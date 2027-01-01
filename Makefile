.PHONY: darwin linux home kanata update

# flake の入力をまとめて更新する。nixpkgs だけ上げると home-manager と版がずれるので、個別には上げない。
# 今は上げると herdr の依存の zig 0.16.0 がビルドできず、home-manager の適用が失敗する。
# zig が直るまで実行しない (経緯と直ったあとの片付けは flake.nix の nixpkgs-kanata)
update:
	nix flake update

# macOS: darwin-rebuild + home-manager
darwin:
	sudo darwin-rebuild switch --flake ".#default" --impure
	home-manager switch --flake . --impure

# Linux (NixOS 以外): home-manager + kanata のサービス
linux:
	$(MAKE) home
	$(MAKE) kanata

# home-manager の適用（共通）
home:
	home-manager switch --flake . --impure

# Linux: kanata をシステムのサービスとして入れる (sudo を使う)。kanata の版もサービスの設定も変わっていなければ何もしない
kanata:
	./kanata/setup-linux.sh
