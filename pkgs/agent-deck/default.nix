{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  git,
  tmux,
}:

buildGoModule rec {
  pname = "agent-deck";
  version = "1.16.42";

  src = fetchFromGitHub {
    owner = "asheshgoplani";
    repo = "agent-deck";
    tag = "v${version}";
    hash = "sha256-PIdLmf8ZfhbEWxW09AjSvviynpJ4zOIkLk4RyF9mmQo=";
  };

  vendorHash = "sha256-Y8/un4ndDtfy95AQrZnANVTzrI03pmAlemCv2iEVoV0=";

  subPackages = [ "cmd/agent-deck" ];

  nativeBuildInputs = [ makeWrapper ];

  # Cover the folding and terminal-input paths previously patched downstream.
  checkPhase = ''
    runHook preCheck
    go test ./internal/ui -run '^(TestParentFold|TestRemoteCollapse|TestTUIInput)'
    runHook postCheck
  '';

  postInstall = ''
    wrapProgram $out/bin/agent-deck \
      --prefix PATH : ${
        lib.makeBinPath [
          tmux
          git
        ]
      }
  '';

  meta = {
    description = "Terminal session manager for AI coding agents";
    homepage = "https://github.com/asheshgoplani/agent-deck";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ siraben ];
    platforms = lib.platforms.unix;
    mainProgram = "agent-deck";
  };
}
