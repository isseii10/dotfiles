{ pkgs, ... }:

{
  # 同梱の skill は skills/default.nix の packagedSkills でリンクする
  programs.gh.extensions = [ pkgs.gh-stack ];
}
