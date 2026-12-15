{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  libx11,
  libxt,
  libxrender,
  libxft,
  libxpm,
  libxmu,
  motif,
  fontconfig,
  freetype,
  libiconv,
  libjpeg,
  libpng,
  cctools,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xnedit";
  version = "1.6.3";

  src = fetchFromGitHub {
    owner = "unixwork";
    repo = "xnedit";
    rev = "v${finalAttrs.version}";
    hash = "sha256-vmI26l23M5pxQO7Gl9dQhy+/rNCMezerm9EN+oEO0lk=";
  };

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
  ];

  buildInputs = [
    libx11
    libxt
    libxrender
    libxft
    libxpm
    libxmu
    motif
    fontconfig
    freetype
    libiconv
    libjpeg
    libpng
  ];

  # Makefile.linux invokes pkg-config by name.
  preBuild = lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
    ln -s "$(command -v "$PKG_CONFIG")" "$TMPDIR/pkg-config"
    export PATH="$TMPDIR:$PATH"
  '';

  makeFlags = [
    "linux"
    "CC=${stdenv.cc.targetPrefix}cc"
    "AR=${stdenv.cc.targetPrefix}ar"
  ];

  # Add extra linker flags on Darwin
  NIX_LDFLAGS = lib.optionalString stdenv.hostPlatform.isDarwin "-liconv -framework CoreFoundation";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp source/xnedit $out/bin/
    cp source/xnc $out/bin/

    runHook postInstall
  '';

  meta = {
    description = "X11 text editor based on NEdit with Unicode support and antialiased text rendering";
    homepage = "https://github.com/unixwork/xnedit";
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.siraben ];
    platforms = lib.platforms.linux;
    mainProgram = "xnedit";
  };
})
