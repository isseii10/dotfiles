{
  config,
  lib,
  pkgs,
  username,
  homeDirectory,
  ...
}:

{
  imports = [
    ./git
    ./zsh
    ./wezterm
    ./ghostty
    ./herdr
    ./skills
    ./hunk
    ./nvim
    ./starship
    ./karabiner
    ./lazygit
    ./delta
    ./superfile
    ./gh
    ./gh-dash
    ./pup
    ./resterm
    ./terminfo
    ./tinycast
    ./mise
  ];
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = username;
  home.homeDirectory = homeDirectory;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages =
    with pkgs;
    [
      # Nix tools
      nerd-fonts.jetbrains-mono
      udev-gothic-nf
      nil
      nixfmt

      # Build tools
      cmake
      gcc
      gnumake
      tree-sitter
      unzip

      # Libraries
      sqlite

      # Shell & terminal utilities
      bat
      bottom
      btop
      direnv
      eza
      fd
      fzf
      gdu
      mcat
      ripgrep
      tmux
      vivid
      zoxide

      # Development tools
      gh-dash # herdr の popup が gh-dash を直接呼ぶ。gh 本体と拡張は gh/default.nix
      grpcurl
      herdr
      hunk
      imagemagick
      mermaid-cli
      plantuml
      protobuf
      shellcheck
      uv

      # Kubernetes / Cloud
      awscli2
      ssm-session-manager-plugin # aws ssm start-session（ポートフォワード）に必要
      kubectx
      kustomize

      # Database
      lazydocker
      mysql84
      postgresql_18
      redis

      # Cross-platform utilities
      zbar

      # Networking
      termshark
      wireshark
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      # macOS-only utilities (GUI アプリは hosts/darwin の homebrew casks で入れる)
      pngpaste
      terminal-notifier
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      chromium
    ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/isseiterada/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
    # mmdc (mermaid-cli) が図を描くときに裏で起動するブラウザ。nixpkgs の chromium は darwin に
    # ないので google-chrome を使う。home.packages には入れず、パスで参照するだけにしている
    # (入れると ~/Applications/Home Manager Apps にアプリとして並び、App Management で守られる)
    PUPPETEER_EXECUTABLE_PATH =
      if pkgs.stdenv.hostPlatform.isDarwin
      then "${pkgs.google-chrome}/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
      else "${pkgs.chromium}/bin/chromium";
    SQLITE_LIB_PATH =
      if pkgs.stdenv.hostPlatform.isDarwin then
        "${pkgs.sqlite.out}/lib/libsqlite3.dylib"
      else
        "${pkgs.sqlite.out}/lib/libsqlite3.so";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
