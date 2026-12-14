{
  addDriverRunpath,
  adwaita-icon-theme,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  bintools,
  bzip2,
  cairo,
  coreutils,
  cups,
  curl,
  dbus,
  expat,
  fetchurl,
  flac,
  fontconfig,
  freetype,
  gcc-unwrapped,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  gtk4,
  harfbuzz,
  icu,
  kdePackages,
  lib,
  libcap,
  libdrm,
  libexif,
  libgbm,
  libglvnd,
  libkrb5,
  libopus,
  libpng,
  libpulseaudio,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  makeWrapper,
  nspr,
  nss,
  pango,
  patchelf,
  pciutils,
  pipewire,
  python3,
  qt6,
  snappy,
  speechd-minimal,
  stdenvNoCC,
  systemd,
  util-linux,
  vulkan-loader,
  wayland,
  wget,
  xdg-utils,
}:

let
  release = lib.importJSON ./release.json;
  opusWithCustomModes = libopus.override { withCustomModes = true; };

  runtimeLibraries = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    bzip2
    cairo
    coreutils
    cups
    curl
    dbus
    expat
    flac
    fontconfig
    freetype
    gcc-unwrapped.lib
    gdk-pixbuf
    glib
    gtk3
    gtk4
    harfbuzz
    icu
    kdePackages.breeze
    kdePackages.plasma-integration
    libcap
    libdrm
    libexif
    libgbm
    libglvnd
    libkrb5
    libpng
    libpulseaudio
    libva
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    nspr
    nss
    opusWithCustomModes
    pango
    pciutils
    pipewire
    qt6.qtbase
    qt6.qtwayland
    snappy
    speechd-minimal
    systemd
    util-linux
    vulkan-loader
    wayland
    wget
  ];
in
stdenvNoCC.mkDerivation {
  pname = "prisma-access-browser";
  inherit (release) version;

  src = fetchurl { inherit (release) url hash; };

  strictDeps = false;
  # Prisma verifies these bundled libraries byte-for-byte at runtime.
  dontPatchELF = true;
  dontStrip = true;

  nativeBuildInputs = [
    makeWrapper
    patchelf
  ];

  buildInputs = [
    adwaita-icon-theme
    glib
    gsettings-desktop-schemas
    gtk3
    gtk4
  ];

  unpackPhase = ''
    runHook preUnpack
    ${lib.getExe' bintools "ar"} x "$src"
    tar xf data.tar.xz
    runHook postUnpack
  '';

  rpath =
    lib.makeLibraryPath runtimeLibraries
    + ":"
    + lib.makeSearchPathOutput "lib" "lib64" runtimeLibraries;
  binpath = lib.makeBinPath runtimeLibraries;

  installPhase = ''
    runHook preInstall

    appDir="$out/share/paloaltonetworks/pab"
    executable="$out/bin/prisma-access-browser-stable"

    mkdir -p "$out/bin" "$out/share"
    cp -a opt/paloaltonetworks "$out/share/"
    cp -a usr/share/* "$out/share/"

    substituteInPlace "$appDir/prisma-access-browser" \
      --replace-fail 'CHROME_WRAPPER' 'WRAPPER'
    substituteInPlace "$out/share/applications/com.paloaltonetworks.PrismaAccessBrowser.desktop" \
      --replace-fail /usr/bin/prisma-access-browser-stable "$executable"
    substituteInPlace "$out/share/applications/prisma-access-browser.desktop" \
      --replace-fail /usr/bin/prisma-access-browser-stable "$executable"

    for iconFile in "$appDir"/product_logo_[0-9]*.png; do
      iconName="''${iconFile##*logo_}"
      iconSize="''${iconName%.*}"
      iconDir="$out/share/icons/hicolor/''${iconSize}x''${iconSize}/apps"
      mkdir -p "$iconDir"
      mv "$iconFile" "$iconDir/prisma-access-browser.png"
    done

    makeWrapper "$appDir/prisma-access-browser" "$executable" \
      --prefix QT_PLUGIN_PATH : "${qt6.qtbase}/lib/qt-6/plugins" \
      --prefix QT_PLUGIN_PATH : "${qt6.qtwayland}/lib/qt-6/plugins" \
      --prefix QT_PLUGIN_PATH : "${kdePackages.plasma-integration}/lib/qt-6/plugins" \
      --prefix QT_PLUGIN_PATH : "${kdePackages.breeze}/lib/qt-6/plugins" \
      --prefix NIXPKGS_QT6_QML_IMPORT_PATH : "${qt6.qtwayland}/lib/qt-6/qml" \
      --prefix LD_LIBRARY_PATH : "$rpath" \
      --prefix PATH : "$binpath" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --prefix XDG_DATA_DIRS : "$XDG_ICON_DIRS:$GSETTINGS_SCHEMAS_PATH:${addDriverRunpath.driverLink}/share" \
      --set CHROME_WRAPPER prisma-access-browser-stable \
      --set NIXOS_OZONE_WL 1

    for elf in PrismaAccessBrowser chrome-management-service chrome-sandbox chrome_crashpad_handler; do
      patchelf --set-rpath "$rpath" "$appDir/$elf"
      patchelf --set-interpreter ${bintools.dynamicLinker} "$appDir/$elf"
    done

    ln -s prisma-access-browser-stable "$out/bin/prisma-access-browser"

    runHook postInstall
  '';

  # The vendor strips --version and launches the GUI even for a version query.
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test -x "$out/bin/prisma-access-browser"
    test -x "$out/share/paloaltonetworks/pab/PrismaAccessBrowser"
    for desktop in com.paloaltonetworks.PrismaAccessBrowser prisma-access-browser; do
      grep -qF "$out/bin/prisma-access-browser-stable" "$out/share/applications/$desktop.desktop"
    done
    runHook postInstallCheck
  '';

  passthru.updateScript = [
    (lib.getExe python3)
    ./update.py
  ];

  meta = {
    description = "Secure enterprise browser from Palo Alto Networks";
    homepage = "https://get.pabrowser.com";
    license = lib.licenses.unfree;
    mainProgram = "prisma-access-browser-stable";
    maintainers = [ lib.maintainers.siraben ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
