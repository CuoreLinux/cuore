// Layout maths for the arrange panel. Screens are rectangles in
// layout pixels: resolution divided by scale, as cuore-hyprland-monitor-arrange
// lists them. Nothing here touches QML, so the shell tests run it in node.

var SAFE_NAME = /^[A-Za-z0-9._-]+$/

// The command's JSON, kept only where every field is what the map needs.
function parseScreens(raw) {
  var list
  try { list = JSON.parse(String(raw || "")) } catch (e) { return [] }
  if (!Array.isArray(list)) return []
  var screens = []
  for (var i = 0; i < list.length; i++) {
    var s = list[i] || {}
    var name = String(s.name || "")
    var width = Math.round(Number(s.width)), height = Math.round(Number(s.height))
    var x = Math.round(Number(s.x)), y = Math.round(Number(s.y))
    if (!SAFE_NAME.test(name) || !(width > 0) || !(height > 0) || !isFinite(x) || !isFinite(y)) continue
    screens.push({
      name: name,
      description: String(s.description || ""),
      x: x, y: y, width: width, height: height,
      focused: s.focused === true
    })
  }
  return screens
}

// What a tile is called: the monitor's own description without the serial
// number that Hyprland appends, or the connector when there is none.
function label(screen) {
  var text = String((screen && screen.description) || "").replace(/[\u0000-\u001f]/g, " ").trim()
  if (!text) return String((screen && screen.name) || "")
  var words = text.split(/\s+/)
  if (words.length > 2 && /^[A-Z0-9]{8,}$/.test(words[words.length - 1])) words.pop()
  text = words.join(" ")
  return text.length > 26 ? text.slice(0, 25) + "…" : text
}

function bounds(screens) {
  var left = Infinity, top = Infinity, right = -Infinity, bottom = -Infinity
  for (var i = 0; i < screens.length; i++) {
    var s = screens[i]
    left = Math.min(left, s.x); top = Math.min(top, s.y)
    right = Math.max(right, s.x + s.width); bottom = Math.max(bottom, s.y + s.height)
  }
  if (!screens.length) return { x: 0, y: 0, width: 0, height: 0 }
  return { x: left, y: top, width: right - left, height: bottom - top }
}

// How the layout is drawn in a map of the given size: map pixels per layout
// pixel, and where layout 0,0 lands. The layout fills `share` of the map so a
// tile has room to be dragged to any side.
function fit(screens, mapWidth, mapHeight, share) {
  var box = bounds(screens)
  if (!(box.width > 0) || !(box.height > 0)) return { scale: 1, offsetX: 0, offsetY: 0 }
  var part = share > 0 ? share : 0.6
  var scale = Math.min(mapWidth * part / box.width, mapHeight * part / box.height)
  return {
    scale: scale,
    offsetX: (mapWidth - box.width * scale) / 2 - box.x * scale,
    offsetY: (mapHeight - box.height * scale) / 2 - box.y * scale
  }
}

function overlap(a, b) {
  return a.x < b.x + b.width && b.x < a.x + a.width && a.y < b.y + b.height && b.y < a.y + a.height
}

// Slide along another screen's edge: stay in contact with it for at least a
// tenth of the shorter side, and catch on its ends and its middle.
function alongEdge(position, size, otherPosition, otherSize, catchWithin) {
  var contact = Math.min(size, otherSize) * 0.1
  var p = Math.max(otherPosition - size + contact, Math.min(otherPosition + otherSize - contact, position))
  var marks = [otherPosition, otherPosition + otherSize - size, otherPosition + (otherSize - size) / 2]
  var best = p, nearest = catchWithin
  for (var i = 0; i < marks.length; i++) {
    var distance = Math.abs(p - marks[i])
    if (distance <= nearest) { nearest = distance; best = marks[i] }
  }
  return Math.round(best)
}

// Where a screen dropped at x,y comes to rest: against the nearest edge of
// another screen, never on top of one. Screens always touch, as the pointer
// cannot cross a gap between them.
function snap(screens, index, x, y) {
  var moved = screens[index]
  if (!moved) return { x: 0, y: 0 }
  var others = []
  for (var i = 0; i < screens.length; i++) if (i !== index) others.push(screens[i])
  if (!others.length) return { x: 0, y: 0 }

  var w = moved.width, h = moved.height
  var catchWithin = Math.max(w, h) * 0.06
  var best = null, bestDistance = Infinity
  for (var o = 0; o < others.length; o++) {
    var other = others[o]
    var candidates = [
      { x: other.x + other.width, y: alongEdge(y, h, other.y, other.height, catchWithin) },
      { x: other.x - w, y: alongEdge(y, h, other.y, other.height, catchWithin) },
      { x: alongEdge(x, w, other.x, other.width, catchWithin), y: other.y + other.height },
      { x: alongEdge(x, w, other.x, other.width, catchWithin), y: other.y - h }
    ]
    for (var c = 0; c < candidates.length; c++) {
      var spot = { x: candidates[c].x, y: candidates[c].y, width: w, height: h }
      var free = true
      for (var k = 0; k < others.length && free; k++) if (overlap(spot, others[k])) free = false
      if (!free) continue
      var distance = (spot.x - x) * (spot.x - x) + (spot.y - y) * (spot.y - y)
      if (distance < bestDistance) { bestDistance = distance; best = spot }
    }
  }
  return best ? { x: best.x, y: best.y } : { x: moved.x, y: moved.y }
}

// A copy of the layout with one screen moved and the whole shifted to 0,0.
function place(screens, index, x, y) {
  var next = []
  for (var i = 0; i < screens.length; i++) {
    var s = screens[i], copy = {}
    for (var key in s) copy[key] = s[key]
    if (i === index) { copy.x = x; copy.y = y }
    next.push(copy)
  }
  var box = bounds(next)
  for (var j = 0; j < next.length; j++) { next[j].x -= box.x; next[j].y -= box.y }
  return next
}

function changed(before, after) {
  if (before.length !== after.length) return true
  var a = bounds(before), b = bounds(after)
  for (var i = 0; i < before.length; i++) {
    if (before[i].x - a.x !== after[i].x - b.x || before[i].y - a.y !== after[i].y - b.y) return true
  }
  return false
}

// The arguments for cuore-hyprland-monitor-arrange.
function commandArguments(screens) {
  var out = []
  for (var i = 0; i < screens.length; i++) {
    if (!SAFE_NAME.test(screens[i].name)) continue
    out.push(screens[i].name + "=" + Math.round(screens[i].x) + "x" + Math.round(screens[i].y))
  }
  return out
}

if (typeof module !== "undefined") {
  module.exports = {
    parseScreens: parseScreens,
    label: label,
    bounds: bounds,
    fit: fit,
    overlap: overlap,
    snap: snap,
    place: place,
    changed: changed,
    commandArguments: commandArguments
  }
}
