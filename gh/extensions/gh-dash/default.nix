{ config, pkgs, ... }:

{
  # gh dash で起動する。herdr の popup も gh dash で呼ぶ
  programs.gh.extensions = [ pkgs.gh-dash ];

  xdg.configFile."gh-dash/config.yml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/gh/extensions/gh-dash/config.yml";
}
