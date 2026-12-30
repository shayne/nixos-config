{ config, pkgs, ... }:
let
  localModel = import ../local-inference.nix;
in
{
  targets.darwin.currentHostDefaults."com.apple.universalcontrol".Disable = true;

  home.file."Library/Application Support/com.mitchellh.ghostty/config.ghostty" = {
    force = true;
    text = ''
      theme = light:One Half Light,dark:Dracula PRO
      # theme = Tomorrow

      font-family = "BerkeleyMono Nerd Font"
      font-size = 15

      window-width = 100
      window-height = 30

      window-padding-x = 6
      window-padding-y = 6
      window-padding-balance = true

      macos-option-as-alt = true

      keybind = global:cmd+ctrl+t=toggle_quick_terminal

      shell-integration = fish

      cursor-invert-fg-bg = true
      keybind = shift+enter=text:\n
    '';
  };

  home.packages = with pkgs; [
    docker-client
    gnugrep
    nil
    yt-dlp

    unstable.devenv
  ];

  programs.fish = {
    shellAliases = {
      tailscale = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
    };
  };

  sops.secrets = {
    ghostty_dracula_pro = { };
    linearmouse_config = { };
  };

  xdg.configFile."ghostty/themes/Dracula PRO" = {
    force = true;
    source = config.lib.file.mkOutOfStoreSymlink config.sops.secrets.ghostty_dracula_pro.path;
  };

  xdg.configFile."linearmouse/linearmouse.json" = {
    force = true;
    source = config.lib.file.mkOutOfStoreSymlink config.sops.secrets.linearmouse_config.path;
  };

  xdg.configFile."opencode/opencode.json" = {
    force = true;
    text = builtins.toJSON {
      "$schema" = "https://opencode.ai/config.json";
      model = "${localModel.provider}/${localModel.id}";
      plugin = [ "superpowers@git+https://github.com/obra/superpowers.git" ];
      provider.${localModel.provider} = {
        npm = "@ai-sdk/openai-compatible";
        name = "Local RTX 4090";
        options = {
          baseURL = localModel.baseUrl;
          apiKey = "{env:LOCAL_LLM_API_KEY}";
          timeout = false;
        };
        models.${localModel.id} = {
          inherit (localModel) name reasoning;
          tool_call = true;
          interleaved.field = "reasoning_content";
          limit = {
            context = localModel.contextWindow;
            output = localModel.maxTokens;
          };
        };
      };
    };
  };
}
