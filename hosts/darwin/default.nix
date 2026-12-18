{ config, ... }:

let
  user = config.system.primaryUser;
  asUser = ''launchctl asuser "$(id -u -- ${user})" sudo --user=${user} --'';

  # symbolichotkeys の1項目を無効にする。CustomUserPreferences だと AppleSymbolicHotKeys 全体を
  # 書き換えて、設定画面で変えたほかのショートカットが消えるので、-dict-add で1項目ずつ足す。
  # parameters は macOS の既定値 (設定画面で有効に戻したときのキー)
  disableHotKey = id: parameters: ''
    ${asUser} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add ${toString id} \
      '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array>${
        builtins.concatStringsSep "" (map (p: "<integer>${toString p}</integer>") parameters)
      }</array><key>type</key><string>standard</string></dict></dict>'
  '';
in
{
  imports = [ ../../kanata/darwin.nix ];

  system.stateVersion = 6;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.primaryUser = builtins.getEnv "SUDO_USER";

  # ctrl+cmd を押しながらウィンドウのどこでもドラッグして移動できるようにする
  # (ghostty はタイトルバーを消しているのでマウスで掴む場所がない)。反映にはログインし直しが必要
  system.defaults.NSGlobalDomain.NSWindowShouldDragOnGesture = true;

  # キーリピートとポインタの速さ。どれも設定画面の最大 (最速・最短)。反映にはログインし直しが要ることがある
  system.defaults.NSGlobalDomain = {
    KeyRepeat = 2; # 30ms
    InitialKeyRepeat = 15; # 225ms
    "com.apple.trackpad.scaling" = 3.0;
  };
  system.defaults.".GlobalPreferences"."com.apple.mouse.scaling" = 3.0;
  system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.scrollwheel.scaling" = 1.7;

  # トラックパッドをタップでクリックする。内蔵と Bluetooth の両方のトラックパッドに書かれる。
  # tapBehavior はログイン画面など、ユーザー設定を読む前の場面向け
  system.defaults.trackpad.Clicking = true;
  system.defaults.NSGlobalDomain."com.apple.mouse.tapBehavior" = 1;

  # Dock は自動で隠し、カーソルを乗せたアイコンを拡大する。適用のたびに Dock が再起動する
  system.defaults.dock = {
    autohide = true;
    tilesize = 35;
    magnification = true;
    largesize = 65;
  };

  # メニューバーを自動で隠す。設定画面は controlcenter 側の AutoHideMenuBarOption にも書くので両方そろえる
  system.defaults.NSGlobalDomain._HIHideMenuBar = true;
  system.defaults.CustomUserPreferences."com.apple.controlcenter".AutoHideMenuBarOption = 1;
  system.defaults.CustomUserPreferences.NSGlobalDomain.AppleMenuBarVisibleInFullscreen = true;

  # Spotlight のショートカットを無効にする (64: ⌘Space で検索、65: ⌥⌘Space で Finder の検索)。
  # システムのショートカットはアプリの全体ショートカットより先に効くので、ランチャーに ⌘Space を譲るにはこちらを切る。
  # activateSettings -u でログインし直さずに反映する
  system.activationScripts.postActivation.text = ''
    ${disableHotKey 64 [ 65535 49 1048576 ]}
    ${disableHotKey 65 [ 65535 49 1572864 ]}
    ${asUser} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  '';

  # /etc/zshrc で compinit / promptinit を実行しない。
  # 補完は plugins.zsh で fpath を整えてから compinit するため、二重実行になると
  # fpath の差で毎回 .zcompdump が再生成され起動が遅くなる。プロンプトは starship を使う。
  programs.zsh.enableCompletion = false;
  programs.zsh.promptInit = "";

  homebrew = {
    enable = true;
    # GUI アプリは brew の cask で入れる (CLI は home.packages)。
    # nixpkgs のバイナリ配布版 (ghostty-bin など) を home-manager に置かせると、Developer ID 署名の
    # アプリは App Management で守られ、権限のないシェル (herdr のペインなど) から適用できなくなる。
    # karabiner はドライバとデーモンを入れるので、もともと brew に任せている
    # (nix-darwin のモジュールは nixpkgs 更新のたびに入力監視の許可を付け直す必要が出やすい)。
    # nixpkgs に無い CLI だけ brew で入れる。pup (Datadog CLI) の skill と agent は pup/default.nix で入れる
    taps = [ "datadog-labs/pack" ];
    brews = [ "datadog-labs/pack/pup" ];
    casks = [
      "claude"
      "codex"
      "ghostty"
      "jetbrains-toolbox"
      "karabiner-elements"
      "obsidian"
      "qmk-toolbox"
      "scroll-reverser"
      "thebrowsercompany-dia"
      "tinycast"
      "wezterm"
    ];
  };
}
