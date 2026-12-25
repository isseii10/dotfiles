{ config, ... }:

{
  # IdeaVim は ~/.ideavimrc が無ければ ~/.config/ideavim/ideavimrc を読む
  xdg.configFile."ideavim/ideavimrc".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ideavim/ideavimrc";
}
