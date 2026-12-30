{ config, lib, ... }:
let
  cfg = config.theme.chrome;
in
{
  options.theme.chrome = {
    enable = lib.mkEnableOption "Velvet unpacked Chrome/Brave theme manifest";
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."velvet-chrome-theme/manifest.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.theme.outputDir}/chrome-theme.json";
  };
}
