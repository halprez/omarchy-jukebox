-- Plexamp lives in a hidden drawer (special:plexamp) so closing its window
-- never stops the music. The halprez.plexamp bar widget shows and hides it.
-- Installed by `bin/plexamp-window setup`, which links this file into
-- ~/.config/hypr/ and adds require("hypr.plexamp") to hyprland.lua.

o.window("(?i)^plexamp$", {
  workspace = "special:plexamp silent",
  float = true,
  center = true,
  size = { 1100, 760 },
})

-- Start Plexamp hidden at login, so the bar can control it right away.
o.exec_on_start(os.getenv("HOME") .. "/.config/omarchy/plugins/halprez.plexamp/bin/plexamp-window start")
