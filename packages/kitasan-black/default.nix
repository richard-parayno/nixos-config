{ pkgs }:
pkgs.stdenvNoCC.mkDerivation {
  pname = "kitasan-black-cursor";
  version = "1.0";

  src = ../../assets/cursors/UmaCursor_Kitasan.tar.gz;

  nativeBuildInputs = [ (pkgs.python3.withPackages (ps: [ ps.pillow ])) ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons/Kitasan-Black
    cp -r * $out/share/icons/Kitasan-Black/

    # upstream only ships 32px images; 40 is 32px on a 1.25x display
    python3 ${./add-sizes.py} $out/share/icons/Kitasan-Black/cursors 40 48 64

    runHook postInstall
  '';

  meta = {
    description = "Kitasan Black cursor theme from Umamusume";
    platforms = pkgs.lib.platforms.all;
  };
}
