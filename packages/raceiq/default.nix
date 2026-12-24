{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
  bun,
  autoPatchelfHook,
  makeWrapper,
  nodejs,
  makeDesktopItem,
  copyDesktopItems,
}:

let
  # RaceIQ needs the Bun version it pins, for `bun compile`
  bun' = bun.overrideAttrs {
    version = "1.5.0";
    src = fetchurl {
      url = "https://github.com/oven-sh/bun/releases/download/bun-v1.5.0/bun-linux-x64.zip";
      hash = "sha256-qIJw1DASw90L9B8Zd691OFHDg7F5yImuHbqCLENTO44=";
    };
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "raceiq";
  version = "0.28.0";

  src = fetchFromGitHub {
    owner = "SpeedHQ";
    repo = "RaceIQ";
    tag = "v${finalAttrs.version}";
    hash = "sha256-s0NkR+MLbFKVrwbFwLHd94H74k0RUHgshqtxjMJKdLU=";
  };

  patches = [
    # Upstream only captures AMS2 and LMU live on Windows. This reads the copies
    # of their shared memory that Winecarte makes in /dev/shm.
    ./linux-live-capture.patch
    # Laps in imported LMU recordings measured 0 m, so they were marked invalid
    ./lmu-import-lap-distance.patch
  ];

  nodeModules = stdenvNoCC.mkDerivation {
    pname = "raceiq-node-modules";
    inherit (finalAttrs) version src;
    nativeBuildInputs = [ bun' ];
    dontConfigure = true;
    dontFixup = true;
    buildPhase = ''
      runHook preBuild
      export HOME=$TMPDIR BUN_INSTALL_CACHE_DIR=$TMPDIR/cache
      bun install --frozen-lockfile --ignore-scripts --no-progress
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir $out
      find . -name node_modules -prune -print0 | xargs -0 cp -a --parents -t $out
      runHook postInstall
    '';
    outputHashMode = "recursive";
    outputHash = "sha256-koKpUcV/5YrWxoMYl5a9t8pmxEV/akg8mbeubyzf5y0=";
  };

  nativeBuildInputs = [
    bun'
    autoPatchelfHook
    makeWrapper
    nodejs
    copyDesktopItems
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  # Both would corrupt the program Bun appends to its own executable
  dontStrip = true;
  dontAutoPatchelf = true;

  configurePhase = ''
    runHook preConfigure
    cp -a $nodeModules/. .
    chmod -R u+w .
    patchShebangs --build node_modules apps/client/node_modules
    runHook postConfigure
  '';

  # What `bun run build` does, without Turborepo
  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR LD_LIBRARY_PATH=${lib.makeLibraryPath [ stdenv.cc.cc.lib ]}
    bun packages/tooling/ci/update-release-version.ts ${finalAttrs.version}
    export RACEIQ_DOCKER_BUILD=1 # turns off the in-app updater
    (cd apps/client && bun run i18n:compile && NODE_ENV=production bun run build)
    bun --env-file=.env.production packages/tooling-build/src/build/build.ts
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/raceiq
    cp -a dist/. $out/lib/raceiq
    autoPatchelf $out/lib/raceiq/node_modules
    makeWrapper $out/lib/raceiq/raceiq $out/bin/raceiq \
      --run 'export DATA_DIR="''${DATA_DIR:-$HOME/RaceIQ}"; mkdir -p "$DATA_DIR"'
    install -Dm644 assets/raceiq-icon.png $out/share/icons/hicolor/512x512/apps/raceiq.png
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "raceiq";
      desktopName = "RaceIQ";
      comment = "Sim racing telemetry";
      exec = "xdg-open http://127.0.0.1:3117";
      icon = "raceiq";
      categories = [ "Game" ];
    })
  ];

  meta = {
    description = "Sim racing telemetry dashboard and lap analysis";
    homepage = "https://github.com/SpeedHQ/RaceIQ";
    license = lib.licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "raceiq";
  };
})
