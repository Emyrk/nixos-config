{ pkgs, ... }:
let
  host = "127.0.0.1";
  port = "6600";
in
{
  users.users.steven.linger = true;
  home-manager.users.steven.systemd.user.services.t3code-headless = {
    Unit.Description = "T3 Code server";
    Install.WantedBy = [ "default.target" ];
    Service = {
      Type = "exec";
      # Keep the desktop app's local environment separate from the always-on host.
      ExecStart = "${pkgs.t3code}/bin/t3 serve --base-dir %h/.t3-headless --host ${host} --port ${port}";
      Environment = "PATH=%h/.local/bin:/etc/profiles/per-user/steven/bin:/run/wrappers/bin:/run/current-system/sw/bin";
      Restart = "always";
      RestartSec = "5s";
      # Pair explicitly instead of logging the startup pairing code.
      StandardOutput = "null";
      StandardError = "journal";
    };
  };

  # Foreground Serve removes only this proxy on stop. Leave HTTPS 443 alone.
  systemd.services.t3code-tailscale = {
    description = "Tailnet-only HTTPS for T3 Code";
    wantedBy = [ "multi-user.target" ];
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
    serviceConfig = {
      ExecStart = "${pkgs.tailscale}/bin/tailscale serve --https=8443 http://${host}:${port}";
      Restart = "always";
      RestartSec = "10s";
    };
  };
}
