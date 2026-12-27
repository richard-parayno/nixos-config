# sc4pac, the SimCity 4 mod manager. See notes/simcity4.md for the setup.
{ self, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.sc4pac = pkgs.callPackage ../../packages/sc4pac { };
    };

  flake.nixosModules.simcity4 =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.sc4pac
      ];
    };
}
