{ config, lib, pkgs, ... }:

{
  # macOS 専用
  xdg.configFile."karabiner" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/karabiner";
  };
}
