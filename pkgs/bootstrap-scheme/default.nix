{
  stdenv,
  lib,
  fetchFromGitHub,
  gmp,
  withGmp ? true,
}:

stdenv.mkDerivation rec {
  name = "bootstrap-scheme";
  src =
    if withGmp then
      fetchFromGitHub {
        owner = "siraben";
        repo = name;
        rev = "994e41ca773c14558c69ae2c4c9967d9d7895b6d";
        hash = "sha256-CM7zFaoQdswVmUCEmDJDmXgzfDUcWvQhEAa5UoMciiw=";
      }
    else
      fetchFromGitHub {
        owner = "petermichaux";
        repo = name;
        rev = "eaa98de2c96635eaed06ec73b20c96826e360f10";
        hash = "sha256-IA/aQIWvvbCCy+YD5PmPoR7C4MxOQwqr+bROywSdoUA=";
      };
  buildInputs = lib.optional withGmp gmp;

  buildPhase = ''
    runHook preBuild
    ${stdenv.cc.targetPrefix}cc -Wall -ansi -O2 ${lib.optionalString withGmp "-lgmp"} -o scheme scheme.c
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 scheme -t $out/bin
    runHook postInstall
  '';

  meta = {
    description = "A quick and very dirty Scheme interpreter";
    homepage = "https://github.com/petermichaux/bootstrap-scheme";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.all;
    mainProgram = "scheme";
  };
}
