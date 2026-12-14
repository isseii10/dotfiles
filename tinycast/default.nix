{ config, ... }:

{
  # Tinycast の「設定ファイルを同期」で書き出される設定。設定画面の変更もこのファイルに書き込まれる。
  # ~/.config/tinycast/ には他のファイルが増えるかもしれないので、ファイル単位でリンクする。
  xdg.configFile."tinycast/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/tinycast/settings.json";
}
