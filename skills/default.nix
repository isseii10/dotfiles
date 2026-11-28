{ config, lib, ... }:

let
  skillsDir = "${config.home.homeDirectory}/dotfiles/skills";
  entries = builtins.readDir skillsDir;
  skillNames = builtins.filter
    (name: name != ".system" && builtins.getAttr name entries == "directory")
    (builtins.attrNames entries);
  skillLinksFor = target: lib.listToAttrs (map
    (name: {
      name = "${target}/${name}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${skillsDir}/${name}";
    })
    skillNames);
in
{
  home.file = skillLinksFor ".claude/skills"
    // skillLinksFor ".codex/skills";
}
