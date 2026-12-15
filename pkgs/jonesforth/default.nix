{
  lib,
  stdenv,
  fetchFromGitHub,
  gcc,
}:

stdenv.mkDerivation {
  pname = "jonesforth";
  version = "0-unstable-2019-01-30";
  src = fetchFromGitHub {
    owner = "nornagon";
    repo = "jonesforth";
    rev = "4f853252f715132e7716cbd44e5306cefb6a6fec";
    hash = "sha256-ZJRcFSNE3HTXbuMeG1uBXVx7fzt1iu/wGxHfflvQQts=";
  };

  nativeBuildInputs = [ gcc ];

  doCheck = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 jonesforth $out/bin/jonesforth
    install -Dm644 jonesforth.f $out/share/jonesforth.f
    runHook postInstall
  '';

  meta = {
    description = "Literate Forth implementation in x86 assembly";
    homepage = "https://github.com/nornagon/jonesforth";
    maintainers = with lib.maintainers; [ siraben ];
    license = lib.licenses.publicDomain;
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
    mainProgram = "jonesforth";
  };
}
