_:

{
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
    };
  };
}
