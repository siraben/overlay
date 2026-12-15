{
  lib,
  dockerTools,
  pkgsStatic,
}:

dockerTools.buildImage {
  name = "nix-hello-minimal";
  tag = "latest";
  copyToRoot = [ pkgsStatic.hello ];
  config.Cmd = [ "/bin/hello" ];
  meta = {
    maintainers = [ lib.maintainers.siraben ];
    platforms = lib.platforms.linux;
  };
}
