{
  lib,
  stdenv,
  fetchFromGitHub,
  libbsd,
}:

stdenv.mkDerivation {
  pname = "micro-lisp";
  version = "0-unstable-2019-12-13";

  src = fetchFromGitHub {
    owner = "alve1801";
    repo = "micro-lisp";
    rev = "faa448de9c7e407ad1d31bb7ec0c10f2367fc736";
    hash = "sha256-gGTdrpo7qWvdaF6/FPo4bM78LKVyfQuM9y/DfezW9kU=";
  };

  buildInputs = [ libbsd ];
  makeFlags = [
    "mlisp89-non-bsd"
    "micro-lisp"
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  checkPhase = ''
    runHook preCheck
    patchShebangs ./test.sh
    make test
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp micro-lisp mlisp89 $out/bin
    runHook postInstall
  '';

  meta = {
    description = "Lisp interpreter in fewer than 200 lines of C";
    homepage = "https://web.archive.org/web/20230526073728/https://carld.github.io/2017/06/20/lisp-in-less-than-200-lines-of-c.html";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ siraben ];
    mainProgram = "micro-lisp";
    platforms = lib.platforms.all;
  };
}
