# dotfiles

macOS と Linux の開発環境の設定。nix-darwin と home-manager の flake で管理している。

## セットアップ

リポジトリは `~/dotfiles` に置く (場所は固定)。

```sh
git clone https://github.com/isseii10/dotfiles ~/dotfiles
cd ~/dotfiles
./init.sh
```

`init.sh` は Nix (macOS では Homebrew も) が無ければ入れ、macOS では nix-darwin と home-manager、Linux では home-manager と kanata のサービスを適用する。初回は `darwin-rebuild` も `home-manager` もまだ無いので、`make` ではなく `init.sh` を使う。終わったらターミナルを開き直す。

- nix-darwin の適用が `Unexpected files in /etc` で止まったら、挙がったファイル (Nix のインストーラが書き換えた `/etc/zshrc` など) を `*.before-nix-darwin` に改名して `./init.sh` をやり直す。

## 反映

2回目からは `make` で適用する。

| コマンド | 内容 |
|---|---|
| `make darwin` | macOS。`darwin-rebuild switch` のあと `home-manager switch` |
| `make linux` | Linux (NixOS ではない)。`home-manager switch` のあと kanata のサービスを登録する |
| `make home` | `home-manager switch` のみ (共通) |
| `nix flake check --impure` | 検証 |

`flake.nix` が `builtins.getEnv` でユーザー名とホームディレクトリを読むので、どれも `--impure` が要る。

- 設定ファイルは `~/dotfiles/...` を直接指すシンボリックリンクにしている。中身を編集すればその場で反映され、再適用が要るのはパッケージやリンクを増減したときだけ。
- リンク先に実ファイルが既にあると適用が止まる。`.bak` に退避してから適用し直す。
- `git/config` は初回にコピーするだけのテンプレート。編集しても `~/.config/git/config` には届かない。
- CLI は `home.nix` の `home.packages`、GUI アプリは macOS では `hosts/darwin` の homebrew casks、Linux では `hosts/linux` の `home.packages` で入れる。

## 構成

| パス | 内容 |
|---|---|
| `flake.nix` / `home.nix` | flake の入口と home-manager の設定。ツールごとのディレクトリを `home.nix` の `imports` で読み込む |
| `hosts/darwin` / `hosts/linux` | OS ごとの設定。macOS の GUI アプリ (homebrew casks) もここ |
| [`nvim`](nvim/README.md) | Neovim。プラグインの一覧はリンク先 |
| `zsh` / `starship` | シェルとプロンプト |
| `ghostty` / `wezterm` / `terminfo` | ターミナル |
| `herdr` | コーディングエージェント向けのターミナルマルチプレクサ |
| `git` / `delta` / `lazygit` / `gh` (拡張は `gh/extensions`) / `hunk` | Git まわり |
| `superfile` | ファイルマネージャ |
| `resterm` | HTTP クライアント |
| [`kanata`](kanata/README.md) | キーボードのリマップ (Neo Ergo と MacBook 本体)。VIA・Karabiner との分担と入れ方はリンク先 |
| `via` | キーボードごとの VIA のキーマップ |
| [`karabiner`](karabiner/README.md) | kanata が使うドライバーのために入れている Karabiner-Elements の設定 (リマップはしていない)。掴ませないキーボードと上げ方はリンク先 |
| `tinycast` | Tinycast の設定 (`settings.json`) |
| `skills` | Claude Code / Codex の自作 skill |

## Nix の外で入れるもの

- herdr のプラグインは `herdr/default.nix` の `plugins` に書く。home-manager switch のたびに、まだ登録されていないものが入る。
- kanata の許可 (macOS) と VIA のキーマップは手で行う。手順は [`kanata/README.md`](kanata/README.md)。

## skills

- `skills/` の skill は `skills/default.nix` から `~/.claude/skills` と `~/.codex/skills` にリンクする。skill を足したら home-manager を再適用する。
