{ config, lib, pkgs, ... }:
let
  cfg = config.theme.grub;
  sem = config.theme.semantic;

  fontFile = "${pkgs.plus-jakarta-sans}/share/fonts/truetype/PlusJakartaSans-SemiBold.ttf";

  wallpaper =
    if cfg.wallpaper == null then null
    else if builtins.isPath cfg.wallpaper then cfg.wallpaper
    else builtins.path { path = cfg.wallpaper; name = "grub-wallpaper.png"; };

  themeText = pkgs.writeText "grub-theme.txt" ''
    # Generated from theme/tokens.toml — do not edit
    title-text: ""
    desktop-image: "background.png"
    desktop-image-scale-method: "stretch"
    desktop-color: "${sem.bg}"
    terminal-font: "Plus Jakarta Sans Regular 16"
    terminal-left: "0"
    terminal-top: "0"
    terminal-width: "100%"
    terminal-height: "100%"
    terminal-border: "0"

    + boot_menu {
      left = 12%
      top = 34%
      width = 640
      height = 46%
      item_font = "Plus Jakarta Sans Regular 22"
      item_color = "${sem.text}"
      selected_item_color = "${sem.on_accent}"
      icon_width = 32
      icon_height = 32
      item_icon_space = 16
      item_height = 48
      item_padding = 12
      item_spacing = 8
      selected_item_pixmap_style = "select_*.png"
    }

    + label {
      top = 88%
      left = 12%
      width = 640
      align = "left"
      font = "Plus Jakarta Sans Regular 16"
      id = "__timeout__"
      text = "Booting in %d seconds"
      color = "${sem.text_muted}"
    }
  '';

  grubTheme = pkgs.stdenvNoCC.mkDerivation {
    pname = "grub-theme-velvet";
    version = "1.0.0";
    nativeBuildInputs = [
      pkgs.imagemagick
      pkgs.grub2
    ];
    dontUnpack = true;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r ${pkgs.catppuccin-grub}/icons $out/icons
      install -m644 ${themeText} $out/theme.txt

      grub-mkfont -s 22 -n "Plus Jakarta Sans" -o $out/font-22.pf2 "${fontFile}"
      grub-mkfont -s 16 -n "Plus Jakarta Sans" -o $out/font-16.pf2 "${fontFile}"

      # GRUB2 rejects indexed PNGs; force truecolor PNG24/PNG32.
      ${
        if wallpaper != null then ''
          magick "${wallpaper}" \
            -resize '2560x1600^' -gravity center -extent 2560x1600 \
            -fill "${sem.bg}" -colorize 28 \
            PNG24:$out/background.png
        '' else ''
          magick -size 2560x1600 gradient:"${sem.surface}-${sem.bg}" \
            -fill "${sem.accent}" -colorize 4 \
            PNG24:$out/background.png
        ''
      }

      for f in select_w.png select_c.png select_e.png; do
        magick ${pkgs.catppuccin-grub}/$f -fill "${sem.accent}" -colorize 100 PNG32:$out/$f
      done

      runHook postInstall
    '';
  };
in
{
  options.theme.grub = {
    enable = lib.mkEnableOption "Velvet GRUB theme";
    wallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Wallpaper image to use as the GRUB background; converted at build time.";
    };
  };

  config = lib.mkIf cfg.enable {
    boot.loader.grub.theme = grubTheme;
  };
}
