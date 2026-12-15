{
  lib,
  stdenv,
  buildPackages,
  targetPackages,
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

  # Upstream's oldminstall runs both the ABI probe and the new compiler.
  installPhase =
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      runHook preInstall
      $CC Tools/machdep.c -o machdep
      ${emulator} ./machdep > src/runtime/MachDeps.h

      pkgDir="$out/mhs-$version"
      # MicroHs.Compile looks up the case-sensitive package name.
      dataDir="$pkgDir/packages/MicroHs-$version/data"
      mkdir -p "$out/bin" "$dataDir/src"
      cp bin/{mhs,cpphs,mcabal} "$out/bin/"
      cp mhs.conf "$dataDir/"
      cp -r src/runtime "$dataDir/src/"
      ${emulator} bin/mhs -Q generated/base.pkg "$pkgDir"
      runHook postInstall
    '';

  postFixup = ''
    wrapProgram $out/bin/mhs \
      --prefix PATH : "$out/bin:${lib.makeBinPath [ targetPackages.stdenv.cc ]}"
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
