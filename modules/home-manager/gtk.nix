{ config, lib, ... }:
let
  cfg = config.theme.gtk;
in
{
  options.theme.gtk = {
    enable = lib.mkEnableOption "Velvet GTK3/GTK4 CSS";
  };

  config = lib.mkIf cfg.enable {
    gtk = {
      enable = true;
      gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
      gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
    };

    xdg.configFile = {
      "gtk-3.0/gtk.css".source =
        config.lib.file.mkOutOfStoreSymlink "${config.theme.outputDir}/gtk3.css";
      "gtk-4.0/gtk.css".source =
        config.lib.file.mkOutOfStoreSymlink "${config.theme.outputDir}/gtk4.css";
    };
  };
}
