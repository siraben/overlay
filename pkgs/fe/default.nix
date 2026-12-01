{
  lib,
  fetchFromGitHub,
  rustPlatform,
  libiconv,
  pkg-config,
  openssl,
  makeWrapper,
  gnutar,
  gzip,
  tree-sitter,
  nodejs,
}:

rustPlatform.buildRustPackage rec {
  pname = "fe";
  version = "26.7.0";

  src = fetchFromGitHub {
    owner = "argotorg";
    repo = "fe";
    tag = "v${version}";
    hash = "sha256-b4/aGU3mEY6AlW3UPuuZuuYd9KgYx8yEM6e+5fhaqjM=";
  };

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    tree-sitter
    nodejs
  ];
  buildInputs = [
    libiconv
    openssl
  ];

  cargoHash = "sha256-r1bJ8+CzRe9hivfwQnpVHtPwlQZmhpVmFfZ4kCCMm5E=";

  doCheck = false;

  postInstall = ''
    wrapProgram $out/bin/fe --prefix PATH : ${
      lib.makeBinPath [
        gnutar
        gzip
      ]
    }
  '';

  meta = {
    description = "A statically typed smart contract language for the Ethereum Virtual Machine";
    homepage = "https://fe-lang.org/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "fe";
  };
}
