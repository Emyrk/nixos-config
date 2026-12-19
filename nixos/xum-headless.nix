{ config, pkgs, ... }:
let
  policy = config.home-manager.users.steven.home.sessionVariables.MUX_POLICY_FILE;
  # Xum writes server.lock after binding the port. Ignore a stale or desktop lock.
  waitForServer = pkgs.writeShellScript "xum-headless-ready" ''
    set -eu
    root="''${XUM_ROOT:-''${MUX_ROOT:-$HOME/.xum}}"
    until ${pkgs.jq}/bin/jq -e --argjson pid "$MAINPID" '.pid == $pid' "$root/server.lock" >/dev/null 2>&1; do
      kill -0 "$MAINPID" 2>/dev/null || exit 1
      ${pkgs.coreutils}/bin/sleep 0.2
    done
  '';
in
{
  # Keep the user manager alive after the last SSH session closes.
  users.users.steven.linger = true;

  # Manual only: no Install.WantedBy. Start with systemctl --user start xum-headless.
  home-manager.users.steven.systemd.user.services.xum-headless = {
    Unit.Description = "Xum headless server";
    Service = {
      Type = "exec";
      Environment = "MUX_POLICY_FILE=${policy}";
      ExecStart = "${pkgs.xum-headless}/bin/xum-headless";
      ExecStartPost = "${waitForServer}";
      TimeoutStartSec = "60s";
      # Xum prints the token on stdout. Read it from the private lockfile instead.
      StandardOutput = "null";
      StandardError = "journal";
    };
  };
}
