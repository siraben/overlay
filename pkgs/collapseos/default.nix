{
  lib,
  stdenv,
  buildPackages,
  fetchgit,
  fetchurl,
  ncurses,
  pkg-config,
  util-linux,
  libx11,
  makeWrapper,
}:

let
  duskos = fetchurl {
    url = "https://git.sr.ht/~vdupras/duskos/archive/v11.tar.gz";
    hash = "sha256-F/fb5LL8c/CuOFJJS/+iVkpKfuogRReSc7LfqhweB1Q=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "collapseos";
  version = "0-unstable-2025-03-25";

  src = fetchgit {
    url = "https://git.sr.ht/~vdupras/${finalAttrs.pname}";
    rev = "1d0cf3d1e602fe2f3dc05b1b856fd8b01fc8fe93";
    hash = "sha256-asNPvBKQJVUXNGzViCNd5ttM6KY91r0wPdoxYJ8Bf2U=";
  };
  depsBuildBuild = [ buildPackages.stdenv.cc ];
  nativeBuildInputs = [
    util-linux
    pkg-config
    makeWrapper
  ];
  buildInputs = [
    ncurses
    libx11
  ];

  postUnpack = ''
    # Extract DuskOS into the source tree where the build expects it
    tar xzf ${duskos} -C $sourceRoot
  '';

  buildPhase = ''
    runHook preBuild
    # The image build runs both tools, including Dusk's own blkpack.
    make CC="$CC_FOR_BUILD" 6502.img
    ${lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
      # Install host binaries, keeping the generated image and embedded data.
      rm blkpack duskos-v11/dusk
      make CC="$CC" blkpack duskos-v11/dusk
    ''}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin $out/share/collapseos
    cp blkpack $out/bin/
    cp cos.blk 6502.img $out/share/collapseos/
    cp duskos-v11/dusk $out/bin/
    runHook postInstall
  '';

  meta = {
    description = "Operating system for resource-constrained computers";
    homepage = "https://git.sr.ht/~vdupras/collapseos";
    license = lib.licenses.cc0;
    mainProgram = "dusk";
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
  };
})
