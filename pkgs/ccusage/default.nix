{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  releases = {
    x86_64-linux = {
      target = "linux-x64";
      hash = "sha512-/GRlq7gPk1LXcqV1wJoSMoM8/99Ztzjr7DLoADE/TSE86Da7rCrWx+mnomDbFHwXYkZAloMMbO+uHhQWv32GmQ==";
    };
    aarch64-linux = {
      target = "linux-arm64";
      hash = "sha512-I2wyYwrMxr5wi+Ei4tAhHzssg3/od0BtvMBMsAaEtYi3yX7AFkNuIXpU1jwVV3Q5KSZ8nkqZGUq7iXisJwVmLQ==";
    };
    aarch64-darwin = {
      target = "darwin-arm64";
      hash = "sha512-8Dd8MNVLjKSzlmlqaOQyPlb1ZEBjiQYDRpmeME2FmNeoiZw1e02O8bDZhvcf3oSD5aBVV566b05sJkdXbiDFtg==";
    };
    x86_64-darwin = {
      target = "darwin-x64";
      hash = "sha512-tI9d+MtFfynwVX9LYRbEGZLLvbOkOZ8TDeW3jomLW3/1h6q6eiI+lPIRAqTo5li3GA4nDe12T2elIq67uIJ+Zw==";
    };
  };
  inherit (releases.${stdenvNoCC.hostPlatform.system}) target hash;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ccusage";
  version = "20.1.2";

  src = fetchurl {
    url = "https://registry.npmjs.org/@ccusage/ccusage-${target}/-/ccusage-${target}-${finalAttrs.version}.tgz";
    inherit hash;
  };

  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/ccusage "$out/bin/ccusage"
    install -Dm644 LICENSE "$out/share/licenses/ccusage/LICENSE"

    runHook postInstall
  '';

  meta = {
    description = "Analyze Claude Code token usage and costs from local JSONL files";
    homepage = "https://github.com/ccusage/ccusage";
    changelog = "https://github.com/ccusage/ccusage/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.siraben ];
    platforms = builtins.attrNames releases;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "ccusage";
  };
})
