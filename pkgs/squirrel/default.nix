{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation {
  pname = "squirrel";
  version = "3.2-unstable-2026-02-28";

  src = fetchFromGitHub {
    owner = "albertodemichelis";
    repo = "squirrel";
    rev = "f9267f2f2a9afa1face89d8ea078c686331e30d1";
    hash = "sha256-cElXmwSR238kOc0si/jVk6bi7ajVyf0vD+yfXr1AYrs=";
  };

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeBool "DISABLE_STATIC" true)
    (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.5")
  ];

  meta = {
    description = "A light-weight scripting language";
    longDescription = ''
      Squirrel is a high level imperative, object-oriented programming language,
      designed to be a light-weight scripting language that fits in the size,
      memory bandwidth, and real-time requirements of applications like video games.
    '';
    homepage = "http://squirrel-lang.org/";
    license = lib.licenses.mit;
    mainProgram = "sq";
    maintainers = with lib.maintainers; [ ];
    platforms = lib.platforms.all;
  };
}
