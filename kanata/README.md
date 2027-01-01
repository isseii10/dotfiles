# キーリマップ (kanata・VIA・Karabiner)

## 分担

キーボードごとに、どこで何を決めるかを分けている。

| どこで | 何を | ファイル |
|---|---|---|
| VIA (キーボード本体) | **配置**: 1キーに1キーコード。Mac 向けの修飾キーの並び、Caps の位置、右 space を `KC_F24` にするなど。Bluetooth・RGB の Fn レイヤーもここ | `via/<キーボード>/layout.json` |
| kanata | **押し方**で変わるもの: tap/hold、記号レイヤー、`'`↔`"`・`;`↔`:`、⌘ 単体で英数・かな、⌘+hjkl、Caps→Control。Neo Ergo・Keychron K2・MacBook 本体のキーボード | `kanata/kanata.kbd` |
| Karabiner-Elements | リマップはしない。kanata が使うドライバー (VirtualHIDDevice) を入れて更新するためだけに残している。キーボードは kanata と取り合わないようすべて `ignore`。詳しくは [`karabiner/README.md`](../karabiner/README.md) | `karabiner/karabiner.json` |

VIA を配置だけにしておくと、kanata のない環境でも Mac 向けの並びのまま打てる。押し方の判定は kanata に一本化しているので、VIA の LT・MT の代わりに kanata の tap-hold を使う。

