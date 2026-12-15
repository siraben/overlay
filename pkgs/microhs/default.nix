{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "microhs";
  version = "0.17.0.0";

  src = fetchFromGitHub {
    owner = "augustss";
    repo = "MicroHs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b5cmdXiNM/FczC+n/s4wytqrP7igMO5XAh0kNkcpQJ8=";
  };

  nativeBuildInputs = [ makeWrapper ];

  makeFlags = [ "PREFIX=$(out)" ];

  installPhase = ''
    runHook preInstall
    make oldminstall MCABAL=$out
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/mhs \
      --prefix PATH : "$out/bin:${lib.makeBinPath [ stdenv.cc ]}"
  '';

  meta = {
    description = "Haskell implemented with combinators";
    mainProgram = "mhs";
    homepage = "https://github.com/augustss/MicroHs";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.siraben ];
    platforms = lib.platforms.all;
  };
})
