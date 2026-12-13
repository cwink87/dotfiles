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
