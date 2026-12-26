{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  autoPatchelfHook,
  wrapGAppsHook3,
  copyDesktopItems,
  makeDesktopItem,
  icoutils,
  stdenv,
  webkitgtk_4_1,
  gtk3,
  glib,
  libnotify,
  glib-networking,
  gst_all_1,
  xdg-utils,
}:

# To update: change version and hash, then regenerate deps.json with
#   nix build .#factory-seat.fetch-deps && ./result packages/factory-seat/deps.json
buildDotnetModule (finalAttrs: {
  pname = "factory-seat";
  version = "1.5.3";

  src = fetchFromGitHub {
    owner = "factoryseatlmuapp";
    repo = "factory-seat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IbdZVO7t4vvXtQm1YM3/XWgDE+CxJ7Twq2pq+T0xTFQ=";
  };

  projectFile = "src/LmuCareer.Linux/LmuCareer.Linux.csproj";
  nugetDeps = ./deps.json;
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;
  executables = [ "factory-seat" ];

  nativeBuildInputs = [
    autoPatchelfHook # for Photino's prebuilt Photino.Native.so
    wrapGAppsHook3
    copyDesktopItems
    icoutils
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    webkitgtk_4_1
    gtk3
    glib
    libnotify
    glib-networking
    # sound in the web view
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
  ];

  # One wrapper with both the .NET and the GTK settings
  dontWrapGApps = true;
  preFixup = ''
    makeWrapperArgs+=(
      "''${gappsWrapperArgs[@]}"
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}
    )
  '';

  postInstall = ''
    icotool -x -o . src/LmuCareer.App/app.ico
    install -Dm644 app_*_256x256x32.png $out/share/icons/hicolor/256x256/apps/factory-seat.png
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "factory-seat";
      desktopName = "Factory Seat";
      comment = "A career mode for Le Mans Ultimate (unofficial)";
      exec = "factory-seat";
      icon = "factory-seat";
      categories = [ "Game" ];
      startupWMClass = "factory-seat";
    })
  ];

  meta = {
    description = "Career mode for Le Mans Ultimate";
    homepage = "https://github.com/factoryseatlmuapp/factory-seat";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode # Photino.Native.so
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "factory-seat";
  };
})
