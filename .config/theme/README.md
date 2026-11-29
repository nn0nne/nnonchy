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
| kitty | `colorscheme/current-theme.conf` symlink → `modus_operandi.conf` / `modus_vivendi.conf`; the custom tab bar (`tab_bar.py`) takes every colour from the live palette, so it follows the switch too | `SIGUSR1 kitty` reloads config |
| foot | both palettes sit in `colorscheme/modus.ini` (`[colors-light]` + `[colors-dark]`); `current-theme.ini` only sets `initial-color-theme` for new instances | `SIGUSR2` = light, `SIGUSR1` = dark (also for `foot --server` clients) |
| eza | `theme.yml` symlink → `modus_operandi.yml` / `modus_vivendi.yml` | read per invocation |
| delta | `theme.gitconfig` symlink → `modus-light.gitconfig` / `modus-dark.gitconfig` (wrapper: `dark=` + include of the untouched upstream palette) | read per invocation |
| nvim | reads `~/.local/state/theme/current`, sets `vim.o.background`, `colorscheme modus` | `SIGUSR1 nvim` + `FocusGained` |
| yazi | `theme.toml`: `[flavor] light = "modus-operandi"`, `dark = "modus-vivendi"` | auto per instance (terminal OSC 11) |
| starship | `starship.toml` keeps `palette = "modus"`; `~/.config/zsh/.zshenv` splices the rendered palette (`~/.cache/theme/starship/palette-<mode>[-ansi].toml`) into a generated `STARSHIP_CONFIG` | new shells |
| lazygit | `config.yml` holds no colours; `LG_CONFIG_FILE` (set in `.zshenv`) merges in the rendered `colorscheme/current.yml` | new instances |
| bottom (`btm`) | ANSI colour names in `[styles]` only — it needs no generated file and rides the terminal palette | automatic (terminal) |
| fzf | rendered `zsh/fzf-colors.zsh` (sourced from `zsh/fzf.zsh`; same roles as the 16-colour TTY palette) | new shells |
| yazi starship plugin | rendered `yazi/starship.toml` — the plugin cannot include a palette, so the whole file is generated | new yazi instances |
| fuzzel | rendered `colorscheme/current-theme.ini` (included from `fuzzel.ini`) | new instances |
| OBS Studio | rendered `obs-studio/themes/modus.ovt` (variables only, extends OBS's Yami) — selected once in OBS Settings → Appearance | OBS restart (`Theme=com.obsproject.Yami.Modus` in `user.ini`) |
| fastfetch | rendered `config.jsonc` (layout/modules kept in `theme/templates/fastfetch.jsonc.tmpl`) | per invocation |
| fnott | rendered `fnott.ini`; no runtime colour reload → daemon restarted | `theme` quits + respawns fnott |
| mako | `config` includes the rendered `colors.ini` (absolute path, mako needs one) | `makoctl reload` (not installed yet) |
| swaylock | rendered `config` (no image: flat Modus background) | next lock |
| mango | colours moved out of `confs/appearance.conf` into the rendered `confs/colors.conf` (sourced from `config.conf`); `root_color` doubles as the wallpaper | `auto_reload_config=1`, plus `mmsg dispatch reload_config` |
| GTK 3 | Adwaita's own stylesheet **recoloured** at render time into `~/.themes/Modus-{Operandi,Vivendi}/gtk-3.0/gtk.css` (no Modus GTK3 port exists upstream, and Adwaita hardcodes its colours, so `@define-color` cannot retheme it) | new instances; `gsettings` switches `gtk-theme` and the icon theme (`Tela-circle-black-light` / `-dark`) |
| GTK 4 / libadwaita | ignores the theme name; `gtk-4.0/gtk.css` redefines the named colours libadwaita consumes, `color-scheme` picks the variant | new instances |
| Qt 5 + 6 | one `QPalette` scheme rendered twice — `qt5ct/colors/modus.conf` and `qt6ct/colors/modus.conf` — with both tools told to use it | new instances |
| Virtual console | `/etc/vtrgb` in `setvtrgb`'s hex format, plus the unit that applies it at boot (`vconsole-apply`) | `sudo ~/.config/theme/vconsole-apply` |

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
.config/zsh/fzf-colors.zsh
.config/yazi/starship.toml
.config/obs-studio/themes/modus.ovt
.config/mango-wlonly/confs/colors.conf
.config/gtk-3.0/settings.ini
.config/gtk-4.0/settings.ini
.config/gtk-4.0/gtk.css
.config/qt6ct/colors/modus.conf
.config/qt6ct/qt6ct.conf
.config/qt5ct/colors/modus.conf
.config/qt5ct/qt5ct.conf
.config/theme/vtrgb
```

## GTK / Qt

- GTK3: there is no Modus GTK3 theme upstream. Adwaita 3.24 is compiled CSS
  with ~105 literal colours and three named ones, so `@define-color` overrides
  do nothing. `render` therefore reads Adwaita's stylesheet out of libgtk's
  GResource and repaints it declaration by declaration, three ways:
  chromatic literals take the hue and chroma of the Modus accent in their hue
  family at their own lightness; neutral literals in a background or border
  declaration are read as a role (window, view, button, menu, hover, active,
  disabled, border) from their property and selector, and replaced by the
  Modus surface that role calls for; everything else (text, shadows) keeps its
  lightness as a neutral grey. The result lands in
  `~/.themes/Modus-{Operandi,Vivendi}/gtk-3.0/gtk.css` — the only place GTK3
  looks a theme up by name (and the place `nwg-look` scans, so the theme is
  selectable there too). Assets are rewritten to the `resource://` URLs they
  actually live at. Needs PyGObject + GTK3 once, at render time; without it
  `render` leaves the theme dirs alone.
- GTK3 needs the roles because Adwaita's hierarchy runs opposite to Modus's:
  its borders are darker than its window, Modus's are lighter, so a monotone
  lightness remap cannot produce a black Vivendi. The role tables
  (`ROLES` in `render`) are therefore read from the selectors; widget states
  Adwaita paints with a gradient flatten to one Modus surface.
- GTK4 / libadwaita: ignores the theme name; `color-scheme` picks the variant
  and `gtk-4.0/gtk.css` supplies `window_bg_color`, `accent_bg_color`, ….
- Qt 5 / Qt 6: these take a `QPalette` from a platformtheme plugin, not from a
  stylesheet, so the colours are a scheme file with three fixed 22-slot arrays
  (`WindowText Button Light Midlight Dark Mid Text BrightText ButtonText Base
  Window Shadow Highlight HighlightedText Link LinkVisited AlternateBase NoRole
  ToolTipBase ToolTipText PlaceholderText Accent`). `templates/qt-scheme.conf.tmpl`
  fills them with Modus roles: `Base` is `bg-main`, `Window` `bg-dim`, `Button`
  `bg-inactive`, `Highlight` the accent with `bg-main` as highlighted text.
  `qt5ct` and `qt6ct` parse the same syntax, so one render writes both copies.
- The trick that lets one environment variable serve both: libqt6ct's plugin
  registers the keys `qt5ct` *and* `qt6ct`, so `QT_QPA_PLATFORMTHEME=qt5ct`
  (`confs/env.conf`) loads `libqt5ct.so` into Qt5 apps and `libqt6ct.so` into Qt6
  apps. Setting it to `qt6ct` instead would leave Qt5 unstyled. Previously this
  pointed at `gtk3`, which meant Qt6 only got a best-effort GTK-ish palette.
- `qt6ct`/`qt5ct` configs are generated too, because the scheme path and the icon
  theme change with the mode; edit the templates, not the files. Qt apps need a
  restart (`QT_QPA_PLATFORMTHEME` and the palette are read at startup).
- Virtual console: systemd here (262) has no `COLOR_*` support in
  `vconsole.conf` — the `COLOR_0…15` lines sitting in it are inert, which is why
  the VT still had the old colours. `render` writes `theme/vtrgb` in
  `setvtrgb`'s hex format (16 lines of `#RRGGBB`, ANSI order, and no comment
  lines — `setvtrgb` parses the file strictly and rejects anything else) from the
  **Vivendi** palette only, since a console cannot be repainted per mode.
  `theme/vconsole-apply` installs it as `/etc/vtrgb` together with
  `theme/vtrgb.service` (root, so it re-execs itself under `sudo`) and enables
  the unit. It is a copy, so it does not follow a later render — `theme status`
  says when `/etc/vtrgb` has drifted.

