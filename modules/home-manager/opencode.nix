{ config, lib, pkgs, ... }:
let
  cfg = config.theme.opencode;
  opencodeCli = pkgs.writeText "opencode-cli.json" ''
    {
      "$schema": "https://opencode.ai/v2/cli.json",
      "theme": {
        "name": "velvet",
        "mode": "dark"
      }
    }
  '';
in
{
  options.theme.opencode = {
    enable = lib.mkEnableOption "OpenCode custom theme linked to rendered tokens";
    select = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Write ~/.config/opencode/cli.json selecting velvet in dark mode.";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      xdg.configFile."opencode/themes/velvet.json".source =
        config.lib.file.mkOutOfStoreSymlink "${config.theme.outputDir}/opencode.json";
      xdg.configFile."opencode/themes/velvet-desktop.json".source =
        config.lib.file.mkOutOfStoreSymlink "${config.theme.outputDir}/opencode-desktop.json";
    })
    (lib.mkIf (cfg.enable && cfg.select) {
      xdg.configFile."opencode/cli.json".source = opencodeCli;
    })
  ];
}
