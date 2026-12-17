-- Apply what was picked in Setup > Mouse and Touchpad.
-- cuore-pointer-settings stores the picks as data, one setting=value per line,
-- never as Lua: the touchpad's name comes from a device descriptor and must
-- never be loaded as code. Every value is checked here before it is used.

local paths = require("default.hypr.paths")

return function()
  -- Hardcoded to ~/.local/state to match cuore-pointer-settings.
  local file = io.open(paths.home .. "/.local/state/cuore/toggles/hypr/pointer-settings", "r")
  if not file then
    return
  end

  local values = {}
  for line in file:lines() do
    local key, value = line:match("^([%w_.]+)=(.*)$")
    if key then
      values[key] = value
    end
  end
  file:close()

  local function number(key, low, high)
    local raw = values[key]
    if not raw or not raw:match("^%-?%d+%.?%d*$") then
      return nil
    end
    local n = tonumber(raw)
    if not n or n < low or n > high then
      return nil
    end
    return n
  end

  local function switch(key)
    if values[key] == "true" then
      return true
    elseif values[key] == "false" then
      return false
    end
    return nil
  end

  local acceleration = switch("mouse.acceleration")

  local input = {}
  input.sensitivity = number("mouse.speed", -1, 1)
  if acceleration ~= nil then
    input.accel_profile = acceleration and "adaptive" or "flat"
  end
  input.scroll_factor = number("mouse.scroll", 0.1, 5)
  input.natural_scroll = switch("mouse.natural")

  local touchpad = {}
  touchpad.scroll_factor = number("touchpad.scroll", 0.1, 5)
  touchpad.tap_to_click = switch("touchpad.tap")
  touchpad.disable_while_typing = switch("touchpad.typing")
  if next(touchpad) then
    input.touchpad = touchpad
  end

  if next(input) then
    hl.config({ input = input })
  end

  -- The touchpad's own speed, and its acceleration when the mouse has none:
  -- a touchpad without acceleration is close to unusable.
  local name = values["touchpad.device"]
  local speed = number("touchpad.speed", -1, 1)
  if name and name ~= "" and not name:find("%c") and (speed or acceleration == false) then
    local device = { name = name }
    device.sensitivity = speed
    if acceleration == false then
      device.accel_profile = "adaptive"
    end
    hl.device(device)
  end
end
