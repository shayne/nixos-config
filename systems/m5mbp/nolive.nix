{ config, inputs, pkgs, ... }:
let
  user = config.system.primaryUser;
  logPath = "${config.users.users.${user}.home}/Library/Logs/NoLive.log";
  nolive = "/Applications/NoLive.app/Contents/MacOS/nolive";
  noliveGrant = pkgs.writeShellScript "nolive-grant" ''
    set -o pipefail
    if ${nolive} status --json | ${pkgs.jq}/bin/jq -e '
      .live_activity_api == true and (.live_activity_writable == false or .controlcenter_access == false)
    ' >/dev/null; then
      exec ${nolive} grant
    fi
  '';
in
{
  nix-homebrew.taps."syscl/homebrew-tap" = inputs.homebrew-syscl-tap;
  homebrew.taps = [ "syscl/tap" ];
  homebrew.casks = [ "syscl/tap/nolive" ];

  home-manager.users.${user}.launchd.agents = {
    # Keep NoLive's label so `nolive grant` can restart the agent after approval.
    nolive = {
      enable = true;
      config = {
        Label = "io.nolive.agent";
        ProgramArguments = [ nolive "daemon" ];
        LimitLoadToSessionType = [ "Aqua" ];
        RunAtLoad = true;
        KeepAlive.SuccessfulExit = false;
        StandardOutPath = logPath;
        StandardErrorPath = logPath;
      };
    };

    # Request access in the GUI session without blocking activation or looping on cancel.
    nolive-grant = {
      enable = true;
      config = {
        ProgramArguments = [ "${noliveGrant}" ];
        LimitLoadToSessionType = [ "Aqua" ];
        RunAtLoad = true;
      };
    };
  };
}
