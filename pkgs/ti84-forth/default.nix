{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  spasm-ng,
}:

stdenvNoCC.mkDerivation {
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
    description = "Forth implementation for the TI-84+ calculator";
    homepage = "https://github.com/siraben/ti84-forth";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
  };
}
