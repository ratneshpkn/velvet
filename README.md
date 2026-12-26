# velvet

Velvet design-token theme for NixOS, Home Manager, and Hyprland.

`theme/tokens.toml` is the single source of truth for colors. A Python stdlib
renderer (`theme-render`) validates the tokens/templates and atomically writes
runtime files to `~/.config/velvet/theme/active/`.

## Flake outputs

Each plugin is a separate module; the `default` outputs simply import them all.

Home Manager:
- `homeManagerModules.default` — core + all home plugins
- `homeManagerModules.core` — tokens + renderer/activation (required by plugins)
- `homeManagerModules.gtk`
- `homeManagerModules.fzf`
- `homeManagerModules.starship`
- `homeManagerModules.strata`
- `homeManagerModules.opencode`

NixOS:
- `nixosModules.default` — core + all system plugins
- `nixosModules.core` — tokens only (required by system plugins)
- `nixosModules.sddm`
- `nixosModules.grub`

## Home Manager

```nix
{
  inputs.velvet.url = "github:ratneshpkn/velvet";
}
```

Enable the default bundle through NixOS:

```nix
home-manager.sharedModules = [ inputs.velvet.homeManagerModules.default ];

theme = {
  enable = true;
  gtk.enable = true;       # GTK3/GTK4 CSS tokens (set gtk.theme in your config)
  fzf.enable = true;       # FZF_DEFAULT_OPTS
  starship.enable = true;  # Velvet Starship prompt
  strata.enable = true;    # ~/.config/strata/themes/velvet.toml
  opencode.enable = true;  # CLI + desktop themes and cli.json
};
```

Or compose only the plugins you want:

```nix
home-manager.sharedModules = [
  inputs.velvet.homeManagerModules.core
  inputs.velvet.homeManagerModules.gtk
  inputs.velvet.homeManagerModules.fzf
];
```

Core options:
- `theme.enable` — install `theme-render` and render outputs on activation
- `theme.tokensFile` (default `theme/tokens.toml`)
- `theme.templatesDir` (default `theme/templates`)
- `theme.outputDir` (default `~/.config/velvet/theme/active`)
- `theme.wallpaperFile` (default `~/.config/velvet/theme/currentwallpaper.png`)
- `theme.semantic`, `theme.terminal` (read-only token attrsets for custom configs)

`theme-render` is installed into `home.packages` and runs on Home Manager
activation after `writeBoundary`. If `theme.wallpaperFile` exists, activation
derives the accent from that wallpaper.

### Wallpaper accent switching

```bash
theme-render --wallpaper ~/.config/velvet/theme/currentwallpaper.png --reload
theme-render --accent '#884bdd' --reload
theme-render --reload          # reset to the base Velvet accent
```

`--wallpaper` extracts a dominant colorful accent with ImageMagick and derives
the accent family (`accent`, `accent_hover`, `accent_pale`, `accent_mid`, tint,
edge, selection, terminal cursor/magenta) while keeping the Velvet
surfaces. `--reload` runs `theme-reload` from `PATH` (or `THEME_RELOAD_CMD`).

Plugin options:
- `theme.gtk.enable`
- `theme.fzf.enable`
- `theme.starship.enable`
- `theme.strata.enable`
- `theme.opencode.enable`, `theme.opencode.select` (default `true`; set `false` to keep your own `cli.json`)

## NixOS

Use the default bundle:

```nix
imports = [ inputs.velvet.nixosModules.default ];

theme.sddm.enable = true;  # defaults to theme name "velvet"
theme.grub.enable = true;
theme.grub.wallpaper = /path/to/wallpaper.png;  # optional; converted at build time
```

Or compose only what you need:

```nix
imports = [
  inputs.velvet.nixosModules.core
  inputs.velvet.nixosModules.sddm
];
```

`theme.sddm.name` selects the SDDM theme directory name (default `velvet`).
`theme.sddm.backgroundDir` (default `/var/lib/sddm-backgrounds`) controls the
SDDM background directory; `backgroundOwner`/`backgroundGroup` control its
ownership for the wallpaper setter.
`theme.tokensFile` and `theme.semantic` are available for custom system configs.

## Runtime app imports

The renderer produces files in `~/.config/velvet/theme/active/`:
`waybar.css`, `rofi.rasi`, `swaync.css`, `walker.css`, `btop.theme`,
`quickshell.json`, `hypr-colors.lua`, `hyprlock.conf`, `ghostty.conf`,
`strata.toml`, `opencode.json`, and `opencode-desktop.json`.

Consumers read those generated files; examples from a matching Hyprland setup:

```css
/* Waybar / Swaync / Walker */
@import url("file:///home/USER/.config/velvet/theme/active/waybar.css");
```

```rasi
/* Rofi */
@import "~/.config/velvet/theme/active/rofi.rasi";
```

- **btop:** `color_theme = "/home/USER/.config/velvet/theme/active/btop.theme"`
- **Ghostty:** `config-file = ?/home/USER/.config/velvet/theme/active/ghostty.conf`
- **Hyprland (Lua):** `dofile(os.getenv("HOME") .. "/.config/velvet/theme/active/hypr-colors.lua")`
- **hyprlock:** `hyprlock --config "$HOME/.config/velvet/theme/active/hyprlock.conf"`
- **Quickshell:** read `~/.config/velvet/theme/active/quickshell.json` with a `FileView`

Edit `theme/tokens.toml`, run `theme-render` (or `home-manager switch`), then
reload the app. Build-time consumers (GTK CSS, FZF, Starship, SDDM, GRUB) use
the base palette and update on the next Home Manager/NixOS switch.

OpenCode has two theme files in `~/.config/opencode/themes/`:

- `velvet.json` — terminal UI theme (selected by `cli.json`)
- `velvet-desktop.json` — desktop app theme (selected in the app)

For the desktop app, select **Velvet** once in
**Settings → Appearance → Theme**. The desktop app stores its selected theme in
its own settings database after that. `opencode --color-theme velvet`
also selects it for a launch.
