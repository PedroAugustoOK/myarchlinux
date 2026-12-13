# Visual prompt for interactive Foot sessions. Colors use the terminal palette.
if [[ $- == *i* && ${TERM-} == foot* ]]; then
    PS1='\[\e[90m\]\u@\h  \[\e[1;35m\]\w\[\e[0m\]\n\[\e[35m\]❯\[\e[0m\] '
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
