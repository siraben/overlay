{
  lib,
  stdenv,
  fetchFromGitHub,
  gmp,
  openssl,
  zlib,
}:

let
  spasm-ng = stdenv.mkDerivation {
    pname = "spasm-ng";
    version = "0-unstable-2022-07-03";

    src = fetchFromGitHub {
      owner = "alberthdev";
      repo = "spasm-ng";
      rev = "5f0786d38f064835be674d4b7df42969967bb73c";
      hash = "sha256-j7Z3oI+J0wZF4EG5OMMjuDe2o69KKGuJvfyHNPTLrXM=";
    };

    buildInputs = [
      gmp
      openssl
      zlib
    ];

    env.NIX_CFLAGS_COMPILE = "-std=c++14";
    makeFlags = [ "CC=${stdenv.cc.targetPrefix}c++" ];
    enableParallelBuilding = true;
    hardeningDisable = [ "fortify" ];

    installPhase = ''
      runHook preInstall
      install -Dm755 spasm -t $out/bin
      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "ti84-forth";
  version = "1.2";

  src = fetchFromGitHub {
    owner = "siraben";
    repo = "ti84-forth";
    rev = "1.2";
    hash = "sha256-nKDbfTtykYKFvWgxHFo3+Gp2LDS+WsrRmQmc8WHbJBo=";
  };

  nativeBuildInputs = [ spasm-ng ];

  buildPhase = ''
    runHook preBuild
    spasm forth.asm forth.8xp
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp forth.8xp $out/bin/
    runHook postInstall
  '';

  meta = {
    description = "A Forth implementation for the TI-84+ calculator";
    homepage = "https://github.com/siraben/ti84-forth";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
  };
}
