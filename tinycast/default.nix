{ config, lib, pkgs, ... }:

{
  # Tinycast の「設定ファイルを同期」で書き出される設定。設定画面の変更もこのファイルに書き込まれる。
  # ~/.config/tinycast/ には他のファイルが増えるかもしれないので、ファイル単位でリンクする。
  # 同期を有効にするかどうかはアプリ側 (UserDefaults) にしか保存されない。新しい端末では
  # 設定 › バックアップ (Backup) で「設定ファイルを同期」をオンにし、既存ファイルを「読み込む」を選ぶ。
  # 読み込まないと、アプリの初期設定でこのファイルが上書きされる。
  # macOS 専用
  xdg.configFile."tinycast/settings.json" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/tinycast/settings.json";
  };
}
