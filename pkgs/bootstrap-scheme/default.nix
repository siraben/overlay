{
  stdenv,
  lib,
  fetchFromGitHub,
  gmp,
  withGmp ? true,
}:

stdenv.mkDerivation {
  pname = "bootstrap-scheme";
  version = if withGmp then "0-unstable-2018-02-27" else "0-unstable-2010-01-25";
  src =
    if withGmp then
      fetchFromGitHub {
        owner = "siraben";
        repo = "bootstrap-scheme";
        rev = "994e41ca773c14558c69ae2c4c9967d9d7895b6d";
        hash = "sha256-CM7zFaoQdswVmUCEmDJDmXgzfDUcWvQhEAa5UoMciiw=";
      }
    else
      fetchFromGitHub {
        owner = "petermichaux";
        repo = "bootstrap-scheme";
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
    description = "Minimal Scheme interpreter in C";
    homepage = "https://github.com/petermichaux/bootstrap-scheme";
    license = lib.licenses.agpl3Plus;
    maintainers = [ lib.maintainers.siraben ];
    platforms = lib.platforms.all;
    mainProgram = "scheme";
  };
}
