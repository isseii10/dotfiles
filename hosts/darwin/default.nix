{ config, ... }:

let
  user = config.system.primaryUser;
  asUser = ''launchctl asuser "$(id -u -- ${user})" sudo --user=${user} --'';
  screenshotDir = "/Users/${user}/Pictures/Screenshots";

  # symbolichotkeys の無効にした1項目。parameters は [文字コード キーコード 修飾キー] で、
  # 設定画面で有効に戻したときに使われるキー
  disabledHotKey = parameters: {
    enabled = false;
    value = {
      inherit parameters;
      type = "standard";
    };
  };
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

  # Finder は拡張子と隠しファイルを常に見せ、リスト表示にする。検索は今のフォルダから。
  # 適用のたびに Finder が再起動する
  system.defaults.finder = {
    AppleShowAllExtensions = true;
    AppleShowAllFiles = true;
    ShowPathbar = true;
    ShowStatusBar = true;
    FXPreferredViewStyle = "Nlsv";
    FXDefaultSearchScope = "SCcf";
    FXEnableExtensionChangeWarning = false;
    _FXShowPosixPathInTitle = true;
  };
  # ネットワークドライブと USB に .DS_Store を作らない
  system.defaults.CustomUserPreferences."com.apple.desktopservices" = {
    DSDontWriteNetworkStores = true;
    DSDontWriteUSBStores = true;
  };

  # スクリーンショットをデスクトップではなく専用のフォルダに保存する。
  # フォルダが無いと保存先が既定に戻るので、適用時に作る (postActivation)
  system.defaults.screencapture.location = screenshotDir;

  # メニューバーを自動で隠す。設定画面は controlcenter 側の AutoHideMenuBarOption にも書くので両方そろえる
  system.defaults.NSGlobalDomain._HIHideMenuBar = true;
  system.defaults.CustomUserPreferences."com.apple.controlcenter".AutoHideMenuBarOption = 1;
  system.defaults.CustomUserPreferences.NSGlobalDomain.AppleMenuBarVisibleInFullscreen = true;

  # システムのショートカットの変更。AppleSymbolicHotKeys は丸ごと書き換わるので、
  # ここに書いていない項目は macOS の既定に戻る (設定画面で変えても適用のたびに消える)。
  # システムのショートカットはアプリの全体ショートカットより先に効くので、ランチャーに ⌘Space を譲るには Spotlight を切る
  system.defaults.CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
    # ⌘Esc: 次のウィンドウを操作対象にする (同じアプリのウィンドウを順に切り替える。⇧ を足すと逆順)。
    # 既定の ⌘` は、Neo Ergo に ` の単独キーがなく押しにくい
    "27" = {
      enabled = true;
      value = {
        parameters = [ 65535 53 1048576 ];
        type = "standard";
      };
    };
    # 同じ ⌘Esc を既定で使う項目。残すと "27" と取り合うので切る (設定画面での名前は未確認。
    # 260 はゲームオーバーレイと思われる)
    "73" = disabledHotKey [ 65535 53 1048576 ];
    "260" = disabledHotKey [ 65535 53 1048576 ];
    "64" = disabledHotKey [ 65535 49 1048576 ]; # ⌘Space: Spotlight 検索を表示
    "65" = disabledHotKey [ 65535 49 1572864 ]; # ⌥⌘Space: Finder の検索ウインドウを表示
  };

  # スクリーンショットの保存先を作り、ショートカットの変更をログインし直さずに反映する
  system.activationScripts.postActivation.text = ''
    ${asUser} mkdir -p ${screenshotDir}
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
