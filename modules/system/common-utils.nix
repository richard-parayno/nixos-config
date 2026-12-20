{ self, inputs, ... }:
{
  flake.nixosModules.common-utils =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        cifs-utils # smb/cifs
        sbctl # secure boot
        gvfs # file manager integration for network shares
        samba
        wsdd # ws-discovery daemon for smb share discovery
        cachix # nix binary cache
        pika-backup # backup client
        usbutils # lsusb etc
        mpv # media player
        nwg-look # gtk settings
        fuse # filesystem
        nemo-with-extensions # file manager
        kdePackages.ark # kde file unzipper
        p7zip
        unrar
        libimobiledevice # iphone
        ifuse # iphone
        font-manager # font management for gtk
        brightnessctl # screen brightness control
        wl-clipboard # wayland clipboard
        valent # kde connect but gnome
        pulseaudio # volume control for pulse audio
        inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default # age secrets management from flake
        # themes
        morewaita-icon-theme
        adwaita-icon-theme
        arashi
        iconpack-obsidian
        # theme-obsidian2
        gnome-themes-extra
        # end themes
        easyeffects # audio effects for pipewire
        glib-networking
        restic # backups
      ];

      # enable nh (nix helper)
      programs.nh = {
        enable = true;
        # lets `nh os switch` run without a path (sets NH_FLAKE)
        # TODO: derive from a shared username once that design is settled
        flake = "/home/richard/nixos-config";
        clean.enable = true;
        clean.extraArgs = "--keep-since 4d --keep 3";
      };

    };
}
