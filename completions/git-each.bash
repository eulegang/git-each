# bash completion for git-each

_git_each_format_codes=(
  '%c' '%C' '%s' '%o' '%e' '%S' '%F' '%O' '%E' '%n' '%(' '%)' '%%'
)

_git_each_complete_git_commands() {
  if declare -F __git_compute_all_commands >/dev/null && declare -F __gitcomp >/dev/null; then
    __git_compute_all_commands
    __gitcomp "$__git_all_commands"
  else
    COMPREPLY=( $(compgen -W "$(git help -a 2>/dev/null | awk '
      /^[[:space:]]+[a-zA-Z0-9][a-zA-Z0-9-]+[[:space:]]/ { print $1 }
    ' | sort -u)" -- "$cur") )
  fi
}

_git_each_complete_command() {
  if (( system_command )); then
    COMPREPLY=( $(compgen -c -- "$cur") )
  else
    _git_each_complete_git_commands
  fi
}

_git_each() {
  local cur prev words cword

  if declare -F _init_completion >/dev/null; then
    _init_completion || return
  else
    COMPREPLY=()
    words=("${COMP_WORDS[@]}")
    cword=$COMP_CWORD
    cur=${COMP_WORDS[COMP_CWORD]}
    prev=${COMP_WORDS[COMP_CWORD-1]}
  fi

  local options='-h --help -V --version -d --directory -s --system -D --discover -j --jobs -f --format -F --file -I --interpreter --'
  local i word skip_next=0 command_start=-1 system_command=0

  for (( i = 1; i < cword; i++ )); do
    word=${words[i]}

    if (( skip_next )); then
      skip_next=0
      continue
    fi

    case $word in
      --)
        command_start=$((i + 1))
        break
        ;;
      -s|--system)
        system_command=1
        ;;
      -d|--directory|-j|--jobs|-f|--format|-F|--file|-I|--interpreter)
        skip_next=1
        ;;
      -*)
        ;;
      *)
        command_start=$i
        break
        ;;
    esac
  done

  case $prev in
    -d|--directory)
      COMPREPLY=( $(compgen -d -- "$cur") )
      return
      ;;
    -F|--file)
      COMPREPLY=( $(compgen -f -- "$cur") )
      return
      ;;
    -I|--interpreter)
      COMPREPLY=( $(compgen -c -- "$cur") )
      return
      ;;
    -f|--format)
      COMPREPLY=( $(compgen -W "${_git_each_format_codes[*]}" -- "$cur") )
      return
      ;;
    -j|--jobs)
      COMPREPLY=()
      return
      ;;
  esac

  if (( command_start >= 0 )); then
    if (( cword == command_start )); then
      _git_each_complete_command
    else
      COMPREPLY=( $(compgen -f -- "$cur") )
    fi
    return
  fi

  if [[ $cur == -* ]]; then
    COMPREPLY=( $(compgen -W "$options" -- "$cur") )
  else
    _git_each_complete_command
  fi
}

complete -F _git_each git-each
