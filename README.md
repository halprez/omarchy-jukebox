# Plexamp for Omarchy

A bar widget for [Omarchy](https://omarchy.org) that puts [Plexamp](https://www.plex.tv/plexamp/)
in your bar: a single Plexamp icon that opens a card with what is playing and the controls, while
Plexamp itself keeps running out of sight.

![Popup](assets/popup.png)

## Features

- **Just the Plexamp mark on the bar**: bright while playing, faded while paused or closed.
- **Now playing card**: cover art, title, artist and album.
- **Playback controls**: play/pause, previous, next, shuffle and repeat.
- **Seek bar** with elapsed and total time, and **Plexamp's volume**.
- **Plexamp keeps playing in the background**: it lives in a hidden Hyprland drawer, so it never
  quits because you closed its window. Bring the full app up from the card and hide it again.
- Talks to Plexamp over MPRIS, inside the shell: no polling scripts, no extra processes.
- Follows your Omarchy theme, English and Spanish.

![Bar](assets/bar.png)

## Install

You need the Plexamp desktop app for Linux (AppImage with a `plexamp.desktop` entry, or the
Flatpak).

```bash
omarchy plugin add https://github.com/halprez/omarchy-plexamp.git --enable
~/.config/omarchy/plugins/halprez.plexamp/bin/plexamp-window setup
```

`setup` hooks the drawer into Hyprland: it links `hypr/plexamp.lua` into `~/.config/hypr/`, adds
`require("hypr.plexamp")` to `~/.config/hypr/hyprland.lua` (after a backup), checks Hyprland
reports no config errors, and starts Plexamp hidden.

If the icon does not show up on the bar right away, run `omarchy restart shell`.

## Usage

| On the bar | |
|---|---|
| Click | Open the card |
| Middle click | Play / pause (starts Plexamp hidden if it is not running) |
| Scroll | Previous / next track |

| In the card | |
|---|---|
| Seek bar | Drag to jump within the track |
| Show Plexamp | Bring the full Plexamp window up (starts it if needed) |
| Hide | Put it back in the drawer; the music keeps playing |

### The drawer

Plexamp quits when its window is closed, so the plugin keeps it in a Hyprland special workspace,
`special:plexamp`:

- Plexamp windows open there, floating and centered, without stealing focus.
- Plexamp starts there when you log in, so the bar can control it right away.
- **Hide it instead of closing it.** Closing the window (`Super + W`) still quits Plexamp.
- Opening Plexamp from the app launcher also lands in the drawer: use the bar to show it.

```
plexamp-window show      Start Plexamp if needed and show the drawer
plexamp-window hide      Hide the drawer
plexamp-window toggle    Show or hide
plexamp-window start     Start Plexamp hidden, if it is not running
plexamp-window setup     Hook the drawer into Hyprland
plexamp-window unsetup   Undo setup
```

Set `PLEXAMP_CMD` to start Plexamp some other way.

### IPC

For keybindings or scripts:

```bash
omarchy-shell halprez.plexamp toggle      # open/close the card
omarchy-shell halprez.plexamp playPause
omarchy-shell halprez.plexamp next
omarchy-shell halprez.plexamp previous
omarchy-shell halprez.plexamp show        # full Plexamp window
omarchy-shell halprez.plexamp hide
omarchy-shell halprez.plexamp status      # JSON: running, playing, title, artist, album
```

For example, in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + SHIFT + P", "Plexamp", "omarchy-shell halprez.plexamp toggle")
```

## Privacy

The widget only reads what Plexamp publishes over MPRIS on your session bus. It makes no network
requests of its own; cover art is whatever URL Plexamp provides.

## Notes

- Not affiliated with Plex. The Plexamp mark in `assets/plexamp-mark.svg` is taken from the icon
  Plexamp ships and belongs to Plex.
- Tested with Plexamp 4.13 on Omarchy with Hyprland 0.57 (Lua config).

## Uninstall

```bash
~/.config/omarchy/plugins/halprez.plexamp/bin/plexamp-window unsetup
omarchy plugin remove halprez.plexamp
```

## License

MIT
