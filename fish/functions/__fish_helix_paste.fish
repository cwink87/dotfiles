# Insert the helix register at the cursor. Quoted expansion keeps embedded
# newlines intact, and `--` protects a leading dash.
function __fish_helix_paste --description 'Insert the helix register at the cursor'
    set -q __fish_helix_register[1]; or return 1
    commandline -i -- $__fish_helix_register
end
