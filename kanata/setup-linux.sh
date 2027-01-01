#!/usr/bin/env bash
# Linux (systemd) で kanata をシステムのサービスとして入れる。init.sh・make linux・make kanata から実行する。
# home-manager はユーザーの権限でしか動かないので、root が要るところだけをここに分けている。
# 何度実行してもよい。入っているものと同じなら何もしない。
set -euo pipefail

dir=$(cd "$(dirname "$0")" && pwd)
config="$dir/kanata.kbd"

unit=/etc/systemd/system/kanata.service
gcroot=/nix/var/nix/gcroots/kanata

# make home で入った kanata を使う。初回は PATH にまだ入っていないので、プロファイルの中も探す
source=$(PATH="$PATH:$HOME/.nix-profile/bin:$HOME/.local/state/nix/profile/bin" command -v kanata || true)
source=$(readlink -f "$source" || true)
case "$source" in
  /nix/store/*/bin/kanata) ;;
  *)
    echo "kanata が /nix/store に見つかりません。先に make home を実行してください" >&2
    exit 1
    ;;
esac

# サービスは root で動くので、/nix/store をユーザーが書き換えられる (シングルユーザーの) Nix では使わない
if [ "$(stat -c %u "$source")" != 0 ]; then
  echo "$source の所有者が root ではありません。Nix をマルチユーザーで入れ直してください" >&2
  exit 1
fi

rendered=$(sed "s|@CONFIG@|$config|g" "$dir/kanata.service")
if [ "$(readlink "$gcroot")" = "${source%/bin/kanata}" ] \
  && [ "$(cat "$unit" 2>/dev/null)" = "$rendered" ] \
  && systemctl is-enabled --quiet kanata.service \
  && systemctl is-active --quiet kanata.service; then
  echo "kanata のサービスは最新です (kanata.kbd を変えたときは sudo systemctl restart kanata)"
  exit 0
fi

# 設定が壊れたまま入れ替えると、全部のキーボードが素の配列に戻るので先に確かめる
"$source" --check -c "$config"

# サービスが使う kanata を root のリンクで固定する。nix の掃除で消えなくなり、make home で版が変わっても
# ここを実行し直すまでは今の版で動き続ける
sudo ln -sfn "${source%/bin/kanata}" "$gcroot"

# kanata は /dev/uinput に仮想キーボードを作る
echo uinput | sudo tee /etc/modules-load.d/kanata.conf >/dev/null
sudo modprobe uinput

echo "$rendered" | sudo tee "$unit" >/dev/null
if command -v restorecon >/dev/null; then
  sudo restorecon "$unit" /etc/modules-load.d/kanata.conf
fi

sudo systemctl daemon-reload
sudo systemctl enable kanata.service
sudo systemctl restart kanata.service
# kanata は起動から2秒待ってキーボードを掴む
sleep 4
systemctl --no-pager --lines=15 status kanata.service
