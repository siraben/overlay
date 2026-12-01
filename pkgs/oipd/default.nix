{
  lib,
  python3Packages,
  fetchFromGitHub,
  fetchPypi,
}:

let
  # OIPD still requires Plotly 5; nixpkgs ships Plotly 6.
  plotly_5 = python3Packages.buildPythonPackage rec {
    pname = "plotly";
    version = "5.24.1";
    format = "wheel";

    src = fetchPypi {
      inherit pname version format;
      dist = "py3";
      python = "py3";
      hash = "sha256-9nBzoeY36w3D5GMk2dUeL+dulyfIkt3mTd8eG1HykIk=";
    };

    dependencies = with python3Packages; [
      packaging
      tenacity
    ];

    pythonImportsCheck = [ "plotly" ];
    inherit (python3Packages.plotly) meta;
  };

  matplotlib-label-lines = python3Packages.buildPythonPackage rec {
    pname = "matplotlib-label-lines";
    version = "0.7.0";
    pyproject = true;

    src = fetchPypi {
      pname = "matplotlib_label_lines";
      inherit version;
      hash = "sha256-2yunr+NKcz98AtKbFiFwac9BLBLOakUpka23G5xP0W8=";
    };

    build-system = with python3Packages; [ setuptools ];

    dependencies = with python3Packages; [
      matplotlib
      more-itertools
      numpy
    ];

    pythonImportsCheck = [ "labellines" ];

    meta = {
      description = "Label lines in matplotlib";
      homepage = "https://github.com/cphyc/matplotlib-label-lines";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [ siraben ];
    };
  };
in
python3Packages.buildPythonPackage rec {
  pname = "oipd";
  version = "2.0.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Open-Lemma";
    repo = "options-implied-probability";
    tag = "v${version}";
    hash = "sha256-DoyeLF8EesPpx3QLbfYrkN2Q866Ev5CDhY59gRCx03A=";
  };

  patches = [ ./pandas-string-dtype.patch ];

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    matplotlib
    matplotlib-label-lines
    numpy
    pandas
    plotly_5
    scipy
    traitlets
    yfinance
  ];

  pythonImportsCheck = [ "oipd" ];

  meta = {
    description = "Computes the market's expectations about the probable future prices of an asset, based on information contained in options data";
    homepage = "https://github.com/Open-Lemma/options-implied-probability";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ siraben ];
  };
}
