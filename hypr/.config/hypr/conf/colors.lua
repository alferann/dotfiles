-- Keep a fallback palette when the pywal cache is absent.
local ok, colors = pcall(require, os.getenv("HOME") .. "/.cache/wal/colors_hyprland.lua")
if ok then return colors end
return {
    background = "rgb(181a15)",
    foreground = "rgb(cbdcee)",
    color0 = "rgb(181a15)",
    color1 = "rgb(3E649D)",
    color2 = "rgb(D36C8F)",
    color3 = "rgb(689AC1)",
    color4 = "rgb(A2A698)",
    color5 = "rgb(C4C7AE)",
    color6 = "rgb(8EB8EA)",
    color7 = "rgb(cbdcee)",
    color8 = "rgb(8e9aa6)",
    color9 = "rgb(3E649D)",
    color10 = "rgb(D36C8F)",
    color11 = "rgb(689AC1)",
    color12 = "rgb(A2A698)",
    color13 = "rgb(C4C7AE)",
    color14 = "rgb(8EB8EA)",
    color15 = "rgb(cbdcee)",
}
