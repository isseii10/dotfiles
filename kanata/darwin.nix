{ config, pkgs, ... }:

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
          break
          ;;
      esac
    done
  '';
in
{
  launchd.daemons.kanata.serviceConfig = {
    Label = "dev.kanata.kanata";
    ProgramArguments = [
      "/opt/kanata/bin/kanata"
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

  launchd.daemons.kanata-rescan.serviceConfig = {
    Label = "dev.kanata.rescan";
    ProgramArguments = [ "${rescan}" ];
    StartInterval = 10;
    StandardOutPath = "/var/log/kanata.log";
    StandardErrorPath = "/var/log/kanata.log";
  };
}
