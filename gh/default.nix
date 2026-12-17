{ ... }:

{
  # 拡張は gh/extensions に1つずつ置く。設定ファイルがあるものはディレクトリにする
  imports = [
    ./extensions/gh-dash
    ./extensions/gh-stack.nix
  ];

  # gh 本体と config.yml を管理する。
  # ログイン情報の hosts.yml は管理せず、端末ごとに gh auth login で作る
  programs.gh = {
    enable = true;
    # 拡張は ~/.local/share/gh/extensions を丸ごとリンクするので、gh extension install では足さない
    settings = {
      git_protocol = "https";
      aliases.co = "pr checkout";
    };
  };
}
