{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
}:

# The release binaries: a static launcher, plus the Windows helper it runs
# inside the game's Proton session.
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "winecarte";
  version = "0.6.2";

  src = fetchurl {
    url = "https://github.com/srounce/winecarte/releases/download/v${finalAttrs.version}/winecarte-v${finalAttrs.version}.tar.gz";
    hash = "sha256-+ZxHdL8EnNtuG2BjHtFhBNI+GpkXQkcQjOPxz89W/vY=";
  };
  sourceRoot = ".";

  nativeBuildInputs = [ makeWrapper ];
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    find . -type f \( -name winecarte-run -o -name winehub -o -name wine2linux.exe \) \
      -exec install -Dm755 -t $out/bin {} +
    test -x $out/bin/winecarte-run && test -x $out/bin/wine2linux.exe

    # AMS2's copy outlives the game under Proton 8, and would then pass for live data
    wrapProgram $out/bin/winecarte-run \
      --run 'rm -f /dev/shm/LMU_Data "/dev/shm/\$pcars2\$"'
    runHook postInstall
  '';

  meta = {
    description = "Mirrors Proton games' shared memory telemetry into /dev/shm";
    homepage = "https://github.com/srounce/winecarte";
    license = lib.licenses.gpl2Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "winecarte-run";
  };
})
