{
  description = "Shayne's nix-darwin systems and cross-platform packages";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    homebrew-core = { url = "github:homebrew/homebrew-core"; flake = false; };
    homebrew-cask = { url = "github:homebrew/homebrew-cask"; flake = false; };
    homebrew-pointfreeco-tap = { url = "github:pointfreeco/homebrew-tap"; flake = false; };
    homebrew-syscl-tap = { url = "github:syscl/homebrew-tap"; flake = false; };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    nixos-apple-silicon.url = "github:tpwrules/nixos-apple-silicon";
    nix-formatter-pack.url = "github:Gerschtli/nix-formatter-pack";

    # Plugin sources
    fish-foreign-env = { url = "github:oh-my-fish/plugin-foreign-env"; flake = false; };
    fish-fzf = { url = "github:jethrokuan/fzf"; flake = false; };
    tmux-dracula = { url = "github:dracula/tmux"; flake = false; };
    tmux-pain-control = { url = "github:tmux-plugins/tmux-pain-control"; flake = false; };
    tree-sitter-proto = { url = "github:mitchellh/tree-sitter-proto"; flake = false; };
    zoxide-fish = { url = "github:kidonng/zoxide.fish"; flake = false; };
  };

  outputs = { self, nixpkgs, nix-formatter-pack, ... }@inputs:
    let
      libx = import ./lib {
        inherit inputs;
        inherit (self) outputs;
        user = "shayne";
        stateVersion = "23.11";
      };
    in
    libx.loadSystems // {
      formatter = libx.forAllSystems (system:
        nix-formatter-pack.lib.mkFormatter {
          inherit nixpkgs system;
          config.tools = {
            alejandra.enable = false;
            deadnix.enable = true;
            nixpkgs-fmt.enable = true;
            statix.enable = true;
          };
        }
      );

      overlays = import ./overlays { inherit inputs; };
      packages = libx.forAllSystems (system:
        import ./pkgs { pkgs = nixpkgs.legacyPackages.${system}; }
      );
    };
}
