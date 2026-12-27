# Sim telemetry for Automobilista 2 and Le Mans Ultimate. Their Steam launch
# options must run the game through `winecarte-run %command%`.
{ self, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.winecarte = pkgs.callPackage ../../packages/winecarte { };
      packages.raceiq = pkgs.callPackage ../../packages/raceiq { };
    };

  flake.nixosModules.raceiq =
    { pkgs, lib, ... }:
    let
      inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) raceiq winecarte;
    in
    {
      environment.systemPackages = [
        raceiq
        winecarte
        (pkgs.writeShellScriptBin "raceiq-start" "exec systemctl --user start raceiq")
        (pkgs.writeShellScriptBin "raceiq-stop" "exec systemctl --user stop raceiq")
      ];

      # dashboard on http://127.0.0.1:3117, laps in ~/RaceIQ
      systemd.user.services.raceiq = {
        description = "RaceIQ telemetry server";
        wantedBy = [ "default.target" ];
        # The login screen's user would start its own copy and hold the port
        unitConfig.ConditionUser = "!@system";
        environment.SERVER_HOST = "127.0.0.1";
        serviceConfig = {
          ExecStart = lib.getExe raceiq;
          Restart = "on-failure";
          Nice = 5;
        };
      };
    };
}
