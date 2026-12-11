-- Each music app lives in its own hidden drawer (special:plexamp,
-- special:spotify) so closing its window never stops the music. The
-- halprez.musicbox bar widget shows and hides them.
-- Installed by `bin/musicbox setup`, which links this file into
-- ~/.config/hypr/ and adds require("hypr.musicbox") to hyprland.lua.

o.window("(?i)^plexamp$", {
  workspace = "special:plexamp silent",
  float = true,
  center = true,
  size = { 1100, 760 },
})

o.window("(?i)^spotify$", {
  workspace = "special:spotify silent",
  float = true,
  center = true,
  size = { 1200, 800 },
})

-- Start Plexamp hidden at login, so the bar can control it right away.
-- `start` does nothing when Plexamp is not installed.
o.exec_on_start(os.getenv("HOME") .. "/.config/omarchy/plugins/halprez.musicbox/bin/musicbox plexamp start")
