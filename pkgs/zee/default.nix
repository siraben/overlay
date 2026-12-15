{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
}:

rustPlatform.buildRustPackage {
  pname = "zee";
  version = "0.3.2-unstable-2025-02-06";

  src = fetchFromGitHub {
    owner = "mcobzarenco";
    repo = "zee";
    rev = "613377e79278068316f3c257fa6566688cac6a2a";
    hash = "sha256-r/BpTzAI50da5Upy14mJHaGRQq9j1rgmdbk6BqOU/ck=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-/U7icE4r/R1aPy5/m4Jahg0mfcqUxsFUUFGM3LNY2Ok=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ openssl ];

  # Disable grammar build which requires missing config directory
  ZEE_DISABLE_GRAMMAR_BUILD = "1";

  meta = {
    description = "Text editor for the terminal written in Rust";
    homepage = "https://github.com/mcobzarenco/zee";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ siraben ];
    mainProgram = "zee";
    platforms = lib.platforms.linux;
  };
}
