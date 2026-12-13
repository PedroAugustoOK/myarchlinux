# Visual prompt for interactive Foot sessions. Colors use the terminal palette.
if [[ $- == *i* && ${TERM-} == foot* ]]; then
    if [[ ${MYARCH_FOOT_MINFLAIR_PREVIEW-} == 1 ]]; then
        # Expand the Git label once per prompt without evaluating branch names as shell code.
        __myarch_preview_git() {
            local branch
            branch=$(git --no-optional-locks symbolic-ref --quiet --short HEAD 2>/dev/null) || return 0
            printf '󰘬 %.13s' "$branch"
        }
        PS1='\[\e[35m\]\[\e[30;45m\]\u\[\e[0;35m\]  󰜥 \[\e[30;45m\]󰉋 \w\[\e[0;35m\] $(__myarch_preview_git)\[\e[0m\]\n\[\e[1;35m\]\[\e[0m\] '
    else
        PS1='\[\e[90m\]\u@\h  \[\e[1;35m\]\w\[\e[0m\]\n\[\e[35m\]❯\[\e[0m\] '
    fi
    if [[ -t 1 ]]; then
        # Draw once before Readline starts; no input is consumed during the effect.
        for myarch_prompt_line in '━━' '━━━━━━' '━━━━━━━━━━' '━━━━━━━━━━━━━━'; do
            printf '\r\033[2K\033[35m%s\033[0m' "$myarch_prompt_line"
            if [[ $myarch_prompt_line != '━━━━━━━━━━━━━━' ]]; then
                sleep 0.025
            fi
        done
        printf '\n'
        unset myarch_prompt_line
    fi
fi
