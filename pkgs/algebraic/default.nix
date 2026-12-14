{
  lib,
  fetchgit,
  python3Packages,
}:

python3Packages.buildPythonApplication {
  pname = "algebraic";
  version = "0-unstable-2019-08-14";

  src = fetchgit {
    url = "https://gist.github.com/andrejbauer/884ef9697384097491834a48d39f3e62";
    rev = "eff728bb8ee34bfd1140854a7118ba686103d461";
    hash = "sha256-6kELDDXwbTPZTBo53CrpunRWJ+yE6RfAAroKgFsSAlA=";
  };
  format = "other";

  propagatedBuildInputs = with python3Packages; [
    numpy
    pycairo
  ];

  dontBuild = true;
  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin algebraic.py
    runHook postInstall
  '';

  meta = {
    description = "Plot algebraic numbers in the complex plane";
    homepage = "https://gist.github.com/andrejbauer/884ef9697384097491834a48d39f3e62";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "algebraic.py";
  };
}
