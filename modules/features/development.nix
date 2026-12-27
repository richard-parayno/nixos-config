{ self, inputs, ... }:
{
  flake.nixosModules.development =
    {
      pkgs,
      config,
      ...
    }:
    let
      userName = "richard";
    in
    {
      imports = [
        self.nixosModules.lsp
        # self.nixosModules.hermes-agent
      ];

      environment.systemPackages = with pkgs; [
        # core
        jq
        fastfetch
        unzip
        unrar
        wget
        git
        gh
        btop
        gnupg
        pinentry-all
        wl-clipboard
        ripgrep
        ydotool
        # TTYs
        ghostty
        alacritty
        kitty
        wezterm
        foot
        # Dev tooling
        herdr
        # Backport of https://github.com/NixOS/nixpkgs/pull/607650: devenv's bundled nix 2.35
        # doesn't build against the libgit2 2.0 used by nixComponents_git.
        # TODO: go back to plain `devenv` once that PR reaches nixos-unstable.
        (devenv.override {
          nixVersions = nixVersions // {
            nixComponents_git = nixVersions.nixComponents_2_35;
          };
        })
        zoxide
        zellij
        lazygit
        mise
        bubblewrap
        distrobox
        # Editors
        neovim
        helix
        code-cursor-fhs
        # inputs.zed-flake.packages.${pkgs.stdenv.hostPlatform.system}.default
        zed-editor-fhs
        # AI
        # opencode
        # opencode-desktop
        agent-browser
        claude-code
        amp-cli
        # dev utils
        nodejs_latest
        python315
        bun
        hugo
        # virtualization related
        dnsmasq

      ];

      # "Integrate with 1Password CLI" needs op to be the setgid /run/wrappers/bin/op
      # that this module installs; the bare package can't reach the desktop app.
      # The GUI side lives in modules/system/common-apps.nix.
      programs._1password.enable = true;

      # amp-cli lives in the read-only store; nix handles updates
      environment.sessionVariables.AMP_SKIP_UPDATE_CHECK = "1";

      # enable nix-index-database and wrap comma
      programs.nix-index-database.comma.enable = true;

      # set nvim as default editor
      programs.neovim.defaultEditor = true;

      # enable tmux
      programs.tmux = {
        enable = true;
        clock24 = true;
        plugins = [
          pkgs.tmuxPlugins.resurrect
          pkgs.tmuxPlugins.continuum
          pkgs.tmuxPlugins.yank
        ];
        extraConfig = ''
          set -g default-shell ${pkgs.fish}/bin/fish
          set -g @plugin 'tmux-plugins/tpm'
          set -g @plugin 'tmux-plugins/tmux-resurrect'
          set -g @plugin 'tmux-plugins/tmux-continuum'
          set -g @plugin 'tmux-plugins/tmux-yank'
          set -g extended-keys on
          set -g extended-keys-format csi-u
          set -g mouse on
          set -sg escape-time 0
          set -g status-right 'Continuum status: #{continuum_status}'
        '';
      };

      # Support binaries downloaded outside of Nix, like agent-browser's Chrome.
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          glib
          nspr
          nss
          atk
          at-spi2-atk
          at-spi2-core
          dbus
          cups
          expat
          alsa-lib
          cairo
          gtk3
          libgbm
          libx11
          libxcb
          libxcomposite
          libxcursor
          libxdamage
          libxext
          libxfixes
          libxi
          libxkbcommon
          libxrandr
          libxrender
          libxscrnsaver
          libxtst
          pango
          libxinerama
          libelf
        ];
      };

      # identity, signing and the gh credential helper live in dotfiles/git/config
      programs.git = {
        enable = true;
        lfs.enable = true;
      };

      # ghostty ships a D-Bus activated user unit; registering it lets new
      # windows open in the already-running instance
      systemd.packages = [ pkgs.ghostty ];
      services.dbus.packages = [ pkgs.ghostty ];

      # shells
      programs.zsh.enable = true;
      programs.fish.enable = true;
      programs.zoxide.enable = true;

      # prompt
      programs.starship.enable = true;

      # enable direnv but clean up the outputs when it activates
      programs.direnv.enable = true;
      programs.direnv.settings = {
        global = {
          log_filter = "^$";
        };
      };

      # enable docker
      virtualisation = {
        docker = {
          enable = true;
          rootless = {
            enable = true;
            setSocketVariable = true;
          };
        };
      };

      # enable qemu + virtmanager
      virtualisation.libvirtd.enable = true;
      virtualisation.libvirtd.qemu.vhostUserPackages = [ pkgs.virtiofsd ];
      programs.virt-manager.enable = true;

      # enable passwordless sudo for docker
      security.sudo.extraRules = [
        {
          users = [ userName ];
          commands = [
            {
              command = "/run/current-system/sw/bin/docker";
              options = [ "NOPASSWD" ];
            }
          ];
        }
      ];
    };
}
