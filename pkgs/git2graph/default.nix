{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  git,
}:

buildGoModule rec {
  pname = "git2graph";
  version = "0-unstable-2024-11-02";

  src = fetchFromGitHub {
    owner = "alaingilbert";
    repo = pname;
    rev = "208395f28f8d1b74dc35bf8ffc4598cf93e9a962";
    hash = "sha256-Wx9a257TA2aSD4v9MO5ehp4vp83BdC5OnCYUtGwpzlI=";
  };

  vendorHash = "sha256-neEcxtIX/uZHQ/TaShZkSrTpbyRWxWdjPewrOIm3dVU=";

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    wrapProgram $out/bin/git2graph --prefix PATH : ${lib.makeBinPath [ git ]}
  '';

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Generate a graph of commits and branches in a Git repository";
    homepage = "https://github.com/alaingilbert/git2graph";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ siraben ];
    mainProgram = "git2graph";
  };
}
