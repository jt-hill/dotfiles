# https://github.com/zsh-users/zsh-autosuggestions
# https://github.com/zsh-users/zsh-syntax-highlighting

# --- Personal Customizations ---
# If not running interactively, don't do anything
[[ $- != *i* ]] && return

export EDITOR=nvim
export SUDO_EDITOR=nvim
export PATH="$HOME/.local/bin:$PATH"

alias ls='ls --color=auto'
alias la='ls -a'
alias ll='ls -l'
alias lla='la -l'
alias dots='cd ~/.dotfiles'
alias ds='source ~/.local/share/venvs/datascience/bin/activate'
bindkey -v

# install ruby gems to ~/gems
export GEM_HOME="$HOME/gems"
export PATH="$HOME/gems/bin:$PATH"

source ~/.config/shell/nvim-aliases
# --- History ---
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # share across sessions
setopt HIST_IGNORE_ALL_DUPS   # no duplicates
setopt HIST_REDUCE_BLANKS     # trim whitespace
setopt INC_APPEND_HISTORY     # write immediately

# --- Completion ---
zstyle ':completion:*' menu select                 # arrow-key menu
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' # case-insensitive

lazy_complete() {
    autoload -Uz compinit
    compinit -C
    bindkey -M viins '^I' expand-or-complete
    zle expand-or-complete
}

zle -N lazy_complete
bindkey -M viins '^I' lazy_complete

# --- Plugins (fish-like behavior) ---
PLUGIN_DIR="${ZDOTDIR:-$HOME}/.zsh/plugins"
[[ -f "$PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
    source "$PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -f "$PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
    source "$PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# --- Autosuggestions config ---
ZSH_AUTOSUGGEST_STRATEGY=(history completion)  # try history first, then completion
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'         # gray suggestions (adjust if hard to see)
bindkey '^[[C' forward-char                     # right arrow accepts suggestion (fish-style)
bindkey '^F' forward-word                       # ctrl+f accepts next word

# --- Better history search (ctrl+r) ---
autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey "^[[A" history-beginning-search-backward-end  # up arrow
bindkey "^[[B" history-beginning-search-forward-end   # down arrow

# --- Directory navigation ---
setopt AUTO_CD           # type dirname to cd
setopt AUTO_PUSHD        # cd pushes to stack
setopt PUSHD_IGNORE_DUPS # no duplicates in stack
alias ..='cd ..'
alias ...='cd ../..'

# --- Prompt (simple, fast) ---
setopt PROMPT_SUBST
autoload -Uz add-zsh-hook

update_git_prompt() {
    local dir=$PWD gitdir gitdir_spec head branch

    while [[ $dir != / ]]; do
        if [[ -d $dir/.git ]]; then
            gitdir=$dir/.git
            break
        elif [[ -f $dir/.git ]]; then
            IFS= read -r gitdir_spec < $dir/.git
            gitdir=${gitdir_spec#gitdir: }
            [[ $gitdir != /* ]] && gitdir=$dir/$gitdir
            break
        fi
        dir=${dir:h}
    done

    if [[ -z $gitdir || ! -r $gitdir/HEAD ]]; then
        git_prompt=
        return
    fi

    IFS= read -r head < $gitdir/HEAD
    if [[ $head == 'ref: refs/heads/'* ]]; then
        branch=${head#ref: refs/heads/}
    else
        branch=${head[1,7]}
    fi

    git_prompt=" %F{cyan}(${branch})%f"
}

add-zsh-hook precmd update_git_prompt
PROMPT='%F{blue}%~%f${git_prompt} %# '

# --- Optional: z for directory jumping ---
# Uncomment if you install zoxide: eval "$(zoxide init zsh)"


# Added by Antigravity CLI installer
export PATH="/home/jth/.local/bin:$PATH"
