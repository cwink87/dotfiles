# Helix-style, selection-first key bindings for the fish command line.
#
# Fish's mode names are reused as-is -- default (helix's normal), insert,
# visual (helix's select), replace_one and replace -- because fish_vi_cursor,
# fish_default_mode_prompt and starship's `--keymap` all key off the string in
# $fish_bind_mode. Inventing names would break all three.
#
# Helix's model is selection-first: motions move a cursor that is itself a
# one-character selection, `v`/`x`/`%` grow a real selection, and d/c/y act on
# it. Fish has exactly one contiguous selection, so that part maps cleanly;
# multiple cursors, registers and tree-sitter textobjects do not exist here.
#
# Requires fish 4.9+ for the vi-accurate motions (forward-word-vi,
# forward-word-end, backward-word-end), which is what the built-in vi bindings
# of that version use too.
function fish_helix_key_bindings --description 'helix-like key bindings for fish'
    if contains -- -h $argv
        or contains -- --help $argv
        echo "Sorry but this function doesn't support -h or --help" >&2
        return 1
    end

    # Erase all preset bindings unless asked to layer on top of another set,
    # the way fish_hybrid_key_bindings composes with the vi bindings.
    set -l rebind true
    if test "$argv[1]" = --no-erase
        set rebind false
        set -e argv[1]
    else
        bind --erase --all --preset
    end

    # Record the name in $fish_key_bindings so the prompt machinery and the
    # reload handler agree with us. --no-event keeps us from being re-entered.
    if test "$fish_key_bindings" != fish_helix_key_bindings
        and test "$rebind" = true
        __fish_change_key_bindings fish_helix_key_bindings || return
    end

    # Helix starts in normal mode. A shell is more useful starting in insert
    # mode, which is also what the vi bindings did; pass `default` for the
    # helix-faithful start.
    set -l init_mode insert
    if contains -- $argv[1] insert default visual
        set init_mode $argv[1]
    else if set -q argv[1]
        echo "Unknown argument $argv" >&2
    end

    # Shell-wide bindings: completion, pager, clipboard, history, ctrl-l,
    # alt-e/alt-v and so on. __fish_shared_key_bindings *prints* a script that
    # refers to $argv, so it has to be evaluated in a scope whose $argv is the
    # mode argument. First, so that anything below wins over it.
    function __fish_helix_key_bindings_shared
        eval "$(__fish_shared_key_bindings)"
    end
    for mode in default insert visual replace replace_one
        __fish_helix_key_bindings_shared -s -M $mode
    end
    functions --erase __fish_helix_key_bindings_shared

    # Insert -> normal. Step back one char so the cursor lands on the character
    # before the insertion point, as vi and helix do.
    set -l on_escape '
        if commandline -P
            commandline -f cancel
        else
            set fish_bind_mode default
            if test (count (commandline --cut-at-cursor | tail -c2)) != 2
                commandline -f backward-char
            end
            commandline -f repaint-mode
        end
    '
    bind -s --preset -M insert escape $on_escape
    bind -s --preset -M insert ctrl-\[ $on_escape

    # Motions shared by normal and select mode. A command line is usually one
    # line, so j/k stay line-aware history motions, as in vi mode.
    set -l eol_keys \$ g,\$ g,l
    set -l bol_keys \^ 0 g,\^ _ g,h

    for mode in default visual
        bind -s --preset -M $mode h backward-char
        bind -s --preset -M $mode l forward-char
        bind -s --preset -M $mode w forward-word-vi
        bind -s --preset -M $mode b backward-word
        bind -s --preset -M $mode e forward-word-end
        bind -s --preset -M $mode W forward-bigword-vi
        bind -s --preset -M $mode B backward-bigword
        bind -s --preset -M $mode E forward-bigword-end
        bind -s --preset -M $mode f forward-jump
        bind -s --preset -M $mode F backward-jump
        bind -s --preset -M $mode t forward-jump-till
        bind -s --preset -M $mode T backward-jump-till
        bind -s --preset -M $mode g,g beginning-of-buffer
        bind -s --preset -M $mode g,e end-of-buffer
        bind -s --preset -M $mode u undo
        bind -s --preset -M $mode U redo
        for key in $eol_keys
            bind -s --preset -M $mode $key end-of-line
        end
        for key in $bol_keys
            bind -s --preset -M $mode $key beginning-of-line
        end
    end

    # Normal mode.
    bind -s --preset -M default j down-or-search
    bind -s --preset -M default k up-or-search
    # Passive so that `l` at the end of the line does not accept an
    # autosuggestion, which would be a surprise in a modal editor.
    bind -s --preset -M default l forward-char-passive
    bind -s --preset -M default ctrl-r redo
    bind -s --preset -M default backspace backward-char
    bind -s --preset -M default ctrl-h backward-char
    bind -s --preset -M default delete delete-char
    bind -s --preset -M default home beginning-of-line
    bind -s --preset -M default end end-of-line

    # d/c act on the character under the cursor, which is helix's
    # one-character selection. y and p use the internal register (see
    # __fish_helix_yank/paste) so yanking does not disturb the undo history.
    bind -s --preset -M default d delete-char
    bind -s --preset -M default -m insert c delete-char repaint-mode
    bind -s --preset -M default y begin-selection forward-char-passive __fish_helix_yank repaint-mode
    bind -s --preset -M default p 'set -g fish_cursor_end_mode exclusive' forward-char-passive 'set -g fish_cursor_end_mode inclusive' __fish_helix_paste repaint-mode
    bind -s --preset -M default P __fish_helix_paste repaint-mode

    # Entering select mode.
    bind -s --preset -M default -m visual v begin-selection repaint-mode
    bind -s --preset -M default -m visual x beginning-of-line begin-selection end-of-line repaint-mode
    bind -s --preset -M default -m visual X beginning-of-line begin-selection up-line beginning-of-line repaint-mode
    bind -s --preset -M default -m visual % beginning-of-buffer begin-selection end-of-buffer repaint-mode

    # Entering insert mode.
    bind -s --preset -M default -m insert i repaint-mode
    bind -s --preset -M default -m insert a 'set fish_cursor_end_mode exclusive' forward-char-passive repaint-mode
    bind -s --preset -M default -m insert I beginning-of-line repaint-mode
    bind -s --preset -M default -m insert A 'set fish_cursor_end_mode exclusive' end-of-line repaint-mode
    bind -s --preset -M default -m insert o 'set fish_cursor_end_mode exclusive' insert-line-under repaint-mode
    bind -s --preset -M default -m insert O 'set fish_cursor_end_mode exclusive' insert-line-over repaint-mode

    # Replace, search, case, join.
    bind -s --preset -M default -m replace_one r repaint-mode
    bind -s --preset -M default -m replace R repaint-mode
    bind -s --preset -M default -m insert / history-pager repaint-mode
    bind -s --preset -M default -m insert '?' history-pager repaint-mode
    bind -s --preset -M default n history-token-search-backward
    bind -s --preset -M default N history-token-search-forward
    bind -s --preset -M default J end-of-line delete-char
    bind -s --preset -M default '~' togglecase-char forward-single-char
    bind -s --preset -M default g,u downcase-word
    bind -s --preset -M default g,U upcase-word
    bind -s --preset -M default \# __fish_toggle_comment_commandline
    bind -s --preset -M default -m insert enter execute
    bind -s --preset -M default -m insert ctrl-j execute
    bind -s --preset -M default -m insert ctrl-m execute

    # Select mode. Motions are shared with normal mode above; these are the
    # keys that only make sense once a selection is live.
    bind -s --preset -M visual j down-line
    bind -s --preset -M visual k up-line
    bind -s --preset -M visual o swap-selection-start-stop repaint-mode
    bind -s --preset -M visual alt-\; swap-selection-start-stop repaint-mode
    bind -s --preset -M visual x end-selection beginning-of-line begin-selection end-of-line repaint-mode
    bind -s --preset -M visual X end-selection beginning-of-line begin-selection up-line beginning-of-line repaint-mode
    bind -s --preset -M visual % end-selection beginning-of-buffer begin-selection end-of-buffer repaint-mode
    bind -s --preset -M visual -m default d __fish_helix_cut backward-char repaint-mode
    bind -s --preset -M visual -m insert c __fish_helix_cut repaint-mode
    bind -s --preset -M visual -m default y __fish_helix_yank repaint-mode
    bind -s --preset -M visual -m default p kill-selection end-selection __fish_helix_paste repaint-mode
    bind -s --preset -M visual -m insert i swap-selection-start-stop end-selection repaint-mode
    bind -s --preset -M visual -m insert a end-selection repaint-mode
    bind -s --preset -M visual -m default v end-selection repaint-mode
    bind -s --preset -M visual -m default ';' end-selection repaint-mode
    bind -s --preset -M visual -m default '~' togglecase-selection end-selection repaint-mode
    bind -s --preset -M visual -m default escape end-selection repaint-mode
    bind -s --preset -M visual -m default ctrl-\[ end-selection repaint-mode
    bind -s --preset -M visual -m default ctrl-c end-selection repaint-mode
    bind -s --preset -M visual -m default \# __fish_toggle_comment_commandline
    bind -s --preset -M visual -m default J end-selection delete-char repaint-mode

    # Insert mode: the shared bindings cover typing. These are the keys vi and
    # helix users expect to keep working, since the shared set only binds them
    # for emacs-style editing.
    bind -s --preset -M insert backspace backward-delete-char
    bind -s --preset -M insert shift-backspace backward-delete-char
    bind -s --preset -M insert ctrl-h backward-delete-char
    bind -s --preset -M insert delete delete-char
    bind -s --preset -M insert home beginning-of-line
    bind -s --preset -M insert end end-of-line
    bind -s --preset -M insert ctrl-n accept-autosuggestion

    # r: replace the character under the cursor, then return to normal.
    bind -s --preset -M replace_one -m default '' 'set -g fish_cursor_end_mode exclusive' delete-char self-insert backward-char repaint-mode 'set -g fish_cursor_end_mode inclusive'
    bind -s --preset -M replace_one -m default enter 'set -g fish_cursor_end_mode exclusive' 'commandline -f delete-char; commandline -i \n; commandline -f backward-char' repaint-mode 'set -g fish_cursor_end_mode inclusive'
    bind -s --preset -M replace_one -m default ctrl-j 'set -g fish_cursor_end_mode exclusive' 'commandline -f delete-char; commandline -i \n; commandline -f backward-char' repaint-mode 'set -g fish_cursor_end_mode inclusive'
    bind -s --preset -M replace_one -m default ctrl-m 'set -g fish_cursor_end_mode exclusive' 'commandline -f delete-char; commandline -i \n; commandline -f backward-char' repaint-mode 'set -g fish_cursor_end_mode inclusive'
    bind -s --preset -M replace_one -m default escape cancel repaint-mode
    bind -s --preset -M replace_one -m default ctrl-\[ cancel repaint-mode

    # R: overwrite until Escape.
    bind -s --preset -M replace '' delete-char self-insert
    bind -s --preset -M replace -m insert enter execute repaint-mode
    bind -s --preset -M replace -m insert ctrl-j execute repaint-mode
    bind -s --preset -M replace -m insert ctrl-m execute repaint-mode
    bind -s --preset -M replace -m default escape cancel repaint-mode
    bind -s --preset -M replace -m default ctrl-\[ cancel repaint-mode
    bind -s --preset -M replace backspace backward-char
    bind -s --preset -M replace shift-backspace backward-char

    # Cursor shape per mode (block for the one-char cursor, bar for insert) and
    # the selection conventions vi and helix expect. The mode handlers are
    # removed again when another keymap takes over.
    fish_vi_cursor
    set -g fish_cursor_selection_mode inclusive
    function __fish_helix_key_bindings_on_mode_change --on-variable fish_bind_mode
        switch $fish_bind_mode
            case insert replace
                set -g fish_cursor_end_mode exclusive
            case '*'
                set -g fish_cursor_end_mode inclusive
        end
    end
    function __fish_helix_key_bindings_remove_handlers --on-variable __fish_active_key_bindings
        functions --erase __fish_helix_key_bindings_remove_handlers
        functions --erase __fish_helix_key_bindings_on_mode_change
        if type -q __fish_vi_cursor
            __fish_vi_cursor fish_cursor_default
        end
        functions --erase fish_vi_cursor_handle
        functions --erase fish_vi_cursor_handle_preexec
        set -e -g fish_cursor_end_mode
        set -e -g fish_cursor_selection_mode
    end

    set fish_bind_mode $init_mode
end
