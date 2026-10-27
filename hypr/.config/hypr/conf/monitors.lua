hl.monitor({ output = "eDP-1", mode = "2560x1600@120", position = "0x0", scale = 1.25 })

hl.monitor({ output = "DP-3", mode = "1920x1200@60", position = "-1920x0", scale = 1 })

hl.monitor({ output = "DP-2", mode = "1920x1200@60", position = "2048x0", scale = 1 })

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.workspace_rule({ workspace = "1", monitor = "DP-3", default = true, persistent = true })
hl.workspace_rule({ workspace = "2", monitor = "eDP-1", default = true, persistent = true })
hl.workspace_rule({ workspace = "3", monitor = "DP-2", default = true, persistent = true })
hl.workspace_rule({ workspace = "4", persistent = true })
hl.workspace_rule({ workspace = "5", persistent = true })
hl.workspace_rule({ workspace = "6", persistent = true })
hl.workspace_rule({ workspace = "7", persistent = true })
hl.workspace_rule({ workspace = "8", persistent = true })
hl.workspace_rule({ workspace = "9", persistent = true })
