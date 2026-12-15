{
  lib,
  stdenv,
  fetchFromGitHub,
  nasm,
  qemu,
  makeWrapper,
}:

stdenv.mkDerivation {
  pname = "treeos";
  version = "0-unstable-2025-12-24";

  src = fetchFromGitHub {
    owner = "cfallin";
    repo = "treeos";
    rev = "eed652cff0286b5ad3ec66724927e606d35a5694";
    hash = "sha256-UKUkUBSKZiEf/KpPw2rvS2qaAD1rDYkdrcyFVhw3wWo=";
  };

  nativeBuildInputs = [
    nasm
    makeWrapper
  ];

  buildPhase = ''
    runHook preBuild
    make floppy.img
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/treeos $out/bin
    cp floppy.img $out/share/treeos/
    makeWrapper ${qemu}/bin/qemu-system-x86_64 $out/bin/treeos \
      --add-flags "-fda $out/share/treeos/floppy.img -snapshot"
    runHook postInstall
  '';

  meta = {
    description = "Christmas tree demo for bare PC hardware written in 16-bit assembly";
    homepage = "https://github.com/cfallin/treeos";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "treeos";
  };
}
