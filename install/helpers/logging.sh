cuore_log_to_stdout() {
  [[ ${CUORE_LOG_TO_STDOUT:-} == "1" || -z ${CUORE_INSTALL_LOG_FILE:-} ]]
}

cuore_log_line() {
  if cuore_log_to_stdout; then
    echo "$1"
  else
    echo "$1" >>"$CUORE_INSTALL_LOG_FILE"
  fi
}

start_install_log() {
  if ! cuore_log_to_stdout; then
    mkdir -p "$(dirname "$CUORE_INSTALL_LOG_FILE")"
    touch "$CUORE_INSTALL_LOG_FILE"
    chmod 666 "$CUORE_INSTALL_LOG_FILE" 2>/dev/null || true
  fi

  export CUORE_START_TIME="${CUORE_START_TIME:-$(date '+%Y-%m-%d %H:%M:%S')}"
  export CUORE_START_EPOCH="${CUORE_START_EPOCH:-$(date +%s)}"

  cuore_log_line "=== Cuore Setup Started: $CUORE_START_TIME ==="
}

stop_install_log() {
  local end_time end_epoch duration mins secs
  end_time=$(date '+%Y-%m-%d %H:%M:%S')
  end_epoch=$(date +%s)

  cuore_log_line "=== Cuore Setup Completed: $end_time ==="

  if [[ -n ${CUORE_START_EPOCH:-} ]]; then
    duration=$((end_epoch - CUORE_START_EPOCH))
    mins=$((duration / 60))
    secs=$((duration % 60))
    cuore_log_line "Cuore setup: ${mins}m ${secs}s"
  fi
}

run_logged() {
  local script="$1"
  local exit_code errexit_was_set=0

  cuore_log_line "[$(date '+%Y-%m-%d %H:%M:%S')] Starting: $script"

  case $- in
    *e*)
      errexit_was_set=1
      set +e
      ;;
  esac

  local runner=(bash -eE)
  if [[ ${CUORE_INSTALL_DEBUG:-} == "1" ]]; then
    runner=(bash -x -eE)
  fi

  if cuore_log_to_stdout; then
    PS4='+ ${BASH_SOURCE[0]##*/}:${LINENO}:${FUNCNAME[0]:-main}: ' \
      "${runner[@]}" -c 'source "$1"' bash "$script" </dev/null 2>&1
  else
    PS4='+ ${BASH_SOURCE[0]##*/}:${LINENO}:${FUNCNAME[0]:-main}: ' \
      "${runner[@]}" -c 'source "$1"' bash "$script" </dev/null >>"$CUORE_INSTALL_LOG_FILE" 2>&1
  fi

  exit_code=$?
  (( errexit_was_set )) && set -e

  if (( exit_code == 0 )); then
    cuore_log_line "[$(date '+%Y-%m-%d %H:%M:%S')] Completed: $script"
  else
    cuore_log_line "[$(date '+%Y-%m-%d %H:%M:%S')] Failed: $script (exit code: $exit_code)"
  fi

  return $exit_code
}
