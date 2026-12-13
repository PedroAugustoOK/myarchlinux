# Minimal interactive Foot prompt. Colors follow the active terminal palette.
if [[ $- == *i* && ${TERM-} == foot* ]]; then
    __myarch_prompt_branch() {
        local branch
        branch=$(git --no-optional-locks symbolic-ref --quiet --short HEAD 2>/dev/null) || return 0
        printf '  %s' "$branch"
    }

    PS1='\[\e[35m\]\w\[\e[90m\]$(__myarch_prompt_branch)\[\e[0m\]\n\[\e[35m\]❯\[\e[0m\] '
fi
