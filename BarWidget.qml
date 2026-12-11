import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.Ui
import qs.Commons
import qs.Commons as Commons

// Plexamp, Spotify and Radio Atlas in the bar. All of them publish themselves
// over MPRIS, so this widget picks the chosen source's player out of
// Mpris.players and drives it directly.
//
//   left/right click  popup: source picker (Auto, Plexamp, Spotify, Radio),
//                     cover art, track, progress, controls, volume, show or
//                     hide the full app
//   middle click      play / pause (launches the app when it is not running)
//   scroll            previous / next track
BarWidget {
  id: root
  moduleName: "halprez.musicbox"

  // ----------------------------------------------------------------- sources

  // kind "drawer": a desktop app kept in a hidden Hyprland drawer by bin/musicbox.
  // kind "radio":  the Radio Atlas plugin (akshar.radio-atlas), whose own
  //                player and globe panel the widget calls into.
  readonly property var allSources: [
    { id: "plexamp", name: "Plexamp", label: "Plexamp", kind: "drawer", match: /plexamp/,
      logo: Qt.resolvedUrl("assets/plexamp-mark.svg"), logoSize: Qt.size(96, 75) },
    { id: "spotify", name: "Spotify", label: "Spotify", kind: "drawer", match: /spotify/,
      logo: Qt.resolvedUrl("assets/spotify-mark.svg"), logoSize: Qt.size(96, 96) },
    { id: "radio", name: "Radio Atlas", label: "Radio", kind: "radio", match: /radio[ _.-]?atlas/,
      logo: Qt.resolvedUrl("assets/radio-atlas-mark.svg"), logoSize: Qt.size(96, 96) }
  ]
  // Radio Atlas is offered only when its plugin is installed.
  property bool radioInstalled: false
  readonly property var sources: allSources.filter(function(s) { return s.kind !== "radio" || radioInstalled })

  readonly property string radioDir: Quickshell.env("HOME") + "/.config/omarchy/plugins/akshar.radio-atlas"
  FileView {
    path: root.radioDir + "/manifest.json"
    printErrors: false
    onLoaded: root.radioInstalled = true
    onLoadFailed: root.radioInstalled = false
  }

  // "auto" follows whichever app is playing; otherwise one app is pinned.
  property string choice: "auto"
  // The app that played most recently, so Auto keeps it when both pause.
  property string lastActive: "plexamp"

  readonly property var players: Mpris.players ? Mpris.players.values : []
  readonly property string playingSource: firstSource(function(id) { var p = findPlayer(players, id); return p && p.isPlaying })

  // Only one source plays at a time: when one starts (from the card, the bar
  // or the app itself), every other source that is playing gets paused.
  readonly property string playingKey: sources.filter(function(s) {
    var p = findPlayer(players, s.id); return p && p.isPlaying
  }).map(function(s) { return s.id }).join(",")
  property var wasPlaying: []
  onPlayingKeyChanged: {
    var now = playingKey ? playingKey.split(",") : []
    var started = now.filter(function(id) { return wasPlaying.indexOf(id) === -1 })
    wasPlaying = now
    if (started.length === 0) return
    var keep = started[0]
    lastActive = keep
    for (var i = 0; i < now.length; i++) if (now[i] !== keep) pauseSource(now[i])
  }

  function pauseSource(id) {
    var p = findPlayer(players, id)
    if (!p || !p.isPlaying) return
    if (p.canPause) p.pause()
    else if (p.canTogglePlaying) p.togglePlaying()
  }

  readonly property string activeSource: {
    if (choice !== "auto") return choice
    var last = findPlayer(players, lastActive)
    if (last && last.isPlaying) return lastActive
    if (playingSource) return playingSource
    if (last) return lastActive
    return firstSource(function(id) { return findPlayer(players, id) !== null }) || lastActive
  }
  readonly property var source: sourceById(activeSource)
  readonly property string appName: source.name
  readonly property url logoUrl: source.logo

  readonly property var player: findPlayer(players, activeSource)
  readonly property bool running: player !== null
  readonly property bool isPlaying: running && !!player.isPlaying
  readonly property bool hasTrack: running && !!(player.trackTitle || player.trackArtist)

  readonly property string title: running ? clip(player.trackTitle) : ""
  readonly property string artist: running ? clip(player.trackArtist) : ""
  readonly property string album: running ? clip(player.trackAlbum) : ""
  readonly property string artUrl: running && player.trackArtUrl ? String(player.trackArtUrl) : ""

  readonly property string glyphPlay: "\u{F040A}"
  readonly property string glyphPause: "\u{F03E4}"
  readonly property string glyphPrev: "\u{F04AE}"
  readonly property string glyphNext: "\u{F04AD}"
  readonly property string glyphShuffle: "\u{F049D}"
  readonly property string glyphShuffleOff: "\u{F049E}"
  readonly property string glyphRepeat: "\u{F0456}"
  readonly property string glyphRepeatOff: "\u{F0457}"
  readonly property string glyphRepeatOnce: "\u{F0458}"
  readonly property string glyphVolume: "\u{F057E}"
  readonly property string glyphOpen: "\u{F03CB}"
  readonly property string glyphHide: "\u{F0209}"

  // The bar arrives after the first bindings run.
  readonly property color fg: bar ? bar.foreground : Commons.Color.foreground
  readonly property color barFg: bar ? bar.barForeground : Commons.Color.foreground
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family
  readonly property bool vertical: !!bar && bar.vertical

  property bool popupOpen: false
  readonly property bool acceptsUnderFullscreen: true

  // open/close/opened let `omarchy-shell shell toggle halprez.musicbox` pick
  // the copy on the focused monitor (there is one per bar).
  readonly property bool opened: popupOpen
  function open() { popupOpen = true }
  function close() { popupOpen = false }

  // The IPC target reaches only one of the copies, so route card opening
  // through the bar, which knows which monitor has focus.
  function routePopup(how) {
    if (root.bar) root.bar.run("omarchy-shell shell " + how + " halprez.musicbox '{}'")
  }

  function sourceById(id) {
    for (var i = 0; i < allSources.length; i++) if (allSources[i].id === id) return allSources[i]
    return allSources[0]
  }

  function isKnown(id) {
    return allSources.some(function(s) { return s.id === id })
  }

  function firstSource(test) {
    for (var i = 0; i < sources.length; i++) if (test(sources[i].id)) return sources[i].id
    return ""
  }

  function isSource(p, id) {
    if (!p) return false
    var haystack = [p.identity, p.desktopEntry, p.dbusName].join(" ").toLowerCase()
    return sourceById(id).match.test(haystack)
  }

  // The playing instance wins if an app somehow shows up twice.
  function findPlayer(list, id) {
    var found = null
    for (var i = 0; i < list.length; i++) {
      var p = list[i]
      if (!isSource(p, id)) continue
      if (p.isPlaying) return p
      if (!found) found = p
    }
    return found
  }

  function setChoice(id) {
    if (id !== "auto" && !isKnown(id)) return
    choice = id
    if (id !== "auto") lastActive = id
    choiceFile.setText(id + "\n")
  }

  // The picked source survives shell restarts, and every bar (one per
  // monitor) follows the file, so they all switch together.
  FileView {
    id: choiceFile
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/halprez.musicbox-source"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      var id = text().trim()
      if (id === "auto" || root.isKnown(id)) {
        root.choice = id
        if (id !== "auto") root.lastActive = id
      }
    }
  }

  // Track metadata comes from outside the shell: keep it a bounded plain string.
  function clip(value) {
    var s = String(value || "")
    return s.length > 300 ? s.substring(0, 300) : s
  }

  function formatTime(seconds) {
    var s = Math.max(0, Math.floor(seconds || 0))
    var h = Math.floor(s / 3600)
    var m = Math.floor((s % 3600) / 60)
    var sec = s % 60
    var pad = function(n) { return n < 10 ? "0" + n : String(n) }
    return h > 0 ? h + ":" + pad(m) + ":" + pad(sec) : m + ":" + pad(sec)
  }

  // ----------------------------------------------------------------- actions

  // A music app can quit when its window closes, so each one lives in a
  // hidden Hyprland drawer (special:<source>) that bin/musicbox shows and hides.
  readonly property string windowScript: String(Qt.resolvedUrl("bin/musicbox")).replace(/^file:\/\//, "")

  function drawer(action) {
    if (!root.bar) return
    if (source.kind === "radio") {
      // Radio Atlas: start resumes the last station, show opens its globe.
      if (action === "start") root.bar.run("'" + radioDir + "/radio-player' resume")
      else if (action === "show") root.bar.run("omarchy-shell shell summon akshar.radio-atlas '{}'")
      return
    }
    root.bar.run("'" + windowScript + "' " + activeSource + " " + action)
  }

  function showApp() {
    drawer("show")
    close()
  }

  function hideApp() {
    drawer("hide")
    close()
  }

  function playPause() {
    if (!running) { drawer("start"); return }
    if (player.canTogglePlaying) player.togglePlaying()
    else if (player.isPlaying && player.canPause) player.pause()
    else if (!player.isPlaying && player.canPlay) player.play()
  }

  function next() { if (running && player.canGoNext) player.next() }
  function previous() { if (running && player.canGoPrevious) player.previous() }

  function toggleShuffle() {
    if (running && player.shuffleSupported) player.shuffle = !player.shuffle
  }

  function cycleLoop() {
    if (!running || !player.loopSupported) return
    if (player.loopState === MprisLoopState.None) player.loopState = MprisLoopState.Playlist
    else if (player.loopState === MprisLoopState.Playlist) player.loopState = MprisLoopState.Track
    else player.loopState = MprisLoopState.None
  }

  function tooltip() {
    if (!running) return strings.t("tooltip.notRunning").arg(appName)
    if (!hasTrack) return appName
    return title + (artist ? " — " + artist : "")
  }

  // MPRIS does not push position updates, so ask for them only while the
  // popup is showing a playing track.
  Timer {
    interval: 1000
    repeat: true
    running: root.popupOpen && root.isPlaying && root.player && root.player.positionSupported
    onTriggered: root.player.positionChanged()
  }


  // For keybindings and scripts: omarchy-shell halprez.musicbox <method>
  ShellIpc {
    target: "halprez.musicbox"
    function toggle(): void { root.routePopup("toggle") }
    function open(): void { root.routePopup("summon") }
    function close(): void { root.broadcast("close") }
    function playPause(): void { root.playPause() }
    function next(): void { root.next() }
    function previous(): void { root.previous() }
    function show(): void { root.showApp() }
    function hide(): void { root.hideApp() }
    function setSource(id: string): void { root.setChoice(id) }
    function status(): string {
      return JSON.stringify({
        choice: root.choice,
        source: root.activeSource,
        running: root.running,
        playing: root.isPlaying,
        title: root.title,
        artist: root.artist,
        album: root.album
      })
    }
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // ----------------------------------------------------------------- bar icon

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    tooltipText: root.popupOpen ? "" : root.tooltip()
    // A Winamp-style lightning bolt, whatever the source; the source's own
    // logo is in the card.
    iconComponent: Component {
      Item {
        width: button.iconSize
        height: button.iconSize
        BoltIcon {
          anchors.centerIn: parent
          iconSize: button.iconSize
          // Full strength while playing, a little softer while paused, faded
          // when the source is not running.
          opacity: root.isPlaying ? 1 : (root.running ? 0.8 : 0.45)
        }
      }
    }
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.MiddleButton) root.playPause()
      else root.popupOpen = !root.popupOpen
    }
    onWheelMoved: function(delta) {
      if (delta > 0) root.previous()
      else if (delta < 0) root.next()
    }
  }

  // ------------------------------------------------------------------- popup

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(320))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(10)

      // Source picker: Auto, then one button per app
      Row {
        id: picker
        width: parent.width
        spacing: Style.space(4)
        readonly property var choices: ["auto"].concat(root.sources.map(function(s) { return s.id }))
        readonly property real buttonWidth: (width - spacing * (choices.length - 1)) / choices.length

        Repeater {
          model: picker.choices
          Button {
            required property string modelData
            width: picker.buttonWidth
            text: modelData === "auto" ? strings.t("popup.auto") : root.sourceById(modelData).label
            tooltipText: modelData === "auto" ? strings.t("popup.autoHint") : ""
            foreground: root.fg
            selected: root.choice === modelData
            onClicked: root.setChoice(modelData)
          }
        }
      }

      // Cover art and track info
      Row {
        spacing: Style.space(10)
        width: parent.width

        BorderSurface {
          width: Style.space(72)
          height: Style.space(72)
          radius: Style.spacing.labelGap
          color: Style.normalFillFor(root.fg, Commons.Color.accent)
          borderSpec: Border.controlSpec("normal", root.fg, Commons.Color.accent)

          // Decoded at drawn size, and only while the popup is visible.
          SizedImage {
            id: albumArt
            anchors.fill: parent
            anchors.margins: Style.space(2)
            crop: true
            cache: false
            url: popup.visible ? root.artUrl : ""
            visible: String(url) !== ""
          }

          Image {
            anchors.centerIn: parent
            width: parent.width * 0.6
            height: width
            source: root.logoUrl
            sourceSize: root.source.logoSize
            fillMode: Image.PreserveAspectFit
            smooth: true
            visible: albumArt.status !== Image.Ready
          }
        }

        Column {
          spacing: Style.space(4)
          width: parent.width - Style.space(82)
          anchors.verticalCenter: parent.verticalCenter

          Text {
            textFormat: Text.PlainText
            text: root.title || (root.running ? strings.t("popup.nothingPlaying") : strings.t("popup.notRunning").arg(root.appName))
            color: root.fg
            font.family: root.fontFamily
            font.pixelSize: Style.font.subtitle
            font.bold: true
            elide: Text.ElideRight
            width: parent.width
          }
          Text {
            textFormat: Text.PlainText
            text: root.artist
            color: Qt.darker(root.fg, 1.3)
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            elide: Text.ElideRight
            width: parent.width
            visible: text !== ""
          }
          Text {
            textFormat: Text.PlainText
            text: root.album
            color: Qt.darker(root.fg, 1.6)
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
            width: parent.width
            visible: text !== ""
          }
        }
      }

      // Progress
      Column {
        width: parent.width
        spacing: Style.space(2)
        visible: root.hasTrack && root.player.lengthSupported && root.player.length > 0

        PanelSlider {
          id: progress
          width: parent.width
          bar: root.bar
          minimum: 0
          maximum: root.running ? Math.max(1, root.player.length) : 1
          value: root.running && root.player.positionSupported ? root.player.position : 0
          enabled: root.running && root.player.canSeek
          onReleased: function(v) { if (root.running && root.player.canSeek) root.player.position = v }
        }

        Item {
          width: parent.width
          height: elapsed.implicitHeight

          Text {
            id: elapsed
            textFormat: Text.PlainText
            anchors.left: parent.left
            text: root.formatTime(progress.liveValue)
            color: Qt.darker(root.fg, 1.5)
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
          }
          Text {
            textFormat: Text.PlainText
            anchors.right: parent.right
            text: root.formatTime(root.running ? root.player.length : 0)
            color: Qt.darker(root.fg, 1.5)
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
          }
        }
      }

      // Transport: shuffle, previous, play/pause, next, repeat
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.space(6)
        visible: root.running
        // Media controls keep their order in every language.
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true

        Button {
          iconText: root.running && root.player.shuffle ? root.glyphShuffle : root.glyphShuffleOff
          tooltipText: strings.t("popup.shuffle")
          foreground: root.fg
          selected: root.running && !!root.player.shuffle
          visible: root.running && root.player.shuffleSupported
          onClicked: root.toggleShuffle()
        }
        Button {
          iconText: root.glyphPrev
          foreground: root.fg
          enabled: root.running && root.player.canGoPrevious
          opacity: enabled ? 1.0 : 0.4
          onClicked: root.previous()
        }
        Button {
          iconText: root.isPlaying ? root.glyphPause : root.glyphPlay
          foreground: root.fg
          horizontalPadding: Style.spacing.panelGap
          iconSize: Style.font.iconLarge
          enabled: root.running && (root.player.canTogglePlaying || root.player.canPlay || root.player.canPause)
          opacity: enabled ? 1.0 : 0.4
          onClicked: root.playPause()
        }
        Button {
          iconText: root.glyphNext
          foreground: root.fg
          enabled: root.running && root.player.canGoNext
          opacity: enabled ? 1.0 : 0.4
          onClicked: root.next()
        }
        Button {
          iconText: !root.running || root.player.loopState === MprisLoopState.None ? root.glyphRepeatOff
            : root.player.loopState === MprisLoopState.Track ? root.glyphRepeatOnce : root.glyphRepeat
          tooltipText: strings.t("popup.repeat")
          foreground: root.fg
          selected: root.running && root.player.loopState !== MprisLoopState.None
          visible: root.running && root.player.loopSupported
          onClicked: root.cycleLoop()
        }
      }

      // Volume
      Row {
        width: parent.width
        spacing: Style.space(8)
        visible: root.running && root.player.volumeSupported && root.player.canControl

        Text {
          textFormat: Text.PlainText
          anchors.verticalCenter: parent.verticalCenter
          text: root.glyphVolume
          color: root.fg
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
        }
        PanelSlider {
          width: parent.width - Style.space(26)
          anchors.verticalCenter: parent.verticalCenter
          bar: root.bar
          minimum: 0
          maximum: 1
          value: root.running ? root.player.volume : 0
          onMoved: function(v) { if (root.running) root.player.volume = v }
        }
      }

      PanelSeparator { foreground: root.fg }

      Row {
        width: parent.width
        spacing: Style.space(6)

        Button {
          width: root.running && root.source.kind === "drawer" ? (parent.width - parent.spacing) * 0.6 : parent.width
          iconText: root.glyphOpen
          text: (root.running ? strings.t("popup.open") : strings.t("popup.launch")).arg(root.appName)
          foreground: root.fg
          onClicked: root.showApp()
        }
        Button {
          visible: root.running && root.source.kind === "drawer"
          width: (parent.width - parent.spacing) * 0.4
          iconText: root.glyphHide
          text: strings.t("popup.hide")
          foreground: root.fg
          onClicked: root.hideApp()
        }
      }
    }
  }
}
