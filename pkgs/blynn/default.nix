{
  lib,
  stdenv,
  fetchFromGitHub,
  llvmPackages,
  time,
}:

stdenv.mkDerivation {
  pname = "precisely";
  version = "0-unstable-2026-03-18";

  src = fetchFromGitHub {
    owner = "blynn";
    repo = "compiler";
    rev = "a1f1c47c9bb3ff6a45a0735ced84984396560535";
    hash = "sha256-xDYN3Ern83a5h8liJYpFBJ9BVzD5YyOJjiHGM5Za+X8=";
  };

  # The bootstrap chain runs every intermediate compiler on the build machine.
  depsBuildBuild = [ llvmPackages.clang ];
  nativeBuildInputs = [ time ];

  postPatch = ''
    patchShebangs --build bootsingularity.sh
  '';

  # Follow upstream's staged bootstrap, without building the website.
  buildFlags = [ "precisely.c" ];

  postBuild = ''
    $CC -O3 precisely.c -o precisely -lm
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 precisely "$out/bin/precisely"

    runHook postInstall
  '';

  meta = {
    description = "Compiler for a subset of Haskell";
    homepage = "https://github.com/blynn/compiler";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.siraben ];
    platforms = lib.platforms.all;
    mainProgram = "precisely";
  };
}
