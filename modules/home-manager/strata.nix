{ config, lib, ... }:
let
  cfg = config.theme.strata;
in
{
  options.theme.strata = {
    enable = lib.mkEnableOption "Strata custom theme linked to rendered tokens";
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."strata/themes/velvet.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.theme.outputDir}/strata.toml";
  };
}
