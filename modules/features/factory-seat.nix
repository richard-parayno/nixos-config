# Career mode for Le Mans Ultimate. It only reads the results LMU saves, so the
# game needs no launch options. Careers are kept in ~/.config/LmuCareer.
{ self, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.factory-seat = pkgs.callPackage ../../packages/factory-seat { };
    };

  flake.nixosModules.factory-seat =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.factory-seat
      ];
    };
}
