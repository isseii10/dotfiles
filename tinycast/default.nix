{ config, ... }:

{
  # Tinycast の「設定ファイルを同期」で書き出される設定。
  # ~/.config/tinycast/ には他のファイルが増えるかもしれないので、ファイル単位でリンクする。
  # スクリプトコマンド (scripts/) は Tinycast の設定 → コマンド →「Raycastスクリプトを読み込む」で取り込む。
  # 取り込んだ一覧は settings.json ではなく defaults (customCommands) に入り、スクリプトはこのパスを直接実行する。
  xdg.configFile."tinycast/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/tinycast/settings.json";
}
