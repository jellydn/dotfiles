# ── Locale ──
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Make managed Homebrew commands available before shell integrations initialize.
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

# ── Editor ──
export EDITOR=nvim
export VISUAL=nvim

# ── Pure prompt ──
# https://github.com/sindresorhus/pure
if command -v brew >/dev/null 2>&1; then
  fpath+=("$(brew --prefix)/share/zsh/site-functions")
fi
autoload -U promptinit; promptinit
if (( ${prompt_themes[(I)pure]} )); then
  prompt pure
fi

# ── History ──
HISTSIZE=100000
SAVEHIST=100000
HISTFILE="$HOME/.zsh_history"
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE

# ── Tools ──
if command -v atuin >/dev/null 2>&1; then eval "$(atuin init zsh)"; fi
if command -v zoxide >/dev/null 2>&1; then eval "$(zoxide init zsh)"; fi
if command -v direnv >/dev/null 2>&1; then eval "$(direnv hook zsh)"; fi
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# ── Kiri / Docker ──
# Remove the stale OrbStack socket left by older shell configuration.
if [[ "${DOCKER_HOST:-}" == "unix://$HOME/.orbstack/run/docker.sock" ]]; then
  unset DOCKER_HOST
fi
# Kiri exposes the Docker API through this socket on macOS. Only set it when
# Kiri is running, so Docker can still use its normal context otherwise.
if [[ -S "$HOME/.kiri/run/docker.sock" && -z "${DOCKER_HOST:-}" ]]; then
  export DOCKER_HOST="unix://$HOME/.kiri/run/docker.sock"
fi

# ── Python ──
for ver in 3.11 3.12 3.13; do
  p="$HOME/Library/Python/$ver/bin"
  [ -d "$p" ] && PATH="$p:$PATH"
done
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv >/dev/null 2>&1; then eval "$(pyenv init -)"; fi

# ── Rust / Cargo ──
[[ -r "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# ── Go ──
if command -v go &>/dev/null; then
  export GOPATH="$(go env GOPATH)"
  export GOROOT="$(go env GOROOT)"
  export PATH="$GOPATH/bin:$GOROOT/bin:$PATH"
fi

# ── JS runtimes ──
export BUN_INSTALL="$HOME/.bun"
export DENO_INSTALL="$HOME/.deno"
export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$BUN_INSTALL/bin:$DENO_INSTALL/bin:$PNPM_HOME:$PATH"
export NODE_OPTIONS="--max_old_space_size=8192"

# ── Paths ──
export PATH="$PATH:/usr/local/sbin"
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin"
export PATH="$PATH:$HOME/.grit/bin"
export PATH="$PATH:$HOME/.moon/bin"
export PATH="$PATH:$HOME/go/bin"
export PATH="$PATH:$HOME/.opencode/bin"
export PATH="$PATH:$HOME/.grok/bin"
export PATH="$PATH:$HOME/.antigravity-ide/antigravity-ide/bin"

# ── Java / Android ──
export JAVA_HOME=/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$PATH:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools"

# ── Aliases ──
alias v='nvim'
alias vi='nvim'
alias vim='nvim'
alias cat='bat'
alias lvim="NVIM_APPNAME=lazyvim nvim"
alias lg='lazygit'

# Git aliases (mirrors fish abbr)
alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gau='git add --update'
alias gapa='git add --patch'
alias gb='git branch -vv'
alias gba='git branch -a -v'
alias gbd='git branch -d'
alias gbD='git branch -D'
alias gc='git commit -v'
alias gca='git commit -v -a'
alias gcm='git commit -m'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gd='git diff'
alias gdca='git diff --cached'
alias gl='git pull'
alias glg='git log --stat'
alias glog='git log --oneline --decorate --color --graph'
alias gp='git push'
alias gpo='git push origin'
alias gpu='git push --set-upstream origin'
alias grb='git rebase'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias gsb='git status -sb'
alias gst='git status'
alias gsta='git stash'
alias gstaa='git stash apply'
alias gstd='git stash drop'
alias gstl='git stash list'
alias gstp='git stash pop'

# Conditional aliases
if [ -x ~/.claude/local/claude ]; then
  alias claude='~/.claude/local/claude'
fi

# Walk
export WALK_EDITOR=nvim
function lk { cd "$(walk --icons "$@")"; }

# try — interactive project selector (https://github.com/tobi/try)
if [ -f "$HOME/.local/try.rb" ]; then
  function try {
    local cmd
    cmd=$(/usr/bin/env ruby "$HOME/.local/try.rb" cd --path "$HOME/src/tries" "$@" 2>/dev/tty)
    local rc=$?
    if [ $rc -eq 0 ]; then
      if echo "$cmd" | grep -q ' && '; then
        eval "$cmd"
      else
        cd "$cmd"
      fi
    else
      echo "$cmd" >&2
    fi
  }
fi

# ── Misc integrations ──
[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"
if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# ── Paths before mise so shims stay first ──
export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
export PATH=$HOME/bin:~/.config/phpmon/bin:$PATH
export PATH=$HOME/bin:~/.composer/vendor/bin:$PATH

# ── mise (last so shims take precedence) ──
# >>> mise:activate >>> managed by mise - do not edit between markers
eval "$(mise activate zsh)"
# <<< mise:activate <<<

# Added by Kiri: its docker and kiri commands (kiri setup --uninstall removes this)
case ":$PATH:" in *":$HOME/.kiri/bin:"*) ;; *) export PATH="$PATH:$HOME/.kiri/bin" ;; esac
