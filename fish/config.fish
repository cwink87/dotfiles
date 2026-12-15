# Default editor. Set outside the interactive guard so non-interactive
# shells (git hooks, cron, scripts) inherit it too.
set -gx EDITOR hx
set -gx VISUAL hx

# Machine-local secrets (tokens, API keys) live outside the repo in
# ~/.secrets.env. Load them for every shell, not just interactive ones, so git
# hooks, cron jobs, and agent tools inherit the same environment. The file is
# optional; skip it silently when absent.
test -f $HOME/.secrets.env; and dotenv $HOME/.secrets.env
if status is-interactive
    # helix-style modal bindings: selection-first (v/x to select, then d/c/y).
    # Modes reuse fish's names (default/insert/visual/replace_one/replace) so
    # fish_vi_cursor, $fish_bind_mode and starship's --keymap keep working.
    # Also sets the cursor shape per mode via fish_vi_cursor.
    # Prefer starting in normal mode? Use: fish_helix_key_bindings default
    fish_helix_key_bindings

    # Who draws the mode indicator: "starship" (its [character] symbol reacts
    # to --keymap), "fish" (functions/fish_mode_prompt.fish), or "none" (also
    # what unset does). Explicit on purpose: a starship config cannot tell us
    # whether it still renders a mode-dependent character.
    set -g fish_helix_mode_indicator starship

    # Theme: ~/.config/fish/themes/tokyonight-storm.theme
    # --color-theme=dark pins the [dark] section; Tokyo Night Storm has no
    # light variant, and without the flag fish only applies a theme section
    # once it has worked out the terminal's background colour.
    fish_config theme choose tokyonight-storm --color-theme=dark

    $HOME/.local/bin/mise activate fish | source

    # Replaces `starship init fish | source`; no-op without starship.
    fish_helix_starship_init
    crush completion fish | source
end
