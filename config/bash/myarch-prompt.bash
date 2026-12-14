# Interactive Foot colors follow the active terminal palette.
if [[ $- == *i* && ${TERM-} == foot* && -t 1 ]]; then
    __myarch_prompt_branch() {
        local branch
        branch=$(git --no-optional-locks symbolic-ref --quiet --short HEAD 2>/dev/null) || return 0
        printf '  %s' "$branch"
    }

    if [[ -v NO_COLOR ]]; then
        PS1='\w$(__myarch_prompt_branch)\n❯ '
    else
        PS1='\[\e[35m\]\w\[\e[90m\]$(__myarch_prompt_branch)\[\e[0m\]\n\[\e[35m\]❯\[\e[0m\] '
        # Directories are blue, symlinks cyan, executables green and broken links red.
        if [[ ! -v LS_COLORS ]]; then
            export LS_COLORS='di=34:ln=36:ex=32:or=31:mi=31:so=35:pi=33'
        fi
        if [[ ! -v GREP_COLORS && ! -v GREP_COLOR ]]; then
            export GREP_COLORS='mt=1;34:fn=35:ln=36:bn=36:se=36'
        fi
        alias ls &>/dev/null || alias ls='ls --color=auto'
        alias grep &>/dev/null || alias grep='grep --color=auto'
        alias diff &>/dev/null || alias diff='diff --color=auto'
        alias ip &>/dev/null || alias ip='ip -color=auto'
    fi
fi
