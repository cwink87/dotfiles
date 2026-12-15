# dotfiles

Manifest-driven symlinks, managed by [`dotlink`](./dotlink).

```
fish/            →  ~/.config/fish/*
helix/           →  ~/.config/helix/*
mise/            →  ~/.config/mise/*
zellij/          →  ~/.config/zellij/*
bashrc           →  ~/.bashrc
profile          →  ~/.profile
```

The mapping lives in [`manifest`](./manifest), not in the directory structure.
Nothing here mirrors `$HOME`.

## Daily use

```sh
cd ~/work/dotfiles
./dotlink check     # is anything missing / wrong / orphaned?  exit 1 if so
./dotlink apply     # make it so
```

Edit files in either place — the symlink means it's the same file:

```sh
$EDITOR ~/.config/fish/config.fish      # same as fish/config.fish
```

## New machine

```sh
git clone <this repo> ~/work/dotfiles
cd ~/work/dotfiles
./dotlink check
./dotlink apply
```

## Adding a file

Drop it in the repo and add one line to `manifest`, or adopt an existing one:

```sh
./dotlink adopt ~/.config/newtool/config.toml
```

## fish: helix key bindings

`fish_helix_key_bindings` (in `fish/functions/`) installs a selection-first,
helix-style keymap for the command line. `config.fish` calls it instead of
`fish_vi_key_bindings`; `fish_vi_key_bindings` and `fish_default_key_bindings`
still switch at runtime.

| mode | fish mode name | enter with |
|---|---|---|
| normal | `default` | `Esc` |
| insert | `insert` | `i` `a` `I` `A` `o` `O` |
| select | `visual` | `v`, `x` (line), `%` (all) |
| replace | `replace_one` / `replace` | `r` / `R` |

`d`/`c`/`y` act on the selection; `u`/`U` undo/redo; `w`/`b`/`e` words;
`gg`/`ge` buffer ends; `/` history search; `f`/`t` jumps. `y` and `p` use an
internal register (`$__fish_helix_register`), not the system clipboard —
`ctrl-x`/`ctrl-v` still do clipboard work. Helix features that need multiple
cursors or tree-sitter textobjects are not available on a command line.

`$fish_helix_mode_indicator` picks who shows the mode: `starship` (the
`[character]` symbol reacts to `--keymap`; needs a starship that knows
`fish_helix_key_bindings`, loaded by `fish_helix_starship_init`), `fish`
(`fish_mode_prompt` prints `[N]`/`[I]`/`[S]`), or `none`.

## Flags worth knowing

| command | what it does |
|---|---|
| `./dotlink check -v` | list every link, including the healthy ones |
| `./dotlink apply --backup` | move real files aside as `*.bak.<ts>` instead of clobbering |
| `./dotlink apply --force` | replace links that point at the wrong place |
| `./dotlink apply --prune` | remove links whose manifest entry is gone |
| `./dotlink unlink` | tear everything down |

## Why per-file links for `~/.config/*`

`fish/*` rather than `fish` (whole-directory) so that runtime state — fish's
`fish_variables`, anything else an app drops in its config dir — lands in a real
directory in `$HOME` and never inside this repo.

## Not tracked

- `~/.bash_logout` (Debian stock, one line)
- `~/.local/bin/fish` — a mise-managed symlink to the fish binary, machine state
- `~/.local/share/mise`, `~/.cache` — program state

## State

`~/.local/state/dotfiles/links.tsv` — machine-local record of what was
deployed. Not in this repo, not committed.
