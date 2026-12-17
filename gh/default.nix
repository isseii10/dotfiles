{ pkgs, ... }:

{
  # gh 本体・config.yml・拡張をまとめて管理する。
  # ログイン情報の hosts.yml は管理せず、端末ごとに gh auth login で作る
  programs.gh = {
    enable = true;
    # ~/.local/share/gh/extensions を丸ごとリンクするので、gh extension install では足さない。
    # gh-stack 同梱の skill は skills/default.nix の packagedSkills でリンクする
    extensions = with pkgs; [
      gh-dash
      gh-stack
    ];
    settings = {
      git_protocol = "https";
      aliases.co = "pr checkout";
    };
  };
}
