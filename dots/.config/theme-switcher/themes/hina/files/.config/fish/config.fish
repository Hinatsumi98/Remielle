# Commands to run in interactive sessions can go here
if status is-interactive
    # Use starship
    function starship_transient_prompt_func
        starship module character
    end
    if test "$TERM" != "linux"
        starship init fish | source
        enable_transience
    end

    # Aliases
    # kitty doesn't clear properly so we need to do this weird printing
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan pacman
    alias q 'qs -c ii'
    if test "$TERM" != "linux"
        alias ls 'eza --icons=auto'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end

    # Remielle/Anastasya/Hina Fastfetch: real image protocols even when NO_COLOR is set.
    function fastfetch --wraps fastfetch
        set -l theme remielle
        if test -f ~/.local/state/theme-switcher/current
            set theme (string trim < ~/.local/state/theme-switcher/current)
        end
        set -l portrait ~/.config/fastfetch/$theme.png

        if test "$TERM" = "xterm-kitty"
            command fastfetch --pipe false --logo-type kitty-direct --logo $portrait $argv
        else if set -q KONSOLE_VERSION; or test "$TERM" = "xterm-256color"
            command fastfetch --pipe false --logo-type sixel --logo $portrait $argv
        else
            command fastfetch --pipe false --logo-type sixel --logo $portrait $argv
        end
    end
    alias fetch fastfetch

    # Run once after TTY init (prevents Hyprland/Kitty startup race)
    function fish_greeting
        if command -q fastfetch; and test "$TERM" != "linux"
            fastfetch
        end
    end
end
