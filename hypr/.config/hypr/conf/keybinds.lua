hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty")) -- @help:APPLICATIONS:Terminal
hl.bind("SUPER + D", hl.dsp.exec_cmd("wofi --show drun --allow-images")) -- @help:APPLICATIONS:Lanceur
hl.bind("SUPER + B", hl.dsp.exec_cmd("brave --password-store=basic")) -- @help:APPLICATIONS:Brave
hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus --new-window")) -- @help:APPLICATIONS:Nautilus
hl.bind("SUPER + N", hl.dsp.exec_cmd("obsidian")) -- @help:APPLICATIONS:Obsidian
hl.bind("SUPER + O", hl.dsp.exec_cmd("superproductivity")) -- @help:APPLICATIONS:SuperProductivity
hl.bind("SUPER + C", hl.dsp.exec_cmd("code")) -- @help:APPLICATIONS:VS Code
hl.bind("SUPER + V", hl.dsp.exec_cmd("vesktop")) -- @help:APPLICATIONS:Vesktop
hl.bind("SUPER + M", hl.dsp.exec_cmd("monero-wallet-gui")) -- @help:APPLICATIONS:Monero
hl.bind("SUPER + P", hl.dsp.exec_cmd("bitwarden-desktop")) -- @help:APPLICATIONS:Bitwarden (passwords)
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("keepassxc")) -- @help:APPLICATIONS:KeePassXC (critical secrets)


hl.bind("SUPER + Q", hl.dsp.window.close()) -- @help:FENETRES:Fermer
hl.bind("SUPER + F", hl.dsp.window.fullscreen()) -- @help:FENETRES:Plein ecran
hl.bind("SUPER + T", hl.dsp.window.float()) -- @help:FENETRES:Flottant
hl.bind("SUPER + SHIFT + M", hl.dsp.exit())
hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock")) -- @help:FENETRES:Verrouiller


hl.bind("SUPER + K", hl.dsp.exec_cmd("~/.config/waybar/scripts/keybinds-visual.sh")) -- @help:APPLICATIONS:Ce menu
hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a")) -- @help:UTILITAIRES:Pipette couleur
hl.bind("SUPER + ALT + C", hl.dsp.exec_cmd("~/.config/waybar/scripts/claude-cheatsheet.sh"))


hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m region")) -- @help:MEDIA:Capture region
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("hyprshot -m window")) -- @help:MEDIA:Capture fenetre
hl.bind("SUPER + Print", hl.dsp.exec_cmd("hyprshot -m output")) -- @help:MEDIA:Capture ecran
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_toggle.sh")) -- @help:MEDIA:Enregistrer ecran (toggle)
hl.bind("SUPER + SHIFT + F11", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_toggle.sh")) -- @help:MEDIA:Enregistrer ecran (toggle, sans Fn)


hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"))
-- @help:MEDIA:Volume (OSD):Vol +/-

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"), { repeating = true })
-- @help:MEDIA:Luminosite (OSD):Lum +/-

hl.bind("XF86KbdBrightnessUp", hl.dsp.exec_cmd("swayosd-client --keyboard-brightness raise"), { repeating = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("swayosd-client --keyboard-brightness lower"), { repeating = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))


hl.bind("SUPER + code:10", hl.dsp.focus({ workspace = "1", on_current_monitor = true })) -- @help:WORKSPACES:Aller au workspace (sur le moniteur focus):SUPER + 1-9
hl.bind("SUPER + code:11", hl.dsp.focus({ workspace = "2", on_current_monitor = true }))
hl.bind("SUPER + code:12", hl.dsp.focus({ workspace = "3", on_current_monitor = true }))
hl.bind("SUPER + code:13", hl.dsp.focus({ workspace = "4", on_current_monitor = true }))
hl.bind("SUPER + code:14", hl.dsp.focus({ workspace = "5", on_current_monitor = true }))
hl.bind("SUPER + code:15", hl.dsp.focus({ workspace = "6", on_current_monitor = true }))
hl.bind("SUPER + code:16", hl.dsp.focus({ workspace = "7", on_current_monitor = true }))
hl.bind("SUPER + code:17", hl.dsp.focus({ workspace = "8", on_current_monitor = true }))
hl.bind("SUPER + code:18", hl.dsp.focus({ workspace = "9", on_current_monitor = true }))

hl.bind("SUPER + SHIFT + code:10", hl.dsp.window.move({ workspace = "1", follow = true })) -- @help:WORKSPACES:Deplacer fenetre:SUPER + Shift + #
hl.bind("SUPER + SHIFT + code:11", hl.dsp.window.move({ workspace = "2", follow = true }))
hl.bind("SUPER + SHIFT + code:12", hl.dsp.window.move({ workspace = "3", follow = true }))
hl.bind("SUPER + SHIFT + code:13", hl.dsp.window.move({ workspace = "4", follow = true }))
hl.bind("SUPER + SHIFT + code:14", hl.dsp.window.move({ workspace = "5", follow = true }))
hl.bind("SUPER + SHIFT + code:15", hl.dsp.window.move({ workspace = "6", follow = true }))
hl.bind("SUPER + SHIFT + code:16", hl.dsp.window.move({ workspace = "7", follow = true }))
hl.bind("SUPER + SHIFT + code:17", hl.dsp.window.move({ workspace = "8", follow = true }))
hl.bind("SUPER + SHIFT + code:18", hl.dsp.window.move({ workspace = "9", follow = true }))

hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind("SUPER + ALT + right", hl.dsp.exec_cmd("~/.config/hypr/scripts/workspace-strip.sh slide-right"))
hl.bind("SUPER + ALT + left", hl.dsp.exec_cmd("~/.config/hypr/scripts/workspace-strip.sh slide-left"))
-- @help:WORKSPACES:Bande glissante:SUPER ALT + Left/Right

hl.bind("SUPER + ALT + up", hl.dsp.exec_cmd("~/.config/hypr/scripts/workspace-strip.sh monitor-prev"))
hl.bind("SUPER + ALT + down", hl.dsp.exec_cmd("~/.config/hypr/scripts/workspace-strip.sh monitor-next"))
-- @help:WORKSPACES:Workspace prev/next:SUPER ALT + Up/Down

hl.bind("SUPER + SHIFT + ALT + right", hl.dsp.window.move({ workspace = "e+1", follow = true }))
hl.bind("SUPER + SHIFT + ALT + left", hl.dsp.window.move({ workspace = "e-1", follow = true }))



-- @help:NAVIGATION:Deplacer fenetre:SUPER + Shift + Fl.
hl.bind("SUPER + SHIFT + left", hl.dsp.window.move({ direction = "left", group_aware = true }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "right", group_aware = true }))
hl.bind("SUPER + SHIFT + up", hl.dsp.window.move({ direction = "up", group_aware = true }))
hl.bind("SUPER + SHIFT + down", hl.dsp.window.move({ direction = "down", group_aware = true }))


hl.bind("SUPER + comma", hl.dsp.focus({ monitor = "left" }))
hl.bind("SUPER + period", hl.dsp.focus({ monitor = "right" }))
hl.bind("SUPER + slash", hl.dsp.focus({ monitor = "0" }))
-- @help:WORKSPACES:Focus ecran:SUPER + , . /

hl.bind("SUPER + SHIFT + comma", hl.dsp.workspace.move({ monitor = "left" }))
hl.bind("SUPER + SHIFT + period", hl.dsp.workspace.move({ monitor = "right" }))


hl.bind("SUPER + code:49", hl.dsp.workspace.toggle_special("scratch")) -- @help:FENETRES:Scratchpad
hl.bind("SUPER + SHIFT + code:49", hl.dsp.window.move({ workspace = "special:scratch", follow = true })) -- @help:FENETRES:Deplacer vers scratchpad


-- @help:NAVIGATION:Focus fenetre:SUPER + Fleches
hl.bind("SUPER + left", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + up", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + down", hl.dsp.focus({ direction = "down" }))

-- @help:NAVIGATION:Redimensionner:SUPER + Ctrl + Fl.
hl.bind("SUPER + CTRL + left", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + CTRL + right", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + CTRL + up", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
hl.bind("SUPER + CTRL + down", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true }) -- @help:NAVIGATION:Deplacer:SUPER + Clic G
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- @help:NAVIGATION:Redimensionner:SUPER + Clic D
