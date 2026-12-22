#!/usr/bin/env bash
# Bootstrap a new Mac: Homebrew, packages, config symlinks, Oh My Zsh, tmux plugins, Neovim config, Raycast.
# Safe to rerun. A failing step is reported at the end instead of stopping the whole run.
set -uo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
FAILED=()

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$1"; }
fail() { printf '\033[1;31m!! %s\033[0m\n' "$1"; FAILED+=("$1"); }

# Ask for the password once up front and keep sudo alive (Homebrew and casks need it).
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &

# --- Homebrew (its installer also installs the Xcode Command Line Tools) ---------------------
step "Homebrew"
if [[ -x /opt/homebrew/bin/brew ]]; then
  BREW=/opt/homebrew/bin/brew
elif [[ -x /usr/local/bin/brew ]]; then
  BREW=/usr/local/bin/brew
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
  if [[ -x /opt/homebrew/bin/brew ]]; then BREW=/opt/homebrew/bin/brew
  elif [[ -x /usr/local/bin/brew ]]; then BREW=/usr/local/bin/brew
  else
    echo "Homebrew did not install. Fix the error above and run this script again."
    exit 1
  fi
fi
eval "$("$BREW" shellenv)"
echo "Using $(brew --version | head -1) at $(brew --prefix)"

# --- Packages ----------------------------------------------------------------------------------
step "Brewfile packages"
brew bundle --file="$DOTFILES/Brewfile" || fail "Some Brewfile entries failed (rerun: brew bundle --file=$DOTFILES/Brewfile)"

# --- Config symlinks (before anything else can fail) -------------------------------------------
step "Linking configs"
"$DOTFILES/link.sh" || fail "link.sh"

# --- Oh My Zsh ---------------------------------------------------------------------------------
step "Oh My Zsh"
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no KEEP_ZSHRC=yes CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended \
    || fail "Oh My Zsh"
  # The installer may drop its own ~/.zshrc; put ours back.
  "$DOTFILES/link.sh" >/dev/null || true
else
  echo "already installed"
fi

# --- tmux plugins ------------------------------------------------------------------------------
step "tmux plugins"
if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm" || fail "tpm clone"
fi
if [[ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]]; then
  GIT_CONFIG_GLOBAL=/dev/null "$HOME/.tmux/plugins/tpm/bin/install_plugins" || fail "tmux plugin install"
fi

# --- Neovim config -----------------------------------------------------------------------------
step "Neovim config"
if [[ ! -d "$HOME/.config/nvim" ]]; then
  git clone https://github.com/MrORE0/nvim-conf.git "$HOME/.config/nvim" || fail "nvim config clone"
else
  echo "already present"
fi

# --- Raycast replaces Spotlight on Cmd+Space ---------------------------------------------------
step "Raycast"
# Turn off Spotlight's Cmd+Space shortcut (symbolic hotkey 64) so Raycast can take it.
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 \
  '{ enabled = 0; value = { parameters = (32, 49, 1048576); type = standard; }; }'
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true
if [[ -d /Applications/Raycast.app ]]; then
  open -a Raycast
  echo "Spotlight's Cmd+Space is off. In Raycast's setup, set its hotkey to Cmd+Space."
else
  fail "Raycast is not installed"
fi

# --- Default shell -----------------------------------------------------------------------------
if [[ "$(dscl . -read "/Users/$USER" UserShell | awk '{print $2}')" != "/bin/zsh" ]]; then
  chsh -s /bin/zsh || fail "chsh to zsh"
fi

echo
if ((${#FAILED[@]})); then
  printf '\033[1;31mFinished with problems:\033[0m\n'
  printf '  - %s\n' "${FAILED[@]}"
  echo "Fix them and rerun $DOTFILES/install.sh (it skips what is already done)."
  exit 1
fi
printf '\033[1;32mDone.\033[0m Quit and reopen Ghostty. Machine-specific settings go in ~/.zshrc.local and ~/.gitconfig.local.\n'
