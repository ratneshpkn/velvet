{ config, lib, ... }:
let
  cfg = config.theme.starship;
  sem = config.theme.semantic;
in
{
  options.theme.starship = {
    enable = lib.mkEnableOption "Velvet Starship prompt";
  };

  config = lib.mkIf cfg.enable {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        format = "[](${sem.accent})$directory[](fg:${sem.accent} bg:${sem.surface_raised})$git_branch$git_status[](fg:${sem.surface_raised}) ";
        right_format = "$nodejs";

        directory = {
          style = "fg:${sem.text} bg:${sem.accent}";
          format = "[$path]($style)";
          truncation_length = 1;
          truncate_to_repo = false;
        };

        git_branch = {
          style = "fg:${sem.text_muted} bg:${sem.surface_raised}";
          symbol = "";
          format = "[ $branch]($style)";
        };

        git_status = {
          style = "fg:${sem.warning} bg:${sem.surface_raised}";
          format = "([$all_status$ahead_behind]($style))";
          ahead = "[ ⇡\${count}](fg:${sem.info} bg:${sem.surface_raised})";
          behind = "[ ⇣\${count}](fg:${sem.info} bg:${sem.surface_raised})";
          staged = "[ +\${count}](fg:${sem.success} bg:${sem.surface_raised})";
          modified = "[ ~\${count}](fg:${sem.warning} bg:${sem.surface_raised})";
          untracked = "[ ?\${count}](fg:${sem.accent} bg:${sem.surface_raised})";
          deleted = "[ ✘\${count}](fg:${sem.error} bg:${sem.surface_raised})";
          stashed = "[ \$\${count}](fg:${sem.accent_mid} bg:${sem.surface_raised})";
        };

        nodejs = {
          style = "fg:${sem.bg} bg:${sem.peach}";
          symbol = " ";
          format = "[](fg:${sem.peach})[$symbol$version]($style)[](fg:${sem.peach})";
        };
      };
    };
  };
}