kanata に移したきっかけは、Neo Ergo の VIA の LT (space で記号レイヤー) で記号が出にくかったこと。ファームウェアの判定は QMK の初期設定のままで、**時間だけ**で決まり、閾値は `TAPPING_TERM` 200ms と思われる (非公式に公開されているソース [qmk_westberry](https://github.com/alexandru0-dev/qmk_westberry) の `keyboards/neo/ergo_trimode` に指定がなく、QMK の初期値が使われる。公式のソースは非公開なので製品と同じかは未確認)。space を 200ms より前に放すと、間に押したキーごと space と文字になる。VIA ではこの閾値を変えられない。

space は左右どちらも、タップで space・ホールドで記号レイヤー。判定のしかたが違う。

- 左 space (と本体キーボードの space): **時間だけ**で判定する (`tap-hold`、140ms)。Neovim の leader (`<leader>e` など) は押し方の癖で「space↓ キー↓ space↑」の同時押しに近くなり、記号の重ね打ちと押す順番が同じになる。ほかのキーとの重なり方で判定すると leader が記号に化けるので、space を押していた長さだけで分ける。100〜130ms では leader が記号に化け、150ms 以上では記号が出にくかった
- 右 space (VIA で `KC_F24`): 記号レイヤーのキーは押した瞬間に hold (`hold-on-press`)、それ以外は PermissiveHold。速く重ねて打っても記号になる。leader には使わない前提

## キーボードを増やすとき

kanata は1つのプロセスが1つの設定ファイルを読む。`kanata.kbd` は Neo Ergo・Keychron K2・本体キーボードを `macos-dev-names-include` で掴んでいる。右 space の F24 は Neo Ergo にしかないので、K2 と本体キーボードの記号レイヤーは space (左 space と同じ時間だけの判定) で使う。本体キーボードの上の段 (明るさ・音量など) だけは `definputdevices` で押されたキーボードを見分けて振り替えている (kanata 経由だと macOS が素の F キーとして受け取るため)。

- **同じ配列で使うキーボード**: `kanata.kbd` の `macos-dev-names-include` に名前を足す (名前は `sudo /opt/kanata/bin/kanata --list`)。
  kanata は起動時につながっていたキーボードしか登録しない (登録したものは抜き差ししても掴み直す)。後からつなぐキーボードは、`kanata/darwin.nix` の見張り役 (`dev.kanata.rescan`、10秒おき) が、kanata が起動時に見つけられなかったと記録した (`doesn't match any connected device`) キーボードがつながっているのを見つけると、kanata を起動し直して掴ませる (続けて3回まで)。見張る名前は Neo Ergo と Keychron K2 なので、足したキーボードも後からつなぐならスクリプトの名前の一覧に足す。
  Karabiner の `ignore` にも足す (足さないと Karabiner が先に掴む。[`karabiner/README.md`](../karabiner/README.md))。
- **配列が違うキーボード**: キーボードごとの設定ファイル (`kanata/<キーボード>.kbd`、`via/<キーボード>/` と同じ名前) と LaunchDaemon (`kanata/darwin.nix`) を1つずつ足す。そのときに `kanata.kbd` も `kanata/neo_ergo.kbd` に改名し、LaunchDaemon の名前も揃える。

## 入れ方 (macOS)

1. `make darwin` で次のものが入る。
   - Karabiner-Elements (cask。上げ方は [`karabiner/README.md`](../karabiner/README.md))。kanata は Karabiner のドライバーを借りるので、ドライバーの版に合う kanata を使う。Karabiner 16・17 のドライバー v8 には kanata v1.13.0 以降が要る。
   - kanata 本体。nixpkgs のもの (版は `flake.nix` の `nixpkgs-kanata` で固定) を `/opt/kanata/bin/kanata` にコピーする (`kanata/darwin.nix`)。中身が変わったときだけ置き換えて起動し直す。
   - LaunchDaemon (`dev.kanata.kanata` と見張り役の `dev.kanata.rescan`、`kanata/darwin.nix`)。
2. `sudo /opt/kanata/bin/kanata --macos-request-permissions` を実行し、システム設定の「プライバシーとセキュリティ」にある「入力監視」と「システムとアプリの保護の上書き」で kanata をオンにする (一覧になければ「＋」で `/opt/kanata/bin/kanata` を追加)。「システムとアプリの保護の上書き」は macOS 27.3 からの名前で、macOS 26 までは「アクセシビリティ」。kanata のログには今も Accessibility と出る。27.3 の「アクセシビリティ」は支援技術のアプリ専用の別の項目。オンにするときの確認画面は、すべての「OK」を押すと許可できる。
   ```
   # システムとアプリの保護の上書き (macOS 26 まではアクセシビリティ)
   open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
   # 入力監視
   open "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
   ```
3. `sudo launchctl kickstart -k system/dev.kanata.kanata` で起動し直す。`/var/log/kanata.log` に `keyboard grabbed` が出れば動いている。

kanata の版を上げると、次の `make darwin` で置き換わり、許可を付け直すまでリマップが止まる。

VIA がキーボードを認識しないときは、メーカーの定義ファイル (JSON) を VIA の「Design」タブで読み込んでから、「Configure」の「Load Saved Layout」で `layout.json` を書き込む (Neo Ergo は https://qwertykeys.com/pages/fw の tri-mode 用)。

## 入れ方 (Linux)

systemd を使うディストリビューション用 (NixOS を除く)。Karabiner のドライバーも、macOS のような許可の設定も要らない。

1. `make linux` (初回は `init.sh`) で次のものが入る。
   - kanata 本体 (`kanata/linux.nix`)。
   - root で動く systemd のサービス (`kanata/kanata.service`)。`kanata/setup-linux.sh` が登録して起動する (途中で sudo を使う)。版もサービスの設定も変わっていなければ何もしない。ここだけやり直すなら `make kanata`。`make home` だけを実行して `run make kanata` と出たら、kanata の版が変わっているので実行する。
2. 日本語入力 (Mozc など) のキー設定で、無変換を「IME をオフ」、変換を「IME をオン」にする。⌘ 単体の英数・かなは、Linux では無変換・変換として届く (Linux の kanata に英数キーがないため)。

macOS と違うところ:

- `kanata.kbd` は共用で、違うところは `(platform (linux) ...)` に分けている。
- 名前で絞らず、つながっているキーボードを全部掴む。あとからつないだものも kanata が自分で掴むので、見張り役はない。
- F キーはどのキーボードでもそのまま送る (`definputdevices` が macOS 専用で、キーボードを見分けられないため)。
- ⌘ は Super として届く。GNOME で Super 単体のアクティビティ画面は切ってある (⌘+hjkl のたびに開くため。`kanata/linux.nix`)。

設定を変えたら `kanata --check -c ~/dotfiles/kanata/kanata.kbd` で確かめ、`sudo systemctl restart kanata`。ログは `journalctl -u kanata`。

ユーザーのサービスにしないのは、自分を `input` グループに入れる必要があり、そうすると自分の権限で動くすべてのプログラムがキー入力を読めるようになるため。

## 権限とセキュリティ (macOS)

kanata は root で動き、キー入力をすべて読める。そのため次の形を保つ。

- **バイナリは `/opt/kanata/bin/kanata` に root:wheel で置く。** ユーザーが書き込める場所 (`/usr/local/bin` など) だと、差し替えで root を取られる。`/nix/store` を直接指さないのは、更新のたびにパスが変わって許可が外れるため。
- **使うのは `cmd` 無効版の `kanata` パッケージ。** 起動ログに `compiled to never allow cmd` と出る。`withCmd = true` にした版は設定からシェルを実行できる。
- **起動引数は `-c` と `--no-wait` だけ。** TCP サーバー (`-p`) は外から操作する口になり、デバッグログ (`-d`・`-t`) は押したキーを記録しうる。
- **起動は launchd から。** herdr のペインから sudo で起動すると、macOS は起動元の herdr の権限で判定するので、「システムとアプリの保護の上書き」の許可が通らない。
- **バイナリが置き換わったら (`make darwin` が知らせる)、「システムとアプリの保護の上書き」と「入力監視」の kanata を削除して追加し直す。** 仮の署名なので、macOS はファイルの中身で許可を覚えている。

## 設定を変えたら (macOS)

```
/opt/kanata/bin/kanata --check -c ~/dotfiles/kanata/kanata.kbd
sudo launchctl kickstart -k system/dev.kanata.kanata
```

ログは `/var/log/kanata.log`。1MB を超えると newsyslog が `kanata.log.0` 〜 `.2` に回す (`kanata/darwin.nix`)。kanata は起動し直すまで回したあとの `.0` に書き続けるので、回した直後は `ls -lt /var/log/kanata.log*` でいちばん新しいものを見る。

スリープ復帰のあとに Neo Ergo が効かなくなるのは、kanata がキーボードを掴み直すときに片方の口を閉じ忘れるため (`IOHIDDeviceOpen error: ... already open Neo Ergo` が出る。karabiner-driverkit 0.4.0 の不具合で、kanata v1.13.0 でも直っていない)。見張り役がログの `re-grabbing input devices` を見つけて kanata を起動し直す。上流で直ったら `kanata/darwin.nix` のこの処理は消す。

kanata が動いているのにリマップが効かないときは、ログに `keyboard grabbed` が出ているかを見る。`macos-continue-if-no-devs-found` で、`macos-dev-names-include` に合うキーボードが見つかるまでエラーを出さずに待つので、名前が合っていないと待ち続けるだけになる。名前は `sudo /opt/kanata/bin/kanata --list` で確かめる。
