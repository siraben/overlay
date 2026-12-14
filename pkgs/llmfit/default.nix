{
  lib,
  fetchFromGitHub,
  buildNpmPackage,
  rustPlatform,
}:

let
  version = "1.1.21";
  src = fetchFromGitHub {
    owner = "AlexsJones";
    repo = "llmfit";
    tag = "v${version}";
    hash = "sha256-q48hPucmCNSAn+3GpfRTWcVNzpWmS8FTBqUp1MXi2r8=";
  };
  webAssets = buildNpmPackage {
    pname = "llmfit-web";
    inherit version src;
    sourceRoot = "${src.name}/llmfit-web";
    npmDepsHash = "sha256-9zQNWWp8sWuS4DFWjgrQfng+TK0DJacNbD8hJN5QnUA=";

    installPhase = ''
      runHook preInstall
      cp -r dist $out
      runHook postInstall
    '';
  };
in
rustPlatform.buildRustPackage {
  pname = "llmfit";
  inherit version src;

  cargoHash = "sha256-7tbX40FCv3aUvi3qHrU7nfOC7bRgK9DS1onaMu6eyGQ=";

  preBuild = ''
    cp -r ${webAssets} llmfit-web/dist
  '';

  # Only build the TUI/CLI binary, not the desktop app which requires Tauri.
  cargoBuildFlags = [
    "-p"
    "llmfit"
  ];
  cargoTestFlags = [
    "-p"
    "llmfit"
    "-p"
    "llmfit-core"
  ];

  meta = {
    description = "Identify large language models that fit the available hardware";
    homepage = "https://github.com/AlexsJones/llmfit";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ siraben ];
    mainProgram = "llmfit";
  };
}
