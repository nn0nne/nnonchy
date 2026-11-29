# theme — Modus Operandi / Modus Vivendi switching

Light = **Modus Operandi**, dark = **Modus Vivendi**, for the terminals, the
shell prompt, the fetch, the launcher, the notifications, the lock screen, the
WM, git tooling, the pager/tui and GTK. Everything is driven from one command:

```
theme light     # sticky
theme dark      # sticky
theme toggle    # sticky (mango: SUPER+ALT+SHIFT+T)
theme auto      # follow gammastep again (mango: SUPER+ALT+SHIFT+A)
theme status
theme sync      # re-apply recorded state and rewrite every generated file
                # (login, after a fresh clone, after editing a template)
```

Options: `--notify` (notify-send), `--quiet`.

State: `~/.local/state/theme/{current,mode}` — `current` is `light|dark`,
`mode` is `auto|manual`. Nothing under `~/dots` is modified by a switch: the
files the apps consume are generated/pointed at from `theme` and are gitignored.

## Two mechanisms

1. **Pointer symlinks** — apps that support an include/pointer file. The palette
   pair is tracked; `theme` only flips a symlink.
2. **Rendering** — apps with no include mechanism. `theme/render` (python3)
   resolves the vendored palettes in `theme/palettes/` and stamps out the config
   from `theme/templates/`. Tokens: `{color:KEY}` `#rrggbb`, `{hex:KEY}`
   `rrggbb`, `{fg:KEY}` `38;2;r;g;b`, `{meta:theme|title|appearance}`.
   Palettes are CC0 snapshots of protesilaos/modus-themes (via
   dive/modus-themes-ports); indirections like `accent-0 → blue-cooler` are
   resolved recursively.

## How each app is switched

| App | Mechanism | Live reload |
|---|---|---|
| kitty | `colorscheme/current-theme.conf` symlink → `modus_operandi.conf` / `modus_vivendi.conf` | `SIGUSR1 kitty` reloads config |
| foot | both palettes sit in `colorscheme/modus.ini` (`[colors-light]` + `[colors-dark]`); `current-theme.ini` only sets `initial-color-theme` for new instances | `SIGUSR2` = light, `SIGUSR1` = dark (also for `foot --server` clients) |
| eza | `theme.yml` symlink → `modus_operandi.yml` / `modus_vivendi.yml` | read per invocation |
| delta | `theme.gitconfig` symlink → `modus-light.gitconfig` / `modus-dark.gitconfig` (wrapper: `dark=` + include of the untouched upstream palette) | read per invocation |
| nvim | reads `~/.local/state/theme/current`, sets `vim.o.background`, `colorscheme modus` | `SIGUSR1 nvim` + `FocusGained` |
| yazi | `theme.toml`: `[flavor] light = "modus-operandi"`, `dark = "modus-vivendi"` | auto per instance (terminal OSC 11) |
| starship | `starship.toml` keeps `palette = "modus"`; `~/.config/zsh/.zshenv` splices the rendered palette (`~/.cache/theme/starship/palette-<mode>[-ansi].toml`) into a generated `STARSHIP_CONFIG` | new shells |
| lazygit | `config.yml` holds no colours; `LG_CONFIG_FILE` (set in `.zshenv`) merges in the rendered `colorscheme/current.yml` | new instances |
| bottom (`btm`) | ANSI colour names in `[styles]` only — it needs no generated file and rides the terminal palette | automatic (terminal) |
| fuzzel | rendered `colorscheme/current-theme.ini` (included from `fuzzel.ini`) | new instances |
| fastfetch | rendered `config.jsonc` (layout/modules kept in `theme/templates/fastfetch.jsonc.tmpl`) | per invocation |
| fnott | rendered `fnott.ini`; no runtime colour reload → daemon restarted | `theme` quits + respawns fnott |
| mako | `config` includes the rendered `colors.ini` (absolute path, mako needs one) | `makoctl reload` (not installed yet) |
| swaylock | rendered `config` (no image: flat Modus background) | next lock |
| mango | colours moved out of `confs/appearance.conf` into the rendered `confs/colors.conf` (sourced from `config.conf`); `root_color` doubles as the wallpaper | `auto_reload_config=1`, plus `mmsg dispatch reload_config` |
| GTK 3 | Adwaita's own stylesheet **recoloured** at render time into `~/.themes/Modus-{Operandi,Vivendi}/gtk-3.0/gtk.css` (no Modus GTK3 port exists upstream, and Adwaita hardcodes its colours, so `@define-color` cannot retheme it) | new instances; `gsettings` switches `gtk-theme` and the icon theme (`Tela-circle-black-light` / `-dark`) |
| GTK 4 / libadwaita | ignores the theme name; `gtk-4.0/gtk.css` redefines the named colours libadwaita consumes, `color-scheme` picks the variant | new instances |

