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
      ];

      # dashboard on http://127.0.0.1:3117, laps in ~/RaceIQ
      systemd.user.services.raceiq = {
        description = "RaceIQ telemetry server";
        wantedBy = [ "default.target" ];
        environment.SERVER_HOST = "127.0.0.1";
        serviceConfig = {
          ExecStart = lib.getExe raceiq;
          Restart = "on-failure";
          Nice = 5;
        };
      };
    };
}
