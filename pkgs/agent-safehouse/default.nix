{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  bash,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "agent-safehouse";
  version = "0.13.1";

  src = fetchFromGitHub {
    owner = "eugene1g";
    repo = "agent-safehouse";
    tag = "v${finalAttrs.version}";
    hash = "sha256-stVZ6iQWXzFAid1nJqXtE3b5Rx2Euku2Kp39aVViqiM=";
  };

  buildInputs = [ bash ];
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 dist/safehouse.sh "$out/bin/safehouse"

    runHook postInstall
  '';

  meta = {
    description = "Sandbox coding agents on macOS";
    homepage = "https://github.com/eugene1g/agent-safehouse";
    changelog = "https://github.com/eugene1g/agent-safehouse/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.siraben ];
    platforms = lib.platforms.darwin;
    mainProgram = "safehouse";
  };
})
