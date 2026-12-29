{ config, pkgs, kanata, ... }:

# kanata の LaunchDaemon (dev.kanata.kanata)。入れ方と権限は kanata/README.md。
# 設定ファイルのパスは make darwin を実行したユーザー (system.primaryUser) のホームから作るので、
# ユーザー名の違う Mac でもそのまま使える。
let
  # kanata は起動時につながっていたキーボードしか登録しない (抜き差しなら掴み直す)。
  # 起動時になかった外付けキーボードを後から掴ませるため、どれかが新しくつながった瞬間に kanata を起動し直す。
  # 名前は kanata.kbd の macos-dev-names-include と揃える。
  rescan = pkgs.writeShellScript "kanata-rescan" ''
    state=/var/run/dev.kanata.rescan.present
    # hidutil はつながっている HID デバイスだけを一覧にする。ioreg で全プロパティを出すより十数倍軽い
    list=$(/usr/bin/hidutil list)
    now=""
    for name in "Neo Ergo" "Keychron K2"; do
      if echo "$list" | /usr/bin/grep -q " $name "; then
        now="$now$name;"
      fi
    done
    prev=$(/bin/cat "$state" 2>/dev/null)
    echo "$now" > "$state"
    # 前回なかった名前が今回あれば、新しくつながったとみなす
    IFS=';'
    for name in $now; do
      case ";$prev" in
        *";$name;"*) ;;
        *)
          echo "$(/bin/date '+%H:%M:%S') $name connected, restarting kanata"
          /bin/launchctl kickstart -k system/dev.kanata.kanata
          exit 0
          ;;
      esac
    done
    unset IFS

    # スリープ復帰などで仮想キーボードとの接続が切れると、kanata はキーボードを放して掴み直す。
    # このとき Neo Ergo のように同じ名前の口を2つ持つキーボードは、片方を閉じ忘れて掴み直せない
    # (karabiner-driverkit 0.4.0 が名前ごとに1つしか覚えないため)。プロセスを起動し直せば解放される。
    # ログの最後が「起動」でなく「掴み直し」なら起動し直す。回した直後の kanata は .0 に書くので両方見る。
    # launchd の間隔は10秒なので、その間も2秒おきに見て早く気づく。
    for _ in 1 2 3 4; do
      last=$(/bin/cat /var/log/kanata.log.0 /var/log/kanata.log 2>/dev/null \
        | /usr/bin/grep -aE 'kanata v.* starting|re-grabbing input devices' | /usr/bin/tail -n 1)
      case "$last" in
        *"re-grabbing input devices"*)
          echo "$(/bin/date '+%H:%M:%S') input re-grabbed after output loss, restarting kanata"
          /bin/launchctl kickstart -k system/dev.kanata.kanata
          exit 0
          ;;
      esac
      /bin/sleep 2
    done
  '';

  binary = "/opt/kanata/bin/kanata";
in
{
  # nixpkgs の kanata (版は flake.nix の nixpkgs-kanata で決まる) を /opt/kanata/bin にコピーして使う。
  # /nix/store を直接指さない理由:
  # - 入力監視と「システムとアプリの保護の上書き」(旧アクセシビリティ) の許可は、パスとバイナリの中身に結びつく。
  #   store のパスは中身が同じでも変わることがあり、そのたびに許可が外れる
  # - 設定画面の「＋」で選ぶパスがいつも同じになり、一覧に古い store のパスが溜まらない
  # 中身が同じなら触らないので許可は残る。中身が変わる更新では、コピーしていても許可の付け直しが要る。
  # nixpkgs 版は /nix/store の libiconv を読み込むので、/opt に置いても /nix がマウントされるまでは起動できない
  # (異常終了しても下の KeepAlive が起動し直す)。
  #
  # launchd の登録より前に動く extraActivation で置く (初回はまだ登録がないので kickstart の失敗は無視する)
  system.activationScripts.extraActivation.text = ''
    if ! /usr/bin/cmp -s ${kanata}/bin/kanata ${binary}; then
      echo "installing kanata ${kanata.version} to ${binary}..." >&2
      /usr/bin/install -d -o root -g wheel -m 755 /opt/kanata /opt/kanata/bin
      /usr/bin/install -o root -g wheel -m 755 ${kanata}/bin/kanata ${binary}.new
      /bin/mv -f ${binary}.new ${binary}
      /bin/launchctl kickstart -k system/dev.kanata.kanata 2>/dev/null || true
      echo "kanata was replaced: remove and re-add it in System & App Protection Override (formerly Accessibility) and Input Monitoring (kanata/README.md)" >&2
    fi
  '';

  launchd.daemons.kanata.serviceConfig = {
    Label = "dev.kanata.kanata";
    ProgramArguments = [
      binary
      "-c"
      "/Users/${config.system.primaryUser}/dotfiles/kanata/kanata.kbd"
      # エラー時に Enter 待ちで止まらず終了し、KeepAlive で起動し直させる
      "--no-wait"
    ];
    RunAtLoad = true;
    KeepAlive.SuccessfulExit = false;
    StandardOutPath = "/var/log/kanata.log";
    StandardErrorPath = "/var/log/kanata.log";
  };

  # /var/log/kanata.log が上限なく育たないよう、1MB を超えたら回して3世代残す。
  # N: シグナルを送らない (kanata はログを開き直せないので、シグナルを送ると止まる)。
  # 圧縮しない: kanata は起動し直すまで回したあとの .0 に書き続けるので、圧縮すると以降の記録が消える。
  environment.etc."newsyslog.d/kanata.conf".text = ''
    # logfilename        [owner:group] mode count size(KB) when flags
    /var/log/kanata.log  root:wheel    644  3     1024     *    N
  '';

  launchd.daemons.kanata-rescan = {
    # スクリプトは /nix/store にあり、Mac の起動直後はまだ /nix がマウントされていないことがある。ProgramArguments で
    # 直接指すと起動に失敗したまま再試行されないので、マウントを待ってから実行する command で書く
    command = "${rescan}";
    serviceConfig = {
      Label = "dev.kanata.rescan";
      StartInterval = 10;
      StandardOutPath = "/var/log/kanata.log";
      StandardErrorPath = "/var/log/kanata.log";
    };
  };
}
