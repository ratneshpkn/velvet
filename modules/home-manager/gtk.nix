{ config, lib, ... }:
let
  cfg = config.theme.gtk;
  sem = config.theme.semantic;

  gtkCss = ''
    /* Velvet — generated from theme/tokens.toml */
    @define-color accent_color ${sem.accent};
    @define-color accent_bg_color ${sem.accent};
    @define-color accent_fg_color ${sem.on_accent};
    @define-color destructive_color ${sem.error};
    @define-color destructive_bg_color ${sem.accent_alt};
    @define-color destructive_fg_color ${sem.on_accent};
    @define-color success_color ${sem.success};
    @define-color warning_color ${sem.warning};
    @define-color error_color ${sem.error};
    @define-color window_bg_color ${sem.bg};
    @define-color window_fg_color ${sem.text};
    @define-color view_bg_color ${sem.surface};
    @define-color view_fg_color ${sem.text};
    @define-color headerbar_bg_color ${sem.surface};
    @define-color headerbar_fg_color ${sem.text};
    @define-color headerbar_border_color ${sem.hairline};
    @define-color card_bg_color ${sem.surface_raised};
    @define-color card_fg_color ${sem.text};
    @define-color popover_bg_color ${sem.surface_raised};
    @define-color popover_fg_color ${sem.text};
    @define-color sidebar_bg_color ${sem.surface};
    @define-color sidebar_fg_color ${sem.text};
    @define-color secondary_sidebar_bg_color ${sem.bg};
    @define-color secondary_sidebar_fg_color ${sem.text_muted};

    button.suggested-action,
    switch:checked {
      background-image: linear-gradient(135deg, ${sem.accent} 0%, ${sem.accent_mid} 55%, ${sem.accent_alt} 100%);
      color: ${sem.on_accent};
    }
    button.suggested-action:hover {
      background-image: linear-gradient(135deg, ${sem.accent_hover} 0%, ${sem.accent_hover_mid} 55%, ${sem.accent_hover_alt} 100%);
    }
    tooltip,
    tooltip.background {
      background-color: ${sem.bg_translucent};
      color: ${sem.text};
      border: 1px solid ${sem.hairline};
      border-radius: 8px;
    }
  '';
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
      gtk3.extraCss = gtkCss;
      gtk4.extraCss = gtkCss;
    };
  };
}
