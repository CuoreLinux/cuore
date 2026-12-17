-- Ordinary scrolling on the touchpad: content moves against the fingers, as a
-- scroll wheel does. Natural scrolling is the default; switching off
-- Trigger > Toggle > Natural Scrolling puts this file in place (D185).
hl.config({
  input = {
    touchpad = {
      natural_scroll = false,
    },
  },
})
