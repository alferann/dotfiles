-- Match panel descriptions because GPU changes can renumber connectors.
local center = "desc:BOE NE160QDM-NZ6"
local left = "desc:Invalid Vendor Codename - RTK S11-HL"
local right = "desc:Invalid Vendor Codename - RTK S11-HR"
-- 49" 32:9 desk monitor, right of the laptop, through the HP DisplayLink dock (evdi).
local samsung = "desc:Samsung Electric Company C49RG9x H1AK500000"

-- Use the panel's preferred mode with either GPU, keeping the same UI scale.
hl.monitor({ output = center, mode = "preferred", position = "0x0", scale = 1.25 })

-- Align bottom edges: the center is 1600 / 1.25 = 1280 logical pixels tall.
hl.monitor({ output = left, mode = "1920x1200@60", position = "-1920x80", scale = 1 })

hl.monitor({ output = right, mode = "1920x1200@60", position = "2048x80", scale = 1 })

-- 120 Hz over DisplayLink only exists at 3840x1080 (native 5120x1440 caps at 60 Hz;
-- a direct USB-C to DisplayPort cable would allow 5120x1440@120).
-- Bottom-aligned: 1280 - 1080 = 200.
hl.monitor({ output = samsung, mode = "3840x1080@120", position = "2048x200", scale = 1 })

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.workspace_rule({ workspace = "1", monitor = left, default = true, persistent = true })
hl.workspace_rule({ workspace = "2", monitor = center, default = true, persistent = true })

-- Workspace 3 is the right-hand screen: the Samsung when plugged, the right RTK otherwise.
-- Rules for the same workspace merge into one, so re-declaring updates it in place.
local function place_ws3()
    local on_samsung = hl.get_monitor(samsung) ~= nil
    hl.workspace_rule({
        workspace = "3",
        monitor = on_samsung and samsung or right,
        default = true,
        persistent = true,
    })

    local target = hl.get_monitor(on_samsung and samsung or right)
    local ws = hl.get_workspace("3")
    -- Only move when needed: the move also steals focus, e.g. on every config reload.
    if target and ws and ws.monitor and ws.monitor.name ~= target.name then
        hl.dispatch(hl.dsp.workspace.move({ workspace = "3", monitor = target.name }))
    end
end

place_ws3()
hl.on("monitor.added", place_ws3)
hl.on("monitor.removed", place_ws3)

hl.workspace_rule({ workspace = "4", persistent = true })
hl.workspace_rule({ workspace = "5", persistent = true })
hl.workspace_rule({ workspace = "6", persistent = true })
hl.workspace_rule({ workspace = "7", persistent = true })
hl.workspace_rule({ workspace = "8", persistent = true })
hl.workspace_rule({ workspace = "9", persistent = true })
