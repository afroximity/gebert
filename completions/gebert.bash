# bash tamamlama — gebert
_gebert() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD-1]}"

  case "$prev" in
    -p|--port|-t|--grace) COMPREPLY=(); return ;;
  esac

  case "$cur" in
    -*)
      COMPREPLY=( $(compgen -W "-y --yes -l --list -n --dry-run -9 --hard \
        -a --all -p --port -f --force -s --self -t --grace -h --help -V --version" -- "$cur") )
      return ;;
  esac

  local names
  names="$(ps -A -o comm= 2>/dev/null | sed 's#.*/##' | sort -u | tr '\n' ' ')"
  COMPREPLY=( $(compgen -W "$names" -- "$cur") )
}
complete -F _gebert gebert
