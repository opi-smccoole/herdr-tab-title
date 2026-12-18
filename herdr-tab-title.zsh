# Herdr tab titles like cmux: the tab shows the shell's directory at the prompt
# and the command while one runs. Source from ~/.zshrc; does nothing outside Herdr.
# Leaves alone any tab you named yourself (label not empty, not the default
# number, and not the last name this hook gave it). Needs jq.

[[ -n $HERDR_ENV && -n $HERDR_PANE_ID ]] && (( $+commands[herdr] && $+commands[jq] )) || return 0

typeset -gi HERDR_TAB_TITLE_MAX=${HERDR_TAB_TITLE_MAX:-32}
typeset -g _htt_state=${XDG_STATE_HOME:-$HOME/.local/state}/herdr-tab-titles

_htt_set() {
  emulate -L zsh
  local want=$1 tab label state
  # Ask for the pane's tab each time: a pane moved to another tab keeps its old HERDR_TAB_ID.
  tab=$(herdr pane get "$HERDR_PANE_ID" 2>/dev/null | jq -r '.result.pane.tab_id // empty') || return
  [[ -n $tab ]] || return
  label=$(herdr tab get "$tab" 2>/dev/null | jq -r '.result.tab.label // empty')
  state=$_htt_state/${HERDR_SESSION:-default}-${tab//[^A-Za-z0-9_-]/_}
  [[ $label == $want ]] && return
  if [[ -n $label && $label != <-> ]]; then
    [[ -r $state && $label == "$(<$state)" ]] || return   # named by hand: keep it
  fi
  herdr tab rename "$tab" "$want" >/dev/null 2>&1 || return
  mkdir -p $_htt_state && print -r -- "$want" >| $state
}

_htt_fit() {
  emulate -L zsh
  local s=$1 max=$HERDR_TAB_TITLE_MAX
  if (( ${#s} > max )); then
    if [[ $2 == path ]]; then s="…${s[-(max-1),-1]}"; else s="${s[1,max-1]}…"; fi
  fi
  print -r -- "$s"
}

_htt_precmd() { _htt_set "$(_htt_fit "${(%):-%~}" path)" }
_htt_preexec() {
  emulate -L zsh
  local cmd=${1//[[:cntrl:]]/ }
  _htt_set "$(_htt_fit "$cmd")"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _htt_precmd
add-zsh-hook preexec _htt_preexec
