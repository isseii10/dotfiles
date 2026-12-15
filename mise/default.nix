{ config, pkgs, ... }:

{
  home.packages = [ pkgs.mise ];

  # `mise use -g` が書き込むのは config.toml だけなので、ファイル単位でリンクする。
  xdg.configFile."mise/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/mise/config.toml";
}
