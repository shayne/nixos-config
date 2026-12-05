{ inputs, pkgs, ... }:
let
  # The main 26.05 pin predates the ML-DSA key format used by Yeet OS.
  openssh = inputs.nixpkgs-ssh.legacyPackages.${pkgs.stdenv.hostPlatform.system}.openssh;
in
{
  home.sessionPath = [ "$HOME/bin" ];
  home.file."bin/ssh".source = "${openssh}/bin/ssh";
  home.file."bin/ssh-keygen".source = "${openssh}/bin/ssh-keygen";

  programs.ssh = {
    enable = true;
    settings = {
      "*" = {
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = true;
        KexAlgorithms = "^mlkem768x25519-sha256";
      };

      "orb" = {
        HostName = "localhost";
        User = "default";
        Port = 32222;
        IdentityFile = "~/.orbstack/ssh/id_ed25519";
      };

      "Match originalhost minilab.home.arpa,10.0.4.2 user yeet" = {
        IdentityFile = "~/.ssh/id_mldsa44_ed25519";
        # Otherwise OpenSSH tries the agent's existing Ed25519 key first.
        IdentityAgent = "none";
      };
    };
  };
}
