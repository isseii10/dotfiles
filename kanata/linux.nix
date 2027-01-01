{ lib, kanata, ... }:

# Linux の kanata。本体だけを入れ、root で動かすサービスは make kanata (kanata/setup-linux.sh) で入れる。
# 入れ方と権限は kanata/README.md
{
  home.packages = [ kanata ];

  # GNOME は Super だけを押して放すとアクティビティ画面を開く。kanata の ⌘+hjkl は Super を外してから矢印を送るので、
  # GNOME には Super だけを押したように見えて、矢印を打つたびに開いてしまう
  dconf.settings."org/gnome/mutter".overlay-key = "";

  home.activation.kanataOutdated = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ "$(readlink /nix/var/nix/gcroots/kanata)" != "${kanata}" ]; then
      echo "the kanata service does not use kanata ${kanata.version} yet: run make kanata (kanata/README.md)" >&2
    fi
  '';
}
