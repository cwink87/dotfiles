# Helix yank: remember the selection without deleting it, then collapse the
# cursor to where the selection started.
#
# Fish has no copy-without-kill primitive (fish_clipboard_copy needs an external
# clipboard tool, kill-* deletes), so the text is kept in a global register that
# __fish_helix_paste reads. string collect is required: without it a multi-line
# selection would be split into a list at the newlines.
function __fish_helix_yank --description 'Copy the selection to the helix register and collapse it'
    set -l start (commandline --selection-start)
    set -g __fish_helix_register (commandline --current-selection | string collect)
    commandline -f end-selection
    set -q start[1]; and commandline --cursor $start
end
