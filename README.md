# Musicbox for Omarchy

A bar widget for [Omarchy](https://omarchy.org) that puts your music app in the bar:
[Plexamp](https://www.plex.tv/plexamp/) or [Spotify](https://www.spotify.com/download/linux/).
A single icon opens a card with what is playing and the controls, and lets you pick the source,
while the app itself keeps running out of sight.

![Popup](assets/popup.png)

## Features

- **Pick the source**: Plexamp, Spotify, or **Auto**, which follows whichever app is playing.
  The choice is remembered.
- **Just the app's mark on the bar**: bright while playing, faded while paused or closed.
- **Now playing card**: cover art, title, artist and album.
- **Playback controls**: play/pause, previous, next, shuffle and repeat (where the app supports them).
- **Seek bar** with elapsed and total time, and the app's **volume**.
- **The apps keep playing in the background**: each one lives in its own hidden Hyprland drawer, so
  it never quits because you closed its window. Bring the full app up from the card and hide it again.
- Talks to the apps over MPRIS, inside the shell: no polling scripts, no extra processes.
- Follows your Omarchy theme, English and Spanish.

![Bar](assets/bar.png)

## Install

You need at least one of the desktop apps for Linux:

- Plexamp: the AppImage with a `plexamp.desktop` entry, or the Flatpak.
- Spotify: the `spotify` package (`omarchy pkg aur add spotify`) or the Flatpak.

```bash
omarchy plugin add https://github.com/halprez/omarchy-musicbox.git --enable
~/.config/omarchy/plugins/halprez.musicbox/bin/musicbox setup
```

`setup` hooks the drawers into Hyprland: it links `hypr/musicbox.lua` into `~/.config/hypr/`, adds
`require("hypr.musicbox")` to `~/.config/hypr/hyprland.lua` (after a backup), checks Hyprland
reports no config errors, and starts Plexamp hidden if it is installed.

If the icon does not show up on the bar right away, run `omarchy restart shell`.

### Your Spotify account

The plugin never sees your Spotify account. It does not use the Spotify Web API, so there is no
client ID, no secret and no token anywhere in it or on your disk because of it. You sign in once
in the Spotify app itself (**Show Spotify** in the card opens it), and the plugin only talks to the
running app over MPRIS. Free and Premium accounts both work.

## Usage

| On the bar | |
|---|---|
| Click | Open the card |
| Middle click | Play / pause (starts the app hidden if it is not running) |
| Scroll | Previous / next track |

| In the card | |
|---|---|
| Auto · Plexamp · Spotify | Choose which app the widget controls |
| Seek bar | Drag to jump within the track |
| Show *app* | Bring the full app window up (starts it if needed) |
| Hide | Put it back in its drawer; the music keeps playing |

### The drawers

Music apps can quit when their window is closed, so the plugin keeps each one in a Hyprland special
workspace, `special:plexamp` and `special:spotify`:

- Their windows open there, floating and centered, without stealing focus.
- Plexamp starts there when you log in, so the bar can control it right away. Spotify starts
  when you first use it from the bar.
- **Hide them instead of closing them.** Closing the window (`Super + W`) may quit the app.
- Opening the app from the launcher also lands in the drawer: use the bar to show it.

```
musicbox <plexamp|spotify> show     Start the app if needed and show its drawer
musicbox <plexamp|spotify> hide     Hide its drawer
musicbox <plexamp|spotify> toggle   Show or hide
musicbox <plexamp|spotify> start    Start the app hidden, if it is not running
musicbox setup                      Hook the drawers into Hyprland
musicbox unsetup                    Undo setup
```

Set `PLEXAMP_CMD` or `SPOTIFY_CMD` to start an app some other way.

### IPC

For keybindings or scripts:

```bash
omarchy-shell halprez.musicbox toggle             # open/close the card
omarchy-shell halprez.musicbox setSource spotify  # auto, plexamp or spotify
omarchy-shell halprez.musicbox playPause
omarchy-shell halprez.musicbox next
omarchy-shell halprez.musicbox previous
omarchy-shell halprez.musicbox show               # full app window
omarchy-shell halprez.musicbox hide
omarchy-shell halprez.musicbox status             # JSON: choice, source, running, playing, title, artist, album
```

For example, in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + SHIFT + P", "Musicbox", "omarchy-shell halprez.musicbox toggle")
```

## Privacy and security

- The widget only reads what the apps publish over MPRIS on your session bus, and makes no network
  requests of its own. Cover art is whatever URL the app provides (Spotify's comes from its
  image CDN over HTTPS) and is loaded only while the card is open.
- It stores one thing: the source you picked, in `~/.local/state/halprez.musicbox-source`.
- Track metadata is shown as plain text and clipped, and the only commands it runs are its own
  `bin/musicbox` with a fixed source name.

## Troubleshooting

- **Spotify closes a few seconds after starting**, with `GPU process isn't usable. Goodbye.` when
  run from a terminal: that is Spotify's GPU process failing, not the plugin. Add
  `--in-process-gpu` to `~/.config/spotify-flags.conf` (one flag per line).

## Notes

- Not affiliated with Plex or Spotify. The Plexamp mark comes from the icon Plexamp ships and belongs
  to Plex; the Spotify icon is a trademark of Spotify AB.
- Tested with Plexamp 4.13 and Spotify 1.3.12 on Omarchy with Hyprland 0.57 (Lua config).

## Uninstall

```bash
~/.config/omarchy/plugins/halprez.musicbox/bin/musicbox unsetup
omarchy plugin remove halprez.musicbox
rm -f ~/.local/state/halprez.musicbox-source
```

## License

MIT
