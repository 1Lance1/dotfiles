if status is-interactive
    # Disable Fish greeting
    set -g fish_greeting
    starship init fish | source
end
