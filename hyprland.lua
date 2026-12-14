-- Packlit: Hyprland extras that colors.toml cannot express.
-- Borders come from colors.toml. Note: `omarchy theme install` drops *.lua from
-- git-cloned themes, so only this machine gets the rounding and glow.

hl.config({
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
