.PHONY: darwin linux home update

# flake の入力をまとめて更新する。nixpkgs だけ上げると home-manager と版がずれるので、個別には上げない。
# 今は上げると herdr の依存の zig 0.16.0 がビルドできず、home-manager の適用が失敗する。
# zig が直るまで実行しない (経緯と直ったあとの片付けは flake.nix の nixpkgs-kanata)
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
