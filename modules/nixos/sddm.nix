{ config, lib, pkgs, ... }:
let
  cfg = config.theme.sddm;
  sem = config.theme.semantic;

  sddmMainQml = pkgs.replaceVars ../../sddm/Main.qml {
    bg = sem.bg;
    text = sem.text;
    accent = sem.accent;
    accent_hover = sem.accent_hover;
    accent_mid = sem.accent_mid;
    accent_mid_hover = sem.accent_hover_mid;
    accent_alt = sem.accent_alt;
    accent_alt_hover = sem.accent_hover_alt;
    accent_muted = sem.accent_muted;
    on_accent = sem.on_accent;
    error = sem.error;
    urgent = sem.urgent;
    backgroundDir = cfg.backgroundDir;
  };

  sddmMetadata = pkgs.replaceVars ../../sddm/metadata.desktop {
    name = cfg.name;
  };

  sddmTheme = pkgs.stdenvNoCC.mkDerivation {
    pname = "sddm-theme-${cfg.name}";
    version = "1.0.0";
    src = ../../sddm;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/sddm/themes/${cfg.name}
      cp -r $src/. $out/share/sddm/themes/${cfg.name}/
      install -m644 ${sddmMainQml} $out/share/sddm/themes/${cfg.name}/Main.qml
      install -m644 ${sddmMetadata} $out/share/sddm/themes/${cfg.name}/metadata.desktop
      runHook postInstall
    '';
  };
in
{
  options.theme.sddm = {
    enable = lib.mkEnableOption "Velvet SDDM theme";
    name = lib.mkOption {
      type = lib.types.str;
      default = "velvet";
      description = "SDDM theme directory name.";
    };

    backgroundDir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/sddm-backgrounds";
      description = "Directory containing current.png used as the SDDM background.";
    };

    backgroundOwner = lib.mkOption {
      type = lib.types.str;
      default = "root";
      description = "Owner of the SDDM background directory.";
    };

    backgroundGroup = lib.mkOption {
      type = lib.types.str;
      default = "root";
      description = "Group of the SDDM background directory.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.displayManager.sddm = {
      enable = lib.mkDefault true;
      wayland.enable = lib.mkDefault true;
      package = lib.mkDefault pkgs.kdePackages.sddm;
      theme = cfg.name;
      extraPackages = with pkgs.kdePackages; [
        qtsvg
        qtmultimedia
        qtvirtualkeyboard
      ];
    };
    environment.systemPackages = [ sddmTheme ];

    systemd.tmpfiles.rules = [
      "d ${cfg.backgroundDir} 0755 ${cfg.backgroundOwner} ${cfg.backgroundGroup} -"
    ];
  };
}
