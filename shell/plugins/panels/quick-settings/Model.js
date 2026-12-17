// The switches Quick Settings shows, in order. `service` switches are held by
// a shell service and read live; the others are files and devices the shell
// cannot see, so `cuore-quick-settings-status` reports them and `command`
// flips them. A switch whose status is "absent" (no touchpad, no battery) or
// not yet known is left out.
var SWITCHES = [
  { id: "night-light", label: "Night Light", service: true },
  { id: "do-not-disturb", label: "Do Not Disturb", service: true },
  { id: "stay-awake", label: "Stay Awake", service: true },
  { id: "touchpad", label: "Touchpad", command: ["cuore-toggle-touchpad"] },
  { id: "natural-scroll", label: "Natural Scrolling", command: ["cuore-hyprland-toggle", "ordinary-scroll"] },
  { id: "workspace-swipe", label: "Workspace Swipe", command: ["cuore-hyprland-toggle", "workspace-swipe"] },
  { id: "window-gaps", label: "Window Gaps", command: ["cuore-hyprland-window-gaps-toggle"] },
  { id: "battery-percentage", label: "Battery Percentage", command: ["cuore-shell", "cuore.power", "togglePercentage"] }
]

function parseStatus(raw) {
  var next = {}
  var lines = String(raw || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var idx = lines[i].indexOf("\t")
    if (idx <= 0) continue
    var value = lines[i].substring(idx + 1).trim()
    if (value === "on" || value === "off" || value === "absent") next[lines[i].substring(0, idx)] = value
  }
  return next
}

// `services` maps a service switch id to true or false. `pending` maps a
// switch id to the value just asked for, shown until the next status arrives.
function rows(status, services, pending) {
  var known = status || {}
  var live = services || {}
  var asked = pending || {}
  var result = []
  for (var i = 0; i < SWITCHES.length; i++) {
    var item = SWITCHES[i]
    var checked
    if (item.service) {
      checked = live[item.id] === true
    } else {
      if (known[item.id] !== "on" && known[item.id] !== "off") continue
      checked = known[item.id] === "on"
      if (asked[item.id] === true || asked[item.id] === false) checked = asked[item.id]
    }
    result.push({ id: item.id, label: item.label, checked: checked, service: item.service === true, command: item.command || [] })
  }
  return result
}

function clampIndex(index, length) {
  if (length <= 0) return 0
  return Math.max(0, Math.min(length - 1, index))
}

if (typeof module !== "undefined") {
  module.exports = {
    SWITCHES: SWITCHES,
    parseStatus: parseStatus,
    rows: rows,
    clampIndex: clampIndex
  }
}
