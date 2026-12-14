{
  stdenv,
  lib,
  fetchurl,
  libx11,
  libxext,
  pkg-config,
  SDL,
  zlib,
}:

stdenv.mkDerivation {
  pname = "almost-ti";
  version = "1.3";

  src = fetchurl {
    url = "https://fms.komkon.org/ATI85/AlmostTI13-Unix-DougMelton-051409.tar.gz";
    hash = "sha256-w9zX0sA5WcYvT0q6Lny5Ean8UWSH0smb3z86wkYdN64=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libx11
    libxext
    SDL
    zlib
  ];

  env.NIX_CFLAGS_COMPILE = "-Wno-implicit-function-declaration -Wno-incompatible-pointer-types -fcommon -Wno-implicit-int";

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace EMULib/Rules.gcc --replace-fail SndUnix.o SndSDL.o
    substituteInPlace EMULib/Unix/SndSDL.c --replace-fail '#include "SDL.h"' '#include <SDL/SDL.h>'
    substituteInPlace EMULib/Rules.Unix --replace-fail '-I/usr/X11R6/include' '-I${libx11.dev} -lSDL -lX11 -lXext'
  '';

  makeFlags = [
    "--directory=ATI85/Unix"
    "CC=${stdenv.cc.targetPrefix}cc"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 ATI85/Unix/ati85 -t $out/bin
    runHook postInstall
  '';

  meta = {
    description = "Emulator of Z80-based TI graphing calculators";
    homepage = "https://fms.komkon.org/ATI85/";
    license = lib.licenses.unfree;
    maintainers = [ lib.maintainers.siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "ati85";
  };
}
