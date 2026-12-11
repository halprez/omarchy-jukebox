# Jukebox for Omarchy

A bar widget for [Omarchy](https://omarchy.org) that puts your music in the bar:
[Plexamp](https://www.plex.tv/plexamp/), [Spotify](https://www.spotify.com/download/linux/) or
live radio from the [Radio Atlas](https://github.com/AksharP5/omarchy-radio-atlas) plugin.
A lightning bolt in the bar, after the classic Winamp mark, opens a card with what is playing and the controls, and lets you pick the source,
while the app itself keeps running out of sight.

The plugin installs as `halprez.musicbox`, so that is the name its folder, commands and IPC use.

![Popup](assets/popup.png)

## Features

- **Pick the source**: Plexamp, Spotify, Radio Atlas, or **Auto**, which follows whichever is playing.
  The choice is remembered.
- **One source at a time**: start one (from the card, the bar or the app itself) and whatever else
  was playing pauses.
- **A Winamp-style lightning bolt on the bar**: bright while playing, softer while paused, faded when
  the source is closed. The card shows the source's own logo.
- **Now playing card**: cover art, title, artist and album.
- **Playback controls**: play/pause, previous, next, shuffle and repeat (where the app supports them).
- **Seek bar** with elapsed and total time, and the app's **volume**.
- **The apps keep playing in the background**: each one lives in its own hidden Hyprland drawer, so
  it never quits because you closed its window. Bring the full app up from the card and hide it again.
- Talks to the apps over MPRIS, inside the shell: no polling scripts, no extra processes.
- Follows your Omarchy theme, English and Spanish.

![Bar](assets/bar.png)

## Icons

![Icons](assets/icons.png)

- **Bar**: a lightning bolt in yellow and orange, a nod to the classic Winamp logo. It is drawn
  natively at the bar's size, so it stays sharp. Bright while playing, softer while paused, faded
  when the source is closed.
- **In the card**: the logo of the source you are listening to, Plexamp, Spotify or Radio Atlas, as
  the cover placeholder when a track has no art.

## Install

You need at least one of the desktop apps for Linux:

- Plexamp: the AppImage with a `plexamp.desktop` entry, or the Flatpak.
- Spotify: the `spotify` package (`omarchy pkg aur add spotify`) or the Flatpak.
- Radio Atlas: the `akshar.radio-atlas` plugin
  (`omarchy plugin add https://github.com/AksharP5/omarchy-radio-atlas.git --enable`). The Radio
  button shows up only when it is installed.

```bash
omarchy plugin add https://github.com/halprez/omarchy-jukebox.git --enable
~/.config/omarchy/plugins/halprez.musicbox/bin/musicbox setup
```

`setup` hooks the drawers into Hyprland: it links `hypr/musicbox.lua` into `~/.config/hypr/`, adds
`require("hypr.musicbox")` to `~/.config/hypr/hyprland.lua` (after a backup), checks Hyprland
reports no config errors, and starts Plexamp hidden if it is installed.

If the bolt does not show up on the bar right away, run `omarchy restart shell`. To move it, use
`omarchy bar put halprez.musicbox --section right` (or `left`, `center`).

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
| Auto · Plexamp · Spotify · Radio | Choose what the widget controls |
| Seek bar | Drag to jump within the track |
| Show *app* | Bring the full app window up (starts it if needed); for Radio Atlas, open its globe |
| Hide | Put it back in its drawer; the music keeps playing |

### Radio Atlas

Radio Atlas plays stations through its own player and publishes them over MPRIS, so the card shows
the station, its logo, previous / next station, play / pause and volume. Middle click on the bar
resumes the last station when the radio is stopped, and **Show Radio Atlas** opens its globe to
pick a station. There is no window to hide, so the card has no Hide button for it.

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
omarchy-shell halprez.musicbox toggle             # open/close the card on the focused monitor
omarchy-shell halprez.musicbox setSource spotify  # auto, plexamp, spotify or radio
omarchy-shell halprez.musicbox playPause
omarchy-shell halprez.musicbox next
omarchy-shell halprez.musicbox previous
omarchy-shell halprez.musicbox show               # full app window
omarchy-shell halprez.musicbox hide
omarchy-shell halprez.musicbox status             # JSON: choice, source, running, playing, title, artist, album
```

For example, in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + SHIFT + P", "Jukebox", "omarchy-shell halprez.musicbox toggle")
```

## Privacy and security

- The widget only reads what the apps publish over MPRIS on your session bus, and makes no network
  requests of its own. Cover art is whatever URL the app provides (Spotify's comes from its
  image CDN over HTTPS; Radio Atlas's are station logos it has already cached on disk) and is
  loaded only while the card is open.
- It stores one thing: the source you picked, in `~/.local/state/halprez.musicbox-source`.
- Track metadata is shown as plain text and clipped. The only commands it runs are its own
  `bin/musicbox` with a fixed source name, and for Radio Atlas its `radio-player resume` and
  `omarchy-shell shell summon akshar.radio-atlas`.

## Troubleshooting

- **Spotify closes a few seconds after starting**, with `GPU process isn't usable. Goodbye.` when
  run from a terminal: that is Spotify's GPU process failing, not the plugin. Add
  `--in-process-gpu` to `~/.config/spotify-flags.conf` (one flag per line).

## Notes

- Not affiliated with Plex, Spotify, Radio Atlas or Winamp. The Plexamp mark comes from the icon Plexamp
  ships and belongs to Plex; the Spotify icon is a trademark of Spotify AB. The lightning bolt (a
  nod to the classic Winamp logo, not a copy of it) and the globe were drawn for this plugin.
- Tested with Plexamp 4.13, Spotify 1.3.12 and Radio Atlas 0.2.0 on Omarchy with Hyprland 0.57
  (Lua config).

## Uninstall

```bash
~/.config/omarchy/plugins/halprez.musicbox/bin/musicbox unsetup
omarchy plugin remove halprez.musicbox
rm -f ~/.local/state/halprez.musicbox-source
```

## License

MIT
