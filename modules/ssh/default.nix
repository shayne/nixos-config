{ pkgs, ... }:
let
  # The Macs initiate these OpenSSH logins. Hermes uses Tailscale SSH for root@minilab.
  yeetLogin = {
    IdentityFile = "~/.ssh/id_mldsa44_ed25519";
    IdentityAgent = "none";
    HostKeyAlgorithms = "ssh-mldsa44-ed25519";
    GlobalKnownHostsFile = "${./known_hosts}";
    StrictHostKeyChecking = "yes";
  };
in
{
  home = {
    sessionPath = [ "$HOME/bin" ];
    file = {
      "bin/ssh".source = "${pkgs.openssh}/bin/ssh";
      "bin/ssh-keygen".source = "${pkgs.openssh}/bin/ssh-keygen";
    };
  };

  programs.ssh = {
    enable = true;
    settings = {
      "*" = {
        IdentityFile = "~/.ssh/id_ecdsa";
        IdentitiesOnly = true;
        KexAlgorithms = "^mlkem768x25519-sha256";
      };

      "orb" = {
        HostName = "localhost";
        User = "default";
        Port = 32222;
        IdentityFile = "~/.orbstack/ssh/id_ed25519";
      };

      "Match originalhost minilab.home.arpa,10.0.4.2 user yeet" = yeetLogin;

      # Yeet sets HostName to the guest's LAN or proxy address.
      "Match originalhost yeet-minilab host 10.0.4.200,192.168.100.14 user ubuntu" = yeetLogin;
    };
  };
}
