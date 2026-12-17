#!/bin/sh
# ctrl+\: snacks.terminal のようにトグルできる popup ターミナル。
#   herdr の popup は閉じるとプロセスごと消えるので、中で tmux のセッションにつなぎ、閉じるときは detach する。
#   セッションは workspace ごとに1つ。最初に開いたときのペインの cwd で始まる。
#   閉じる: popup の中でもう一度 ctrl+\。シェルを exit するとセッションも消える。
#   普段の tmux と混ざらないよう、専用のソケット (-L herdr-popup) と設定 (popup-terminal.tmux.conf) で動かす。
export PATH="$HOME/.nix-profile/bin:/opt/homebrew/bin:$PATH"

dir=$(dirname "$0")
# tmux のセッション名に使えない . と : を _ にする
session="popup-$(printf '%s' "${HERDR_ACTIVE_WORKSPACE_ID:-default}" | tr '.:' '__')"

exec tmux -L herdr-popup -f "$dir/popup-terminal.tmux.conf" \
  new-session -A -s "$session" -c "${HERDR_ACTIVE_PANE_CWD:-$PWD}"
