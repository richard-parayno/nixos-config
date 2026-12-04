{ ... }:
{
  flake.nixosModules.flameshot =
    { pkgs, ... }:
    {
      # settings live in dotfiles/flameshot/flameshot.ini (see the dotfiles module)
      environment.systemPackages = with pkgs; [
        grim
        flameshot
      ];

      systemd.user.services.flameshot = {
        description = "Flameshot screenshot tool";
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.flameshot}/bin/flameshot";
          Restart = "on-abort";
        };
      };
    };
}
