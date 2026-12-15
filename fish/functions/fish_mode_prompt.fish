# Mode indicator for fish_helix_key_bindings.
#
# Renders only when $fish_helix_mode_indicator is "fish"; "starship" (its
# [character] symbol carries the mode), "none" and unset all return silently.
# Empty output is the "no indicator" case on purpose. Under starship this file
# is not even autoloaded -- its init ends with `builtin functions -e
# fish_mode_prompt`, and erasing a function also suppresses autoloading of that
# name -- so the guard is what makes "none" and the default behave, and no
# shadowing stub is needed in config.fish.
function fish_mode_prompt --description 'Displays the current mode'
    # vi/hybrid keep fish's stock indicator.
    switch "$fish_key_bindings"
        case fish_vi_key_bindings fish_hybrid_key_bindings
            fish_default_mode_prompt
            return
    end

    test "$fish_helix_mode_indicator" = fish; or return

    switch "$fish_bind_mode"
        case insert
            set_color --bold green
            echo -n '[I]'
        case visual
            set_color --bold cyan
            echo -n '[S]'
        case replace replace_one
            set_color --bold yellow
            echo -n '[R]'
        case '*'
            set_color --bold magenta
            echo -n '[N]'
    end
    set_color normal
    echo -n ' '
end
