{
  lib,
  stdenv,
  buildPackages,
  fetchgit,
  fetchurl,
  pkg-config,
  libxcb,
  libx11,
  makeWrapper,
  util-linux,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "collapseos-ti84";
  version = "0-unstable-2024-08-21";

  src = fetchgit {
    url = "https://git.sr.ht/~vdupras/collapseos-ti84";
    rev = "3955792a4c9de4615e9cf038eaff18a495ef36fe";
    hash = "sha256-qPHrQ/OtX42VVIJc8zRGxA+K5ToFNj0pxfp139f8GfY=";
  };

  dusk = fetchurl {
    url = "https://git.sr.ht/~vdupras/duskos/archive/v9.tar.gz";
    hash = "sha256-NpkFZkNxbV9Tp34dlJjSnF7E/3ZVrRH588HFE7ay7s4=";
  };

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    util-linux
  ];
  buildInputs = [
    libxcb
    libx11
  ];

  patches = [ ./xcb-connection-check.patch ];

  buildPhase = ''
    runHook preBuild

    # Extract Dusk OS which is needed for bootstrapping
    tar zxf ${finalAttrs.dusk}
    export DUSKDIR="$PWD/duskos-v9"
    patchShebangs --build "$DUSKDIR"/{inlinefs,embedh}.sh

    # Copy ti84.fs to the expected location
    cp ti84.fs $DUSKDIR/cos/extra.fs

    # Both blkpack and dusk run on the build machine to generate the ROM.
    make -C "$DUSKDIR" dusk CC="$CC_FOR_BUILD"

    # Create symlink for cos.blk
    ln -sf $DUSKDIR/fs/data/cos.blk cos.blk

    # Build the TI-84+ ROM
    dd if=/dev/zero of=ti84.rom bs=1K count=8
    echo "Running dusk to build ROM..."
    $DUSKDIR/dusk -f build.fs
    echo "ROM built successfully"
    ls -la ti84.rom

    # The emulator Makefile invokes pkg-config by name.
    ${lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
      ln -s "$(command -v "$PKG_CONFIG")" "$TMPDIR/pkg-config"
      export PATH="$TMPDIR:$PATH"
    ''}
    make -C emul ti84 CC="$CC"

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/collapseos-ti84

    # Install the ROM
    cp ti84.rom $out/share/collapseos-ti84/

    # Install the emulator
    cp emul/ti84 $out/bin/collapseos-ti84-emul

    # Install documentation and source files
    cp -r doc $out/share/collapseos-ti84/
    cp README.md COPYING $out/share/collapseos-ti84/

    # Create wrapper script to run emulator with ROM
    makeWrapper $out/bin/collapseos-ti84-emul $out/bin/collapseos-ti84 \
      --add-flags "$out/share/collapseos-ti84/ti84.rom"

    runHook postInstall
  '';

  meta = {
    description = "Port of Collapse OS to the TI-84+ calculator";
    homepage = "https://git.sr.ht/~vdupras/collapseos-ti84";
    license = lib.licenses.gpl3;
    maintainers = [ lib.maintainers.siraben ];
    mainProgram = "collapseos-ti84";
    platforms = lib.platforms.linux;
  };
})
