# Keep useful, shared Bash history.
HISTCONTROL="ignoreboth:erasedups"
HISTSIZE=10000
HISTFILESIZE=20000
HISTTIMEFORMAT='%F %T  '
HISTIGNORE='&:[ ]*:exit:clear:history'
shopt -s histappend

# Save new commands before displaying the next prompt.
PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
