# ~/.config/zsh/functions/tmux.zsh

tdl() {
  if [[ -z $1 ]]; then
    echo "Usage: tdl <c|cx|codex|other_ai> [<second_ai>]"
    return 1
  fi
  if [[ -z $TMUX ]]; then
    echo "You must start tmux to use tdl."
    return 1
  fi

  local current_dir="$PWD"
  local editor_pane ai_pane ai2_pane
  local ai="$1"
  local ai2="$2"

  editor_pane="$TMUX_PANE"

  tmux rename-window -t "$editor_pane" "${${current_dir:t}}"

  tmux split-window -v -p 15 -t "$editor_pane" -c "$current_dir"

  ai_pane=$(tmux split-window -h -p 30 -t "$editor_pane" -c "$current_dir" -P -F '#{pane_id}')

  if [[ -n $ai2 ]]; then
    ai2_pane=$(tmux split-window -v -t "$ai_pane" -c "$current_dir" -P -F '#{pane_id}')
    tmux send-keys -t "$ai2_pane" "$ai2" C-m
  fi

  tmux send-keys -t "$ai_pane" "$ai" C-m
  tmux send-keys -t "$editor_pane" "$EDITOR ." C-m
  tmux select-pane -t "$editor_pane"
}

tdlm() {
  if [[ -z $1 ]]; then
    echo "Usage: tdlm <c|cx|codex|other_ai> [<second_ai>]"
    return 1
  fi
  if [[ -z $TMUX ]]; then
    echo "You must start tmux to use tdlm."
    return 1
  fi

  local ai="$1"
  local ai2="$2"
  local base_dir="$PWD"
  local first=true

  tmux rename-session "${${base_dir:t}//[.:]/--}"

  local dir dirpath pane_id
  for dir in "$base_dir"/*/; do
    [[ -d $dir ]] || continue
    dirpath="${dir%/}"

    if $first; then
      tmux send-keys -t "$TMUX_PANE" "cd '$dirpath' && tdl $ai $ai2" C-m
      first=false
    else
      pane_id=$(tmux new-window -c "$dirpath" -P -F '#{pane_id}')
      tmux send-keys -t "$pane_id" "tdl $ai $ai2" C-m
    fi
  done
}

tsl() {
  if [[ -z $1 || -z $2 ]]; then
    echo "Usage: tsl <pane_count> <command>"
    return 1
  fi
  if [[ -z $TMUX ]]; then
    echo "You must start tmux to use tsl."
    return 1
  fi

  local count="$1"
  local cmd="$2"
  local current_dir="$PWD"
  local -a panes

  tmux rename-window -t "$TMUX_PANE" "${${current_dir:t}}"

  panes+=("$TMUX_PANE")

  local new_pane split_target
  while (( ${#panes[@]} < count )); do
    split_target="${panes[-1]}"
    new_pane=$(tmux split-window -h -t "$split_target" -c "$current_dir" -P -F '#{pane_id}')
    panes+=("$new_pane")
    tmux select-layout -t "${panes[0]}" tiled
  done

  local pane
  for pane in "${panes[@]}"; do
    tmux send-keys -t "$pane" "$cmd" C-m
  done

  tmux select-pane -t "${panes[0]}"
}
