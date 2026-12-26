-- Remielle (Moonlight Whispers / New Eridu) Theme
hl.config({
    general = {
        col = {
            active_border   = { colors = { "rgba({{ colors.surface_tint.default.hex_stripped }}cc)", "rgba({{ colors.tertiary.default.hex_stripped }}aa)" }, angle = 45 },
            inactive_border = "rgba({{ colors.surface_container_highest.default.hex_stripped }}55)",
        },
    },
    misc = {
        background_color = "rgba({{ colors.background.default.hex_stripped }}FF)",
    },
})

hl.window_rule({
    match        = { pin = true },
    border_color = { colors = { "rgba({{ colors.error.default.hex_stripped }}cc)", "rgba({{ colors.surface_tint.default.hex_stripped }}aa)" }, angle = 45 },
})
