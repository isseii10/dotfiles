#!/bin/sh
# lazygit の os.edit / os.editAtLine から呼ぶ。使い方: edit.sh <file> [line]
#   - nvim の中の lazygit ($NVIM あり): lazygit の float を隠し、呼び出し元の nvim で開く
#   - herdr の popup の lazygit (prefix+g): herdr-nvim のサイドバーで開き、lazygit を終わらせて popup を閉じる
#   - それ以外: その場で nvim を起動する
#
# herdr の popup の分岐は、公開されていない動きに頼っている。herdr や herdr-nvim を更新して動かなくなったら次を疑う。
# どれが壊れても、ファイルが開かないか popup の中の nvim で開くだけで、ほかに害はない。
#   1. herdr-nvim の open-link を直接呼んでいる。本来は herdr が Ctrl+クリックで呼ぶもので、
#      クリックされたふりの環境変数 (HERDR_PLUGIN_CLICKED_URL・HERDR_PANE_ID・HERDR_WORKSPACE_ID・HERDR_TAB_ID) を渡している
#   2. open-link のフォーカス (herdr agent focus) はサイドバーでは失敗するので、
#      ペインのラベル "nvim sidebar" で探して herdr plugin pane focus で移し直している
#   3. herdr-nvim の実行ファイルを、インストール先のディレクトリ名 (chmarax.herdr-nvim-<ハッシュ>) から探している
#   4. herdr に popup を閉じるコマンドがないので、祖先から lazygit を探して止めている
#   5. macOS に setsid コマンドがないので、perl の POSIX::setsid で popup から切り離している
# herdr-nvim に「ファイルを指定してサイドバーで開く」公開のアクションができたら、1〜3 はそれに置き換えられる
file=$1
line=$2

if [ -n "$NVIM" ]; then
  nvim --server "$NVIM" --remote-expr "luaeval('SwitchFromLazygit()')" &&
    exec nvim --server "$NVIM" --remote ${line:++$line} "$file"
fi

# popup には HERDR_PANE_ID が渡らず、呼び出し元のペインは HERDR_ACTIVE_PANE_ID に入る
if [ -n "$HERDR_ACTIVE_PANE_ID" ]; then
  # herdr-nvim の Ctrl+クリック (open-link) と同じ入口を使う。サイドバーが閉じていれば開き、行に移ってフォーカスする
  open_link=$(ls -d "$HOME"/.config/herdr/plugins/github/chmarax.herdr-nvim-*/bin/herdr-nvim 2>/dev/null | head -n 1)
  pane=$(herdr pane get "$HERDR_ACTIVE_PANE_ID" 2>/dev/null)
  workspace=$(printf '%s' "$pane" | jq -r '.result.pane.workspace_id // empty')
  tab=$(printf '%s' "$pane" | jq -r '.result.pane.tab_id // empty')
  # lazygit の pid。popup は lazygit が終わると閉じるので、祖先をたどって探しておく
  lazygit=
  pid=$PPID
  while [ "${pid:-1}" -gt 1 ]; do
    if [ "$(basename "$(ps -o comm= -p "$pid")")" = lazygit ]; then
      lazygit=$pid
      break
    fi
    pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
  done
  # 消したファイルなどは open-link が黙って何もしないので、そのときは popup の中の nvim に任せる
  if [ -f "$file" ] && [ -n "$open_link" ] && [ -n "$tab" ] && [ -n "$lazygit" ]; then
    # サイドバーを開くのは数百 ms かかるので、待たずに popup を閉じて裏で開く。
    # popup を閉じるとその端末のプロセスも止まるので、setsid で切り離してから lazygit を止める
    # (先に止めると、切り離す前に popup ごと止められる)
    HERDR_PLUGIN_CLICKED_URL="$file${line:+:$line}" \
      HERDR_PANE_ID="$HERDR_ACTIVE_PANE_ID" \
      HERDR_WORKSPACE_ID="$workspace" \
      HERDR_TAB_ID="$tab" \
      /usr/bin/perl -MPOSIX -e 'POSIX::setsid(); exec @ARGV or die' \
      sh -c '
        kill "$1"
        "$2" open-link
        # open-link はサイドバーに herdr agent focus でフォーカスしようとするが、
        # サイドバーはエージェントのペインではないので失敗する。plugin pane focus で移し直す
        sidebar=$(herdr pane list | jq -r --arg tab "$HERDR_TAB_ID" \
          ".result.panes[] | select(.tab_id == \$tab and .label == \"nvim sidebar\") | .pane_id" | head -n 1)
        [ -n "$sidebar" ] && herdr plugin pane focus "$sidebar"
      ' _ "$lazygit" "$open_link" \
      </dev/null >/dev/null 2>&1 &
    exit 0
  fi
fi

exec nvim ${line:++$line} "$file"
