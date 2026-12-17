-- Essential application bindings.
o.bind("SUPER + RETURN", "Terminal", { cuore = "terminal" })
o.bind("SUPER + SHIFT + RETURN", "Browser", { cuore = "browser" })
if o.app_installed("nautilus") then
  o.bind("SUPER + SHIFT + F", "File manager", { cuore = "nautilus" })
  o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { cuore = "nautilus-cwd" })
end
o.bind("SUPER + SHIFT + B", "Browser", { cuore = "browser" })
o.bind("SUPER + SHIFT + ALT + B", "Browser (private)", { cuore = "browser --private" })
o.bind("SUPER + SHIFT + N", "Editor", { cuore = "editor" })

-- Each app's shortcuts, only while it is installed (D93).
local apps = {
  { "tmux", "SUPER + ALT + RETURN", "Tmux", { cuore = "terminal-tmux" } },
  { "herdr", "SUPER + CTRL + RETURN", "Herdr", { cuore = "terminal-herdr" } },
  { "spotify", "SUPER + SHIFT + M", "Music", { cuore = "spotify" } },
  { "lazydocker", "SUPER + SHIFT + D", "Docker", { tui = "cuore-launch-docker-tui" } },
  { "signal-desktop", "SUPER + SHIFT + G", "Signal", { cuore = "signal" } },
  { "obsidian", "SUPER + SHIFT + O", "Obsidian", { launch = "obsidian", focus = "^obsidian$" } },
  { "1password", "SUPER + SHIFT + SLASH", "Passwords", { cuore = "1password" } },
}
for _, app in ipairs(apps) do
  if o.app_installed(app[1]) then
    o.bind(app[2], app[3], app[4])
  end
end

local webapps = {
  { "Claude", "SUPER + SHIFT + A", { webapp = "https://claude.ai/" } },
  { "YouTube", "SUPER + SHIFT + Y", { webapp = "https://youtube.com/" } },
  { "Google Messages", "SUPER + SHIFT + CTRL + G", { webapp = "https://messages.google.com/web/conversations", focus = true } },
  { "Google Photos", "SUPER + SHIFT + P", { webapp = "https://photos.google.com/", focus = true } },
  { "Google Maps", "SUPER + SHIFT + S", { webapp = "https://maps.google.com/", focus = true } },
}
for _, webapp in ipairs(webapps) do
  if o.webapp_installed(webapp[1]) then
    o.bind(webapp[2], webapp[1], webapp[3])
  end
end
