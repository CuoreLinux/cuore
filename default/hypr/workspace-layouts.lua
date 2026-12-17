-- Restore workspace layouts saved by cuore-hyprland-workspace-layout-toggle.

local paths = require("default.hypr.paths")
local require_all = require("default.hypr.require_all")

local layouts_dir = paths.state_home .. "/cuore/workspace-layouts"

require_all.files(layouts_dir, "cuore.workspace-layouts", { reload = true })
