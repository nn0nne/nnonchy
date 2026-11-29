# theme — Modus Operandi / Modus Vivendi switching

Light = **Modus Operandi**, dark = **Modus Vivendi**, for kitty, foot, eza,
delta and nvim. yazi needs no switching: it picks its flavour from the
terminal's reported background.

```
theme light     # sticky
theme dark      # sticky
theme toggle    # sticky (mango: SUPER+ALT+SHIFT+T)
theme auto      # follow gammastep again (mango: SUPER+ALT+SHIFT+A)
theme status
theme sync      # recreate the pointers, re-apply recorded state (login / fresh clone)
```

State: `~/.local/state/theme/{current,mode}` — `current` is `light|dark`,
`mode` is `auto|manual`. Nothing under `~/dots` changes when you toggle; the
only runtime artifacts are gitignored pointer symlinks.

## How each app is switched

| App | Mechanism | Live reload |
|---|---|---|
| kitty | `colorscheme/current-theme.conf` symlink → `modus_operandi.conf` / `modus_vivendi.conf` | `SIGUSR1 kitty` reloads config |
| foot | both palettes sit in `colorscheme/modus.ini` (`[colors-light]` + `[colors-dark]`); `current-theme.ini` only sets `initial-color-theme` for new instances | `SIGUSR2` = light, `SIGUSR1` = dark (also switches `foot --server` clients) |
| eza | `theme.yml` symlink → `modus_operandi.yml` / `modus_vivendi.yml` | read per invocation |
| delta | `theme.gitconfig` symlink → `modus-light.gitconfig` / `modus-dark.gitconfig` (wrapper: `dark=` + include of the untouched upstream palette) | read per invocation |
| nvim | reads `~/.local/state/theme/current`, sets `vim.o.background`, `colorscheme modus` | `SIGUSR1 nvim` + `FocusGained` check |
| yazi | `theme.toml`: `[flavor] light = "modus-operandi"`, `dark = "modus-vivendi"` | auto per instance (terminal OSC 11) |

Gitignored pointers (created by `theme sync`): `.config/kitty/colorscheme/current-theme.conf`,
`.config/foot/colorscheme/current-theme.ini`, `.config/eza/theme.yml`,
`.config/delta/theme.gitconfig`.

## Time-based switching = gammastep

`theme tick` asks the same questions gammastep asks, reading
`~/.config/gammastep/config.ini`:

- `dawn-time` / `dusk-time` set → light between the midpoints of the two
  windows (same rule gammastep uses).
- otherwise solar elevation from `[manual] lat/lon` against
  `elevation-high` (default 3°) and `elevation-low` (default -6°); inside the
  transition it flips at the horizon.

Triggers:

- `~/.config/gammastep/hooks/theme` — gammastep's own `period-changed` hook, so
  a running gammastep switches the theme at its real boundary.
- `theme-auto.timer` (systemd user, every 10 min) — fallback for when gammastep
  is not running (the `SUPER+F1/F2/F3` dim binds kill it / run one-shot `-O`).

Both only act while `mode=auto`; a manual toggle survives until `theme auto`.

Known caveat: `SUPER+F1/F2` start gammastep with `-O 6500`, a one-shot fixed
temperature that ignores the day/night schedule. The theme still follows the
clock correctly; the screen tint just stops tracking the sun. Fix belongs to
the dim binds, not here.

## Adding another app

Add its palette pair to `~/dots/.config/<app>/`, then extend `apply()` in
`theme` with the pointer/palette switch and, if it can reload live, the signal.
Keep pointers out of git and list them in `.gitignore`.
