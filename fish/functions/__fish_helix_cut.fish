# Helix delete/change: remember the selection, then remove it.
#
# The register feeds __fish_helix_paste; kill-selection additionally fills the
# killring, so ctrl-y still pastes the last deletion the way it always did.
function __fish_helix_cut --description 'Delete the selection, remembering it for paste'
    set -g __fish_helix_register (commandline --current-selection | string collect)
    commandline -f kill-selection end-selection
end
