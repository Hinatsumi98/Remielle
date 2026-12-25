-- Sorasaki Hina (Dark Blue Archive) Theme
hl.config({
    general = {
        col = {
            active_border   = { colors = { "rgba(72c7ffcc)", "rgba(c09af1aa)" }, angle = 45 },
            inactive_border = "rgba(1c234055)",
        },
    },
    misc = {
        background_color = "rgba(080b18FF)",
    },
})

hl.window_rule({
    match        = { pin = true },
    border_color = { colors = { "rgba(ff5e7dcc)", "rgba(72c7ffaa)" }, angle = 45 },
})
