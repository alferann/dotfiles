hl.window_rule({
    name = "scratchpad",
    match = { class = "^(scratchpad)$" },
    float = true,
    size = "80% 60%",
    center = true,
    workspace = "special:scratch",
    opacity = "0.80 0.70",
})


hl.window_rule({
    name = "opacity-kitty",
    match = { class = "^(kitty)$" },
    opacity = "0.85 0.75",
})

hl.window_rule({
    name = "opacity-nautilus",
    match = { class = "^(org.gnome.Nautilus)$" },
    opacity = "0.90 0.80",
})

hl.window_rule({
    name = "opacity-code",
    match = { class = "^(code)$" },
    opacity = "0.92 0.85",
})

hl.window_rule({
    name = "opacity-btop",
    match = { class = "^(btop)$" },
    opacity = "0.85 0.75",
})

hl.window_rule({
    name = "opacity-vesktop",
    match = { class = "^(vesktop)$" },
    opacity = "0.95 0.90",
})

hl.window_rule({
    name = "opacity-telegram",
    match = { class = "^(org.telegram.desktop)$" },
    opacity = "0.95 0.90",
})

hl.window_rule({
    name = "pavucontrol",
    match = { class = "^(pavucontrol)$" },
    opacity = "0.90 0.80",
    float = true,
})

hl.window_rule({
    name = "opacity-wofi",
    match = { class = "^(wofi)$" },
    opacity = "0.85 0.85",
})

hl.window_rule({
    name = "opacity-monero",
    match = { class = "^(monero-wallet-gui)$" },
    opacity = "0.95 0.90",
})

hl.window_rule({
    name = "opacity-superproductivity",
    match = { class = "^(superProductivity)$" },
    opacity = "0.85 0.75",
})

hl.window_rule({
    name = "opaque-brave",
    match = { class = "^(brave-browser)$" },
    opacity = "1.0 1.0",
})

hl.window_rule({
    name = "opaque-firefox",
    match = { class = "^(firefox)$" },
    opacity = "1.0 1.0",
})



hl.window_rule({
    name = "opaque-mpv",
    match = { class = "^(mpv)$" },
    opacity = "1.0 1.0",
})


hl.window_rule({
    name = "ws-code",
    match = { class = "^(Code)$" },
    workspace = "3",
})

hl.window_rule({
    name = "ws-monero",
    match = { class = "^(monero-wallet-gui)$" },
    workspace = "5",
})

hl.window_rule({
    name = "ws-brave",
    match = { class = "^(brave-browser)$" },
    workspace = "2",
})


hl.window_rule({
    name = "ws-mpv",
    match = { class = "^(mpv)$" },
    workspace = "4",
})


hl.window_rule({
    name = "ws-btop",
    match = { class = "^(btop)$" },
    workspace = "9",
})


hl.window_rule({
    name = "float-nm",
    match = { class = "^(nm-connection-editor)$" },
    float = true,
})

hl.window_rule({
    name = "float-blueman",
    match = { class = "^(blueman-manager)$" },
    float = true,
})

hl.window_rule({
    name = "float-nwg",
    match = { class = "^(nwg-look)$" },
    float = true,
})

hl.window_rule({
    name = "float-mullvad",
    match = { class = "^(Mullvad VPN)$" },
    float = true,
    size = "400 600",
    center = true,
})

hl.window_rule({
    name = "float-yad",
    match = { class = "^(yad)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "float-xdg-portal",
    match = { class = "^(xdg-desktop-portal-gtk)$" },
    float = true,
    size = "900 600",
    center = true,
})

hl.window_rule({
    name = "obsidian",
    match = { class = "^(obsidian)$" },
    opacity = "0.95 0.90",
})

hl.window_rule({
    name = "opacity-keepassxc",
    match = { class = "^(org.keepassxc.KeePassXC)$" },
    opacity = "0.92 0.85",
})

hl.window_rule({
    name = "opacity-bitwarden",
    match = { class = "^(Bitwarden)$" },
    opacity = "0.92 0.85",
})

-- MotiveWave tool palettes are untitled floating X11 windows. Their requested
-- position can land on another monitor; anchor them next to the invoking cursor.
hl.window_rule({
    name = "motivewave_palette_position",
    match = {
        class = "^MotiveWave$",
        title = "^$",
        float = true,
        xwayland = true,
    },
    move = { "cursor_x+20", "cursor_y+10" },
})
