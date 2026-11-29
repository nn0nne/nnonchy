# Theme coverage — what follows Modus, what does not

Status after the phase-2 pass. Mechanisms are documented in `README.md`; this
file tracks the gaps.

## Covered

| App | How |
|---|---|
| kitty, foot | pointer symlink / dual `[colors-light]`+`[colors-dark]` + signal |
| eza, delta | pointer symlink |
| nvim | state file + `SIGUSR1`/`FocusGained` |
| yazi | `[flavor] light`/`dark`; the starship plugin reads a generated `yazi/starship.toml` |
| starship | generated `STARSHIP_CONFIG` from `.zshenv` |
| lazygit | `LG_CONFIG_FILE` merge |
| fuzzel, fastfetch, fnott, mako, swaylock | rendered config |
| fzf | rendered `zsh/fzf-colors.zsh`, sourced from `zsh/fzf.zsh` |
| OBS Studio | rendered `themes/modus.ovt` (theme variables only, extends Yami) |
| bottom | ANSI names only |
| mango | generated `confs/colors.conf` (`root_color` = wallpaper) |
| GTK3 | Adwaita stylesheet recoloured into `~/.themes/Modus-*` |
| GTK4 / libadwaita | `@define-color` overrides + `color-scheme` |
| icons | `Tela-circle-black-light` / `-dark` |
| Qt 5 + Qt 6 | palette scheme rendered for `qt5ct` and `qt6ct` (one env var loads both plugins) |
| virtual console | rendered `theme/vtrgb` → `/etc/vtrgb` via `vconsole-apply` |

## Deliberately not covered

- **bat** — no longer used (`cat` alias only). Palette files removed.
- **opencode** — replaced by pi, which inherits the terminal palette.
- **console text itself** — starship and the other TUIs get the ANSI palette, but
  the vconsole font/glyphs are kernel-side; only the 16 colours are ours.
- **Qt5 needs `qt5ct` installed** — the package is not installed here
  (`pacman -S qt5ct`), so `libqt5ct.so` is missing and Qt5 apps (VLC) still get
  Fusion's default palette. The config and scheme are already in place; the
  install is the only missing piece. Qt6 needs nothing extra: `libqt6ct.so`
  answers to the `qt5ct` key too.
- **Qt internal palettes that ignore the platform theme** — apps that ship their
  own stylesheet (OBS, Qt Creator) keep their own colours; OBS is covered
  separately through its theme variables.

## Known rough edges

- **mako** — config is themed but the daemon is not installed, so `makoctl reload`
  never runs here. If it is installed later, `theme` already reloads it.
- **fnott** — no colour reload in 1.8.0, so `theme` quits and respawns it; any
  notification on screen at that moment disappears.
- **GTK3 fidelity** — Adwaita's shapes with Modus surfaces, accents and text.
  Surfaces come from role tables (`ROLES` in `render`) keyed on the property and
  the selector, because Adwaita's hierarchy is inverted against Modus's (its
  borders are darker than its window, Modus's are lighter) and a monotone
  lightness remap cannot produce a black Vivendi. Rough edges: gradient
  backgrounds flatten to one surface, and selectors whose role the table does not
  recognise fall back to the lightness-preserving grey. A Modus GTK3 port does
  not exist upstream.
- **GTK3 needs PyGObject at render time** — `render` reads Adwaita's stylesheet
  from libgtk-3's GResource. Without `gi` it leaves `~/.themes/Modus-*` alone,
  so GTK3 falls back to plain Adwaita with the right light/dark variant.
- **nwg-look writes `gtk-{3,4}.0/settings.ini`** — both are generated files
  now, so a theme or font picked in nwg-look lasts until the next `theme`
  switch. Put lasting preferences in `theme/templates/gtk{3,4}-settings.ini.tmpl`.
- **swaylock** — flat Modus background, no image. Add `image=` to the template if
  the wallpaper should show through.
- **mango bars** — bar/tab decoration geometry stayed in `appearance.conf`, only
  the colours moved. If a decoration colour is added there it will drift from
  `confs/colors.conf`.
- **eza `tty/` theme** — still rose-pine derived (16-colour console variant);
  converting it gains little since it is only loaded under `TERM=linux`.
- **OBS** — `obs-studio/themes/RosePineMono.ovt` is still rose-pine. A `.ovt` is
  a plain INI, so it can be hand-ported if wanted; not done.
- **bottom** — themed through ANSI names, so it can only use the terminal's 16
  colours (no Modus accent tints in its graphs unless the app grows a palette).

## Ideas parked

- Papirus icon theme instead of Tela (needs `pacman -S papirus-icon-theme`);
  per-mode Tela already switches automatically.
- Wallpaper images per mode — currently skipped: mango paints `root_color`.
- GTK accent via `~/.config/gtk-3.0` accent define (modus-operandi = blue,
  vivendi = blue-cooler) so libadwaita's accent buttons follow too.
