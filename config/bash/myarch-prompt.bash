# Visual prompt for interactive Foot sessions. Colors use the terminal palette.
if [[ $- == *i* && ${TERM-} == foot* ]]; then
    PS1='\[\e[90m\]\u@\h  \[\e[1;35m\]\w\[\e[0m\]\n\[\e[35m\]❯\[\e[0m\] '
fi
