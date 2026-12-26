{ config, lib, ... }:
let
  cfg = config.theme;
  tokens = builtins.fromTOML (builtins.readFile cfg.tokensFile);
in
{
  options.theme = {
    tokensFile = lib.mkOption {
      type = lib.types.path;
      default = ../../theme/tokens.toml;
      description = "TOML file with semantic and terminal color tokens.";
    };

    semantic = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      readOnly = true;
      default = tokens.semantic;
      description = "Semantic color tokens from tokensFile.";
    };
  };
}
