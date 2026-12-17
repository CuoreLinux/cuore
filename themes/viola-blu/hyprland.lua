-- Viola Blu: white active border, royal-blue inactive, square corners; gaps halved from the original.
local active_border_color = "rgb(fdfdfc)"
local inactive_border_color = "rgb(3434e0)"

hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 10,
    border_size = 2,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  decoration = {
    rounding = 0,
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },
})
