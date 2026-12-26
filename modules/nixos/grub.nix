{ config, lib, pkgs, ... }:
let
  cfg = config.theme.grub;
  sem = config.theme.semantic;

  grubTheme = pkgs.stdenvNoCC.mkDerivation {
    pname = "grub-theme-velvet";
    version = "1.0.0";
    src = pkgs.catppuccin-grub;
    nativeBuildInputs = [ pkgs.imagemagick ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r $src/. $out/
      chmod -R u+w $out

      # Recolor GRUB to Velvet; force truecolor PNG24/PNG32 (GRUB2 rejects indexed PNGs)
      magick -size 640x480 xc:"${sem.bg}" PNG24:$out/background.png
      for f in select_w.png select_c.png select_e.png; do
        magick $out/$f -fill "${sem.accent}" -colorize 100 PNG32:$out/$f
      done

      substituteInPlace $out/theme.txt \
        --replace-fail '#1E1E2E' '${sem.bg}' \
        --replace-fail 'selected_item_color = "#CDD6F4"' 'selected_item_color = "${sem.on_accent}"' \
        --replace-fail 'item_color = "#CDD6F4"' 'item_color = "${sem.text_muted}"' \
        --replace-fail '  color = "#CDD6F4"' '  color = "${sem.text_muted}"'
      runHook postInstall
    '';
  };
in
{
  options.theme.grub = {
    enable = lib.mkEnableOption "Velvet GRUB theme";
  };

  config = lib.mkIf cfg.enable {
    boot.loader.grub.theme = grubTheme;
  };
}
