#!/usr/bin/env bash
# Linux (systemd) で kanata をシステムのサービスとして入れる。make kanata から実行する。
# home-manager はユーザーの権限でしか動かないので、root が要るところだけをここに分けている。
# 何度実行してもよい。kanata の版か kanata.service を変えたら実行し直す。
set -euo pipefail

dir=$(cd "$(dirname "$0")" && pwd)
config="$dir/kanata.kbd"

# 引数がなければ、make home で入った kanata を使う
source=$(readlink -f "${1:-$(command -v kanata || true)}")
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

# 設定が壊れたまま入れ替えると、全部のキーボードが素の配列に戻るので先に確かめる
"$source" --check -c "$config"

# サービスが使う kanata を root のリンクで固定する。nix の掃除で消えなくなり、make home で版が変わっても
# ここを実行し直すまでは今の版で動き続ける
sudo ln -sfn "${source%/bin/kanata}" /nix/var/nix/gcroots/kanata

# kanata は /dev/uinput に仮想キーボードを作る
echo uinput | sudo tee /etc/modules-load.d/kanata.conf >/dev/null
sudo modprobe uinput

sed "s|@CONFIG@|$config|g" "$dir/kanata.service" | sudo tee /etc/systemd/system/kanata.service >/dev/null
if command -v restorecon >/dev/null; then
  sudo restorecon /etc/systemd/system/kanata.service /etc/modules-load.d/kanata.conf
fi

sudo systemctl daemon-reload
sudo systemctl enable kanata.service
sudo systemctl restart kanata.service
# kanata は起動から2秒待ってキーボードを掴む
sleep 4
systemctl --no-pager --lines=15 status kanata.service
