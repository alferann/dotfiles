local colors = require("conf.colors")

hl.config({ ["general.gaps_in"] = 5 })
hl.config({ ["general.gaps_out"] = { 2, 5, 5, 5 } })
hl.config({ ["general.border_size"] = 2 })
hl.config({ ["general.col.active_border"] = { colors = { colors.color1, colors.color2 }, angle = 45 } })
hl.config({ ["general.col.inactive_border"] = colors.color0 })
hl.config({ ["general.layout"] = "dwindle" })

hl.config({ ["general.resize_on_border"] = true })


hl.config({ ["decoration.rounding"] = 10 })

hl.config({ ["decoration.blur.enabled"] = true })
hl.config({ ["decoration.blur.size"] = 8 })
hl.config({ ["decoration.blur.passes"] = 3 })
hl.config({ ["decoration.blur.xray"] = false })
hl.config({ ["decoration.blur.ignore_opacity"] = false })
hl.config({ ["decoration.blur.noise"] = 0.0117 })
hl.config({ ["decoration.blur.contrast"] = 1.1 })
hl.config({ ["decoration.blur.brightness"] = 1.0 })
hl.config({ ["decoration.blur.vibrancy"] = 0.2 })
hl.config({ ["decoration.blur.vibrancy_darkness"] = 0.2 })

hl.config({ ["decoration.shadow.enabled"] = true })
hl.config({ ["decoration.shadow.range"] = 30 })
hl.config({ ["decoration.shadow.render_power"] = 3 })
hl.config({ ["decoration.shadow.color"] = "rgba(1a1a1aee)" })

hl.config({ ["decoration.dim_inactive"] = true })
hl.config({ ["decoration.dim_strength"] = 0.1 })

hl.layer_rule({ name = "blur-waybar", match = { namespace = "waybar" }, blur = true })
hl.layer_rule({ name = "ignore_alpha-waybar", match = { namespace = "waybar" }, ignore_alpha = 0.3 })
hl.layer_rule({ name = "blur-notifications", match = { namespace = "notifications" }, blur = true })
hl.layer_rule({ name = "ignore_alpha-notifications", match = { namespace = "notifications" }, ignore_alpha = 0.3 })
hl.layer_rule({ name = "blur-wofi", match = { namespace = "wofi" }, blur = true })
hl.layer_rule({ name = "ignore_alpha-wofi", match = { namespace = "wofi" }, ignore_alpha = 0.3 })


hl.config({ ["animations.enabled"] = true })
hl.curve("myBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1.0} } })
hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "almostLinear", style = "slide" })

-- Hyprland 0.57 offers an HDR image description to any fullscreen surface and, with
-- cm_auto_hdr = 1, switches the output to HDR mode when the client takes it (Brave does):
-- modeset blackout then washed-out SDR colours on the HDR-capable externals (DP-3/DP-4).
hl.config({ ["render.cm_auto_hdr"] = 0 })
