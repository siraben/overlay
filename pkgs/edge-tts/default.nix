{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonPackage rec {
  pname = "edge-tts";
  version = "7.4.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "rany2";
    repo = "edge-tts";
    tag = version;
    hash = "sha256-YHxArxdYUXijR5PTrv/KofOzBs4hQ0mw82xjlT5UJd8=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    aiohttp
    certifi
    tabulate
    typing-extensions
  ];

  pythonImportsCheck = [
    "edge_tts"
    "edge_playback"
  ];

  meta = {
    description = "Use Microsoft Edge's online text-to-speech service from Python";
    homepage = "https://github.com/rany2/edge-tts";
    license = with lib.licenses; [
      lgpl3Only
      mit
    ];
    maintainers = with lib.maintainers; [ ];
    mainProgram = "edge-tts";
  };
}
