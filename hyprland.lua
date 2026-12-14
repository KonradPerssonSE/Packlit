-- Packlit: Hyprland look. A theme's hyprland.lua replaces the generated one,
-- so the borders are repeated here; keep them in step with colors.toml
-- (hyprland_active_border / hyprland_inactive_border).
-- Note: `omarchy theme install` drops *.lua from git-cloned themes; those users
-- get the borders from colors.toml but default corners and no glow.

local active_border_color = { colors = { "rgba(5fb1cdff)", "rgba(0b7c99ff)" }, angle = 56 }
local inactive_border_color = "rgba(2e261b4f)"

hl.config({
  general = {
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },

  decoration = {
    rounding = 2,

    -- Faint warm glow on the focused window only (#f1eae0 at ~8%).
    shadow = {
      enabled = true,
      range = 10,
      render_power = 3,
      offset = "0 0",
      color = "rgba(f1eae014)",
      color_inactive = "rgba(00000000)",
    },
  },
})