## Time-based switching = gammastep

`theme tick` asks the same questions gammastep asks, reading
`~/.config/gammastep/config.ini`:

- `dawn-time` / `dusk-time` set → light between the midpoints of the two windows
  (same rule gammastep uses).
- otherwise solar elevation from `[manual] lat/lon` against `elevation-high`
  (default 3°) and `elevation-low` (default -6°); inside the transition it flips
  at the horizon.

gammastep itself runs as a systemd user unit,
`~/.config/systemd/user/gammastep.service` (symlink into `~/dots`), enabled for
`default.target`. It is what applies the colour temperature — and it is also
what makes automatic switching instant, because of its hook:

- `~/.config/gammastep/hooks/theme` — gammastep's own `period-changed` hook, so
  the theme switches at the real boundary instead of on a polling tick.
- `theme-auto.timer` (systemd user, every 10 min) — fallback for when the unit is
  stopped (`SUPER+SHIFT+G`) or gammastep dies.

Both only act while `mode=auto`; a manual toggle survives until `theme auto`.

The filter binds stop the unit first instead of only killing the process, and
`SIGTERM` is a success exit for it, so systemd does not respawn the scheduled
instance on top of a manual one:

- `SUPER+F1` / `SUPER+F2` — manual `-b 0.5` / `-b 0.7` at `-O 6500` (dimmer, no
  tint; one-shot, ignores the schedule).
- `SUPER+F3` — back to the day/night schedule (`systemctl --user start`).
- `SUPER+SHIFT+G` — filter on/off (`scripts/toggle-gammastep.sh`).

Note `temp-day=5700` in `config.ini` is a mild tint by design; the visible
change starts around sunset, when the transition runs to `temp-night=3500`.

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
