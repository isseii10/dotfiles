{ config, lib, ... }:

let
  # 使う skill と agent だけを入れる。名前を指定しないと pup の skill・agent をすべて (agent は約50件) 入れてしまう。
  # 名前は `pup skills list` で見られる
  skills = [ "dd-pup" "dd-apm" "dd-docs" "dd-logs" "dd-monitors" ];
  agents = [ "logs" "metrics" "traces" "error-tracking" "container-monitoring" "database-monitoring" ];
in
{
  # Datadog CLI (pup) の skill と agent を Claude Code に入れる。
  # pup 本体は nixpkgs に無い (nixpkgs の pup は別物の HTML パーサー) ので、hosts/darwin の Homebrew で入れる。
  # skill は ~/.claude/skills、agent は ~/.claude/agents に書き出され、pup を上げると switch で追従する。
  # activation の PATH は最小限なので Homebrew の bin を足す。pup が無い・失敗しても switch は止めない
  home.activation.pupSkills = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ -z "''${DRY_RUN:-}" ]; then
      (
        PATH="/opt/homebrew/bin:${config.home.profileDirectory}/bin:/usr/bin:/bin:$PATH"
        command -v pup >/dev/null || exit 0
        for name in ${lib.escapeShellArgs (skills ++ agents)}; do
          pup skills install claude-code --name "$name" --yes >/dev/null \
            || echo "[pup] install failed: $name" >&2
        done
      )
    fi
  '';
}
