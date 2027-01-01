{ pkgs, ... }:

# Linux だけの home-manager の設定。flake.nix が Linux のときだけ読み込む
{
  imports = [ ../../kanata/linux.nix ];

  # NixOS 以外のディストリビューションで、Nix で入れたアプリの .desktop や terminfo などを見つけられるようにする。
  # NixOS では要らないので false にする
  targets.genericLinux.enable = true;

  # home.packages で入れたフォントをアプリから見つけられるようにする
  fonts.fontconfig.enable = true;

  # GUI アプリ (macOS では hosts/darwin の homebrew casks で入れる)
  home.packages = with pkgs; [
    ghostty
    obsidian
    vicinae # ランチャー。macOS の tinycast の代わり
    wl-clipboard # nvim などが Wayland のクリップボードを使うのに要る
  ];
}
