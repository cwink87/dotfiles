# Source the starship prompt, taught about fish_helix_key_bindings.
#
# Replaces `starship init fish | source` so config.fish stays declarative and
# so the starship-specific quirks live in one place:
#
#   * starship forwards $fish_bind_mode as --keymap only for keymap function
#     names it knows. Current versions (the one pinned in mise/config.toml)
#     already list fish_helix_key_bindings; older ones do not, and the symbol
#     then never changes -- so say so rather than fail silently.
#   * starship's init erases fish_mode_prompt, and erasing a function also
#     blocks autoloading of that name, so the indicator file has to be loaded
#     explicitly when fish is the one drawing it.
function fish_helix_starship_init --description 'Source the starship prompt, taught about fish_helix_key_bindings'
    set -q __fish_helix_starship_init_done; and return
    type -q starship; or return
    set -g __fish_helix_starship_init_done 1

    starship init fish | source

    if test "$fish_helix_mode_indicator" = starship
        and not functions fish_prompt | string match -q '*fish_helix_key_bindings*'
        echo 'warning: this starship does not forward $fish_bind_mode for fish_helix_key_bindings; the mode symbol will not change' >&2
    end

    if test "$fish_helix_mode_indicator" = fish
        source (status dirname)/fish_mode_prompt.fish
    end
end
