## Lines configured by zsh-newuser-install
#HISTFILE=~/.histfile
#HISTSIZE=1000
#SAVEHIST=1000
#unsetopt beep
#bindkey -e
## End of lines configured by zsh-newuser-install
## The following lines were added by compinstall
#zstyle :compinstall filename '/home/eddi/.zshrc'
#
#autoload -Uz compinit
#compinit
# End of lines added by compinstall
#
# # History (Bash-like)
HISTFILE=~/.bash_history
HISTSIZE=1000
SAVEHIST=1000
setopt HIST_IGNORE_DUPS     # Don't store duplicates
setopt HIST_IGNORE_SPACE    # Ignore commands starting with a space
setopt HIST_VERIFY
setopt SHARE_HISTORY

# No annoying beeps
unsetopt beep

# Use Emacs-style keybindings like Bash
bindkey -e

# Make unmatched globs not throw errors (Bash default)
setopt NO_NOMATCH

# Allow comments in interactive mode (like Bash)
setopt INTERACTIVE_COMMENTS

# Allow variable expansion in prompt
setopt PROMPT_SUBST

export PATH="$HOME/scripts/:$PATH"
export ZTL_ROOT="$HOME/zettel-box"
#export ZTL_CORE="$HOME/scripts/ZTL/core"
#export ZTL_WORKFLOWS="$HOME/scripts/ZTL/workflows"

# Aliases from your .bashrc
alias rp='realpath'
alias ls='ls --color=auto'
alias tree='tree -C'
alias todo='~/scripts/misc/todo.sh'
alias todoc='~/scripts/misc/todoc.sh'
alias notes='~/scripts/misc/notes.sh'
alias c2m='~/scripts/misc/code2m ed.sh'
alias sdn='~/scripts/misc/scan_dev_notes.sh'
alias snsv='~/scripts/misc/split_n_stitch.sh'
alias neofetch='fastfetch'
alias gf='~/Apps/gf/gf2'
alias mingcc='x86_64-w64-mingw32-gcc'
alias ming++='x86_64-w64-mingw32-g++'
alias drgn='dragon-drop'
alias brave='brave-browser-stable'
alias v='nvim'
alias rg='rg --no-heading'

if [ -n "$TMUX" ]; then
	#WINDOW_NUM=$(tmux display-message -p '#I')
	WINDOW_INDEX=$(tmux display-message -p '#I')
	NVIM_SOCKET="/tmp/nvimsocket_win_${WINDOW_INDEX}"
	#NVIM_SOCKET="/tmp/nvimsocket_$WINDOW_NUM"
	export NVIM_SOCKET
	alias vs="nvim --listen $NVIM_SOCKET"
fi


#TODO fidgure out how to do stuff like this using variable paths
alias ztl-add-tag='~/scripts/ZTL/core/ztl-add-tag.sh'
alias ztl-add='~/scripts/ZTL/core/ztl-add.sh'
alias ztl-clean='~/scripts/ZTL/core/ztl-clean.sh'
alias ztl-init='~/scripts/ZTL/core/ztl-init.sh'
alias ztl-link='~/scripts/ZTL/core/ztl-link.sh'
alias ztl-name='~/scripts/ZTL/core/ztl-name.sh'
alias ztl-rename-tag='~/scripts/ZTL/core/ztl-rename-tag.sh'
alias ztl-rm-tag='~/scripts/ZTL/core/ztl-rm-tag.sh'
alias ztl-rm='~/scripts/ZTL/core/ztl-rm.sh'
alias ztl-tag='~/scripts/ZTL/core/ztl-tag.sh'
alias ztl-unlink='~/scripts/ZTL/core/ztl-unlink.sh'
alias ztl-untag='~/scripts/ZTL/core/ztl-untag.sh'
alias ztl-move='~/scripts/ZTL/core/ztl-move.sh'


export EDITOR=nvim
# Prompt (converted from your Bash PS1)
# Zsh prompt codes differ from Bash's \u, \h, etc.
PROMPT='%F{136}%n%f@%F{172}%m%f: %F{137}%~%f
%F{106}λ%f '

# Environment variables
export XDG_RUNTIME_DIR="/run/user/$(id -u)"

# NVM setup
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

# Enable bash-style completions
#autoload -U bashcompinit
#bashcompinit

# Basic auto/tab complete:
autoload -U compinit
zstyle ':completion:*' menu select
zmodload zsh/complist
compinit
_comp_options+=(globdots)		# Include hidden files.

# Use vim keys in tab complete menu:
#bindkey -M menuselect 'h' vi-backward-char
#bindkey -M menuselect 'k' vi-up-line-or-history
#bindkey -M menuselect 'l' vi-forward-char
#bindkey -M menuselect 'j' vi-down-line-or-history
#bindkey -v '^?' backward-delete-char

# Home key → move to start of line
bindkey '^[[H' beginning-of-line
bindkey '^[[1~' beginning-of-line

# End key → move to end of line
bindkey '^[[F' end-of-line
bindkey '^[[4~' end-of-line

# Delete key → delete char under cursor
bindkey '^[[3~' delete-char


# Define a function for the command you want to run
function list-directory() {
  echo ""
  ls .. -tA
  echo "======================================================="
  ls -tA
  zle accept-line
}

zle -N list-directory

bindkey '\el' list-directory
bindkey -s '\eg' '\C-u\C-kprint -z $(~/scripts/plumbing/gfs.sh) \n\x01'
bindkey -s '\ec' '\C-u\C-kprint -z $(~/scripts/plumbing/plumb.sh)\n'
bindkey -s '\ek' '\C-u\C-kcd .. \n'
bindkey -s '\eo' '\C-u\C-kcd - \n'
bindkey -s '^[d' 'drgn '


# Load syntax highlighting; should be last.
source ~/.config/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh 2>/dev/null
