{ self, inputs, ... }:
{
  flake.nixosModules.mango =
    { pkgs, lib, ... }:
    {
      # config lives in dotfiles/mango/config.conf (see the dotfiles module)

      # started from the config's exec_once; pulls in graphical-session.target
      # so user services bound to the graphical session start under mango
      systemd.user.targets.mango-session = {
        description = "mango compositor session";
        documentation = [ "man:systemd.special(7)" ];
        bindsTo = [ "graphical-session.target" ];
        wants = [ "graphical-session-pre.target" ];
        after = [ "graphical-session-pre.target" ];
      };

      environment.systemPackages = with pkgs; [
        foot
        rofi
        swaybg
        wl-clipboard
        libxcb-wm
      ];

      programs.mango = {
        enable = true;
        package = inputs.mango.packages.${pkgs.stdenv.hostPlatform.system}.mango;
      };

      xdg.portal = {
        enable = true;
        # extraPortals = with pkgs; [
        #   xdg-desktop-portal-gtk
        #   xdg-desktop-portal-wlr
        #   xdg-desktop-portal
        #   kdePackages.xdg-desktop-portal-kde
        # ];
        xdgOpenUsePortal = true;
        config = {
          mango = {
            "org.freedesktop.impl.portal.Secret" = lib.mkForce "kwallet";
            "org.freedesktop.impl.portal.FileChooser" = "gtk";
          };
          kde = {
            "org.freedesktop.impl.portal.ScreenCast" = "kde";
            "org.freedesktop.impl.portal.Screenshot" = "kde";
            "org.freedesktop.impl.portal.FileChooser" = "kde";
          };
        };
      };

      environment.sessionVariables = {
        # XDG_CURRENT_DESKTOP = "mango";
        # QT_QPA_PLATFORM = "wayland";
        # QT_QPA_PLATFORMTHEME = "gtk3";
        # QT_QPA_PLATFORMTHEME_QT6 = "gtk3";
      };
    };
}
