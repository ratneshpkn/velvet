{ config, lib, ... }:
let
  cfg = config.theme.obsidian;
in
{
  options.theme.obsidian = {
    enable = lib.mkEnableOption "Velvet Obsidian CSS snippet linked to rendered tokens";
    vaults = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Vault paths relative to the user's home directory where .obsidian/snippets/velvet.css will be linked.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = builtins.all (v: !(lib.hasPrefix "/" v)) cfg.vaults;
        message = "theme.obsidian.vaults entries must be paths relative to home.homeDirectory";
      }
    ];

    home.file = lib.listToAttrs (map (vault: {
      name = "${vault}/.obsidian/snippets/velvet.css";
      value.source = config.lib.file.mkOutOfStoreSymlink "${config.theme.outputDir}/obsidian.css";
    }) cfg.vaults);
  };
}
