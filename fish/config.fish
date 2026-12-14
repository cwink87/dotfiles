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
    # vi key bindings: insert mode by default, Esc for normal mode.
    # Also sets the cursor shape per mode via fish_vi_cursor.
    # Prefer starting in normal mode? Use: fish_vi_key_bindings default
    fish_vi_key_bindings

    # Theme: ~/.config/fish/themes/tokyonight-storm.theme
    # --color-theme=dark pins the [dark] section; Tokyo Night Storm has no
    # light variant, and without the flag fish only applies a theme section
    # once it has worked out the terminal's background colour.
    fish_config theme choose tokyonight-storm --color-theme=dark

    $HOME/.local/bin/mise activate fish | source

    starship init fish | source
    crush completion fish | source
end
