{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation {
  pname = "attoforth";
  version = "0-unstable-2019-01-05";

  src = fetchFromGitHub {
    owner = "tabemann";
    repo = "attoforth";
    rev = "887268d84c73bbf56d4f991889a81d56569eef79";
    hash = "sha256-cSiClCyI+awT27ewL8UFpXb/BWbPF5HxzmvtWhMH1lk=";
  };

  postPatch = ''
    substituteInPlace src/runtime/builtin.c \
      --replace-fail /usr/local/share/attoforth/src "$out/share/attoforth/src"
  '';

  makeFlags = [
    "CC=${stdenv.cc.targetPrefix}cc"
    "PREFIX=$(out)"
  ];

  meta = {
    description = "POSIX Forth implementation with preemptive multitasking";
    homepage = "https://github.com/tabemann/attoforth";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "attoforth";
  };
}
