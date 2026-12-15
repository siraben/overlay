{
  lib,
  stdenv,
  fetchFromGitHub,
  texliveFull,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "essentials-of-compilation";
  version = "2026-12-01";
  rev = "64fa46016986cf83b5b04f8b338225630e3cd866";

  src = fetchFromGitHub {
    owner = "IUCompilerCourse";
    repo = "essentials-of-compilation";
    inherit (finalAttrs) rev;
    hash = "sha256-R85H3ey1hSZo1zLb4/LZQHhjFZrxqOTNrYndhTgrYK8=";
  };

  nativeBuildInputs = [ texliveFull ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share
    cp book.pdf $out/share
    runHook postInstall
  '';

  meta = {
    description = "Book about compiling Racket and Python to x86-64 assembly";
    homepage = "https://github.com/IUCompilerCourse/essentials-of-compilation";
    maintainers = with lib.maintainers; [ siraben ];
    # The copyright page specifies CC-BY-NC-ND without a license version.
    license = {
      shortName = "CC-BY-NC-ND";
      fullName = "Creative Commons Attribution-NonCommercial-NoDerivatives";
      url = "https://github.com/IUCompilerCourse/essentials-of-compilation/blob/${finalAttrs.rev}/book.tex#L139-L142";
      free = false;
      redistributable = false;
    };
    platforms = lib.platforms.all;
  };
})
