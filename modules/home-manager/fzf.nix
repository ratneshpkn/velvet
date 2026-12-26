{ config, lib, ... }:
let
  cfg = config.theme.fzf;
  sem = config.theme.semantic;
in
{
  options.theme.fzf = {
    enable = lib.mkEnableOption "Velvet FZF colors";
  };

  config = lib.mkIf cfg.enable {
    home.sessionVariables.FZF_DEFAULT_OPTS = "--color=bg+:${sem.surface_raised},bg:${sem.bg},spinner:${sem.accent},hl:${sem.accent},fg:${sem.text},header:${sem.text_muted},info:${sem.accent},pointer:${sem.accent},marker:${sem.success},fg+:${sem.text},prompt:${sem.accent},hl+:${sem.accent},border:${sem.border}";
  };
}
