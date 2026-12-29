[[ -o interactive ]] || return
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt append_history share_history hist_ignore_dups hist_ignore_space extended_history
setopt autocd correct interactive_comments prompt_subst no_beep glob_dots
export PAGER=less LESS=-R
bindkey -e
autoload -Uz compinit
compinit -d "${ZDOTDIR:-$HOME}/.zcompdump"

if (( $+commands[lsd] )); then
  alias ls='lsd --group-dirs first --icon always' lt='ls --tree'
fi
alias ll='ls -lh --color=auto' la='ls -lha --color=auto'
(( $+commands[batcat] )) && alias cat=batcat
(( $+commands[bat] )) && alias cat=bat
alias ..='cd ..' ...='cd ../..' gs='git status -sb' gc='git commit' gp='git push' gl='git pull --rebase --autostash' ex=dolphin
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
cdf() { cd -- "$(dirname -- "$1")"; }
r() {
  local tmp="$(mktemp)" dest
  ranger --choosedir="$tmp" "$@"; dest=$(<"$tmp"); rm -f -- "$tmp"
  [[ -d $dest ]] && cd -- "$dest"
}
local_plugins="$HOME/.zsh/plugins"
if [[ -r $local_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source "$local_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
  _tab_suggest_or_complete() {
    if [[ -n $POSTDISPLAY && $CURSOR -eq ${#BUFFER} ]]; then
      zle autosuggest-accept
    else
      zle expand-or-complete
    fi
  }
  zle -N _tab_suggest_or_complete
  bindkey -M emacs '^I' _tab_suggest_or_complete
fi
if (( $+commands[fzf] && $+commands[rg] )); then
  fuzzy-file-insert() {
    local file
    if file=$(command rg --files --null --hidden -g '!.git' . |
      command fzf --read0 --print0 --no-multi --height=45% --layout=reverse \
        --border --prompt='Find file > ' --header='Enter: insert path   Esc: cancel'); then
      file=${file%$'\0'}
      [[ -z $LBUFFER || $LBUFFER[-1] == [[:space:]] ]] || LBUFFER+=' '
      LBUFFER+=${(q)file}
    fi
    zle reset-prompt
  }
  zle -N fuzzy-file-insert
  bindkey -M emacs '^F' fuzzy-file-insert
fi
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%F{green}%n@%m%f:%F{blue}%~%f %# '
fi
[[ -r "$local_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
  source "$local_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
