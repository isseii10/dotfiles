#!/bin/bash
set -e

# 初回のセットアップ。2回目からは make darwin / make linux で適用する。
# 初回は darwin-rebuild も home-manager もまだ無いので、どちらも nix run で呼ぶ。

# nix コマンドを flakes 付きで使う (Nix が flakes 無しで入っている端末でも通るように)
export NIX_CONFIG="extra-experimental-features = nix-command flakes"

if [[ "$OSTYPE" == "darwin"* ]]; then
  # hosts/darwin で homebrew.enable にしているが、nix-darwin は brew 本体を入れない
  if [[ ! -x /opt/homebrew/bin/brew ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
fi

# Nix インストール
if ! command -v nix &>/dev/null && [[ ! -e /nix/var/nix/profiles/default/bin/nix ]]; then
  curl -sSfL https://channels.nixos.org/nix-latest/nix-installer | sh -s -- install --enable-flakes
fi

# Nix デーモンの環境変数を現在のシェルに読み込む
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

if [[ "$OSTYPE" == "darwin"* ]]; then
  # macOS: nix-darwin + home-manager。sudo は環境変数を引き継がないので、フラグで flakes を有効にする
  sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin -- switch --flake ".#default" --impure
fi

# home-manager の適用 (macOS / Linux 共通)
nix run home-manager -- switch --flake . --impure

if [[ "$OSTYPE" == "linux"* ]]; then
  # kanata をシステムのサービスとして入れる (sudo を使う)
  ./kanata/setup-linux.sh
fi

echo "完了。ターミナルを開き直すと、次からは make darwin (macOS) / make linux (Linux) で適用できる。"
