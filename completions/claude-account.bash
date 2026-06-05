# bash completion for claude-account
_claude_account(){
  local cur prev store accounts
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD-1]}"
  store="$HOME/.claude/accounts"
  accounts=""
  [ -d "$store" ] && accounts="$(cd "$store" && ls -1 *.json 2>/dev/null | sed 's/\.json$//')"

  if [ "$COMP_CWORD" -eq 1 ]; then
    COMPREPLY=( $(compgen -W "save list whoami $accounts" -- "$cur") )
  elif [ "$COMP_CWORD" -eq 2 ] && [ "$prev" = "save" ]; then
    COMPREPLY=( $(compgen -W "$accounts" -- "$cur") )
  fi
}
complete -F _claude_account claude-account
