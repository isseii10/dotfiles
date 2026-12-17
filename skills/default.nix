{ config, lib, pkgs, ... }:

let
  skillsDir = "${config.home.homeDirectory}/dotfiles/skills";
  # ツール本体に同梱されている skill。インストールしたバージョンのものをリンクする
  packagedSkills = {
    hunk-review = "${pkgs.hunk}/skills/hunk-review";
    herdr = "${pkgs.herdr}/share/skills/herdr/herdr";
    gh-stack = "${pkgs.gh-stack}/share/skills/gh-stack/gh-stack";
  };
  # バイナリに埋め込まれていて、コマンドで書き出す skill。ビルド時に書き出してリンクする
  generatedSkills = {
    resterm = "${pkgs.runCommand "resterm-skill" { } ''
      ${pkgs.resterm}/bin/resterm skill --dir $out
    ''}/resterm";
  };
  # ツール側で置き場所が変わった skill は、リンクせずに警告だけ出す（適用は止めない）
  skillExists = src: builtins.pathExists "${src}/SKILL.md";
  foundSkills = lib.filterAttrs (_: skillExists) packagedSkills // generatedSkills;
  missingSkills = lib.filterAttrs (_: src: !skillExists src) packagedSkills;
  entries = builtins.readDir skillsDir;
  skillNames = builtins.filter
    (name: name != ".system" && builtins.getAttr name entries == "directory")
    (builtins.attrNames entries);
  skillLinksFor = target: lib.listToAttrs (map
    (name: {
      name = "${target}/${name}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${skillsDir}/${name}";
    })
    skillNames)
  // lib.mapAttrs'
    (name: src: lib.nameValuePair "${target}/${name}" { source = src; })
    foundSkills;
in
{
  home.file = skillLinksFor ".claude/skills"
    // skillLinksFor ".codex/skills";

  warnings = lib.mapAttrsToList
    (name: src: "packaged skill '${name}' not found: ${src}/SKILL.md (skills/default.nix の packagedSkills を直す)")
    missingSkills;
}
