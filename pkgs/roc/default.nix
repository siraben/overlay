{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  version = "0.1.0";
  releases = {
    x86_64-linux = {
      target = "linux_x86_64";
      hash = "sha256-QPPkP3YtvxhZcgFzmm9kW63NBe2/nqNTgFxUU6kzbP0=";
    };
    aarch64-linux = {
      target = "linux_arm64";
      hash = "sha256-Y1w4oBKP3HfP5PIl7NLiE+JPBP5l48y6/qXKIOBB0B8=";
    };
    aarch64-darwin = {
      target = "macos_apple_silicon";
      hash = "sha256-YUPtfrK1vrrvpsS0j5fe3g6XZE1P3gdrYlgHbL7PxQQ=";
    };
  };
  inherit (releases.${stdenvNoCC.hostPlatform.system}) target hash;
in
stdenvNoCC.mkDerivation {
  pname = "roc";
  inherit version;

  src = fetchurl {
    url = "https://github.com/roc-lang/roc/releases/download/${version}/roc-${target}-${version}.tar.gz";
    inherit hash;
  };

  dontBuild = true;
  # Keep the upstream binary intact, including its signature on macOS.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 roc "$out/bin/roc"
    install -Dm644 LICENSE legal_details -t "$out/share/licenses/roc"
    runHook postInstall
  '';

  doInstallCheck = stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/roc" --version)" = "Roc compiler version $version"
    runHook postInstallCheck
  '';

  meta = {
    description = "Fast, friendly, functional programming language";
    homepage = "https://www.roc-lang.org/";
    changelog = "https://github.com/roc-lang/roc/releases/tag/${version}";
    license = lib.licenses.upl;
    platforms = builtins.attrNames releases;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "roc";
  };
}
