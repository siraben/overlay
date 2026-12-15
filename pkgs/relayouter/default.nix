{
  lib,
  stdenv,
  fetchFromGitHub,
  fasm,
  gnumake,
}:

stdenv.mkDerivation {
  pname = "relayouter";
  version = "0-unstable-2025-08-01";

  src = fetchFromGitHub {
    owner = "peachey2k2";
    repo = "relayouter";
    rev = "3e94749b588cba30db3b778ac6f5f7127e76f12a";
    hash = "sha256-i8yAGJLGkfmxVQ4dHtFzyIyTOHVp3yB/8ljPmkwIgDE=";
  };

  nativeBuildInputs = [
    fasm
    gnumake
  ];

  buildPhase = ''
    runHook preBuild
    make build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp relayouter $out/bin/
    runHook postInstall
  '';

  meta = {
    mainProgram = "relayouter";
    description = "Minimal multi-process HTTP server written in assembly";
    homepage = "https://github.com/peachey2k2/relayouter";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    maintainers = [ lib.maintainers.siraben ];
  };
}
