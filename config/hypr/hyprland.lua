-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Cuore's bootstrap keeps path setup out of this user config.
dofile((os.getenv("CUORE_PATH") or "/usr/share/cuore") .. "/default/hypr/bootstrap.lua")

-- Disable all Cuore default bindings. Add your own in hypr/bindings.lua.
-- cuore_default_bindings = false
--
-- Or disable only bindings for Cuore's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- cuore_preinstalled_bindings = false

-- Load Cuore defaults.
require("default.hypr.cuore")

-- Put your personal overrides in these files. They're loaded after Cuore's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })
