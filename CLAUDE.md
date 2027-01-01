# dotfiles

日本語で会話する。

## 反映の仕組み (Nix)

- nix-darwin + home-manager の flake で管理している。適用は `make darwin` (macOS) / `make linux` (Linux)。`builtins.getEnv` を使うので `--impure` が要る。検証は `nix flake check --impure`。
- ツールごとのディレクトリに `default.nix` を置き、`home.nix` の `imports` に足す。
- 設定ファイルは `mkOutOfStoreSymlink` で `~/dotfiles/...` を直接指す。中身の編集はその場で反映され、再適用が要るのはパッケージやリンクを増減したときだけ。リポジトリの場所は `~/dotfiles` 固定。
- ツールが設定ディレクトリに状態を書き込むもの (herdr のソケットやログ、superfile の `theme/`) は、ディレクトリではなくファイル単位でリンクする。
- リンク先に実ファイルが既にあると switch が止まる。`.bak` に退避してから適用する。
- `git/config` だけは初回にコピーするテンプレート。編集しても `~/.config/git/config` には届かない。
- CLI は `home.packages`、GUI アプリは macOS では `hosts/darwin` の homebrew casks、Linux では `hosts/linux` の `home.packages` で入れる。nixpkgs のバイナリ配布版 (ghostty-bin など) を home-manager の `~/Applications/Home Manager Apps` に置くと、Developer ID 署名のアプリは App Management で守られる。そのため、herdr のペインのように権限のないシェルからは適用が止まる (ペインは launchd 配下の `herdr server` の子で、home-manager に SSH 越しとみなされる)。
- unfree のパッケージを入れるときは、`flake.nix` の `allowUnfreePredicate` に名前を足す。

## skills

- `skills/` の自作 skill は `skills/default.nix` から `~/.claude/skills` と `~/.codex/skills` にリンクする。skill を足したら home-manager を再適用する。
- ツール本体に同梱されている skill（hunk・herdr など）はコピーせず、`skills/default.nix` の `packagedSkills` にパッケージ内のパスを書いてリンクする。ツールを更新すると skill も追従する。バイナリに埋め込まれていてコマンドで書き出す skill (resterm など) は、`generatedSkills` でビルド時に書き出してリンクする。
- 他人の skill はコピーせずプラグインで入れる (Claude Code / Codex とも `mattpocock-skills`)。

## gh

- gh 本体・`config.yml` は `gh/default.nix` の `programs.gh` で管理する。拡張は `gh/extensions/` に1つずつ置き、それぞれ `programs.gh.extensions` に nixpkgs のパッケージを足して `gh/default.nix` の `imports` に加える。設定ファイルを持つ拡張 (gh-dash) はディレクトリにして設定もそこに置く。`~/.local/share/gh/extensions` を丸ごとリンクするので、`gh extension install` では足さない。
- `hosts.yml`（ログイン情報）は管理しない。端末ごとに `gh auth login` で作る。

## herdr

- config.toml の `plugin_action` が使うプラグインは `herdr/default.nix` の `plugins` に足す。home-manager switch の activation が、まだ登録されていないものを入れる。
- 設定を変えたら `herdr config check` してから `herdr server reload-config`。
- popup のコマンドには `HERDR_PANE_ID` が渡らない。呼び出し元のペインは `HERDR_ACTIVE_PANE_ID` で取る。PATH も最小なので `$HOME/.nix-profile/bin` を先頭に足す。
- herdr-nvim のサイドバーは、常駐するデーモン nvim に `--remote-ui` でつないでいるだけ。デーモンの環境変数は最初に起動したときのままなので、`HERDR_PANE_ID` は `nvim/lua/user/extras/smart-splits.lua` で追従させている。デーモンを作り直すときはサイドバーで `:qa` してから開き直す。

## キーリマップ

- kanata・VIA・Karabiner を触るときは、先に `kanata/README.md` を読む (分担、入れ方、権限とセキュリティ)。Karabiner の `ignore` と上げ方は `karabiner/README.md`。

## Neovim

- プラグインは `nvim/lua/user/` (補助的なものは `extras/`) に lazy.nvim の spec を1ファイルずつ書き、`nvim/init.lua` で `register "user.<name>"` / `register "user.extras.<name>"` する。

## コミット

- Conventional Commits で、scope はツール名にする (`feat(nvim): ...`、`fix(herdr): ...`)。
