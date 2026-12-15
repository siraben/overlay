{
  lib,
  mkDerivation,
  fetchFromGitHub,
  base,
  gloss,
  vector-space,
}:

mkDerivation rec {
  pname = "double-pendulum-simulation";
  version = "0.1.0.0";
  src = fetchFromGitHub {
    owner = "lotz84";
    repo = pname;
    rev = "ae0ad4c93e0cd8da5ff0ccebbec26c970254decb";
    hash = "sha256-pbd4Xz/y8H1h/bwjKvn1WKF7j9XYSG/kU8HnCMFSIkI=";
  };
  isLibrary = true;
  isExecutable = true;
  libraryHaskellDepends = [
    base
    vector-space
  ];
  executableHaskellDepends = [
    base
    gloss
  ];
  description = "Double pendulum simulation";
  homepage = "https://github.com/lotz84/double-pendulum-simulation#readme";
  license = lib.licenses.bsd3;
  maintainers = [ lib.maintainers.siraben ];
  mainProgram = "double-pendulum-simulation-exe";
}
