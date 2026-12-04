# Richard's nixos flake
nixos flake for my thinkpad and desktop (maybe macbook if i feel like it)

this has most of my preferred applications and settings when using Linux

`wallpapers/` is just a collection of wallpapers i found from the internet. i do not own any of these pictures

## Requirements
This flake is designed to run on a NixOS minimal install on a thinkpad e14 gen 6. WARNING: this repo isn't designed to support other devices _yet_, but you might be able to get it to work with enough Nix knowledge

## How to use

1. First, clone the repo:
`git clone git@github.com:richard-parayno/nixos-config.git`

2. Then, replace the `userName` and `hostName` variables as needed

3. This flake uses Agenix to store user secrets. Use `agenix` to generate your own `github-pat.sops` file.

4. Switch your current configuration to this one
If you have NH:
`nh os switch /home/{your-username}/nixos-config --hostname thinkpad --ask`

If you don't have NH:
`sudo nixos-rebuild switch --flake /home/{your-username}/nixos-config#thinkpad`

## Dotfiles
App and window manager configs live as plain files in `dotfiles/`, laid out like `~/.config` (e.g. `dotfiles/mango/config.conf` is `~/.config/mango/config.conf`). There's no home-manager; `modules/system/dotfiles.nix` symlinks every file in `dotfiles/` into `~/.config`, pointing at the checkout rather than the Nix store.

- the links point at `~/nixos-config/dotfiles/...`, so the repo has to be cloned to `~/nixos-config`
- editing a dotfile takes effect right away, no rebuild needed
- adding a new dotfile needs one rebuild to create its link (then log out and back in, or run `systemd-tmpfiles --user --create`)
- new files have to be `git add`ed before rebuilding, since flakes ignore untracked files
- if an app replaces a link with its own file, the link gets put back on the next login, so make lasting changes in `dotfiles/`
