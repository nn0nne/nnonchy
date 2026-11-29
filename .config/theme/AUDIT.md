# .config audit — Modus rollout gaps

Scope: everything under `~/dots/.config` (the tracked tree; every `~/.config/<app>`
that is a symlink points here). Live-session evidence: `ps`, installed binaries,
`mango-wlonly/confs/{startup,bind}.conf`, `pacman -Q`.

**Done already (light=operandi, dark=vivendi):** kitty, foot, eza, delta, nvim, yazi.

## 1. Live apps that still carry a non-Modus palette

| App | Where | Current | Needs | Mechanism |
|---|---|---|---|---|
| bat | `bat/config:1` | `--theme="Rose-Pine-Moon"` | 2 tmThemes | upstream port (`dive/modus-themes-ports/ports/bat`), `bat cache --build`, `BAT_THEME` from state at shell init |
| fuzzel | `fuzzel/fuzzel.ini:2` | `include=colorscheme/current-theme.ini` (points at rose-pine) | 2 palettes | pointer already exists — add `modus-{operandi,vivendi}.ini`, flip like kitty |
| fnott | `fnott/fnott.ini` | rose-pine hexes inline (`2a273f`, `e0def4`, `eb6f92`…) | 2 palettes | fnott 1.8 has **no `include=` and no reload signal** → generate `fnott.ini` from `base.ini` + palette, then `fnottctl quit; fnott` |
| lazygit | `lazygit/config.yml:87-118` | rose-pine hex theme | ANSI-16 theme (follows terminal) or 2 configs | hex → ANSI names needs no switching; also pager lines 248/250 hardcode `delta --dark` |
| starship | `starship.toml:62` + `[palettes.rose-pine-moon]` (6 names) | 24-bit hex palette | 2 palettes | `.zshenv` already swaps `STARSHIP_CONFIG` for TTY: extend it to pick a per-mode config (new shells only) |
| fastfetch | `fastfetch/config.jsonc` (symlink) | → `rose-pine-moon.jsonc` | 2 variants | pointer already exists — add `modus-{operandi,vivendi}.jsonc`, flip like kitty |
| obs | `obs-studio/themes/RosePineMono.ovt` | custom OBS theme | — | no Modus OBS port; `.ovt` is an INI, generable but low value |
| eza (tty) | `eza/tty/theme.yml` | rose-pine-derived, console only (`TERM=linux`) | optional | regenerate from vivendi |
| nvim | `nonevim-lazy/colors/darker-zenwritten.lua`, `lua/nnonne/config/autocommands.lua` | leftovers | — | modus plugin already active; delete leftover file |

`mpv`, `gthumb`, `gimp`-class apps carry no palette of their own.

## 2. GTK

- **Untracked** (`~/.config/gtk-3.0/`, `~/.config/gtk-4.0/` are real dirs, not symlinks into dots).
- `gtk-3.0/settings.ini`: `gtk-theme-name=rose-pine-moon-gtk`, `gtk-icon-theme-name=RoséPine-Moon`, `gtk-application-prefer-dark-theme=1`.
- `gtk-4.0/settings.ini`: same; `gtk.css` + `gtk-dark.css` → `rose-pine-moon.css` (1.2 kB, `@define-color accent_*`).
- dconf: `gtk-theme=rose-pine-moon-gtk`, `icon-theme=RoséPine-Moon`, `color-scheme=prefer-dark`.
- The theme itself lives in `/usr/share/themes/rose-pine-moon-gtk` (manual install, **not owned by a package, not tracked**).
- No Modus GTK theme exists in repos or AUR (`/usr/share/themes` has only rose-pine + Nightfox/Osaka).
- Live GTK3 app: `gthumb`; GTK4/libadwaita: file choosers (portal), `libadwaita` installed.

## 3. Qt

- `mango-wlonly/confs/env.conf:8` → `QT_QPA_PLATFORMTHEME=gtk3`, plugin `/usr/lib/qt6/plugins/platformthemes/libqgtk3.so` → **Qt6 apps follow the GTK3 theme**. Qt5 has no platformtheme plugin installed at all, so Qt5 apps are unstyled.
- `qt6ct` is installed (`libqt6ct.so`, `libqt6ct-style.so`, `/usr/share/qt6ct/colors/*.conf`) but the env var points at `gtk3`, so `qt6ct/qt6ct.conf` is **inert today** — and it is stale anyway: `color_scheme_path=…/rose-pine-moon.conf`, `icon_theme=rose-pine-moon-icons` (that icon theme is not installed; the installed one is `RoséPine-Moon`).
- Nothing in `/etc/environment`, `/etc/xdg/qt6ct`, `/usr/share/color-schemes` — no system-wide override to fight.
- Live Qt6 app: `obs`.

## 4. Dead configs / leftovers (prune candidates)

No binary installed, config still present:
`btop`, `bottom`, `cava`, `dunst`, `mako`, `swaync`, `waybar`, `polybar`, `yambar`, `ironbar`, `rofi`, `wofi`, `picom`, `i3`, `sway`, `niri`, `hypr`, `hypr-conf`, `oxwm`, `ghostty`, `tmux`, `gitui`, `oxker`, `ducker`, `wired`, `gh-dash`, `xed`, `helix`, `vicinae`, `ly`, `slumber`, `maclean`, `neofetch`, `arch-config`, `paru`, `octopi`.
Installed and live but palette-free (ANSI only): `bluetui`, `impala`, `lazydocker`.
Stale trees: `nonevim`, `nonevim_minis`, `nonevim.old`, `nvim.old`, `minimal_nvim`, `yazi_pre_26815`.
Old palettes kept next to the new ones: kitty 10 files, eza 4, delta 4, fuzzel 6, fastfetch 4,
yazi 2 + `yazi/colorscheme/`, bat 4, btop 4.

Live but unthemed-by-design: `foot`/`kitty` pointers, `eza/tty` (16-colour console), `zsh/tty-theme.zsh`, `fzf` colours commented out.

## 5. Wallpaper / brand bits

Old `theme-switcher.sh` also swapped wallpaper (`wbg` + `background-changer.sh`) and the
Helium profile `~/.config/net.imput.helium/Default/background.jpg`. Nothing sets a
wallpaper right now (`swaybg` line commented in `startup.conf`, `wbg` not running).
