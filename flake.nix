{
  description = "Home Manager configuration of isseiterada";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    # kanata だけを取る、1.13.0 が入った版に固定した nixpkgs。この版以降の nixpkgs-unstable は
    # aarch64-darwin で zig 0.16.0 をビルドできず、herdr が入らないので、全体はまだ上げられない。
    # zig が直って nixpkgs を上げたら、この入力は消して kanata/darwin.nix と kanata/linux.nix を pkgs.kanata に戻す
    nixpkgs-kanata.url = "github:nixos/nixpkgs/dc6ea0273c338051f4e9a3cbfc6f6525e1a04aa0";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-kanata,
      home-manager,
      nix-darwin,
      ...
    }:
    let
      username = builtins.getEnv "USER";
      homeDirectory = builtins.getEnv "HOME";
      system = builtins.currentSystem;
      kanata = nixpkgs-kanata.legacyPackages.${system}.kanata;
      pkgs = import nixpkgs {
        inherit system;
        # unfree は明示したものだけ許可する
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [ "google-chrome" "obsidian" ];
      };
    in
    {
      homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./home.nix ] ++ nixpkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux ./hosts/linux;
        extraSpecialArgs = { inherit username homeDirectory kanata; };
      };

      darwinConfigurations.default = nix-darwin.lib.darwinSystem {
        specialArgs.kanata = nixpkgs-kanata.legacyPackages.aarch64-darwin.kanata;
        modules = [
          ./hosts/darwin
          { nixpkgs.hostPlatform = "aarch64-darwin"; }
        ];
      };
    };
}
