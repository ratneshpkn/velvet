{ config, lib, pkgs, ... }:
let
  cfg = config.theme.qt;
  outDir = config.theme.outputDir;
  xdgCfg = config.xdg.configHome;

  kvantumConfig = pkgs.writeText "kvantum.kvconfig" ''
    [General]
    theme=Velvet
  '';

  mkQtctConfig = { dirName, fontWeight }:
    pkgs.writeText "${dirName}.conf" ''
      [Appearance]
      color_scheme_path=${xdgCfg}/${dirName}/colors/velvet.conf
      custom_palette=true
      icon_theme=${cfg.iconTheme}
      standard_dialogs=${cfg.standardDialogs}
      style=kvantum

      [Fonts]
      fixed="${cfg.monoFont},${toString cfg.monoFontSize},-1,5,${fontWeight},0,0,0,0,0,0,0,0,0,0,1"
      general="${cfg.font},${toString cfg.fontSize},-1,5,${fontWeight},0,0,0,0,0,0,0,0,0,0,1"

      [Interface]
      activate_item_on_single_click=1
      buttonbox_layout=0
      cursor_flash_time=1000
      dialog_buttons_have_icons=1
      double_click_interval=400
      gui_effects=@Invalid()
      keyboard_scheme=2
      menus_have_icons=true
      show_shortcuts_in_context_menus=true
      toolbutton_style=4
      underline_shortcut=1
      wheel_scroll_lines=3
    '';
in
{
  options.theme.qt = {
    enable = lib.mkEnableOption "Velvet Qt5/Qt6 (qt5ct/qt6ct) and Kvantum configuration";

    font = lib.mkOption {
      type = lib.types.str;
      default = "Sans Serif";
      description = "General UI font family for qt5ct/qt6ct.";
    };

    fontSize = lib.mkOption {
      type = lib.types.int;
      default = 10;
      description = "General UI font point size for qt5ct/qt6ct.";
    };

    monoFont = lib.mkOption {
      type = lib.types.str;
      default = "Monospace";
      description = "Monospace font family for qt5ct/qt6ct.";
    };

    monoFontSize = lib.mkOption {
      type = lib.types.int;
      default = 10;
      description = "Monospace font point size for qt5ct/qt6ct.";
    };

    iconTheme = lib.mkOption {
      type = lib.types.str;
      default = "Papirus-Dark";
      description = "Icon theme name for qt5ct/qt6ct.";
    };

    standardDialogs = lib.mkOption {
      type = lib.types.str;
      default = "default";
      description = "Standard dialog backend (e.g., default, gtk3, xdgdesktopportal).";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = {
      "Kvantum/kvantum.kvconfig".source = kvantumConfig;
      "Kvantum/Velvet/Velvet.kvconfig".source =
        config.lib.file.mkOutOfStoreSymlink "${outDir}/kvantum-velvet.kvconfig";
      "Kvantum/Velvet/Velvet.svg".source =
        config.lib.file.mkOutOfStoreSymlink "${outDir}/kvantum-velvet.svg";

      "qt6ct/qt6ct.conf".source = mkQtctConfig {
        dirName = "qt6ct";
        fontWeight = "400";
      };
      "qt6ct/colors/velvet.conf".source =
        config.lib.file.mkOutOfStoreSymlink "${outDir}/qt6ct-velvet.conf";

      "qt5ct/qt5ct.conf".source = mkQtctConfig {
        dirName = "qt5ct";
        fontWeight = "50";
      };
      "qt5ct/colors/velvet.conf".source =
        config.lib.file.mkOutOfStoreSymlink "${outDir}/qt5ct-velvet.conf";
    };
  };
}
