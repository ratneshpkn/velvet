{ config, lib, pkgs, ... }:
let
  cfg = config.theme;
  tokens = builtins.fromTOML (builtins.readFile cfg.tokensFile);

  renderer = pkgs.writeShellScriptBin "theme-render" ''
    export THEME_TOKENS_FILE=${lib.escapeShellArg (toString cfg.tokensFile)}
    export THEME_TEMPLATES_DIR=${lib.escapeShellArg (toString cfg.templatesDir)}
    export THEME_OUTPUT_DIR=${lib.escapeShellArg cfg.outputDir}
    export THEME_WALLPAPER_FILE=${lib.escapeShellArg cfg.wallpaperFile}
    export THEME_MAGICK=${pkgs.imagemagick}/bin/magick
    exec ${pkgs.python3}/bin/python3 ${../../scripts/theme-render} "$@"
  '';
in
{
  options.theme = {
    enable = lib.mkEnableOption "Velvet runtime theme renderer";

    tokensFile = lib.mkOption {
      type = lib.types.path;
      default = ../../theme/tokens.toml;
      description = "TOML file with semantic and terminal color tokens.";
    };

    templatesDir = lib.mkOption {
      type = lib.types.path;
      default = ../../theme/templates;
      description = "Directory of templates rendered by theme-render.";
    };

    outputDir = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.config/velvet/theme/active";
      description = "Writable runtime directory for rendered theme files.";
    };

    wallpaperFile = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.config/velvet/theme/currentwallpaper.png";
      description = "Path to the current wallpaper image used for accent extraction and lock-screen rendering.";
    };

    semantic = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      readOnly = true;
      default = tokens.semantic;
      description = "Semantic color tokens from tokensFile.";
    };

    terminal = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      readOnly = true;
      default = tokens.terminal;
      description = "Terminal palette and syntax tokens from tokensFile.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ renderer ];

    # Render design-token outputs at activation, using the current wallpaper's
    # accent when one has been set.
    home.activation.themeRender = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -f "${cfg.wallpaperFile}" ]; then
        run ${renderer}/bin/theme-render --wallpaper "${cfg.wallpaperFile}" || true
      else
        run ${renderer}/bin/theme-render || true
      fi
    '';
  };
}
