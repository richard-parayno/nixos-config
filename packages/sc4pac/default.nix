{
  lib,
  stdenv,
  fetchurl,
  unzip,
  autoPatchelfHook,
  wrapGAppsHook3,
  gtk3,
  glib,
  libepoxy,
  temurin-jre-bin-21,
  mono,
  xdg-utils,
}:

# The GUI release, which bundles the matching CLI.
stdenv.mkDerivation (finalAttrs: {
  pname = "sc4pac";
  version = "1.6.2";

  src = fetchurl {
    url = "https://github.com/memo33/sc4pac-gui/releases/download/${finalAttrs.version}/sc4pac-gui-linux-x64.zip";
    hash = "sha256-UJ713uu9P5IXqBe04lYSUn4TrigROT1e2mnziUZdJtw=";
  };
  sourceRoot = ".";

  nativeBuildInputs = [
    unzip
    autoPatchelfHook
    wrapGAppsHook3
  ];
  buildInputs = [
    gtk3
    glib
    libepoxy
    stdenv.cc.cc.lib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/opt/sc4pac $out/bin
    cp -r sc4pac-gui lib data cli $out/opt/sc4pac/
    chmod +x $out/opt/sc4pac/sc4pac-gui $out/opt/sc4pac/cli/sc4pac
    install -Dm644 sc4pac-gui.desktop -t $out/share/applications
    install -Dm644 sc4pac-gui.png -t $out/share/icons/hicolor/512x512/apps
    runHook postInstall
  '';

  # Java runs sc4pac itself, Mono its extractor for some old installers
  postFixup = ''
    makeWrapper $out/opt/sc4pac/sc4pac-gui $out/bin/sc4pac-gui \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : ${
        lib.makeBinPath [
          temurin-jre-bin-21
          mono
          xdg-utils
        ]
      }
    makeWrapper $out/opt/sc4pac/cli/sc4pac $out/bin/sc4pac \
      --prefix PATH : ${
        lib.makeBinPath [
          temurin-jre-bin-21
          mono
        ]
      }
  '';

  meta = {
    description = "Mod manager for SimCity 4";
    homepage = "https://memo33.github.io/sc4pac/";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [
      binaryNativeCode
      binaryBytecode
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "sc4pac-gui";
  };
})
