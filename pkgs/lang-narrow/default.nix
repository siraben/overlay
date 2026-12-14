{
  buildDunePackage,
  lib,
  fetchFromGitHub,
  menhir,
}:

buildDunePackage {
  pname = "lang_narrow";
  version = "0-unstable-2022-05-31";

  src = fetchFromGitHub {
    owner = "ayazhafiz";
    repo = "lang_narrow";
    rev = "e0c68cba3444eb7b105fee5ca900c682c57d84c1";
    hash = "sha256-aI1J9jEAP0rBtre2J6gzTMXXW/Eq5Qk62F/GuxyO1C0=";
  };

  outputs = [ "out" ];

  nativeBuildInputs = [ menhir ];

  buildPhase = ''
    runHook preBuild
    dune build src/main.exe
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 _build/default/src/main.exe $out/bin/lang-narrow
    install -Dm644 src/runtime.c $out/share/lang-narrow/src/runtime.c
    runHook postInstall
  '';

  meta = {
    description = "Programming language with flow typing and structural type narrowing";
    homepage = "https://github.com/ayazhafiz/lang_narrow";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "lang-narrow";
  };
}
