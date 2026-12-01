{
  lib,
  stdenv,
  fetchsvn,
}:

stdenv.mkDerivation {
  pname = "acme";
  version = "0.97-unstable-2026-11-24";

  src = fetchsvn {
    url = "https://svn.code.sf.net/p/acme-crossass/code-0/trunk";
    rev = 517;
    hash = "sha256-iqdmeo96fACsKIPRzOu+tfTwwEjfH9MJD81R5c7pWhI=";
  };

  enableParallelBuilding = true;

  makeFlags = [
    "-C"
    "src"
    "CC=${stdenv.cc.targetPrefix}cc"
  ];

  installFlags = [ "BINDIR=$(out)/bin" ];

  meta = {
    description = "Multi-platform cross assembler for 6502/6510/65816 CPUs";
    homepage = "https://sourceforge.net/projects/acme-crossass/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "acme";
  };
}
