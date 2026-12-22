# dotfiles

Terminal setup for macOS: zsh (Oh My Zsh), tmux, git, Ghostty, Raycast and Homebrew packages.

## New machine

```sh
git clone https://github.com/MrORE0/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

Run it from Terminal.app on a fresh Mac; it asks for your password once. `install.sh` installs
Homebrew (and the Xcode Command Line Tools with it), everything in `Brewfile`, symlinks the configs
below, then Oh My Zsh, tmux plugins (tpm) and the Neovim config. It turns off Spotlight's Cmd+Space
and opens Raycast so you can give it that hotkey. A failed step doesn't stop the run; failures are
listed at the end. It is safe to rerun.

To only relink configs: `~/dotfiles/link.sh`. 
Files it replaces are kept as `*.backup-<timestamp>`.

## Layout

| Repo path | Linked to |
| --- | --- |
| `zsh/zshrc`, `zsh/zprofile`, `zsh/zshenv` | `~/.zshrc`, `~/.zprofile`, `~/.zshenv` |
| `tmux/tmux.conf`, `tmux/*.sh` | `~/.tmux.conf`, `~/.tmux/*.sh` |
| `git/gitconfig`, `git/ignore` | `~/.gitconfig`, `~/.config/git/ignore` |
| `ssh/config` | `~/.ssh/config` |
| `ghostty/config.ghostty` | `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty` |
| `ghostty/themes` | `~/.config/ghostty/themes` |
| `Brewfile` | `brew bundle` |

## Updating

Edits to linked files land in the repo directly; commit them. Refresh the package list with
`brew bundle dump --file=~/dotfiles/Brewfile --force`.
