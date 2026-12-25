hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )
hl.bind("SUPER + ALT + T", hl.dsp.exec_cmd("pkill -x fuzzel || $HOME/.config/theme-switcher/select.sh"), { description = "Shell: Open theme selector" })
