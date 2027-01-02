{
  self,
  inputs,
  ...
}:
let
  userName = "richard";
  hostName = "netrunner";
in
{
  flake.nixosModules.netrunnerConfiguration =
    {
      pkgs,
      config,
      ...
    }:
    {
      imports = [
        self.nixosModules.netrunner-hardware
        self.nixosModules.user
        self.nixosModules.common-system-config
        self.nixosModules.mango # mango wm
        self.nixosModules.plasma # kde plasma
        # self.nixosmodules.gnome # gnome
        self.nixosModules.noctalia # noctalia
        self.nixosModules.gaming # gaming packages
        self.nixosModules.raceiq # AMS2 and LMU telemetry
        self.nixosModules.simcity4 # SimCity 4 mod manager
        self.nixosModules.factory-seat # LMU career mode
        # self.nixosModules.openmw # OpenMW and modding tools
        self.nixosModules.vr # vr support
        self.nixosModules.sunshine
      ];

      # rex shared server; members of the rex group can connect
      services.rex = {
        enable = true;
        # the default rex user has no login shell, so its terminals exit right away
        user = userName;
        # reachable from other devices at rex-netrunner on the tailnet
        tailscale = {
          enable = true;
          hostname = "rex-netrunner";
        };
      };
      # plain `rex` commands use the shared server instead of a personal one
      environment.sessionVariables.REX_SERVER = "/run/rex/server.sock";
      users.users.${userName}.extraGroups = [ "rex" ];

      boot.loader.efi.canTouchEfiVariables = true;
      boot.loader.limine = {
        enable = true;
        maxGenerations = 5;
        secureBoot.enable = true;
      };

      # use agenix
      age.secrets.github-pat.file = self + /secrets/github-pat.age;

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      nix.extraOptions = ''
        !include ${config.age.secrets.github-pat.path}
      '';

      boot.kernelPackages = pkgs.linuxPackages_latest; # default latest from nixpkgs

      networking.hostName = hostName;
      networking.networkmanager.enable = true;
      # nothing here needs the network before graphical login; saves ~6s of boot
      systemd.services.NetworkManager-wait-online.enable = false;

      networking.nftables.enable = true;
      virtualisation.libvirtd.firewallBackend = "nftables";

      hardware = {
        nvidia = {
          package = config.boot.kernelPackages.nvidiaPackages.latest;
          open = true;
          modesetting.enable = true;
          powerManagement.enable = true;
          powerManagement.finegrained = false;
          nvidiaSettings = true;
        };
        graphics = {
          enable = true;
          enable32Bit = true;
          extraPackages = with pkgs; [
            nvidia-vaapi-driver
            libvdpau-va-gl
          ];
        };
      };

      services.xserver.videoDrivers = [ "nvidia" ];

      nixpkgs.config.nvidia.acceptLicense = true;

      # env vars for stuff like vaapi/hardware acceleration on nvidia
      environment.variables = {
        GBM_BACKEND = "nvidia-drm";
        LIBVA_DRIVER_NAME = "nvidia";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        # gdm specific
        GSK_RENDERER = "ngl";
        XCURSOR_SIZE = "32";
        __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
      };

      environment.sessionVariables = {
        # WLR_DRM_NO_ATOMIC = 1;
        NIXOS_OZONE_WL = "1";
        MOZ_ENABLE_WAYLAND = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "wayland";
      };

      services.power-profiles-daemon.enable = true;
      services.upower.enable = true;

      # enable swapfile for hibernation
      swapDevices = [
        {
          device = "/swap";
          size = 30 * 1024;
          options = [ "discard" ];
        }
      ];

      fileSystems."/mnt/SpeedyZwei" = {
        device = "/dev/disk/by-uuid/22865d28-bd6a-4528-96b9-a9a39864492e";
        fsType = "btrfs";
        options = [
          "users" # Allows any user to mount and unmount
          "nofail" # Prevent system from failing if this drive doesn't mount
          "exec" # Allow execution of binaries (required for Steam libraries)
        ];
      };

      system.stateVersion = "25.05";
    };
}