Gitignored runtime files (all written by `theme`):

```
.config/kitty/colorscheme/current-theme.conf
.config/foot/colorscheme/current-theme.ini
.config/eza/theme.yml
.config/delta/theme.gitconfig
.config/fuzzel/colorscheme/current-theme.ini
.config/fastfetch/config.jsonc
.config/fnott/fnott.ini
.config/mako/colors.ini
.config/swaylock/config
.config/lazygit/colorscheme/current.yml
.config/mango-wlonly/confs/colors.conf
.config/gtk-3.0/settings.ini
.config/gtk-4.0/settings.ini
.config/gtk-4.0/gtk.css
```

## GTK / Qt

- GTK3: there is no Modus GTK3 theme upstream. Adwaita 3.24 is compiled CSS
  with 105 literal colours and three named ones, so `@define-color` overrides
  do nothing. `render` therefore reads Adwaita's stylesheet out of libgtk's
  GResource and repaints every literal: it keeps each colour's OKLab
  lightness and takes the hue and chroma of the matching Modus accent (greys
  stay grey). Contrast relationships survive, the palette becomes Modus, and
  the result lands in `~/.themes/Modus-{Operandi,Vivendi}/gtk-3.0/gtk.css` —
  the only place GTK3 looks a theme up by name (and the place `nwg-look`
  scans, so the theme is selectable there too). Assets are rewritten to the
  `resource://` URLs they actually live at. Needs PyGObject + GTK3 once, at
  render time; without it `render` leaves the theme dirs alone.
- GTK3 surfaces keep their Adwaita lightness, so Vivendi is dark grey rather
  than Modus's pure black: only hue and chroma are Modus, the layout of light
  and dark stays Adwaita's. Role-based overrides (window/headerbar/view) are
  the next step if that is not close enough.
- GTK4 / libadwaita: ignores the theme name; `color-scheme` picks the variant
  and `gtk-4.0/gtk.css` supplies `window_bg_color`, `accent_bg_color`, ….
- Qt6 follows GTK because mango sets `QT_QPA_PLATFORMTHEME=gtk3`
  (`confs/env.conf`). `qt6ct` is therefore inert and left alone; Qt5 has no
  platformtheme plugin installed and stays unstyled.

## Time-based switching = gammastep

`theme tick` asks the same questions gammastep asks, reading
`~/.config/gammastep/config.ini`:

- `dawn-time` / `dusk-time` set → light between the midpoints of the two windows
  (same rule gammastep uses).
- otherwise solar elevation from `[manual] lat/lon` against `elevation-high`
  (default 3°) and `elevation-low` (default -6°); inside the transition it flips
  at the horizon.

Triggers:

- `~/.config/gammastep/hooks/theme` — gammastep's own `period-changed` hook, so
  a running gammastep switches the theme at its real boundary.
- `theme-auto.timer` (systemd user, every 10 min) — fallback for when gammastep
  is not running (the `SUPER+F1/F2/F3` dim binds kill it / run one-shot `-O`).

Both only act while `mode=auto`; a manual toggle survives until `theme auto`.

Known caveat: `SUPER+F1/F2` start gammastep with `-O 6500`, a one-shot fixed
temperature that ignores the day/night schedule. The theme still follows the
clock correctly; the screen tint just stops tracking the sun. Fix belongs to the
dim binds, not here.

## Adding another app

- If it has an include/pointer file: add the palette pair next to it, then extend
  `apply()` in `theme` with the pointer flip (+ reload signal), and list the
  pointer in `.gitignore`.
- If it does not: add `theme/templates/<app>.tmpl` and an entry in `OUTPUTS` in
  `theme/render`, run `theme sync`, and gitignore the generated file.

## Not themed on purpose

- `bat` — not used (only the `cat` alias), skipped.
- `opencode` — replaced by pi, which inherits the terminal palette.
- fzf/fzf-tab colours stay commented out; they follow the terminal.
- console (`TERM=linux`): starship gets the ANSI palette variant, but the vconsole
  colours themselves are kernel-side and not managed here.
