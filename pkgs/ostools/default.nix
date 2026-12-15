{
  lib,
  stdenv,
  fetchzip,
}:

stdenv.mkDerivation {
  pname = "ostools";
  version = "0-unstable-2004-09-02";

  src = fetchzip {
    url = "https://www.ticalc.org/pub/unix/ostools.zip";
    hash = "sha256-Jm3akQVPtlE5Sr2bQo8zQ3rp3QP8tf64WuB9ZHqoPMs=";
  };

  buildPhase = ''
    runHook preBuild
    ${stdenv.cc.targetPrefix}cc -O2 -o multihex multihex.c
    ${stdenv.cc.targetPrefix}cc -O2 -o packxxu packxxu.c
    ${stdenv.cc.targetPrefix}cc -O2 -o rompatch rompatch.c
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 multihex packxxu rompatch -t $out/bin
    runHook postInstall
  '';

  meta = {
    description = "Tools for creating applications and operating systems for TI graphing calculators";
    longDescription = ''
      Three programs that are useful for creating both Apps and OSes
      for the TI 83+/84+/73: multihex, a program to add page headers
      to your hex files; rompatch, a program to install TI-Hex files
      into a binary ROM image; and packxxu, a program to generate 8XU
      and 73U files.
    '';
    homepage = "https://www.ticalc.org/archives/files/fileinfo/350/35057.html";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.all;
  };
}
