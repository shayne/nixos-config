{ config, currentSystemName, inputs, lib, pkgs, myModulesPath, ... }:

let
  inherit (pkgs.stdenv) isDarwin isLinux;
  useGitHubP384 = builtins.elem currentSystemName [ "m5mbp" "m5studio" ];
in
{
  # Home-manager 22.11 requires this be set. We never set it so we have
  # to use the old state version.
  home = {
    stateVersion = "18.09";

    #---------------------------------------------------------------------
    # Packages
    #---------------------------------------------------------------------

    packages = with pkgs; [
      age
      bat
      bind
      fd
      ffmpeg
      fzf
      gcc
      gh
      # go
      google-cloud-sdk
      gopls
      htop
      httpie
      hub
      jq
      nix-diff
      nodejs # Node is required for Copilot.vim
      prettier
      ookla-speedtest
      (python3.withPackages (ps: with ps; [
        pyyaml
      ]))
      ripgrep
      rlwrap
      silver-searcher-ng
      sops
      tree
      tui-use # TUI automation for terminal sessions
      upterm # Terminal sharing
      watch
      zoxide

      # unstable packages
      # ...
    ] ++ (lib.optionals isLinux [
      ramfetch
      traceroute
      whois
    ]);

    #---------------------------------------------------------------------
    # Env vars and dotfiles
    #---------------------------------------------------------------------

    sessionVariables = {
      LANG = "en_US.UTF-8";
      LC_CTYPE = "en_US.UTF-8";
      LC_ALL = "en_US.UTF-8";
      CLICOLOR = "1";
      EDITOR = "nvim";
      ET_NO_TELEMETRY = "1";
      PAGER = "less -FirSwX";
      MANPAGER = "${pkgs.bat}/bin/bat -l man -p";
      SOPS_AGE_SSH_PRIVATE_KEY_FILE = "${config.home.homeDirectory}/.ssh/id_ed25519";
    };

    # Prevent the "Last login" message from showing up
    file.".hushlogin".text = "";
  };

  imports = [
    ./hermes
    ./pi
    ./sops.nix
    (myModulesPath + "/bash")
    (myModulesPath + "/custom-fonts")
    (myModulesPath + "/fish")
    (myModulesPath + "/neovim")
    (myModulesPath + "/ssh")
    (myModulesPath + "/tree-sitter")
  ];

  xdg = {
    enable = true;
    configFile = {
      "git/allowed_signers".text = ''
        79330+shayne@users.noreply.github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKxq71dQw4zBQAe3mtfiNwuCwP0Lu8x9PdRVxy2+T8Pw
        79330+shayne@users.noreply.github.com ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBFWGF/onZrjnXoZLOd02qAXZVUExQa0jWc64Ju79AM/ixUd04FOzYVjswrLpNzbWOHZAj3jcd6w/2yiggScq3LUs6Ud95frbDrZO+IHUCa2CWqzby3j7fjO5dMoxXBkS+w==
      '';
      "yeet/config.toml" = lib.mkIf isDarwin {
        text = ''
          default_host = "yeet-minilab"
          hosts = ["yeet-hetz"]
        '';
      };
    };
  };

  # Home Manager's manpage generation currently forces options docs evaluation
  # and triggers an upstream string-context warning during darwin-rebuild.
  manual = {
    manpages.enable = false;
    html.enable = false;
    json.enable = false;
  };

  #---------------------------------------------------------------------
  # Programs
  #---------------------------------------------------------------------
  programs = {
    direnv = {
      enable = true;
      nix-direnv = {
        enable = true;
      };
      config = {
        whitelist = {
          exact = [ "$HOME/.envrc" ];
        };
      };
    };

    ssh.settings."github.com ssh.github.com" = lib.mkIf useGitHubP384 {
      IdentityFile = "~/.ssh/id_ecdsa";
      IdentityAgent = "none";
    };

    git = {
      enable = true;
      signing = {
        format = "ssh";
        key = "${config.home.homeDirectory}/.ssh/"
          + (if useGitHubP384 then "id_ecdsa" else "id_ed25519.pub");
        signByDefault = true;
      };
      settings = {
        user = {
          name = "shayne";
          email = "79330+shayne@users.noreply.github.com";
        };
        alias = {
          cleanup = "!git branch --merged | grep -v '\\*\\|master\\|develop' | xargs -n 1 -r git branch -d";
          prettylog = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
          root = "rev-parse --show-toplevel";
          amend = "commit --amend --no-edit";
        };
        branch.autosetuprebase = "always";
        color.ui = true;
        core.askPass = ""; # needs to be empty to use terminal for ask pass
        credential.helper = "store"; # want to make this more secure
        fetch.prune = true;
        gitbutler.signCommits = true;
        github.user = "shayne";
        gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
        init.defaultBranch = "main";
        push.default = "tracking";
      };
    };

    diff-so-fancy = {
      enable = true;
      enableGitIntegration = true;
    };

    go = {
      enable = true;
      package = pkgs.unstable.go_1_26;
    };

    ssh.enableDefaultConfig = false;

    tmux = {
      enable = true;
      package = if isDarwin then null else pkgs.tmux;
      terminal = "xterm-256color";
      shortcut = "a";
      secureSocket = false;

      extraConfig = ''
        set -ga terminal-overrides ",*256col*:Tc"
        set -g mouse on

        set -g @dracula-plugins "time"

        bind a send-prefix
        bind -n C-k send-keys "clear"\; send-keys "Enter"

        run-shell ${inputs.tmux-pain-control}/pain_control.tmux
        run-shell ${inputs.tmux-dracula}/dracula.tmux
      '';
    };

  };
}
