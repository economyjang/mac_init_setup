# Setup macOS Dock
defaults write com.apple.dock autohide-time-modifier -float 0.4
defaults write com.apple.dock autohide-delay -float 0
killall Dock

# Install homebrew
echo "📦 Installing Homebrew"
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# Install Programming Languages
echo "📦 Installing Programming Languages"
brew install fnm pyenv

# Install Utilities
echo "📦 Installing Utilities"
brew install bat fzf eza ripgrep tree zoxide zsh-autosuggestions zsh-syntax-highlighting starship neovim git pyenv-virtualenv tmux lazygit uv awscli poppler terminal-notifier
brew install oven-sh/bun/bun

# Install PostgreSQL (서버 + psql 등 클라이언트)
echo "📦 Installing PostgreSQL"
brew install postgresql@16

# Install Cask
echo "📦 Installing Applications"
brew install --cask font-d2coding-nerd-font orbstack google-chrome notion obsidian slack raycast wezterm chatgpt claude postman visual-studio-code another-redis-desktop-manager beekeeper-studio zed session-manager-plugin

# Set hushlogin
touch ~/.hushlogin

# Set Fnm, yarn and pnpm before .zsh setting
eval "$(fnm env --use-on-cd)"
fnm install --lts
fnm default lts-latest
npm install --global yarn pnpm

# Claude Code 설정 (비공개 저장소). ~/.claude가 생기기 전에 받아야 하므로 설치보다 먼저 실행
echo "📦 Cloning Claude Code config"
[ -e ~/.claude ] || git clone git@github-personal:economyjang/claude_config.git ~/.claude

# Install Claude Code (공식 설치 스크립트, ~/.local/bin에 설치됨)
echo "📦 Installing Claude Code"
curl -fsSL https://claude.ai/install.sh | bash

# Claude Code 플러그인
for repo in jarrodwatts/claude-hud cursor/plugins Spodia-Inc/nestjs-conventions; do
  ~/.local/bin/claude plugin marketplace add "$repo"
done
for plugin in claude-hud@claude-hud pstack@cursor-plugins spodia-nestjs@nestjs-conventions; do
  ~/.local/bin/claude plugin install "$plugin"
done
# 플러그인 설치가 settings.json을 다시 쓰므로 저장소 내용으로 되돌린다
git -C ~/.claude checkout -- settings.json

# Claude Code 알림용 terminal-notifier (Homebrew 경로에서는 macOS가 알림 권한을 거부해 ~/Applications에 복사)
mkdir -p ~/Applications
ditto "$(brew --prefix terminal-notifier)/terminal-notifier.app" ~/Applications/terminal-notifier.app
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f ~/Applications/terminal-notifier.app

# Starship
mkdir -p ~/.config/starship
cp ~/Development/mac_init_setup/starship/starship.toml ~/.config/starship

# Wezterm
cp ~/Development/mac_init_setup/wezterm/wezterm.lua ~/.wezterm.lua

# tmux
cp ~/Development/mac_init_setup/tmux/tmux.conf ~/.tmux.conf

# tpm + 플러그인 (tmux 서버 없이도 install_plugins가 tmux.conf의 @plugin 목록을 설치)
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins

# nvim (LazyVim, 플러그인은 nvim 첫 실행 시 자동 설치)
mkdir -p ~/.config/nvim
cp -R ~/Development/mac_init_setup/nvim/. ~/.config/nvim

# lazygit (macOS 기본 설정 경로)
mkdir -p ~/Library/Application\ Support/lazygit
cp ~/Development/mac_init_setup/lazygit/config.yml ~/Library/Application\ Support/lazygit/config.yml

# Git alias (아래 .zshrc의 git() 함수와 짝. zsh _git 보완은 git config alias만 읽으므로
# 여기에 등록해야 `git co <TAB>` 에서도 브랜치 자동완성이 뜬다)
echo "📦 Setting git alias"
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.st status

# Set .zshrc
rm ~/.zshrc
touch ~/.zshrc

ZSH_CONTENT=$(cat << 'EOF'
# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# PYENV
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/shims:$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init --path)"
eval "$(pyenv init -)"
eval "$(pyenv virtualenv-init -)"

alias py="python"

# fnm
eval "$(fnm env --use-on-cd)"

# Yarn
export PATH="$PATH:$(yarn global bin)"

# Docker
alias dps='docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Status}}"'
alias dpsp='docker ps --format "table {{.Names}}\t{{.Ports}}"'

# custom alias
alias ls="eza --color=always --long --no-filesize --icons=always"
alias lsf="eza -alf --color=always --sort=size | grep -v /"
alias ld="eza -lD"
alias lf="eza -lf --color=always | grep -v /"
alias lh="eza -dl .* --group-directories-first"
alias ll="eza -al --group-directories-first"
alias lt="eza -al --sort=modified"
alias l="ll"

# Zoxide
eval "$(zoxide init zsh)"

# OrbStack command-line tools
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# completion (반드시 zsh 플러그인/fzf보다 먼저 — 둘 다 compdef에 의존)
autoload -Uz compinit
compinit

# zsh plugins
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Starship
eval "$(starship init zsh)"
export STARSHIP_CONFIG=~/.config/starship/starship.toml

# FZF
if [ -n "$ZSH_VERSION" ]; then
  source <(fzf --zsh)
fi
export FZF_DEFAULT_OPTS="--preview 'bat --color=always {}'"

# git command custom
git() {
  if [[ $1 == "lg" ]]; then
    command git log --date=short --pretty=format:"%C(yellow)%h%Creset - %C(cyan)%an%Creset, %C(green)%ad%Creset : %C(magenta)%s%Creset %C(auto)%d%Creset"
  elif [[ $1 == "br" ]]; then
    command git branch "${@:2}"
  elif [[ $1 == "co" ]]; then
    command git checkout "${@:2}"
  elif [[ $1 == "st" ]]; then
    command git status
  else
    command git "$@"
  fi
}

# Claude code
export PATH="$HOME/.local/bin:$PATH"
alias claude-auto="claude --permission-mode auto"
alias claude-safe="claude"
alias claude-danger="claude --dangerously-skip-permissions"
alias claude-bypass="claude --permission-mode bypassPermissions"

# PostgreSQL
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"
EOF
)

## .zshrc에 내용 추가
echo "$ZSH_CONTENT" >> ~/.zshrc
source ~/.zshrc

## 완료 메시지
echo "📦 Setting .zshrc Complete"
