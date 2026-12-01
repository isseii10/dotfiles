.PHONY: darwin linux home update

# flake の入力をまとめて更新する。nixpkgs だけ上げると home-manager と版がずれるので、個別には上げない
update:
	nix flake update

# macOS: darwin-rebuild + home-manager
darwin:
	sudo darwin-rebuild switch --flake ".#default" --impure
	home-manager switch --flake . --impure

# Linux(not NixOS): home-manager のみ
linux: home

# home-manager の適用（共通）
home:
	home-manager switch --flake . --impure
