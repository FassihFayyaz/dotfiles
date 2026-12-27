# Dotfiles

Personal dotfiles for my Arch Linux + Umbriel + Noctalia v5 setup.

## What's included

- **umbriel** — Wayland compositor config (`config.toml` + Noctalia theme)
- **noctalia** — Noctalia v5 shell settings (`~/.local/state/noctalia/settings.toml`) + legacy v4 configs
- **niri** — Niri compositor config (split into `cfg/*.kdl`)
- **alacritty** — terminal config + Noctalia theme
- **fastfetch** — system info config + Noctalia theme
- **bash** — `.bashrc`
- **starship** — prompt config
- **easyeffects** — PipeWire audio effects presets
- **Thunar** — file manager settings
- **xfce4** — Thunar helper settings
- **gtk-3.0 / gtk-4.0** — GTK theming (Noctalia)
- **qt5ct / qt6ct** — Qt theming (Noctalia)
- **nwg-look** — GTK appearance settings
- **mpv** — media player config
- **fixes** — post-install troubleshooting scripts (ignored by Stow via `.stow-local-ignore`)

## Install

Clone and symlink with GNU Stow:

```bash
git clone https://github.com/FassihFayyaz/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow -t ~ --ignore='(assets|gtk-dark\.css)' */
```

Each package directory mirrors the home directory layout and symlinks into `~` (Noctalia v5 writes GUI changes directly through the `settings.toml` symlink). The `--ignore` flag skips the two system theme symlinks inside `gtk-4.0` that GNU Stow will not stow as absolute symlinks.

## Post-Install Fixes

Scripts in `fixes/` are ignored by Stow and can be run directly on a fresh Arch install:

- `./fixes/audio-rear-automute-fix.sh` — installs `alsa-utils` + `pavucontrol`, disables ALSA `Auto-Mute Mode` so rear Line Out (IEMs/speakers) isn't muted by front-panel jack detection, persists via `alsactl store`, and switches the sink port to `analog-output-lineout`.
- `./fixes/mic-denoise-rnnoise.sh` — installs PipeWire + RNNoise (`noise-suppression-for-voice`), enables the Noctalia `goldesquemoon/mic-denoise` plugin, restarts PipeWire services, and verifies `rnnoise_source`.

## Related

- [ArchFassih](https://github.com/FassihFayyaz/ArchFassih) — install script for the full system
