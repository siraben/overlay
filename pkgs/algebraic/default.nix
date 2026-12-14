{
  lib,
  fetchgit,
  python3Packages,
}:

python3Packages.buildPythonApplication rec {
  pname = "algebraic";
  version = "unstable-2019-08-14";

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
    description = "Compute algebraic numbers in the complex plane and draw a nice picture";
    homepage = "https://gist.github.com/andrejbauer/884ef9697384097491834a48d39f3e62";
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "algebraic.py";
  };
}
