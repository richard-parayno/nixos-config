{ self, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.kitasan-black = pkgs.callPackage ../../../packages/kitasan-black { };
    };

  flake.nixosModules.cursor =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.kitasan-black
      ];

      # system-wide default (icons/default/index.theme in the system profile);
      # a theme picked in Plasma's settings still overrides it per user
      xdg.icons.fallbackCursorThemes = [ "Kitasan-Black" ];

      # XCURSOR_SIZE is set per host
      environment.sessionVariables.XCURSOR_THEME = "Kitasan-Black";
    };
}
