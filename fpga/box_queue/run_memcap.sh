#!/usr/bin/env bash
# Run a command under a hard RSS+swap cap on its process tree.
# Linux does not enforce RLIMIT_RSS; ulimit -v caps virtual size, and Yosys
# may reserve a large VSZ even for small designs. This watchdog sums
# VmRSS+VmSwap of the tree and sends TERM, then KILL, if the cap is exceeded.
#
# Usage: run_memcap.sh [CAP_KIB] command...
# Default cap is 9 GiB (9437184 KiB). Exit 152 means the cap fired.
# A stamp file MEMCAP_STAMP (if set) is written on a cap kill.
set -u
CAP_KIB=${1:-}
if [[ "${CAP_KIB}" =~ ^[0-9]+$ ]]; then
  shift
else
  CAP_KIB=${MEMCAP_KIB:-9437184}
fi
if [ "$#" -lt 1 ]; then
  echo "usage: run_memcap.sh [CAP_KIB] command..." >&2
  exit 2
fi

tree_kib() {
  local root=$1 sum=0 p rss swap
  # Descendants via /proc walk (cheap, no ps).
  local stack=("$root")
  local seen=":$root:"
  while [ "${#stack[@]}" -gt 0 ]; do
    p=${stack[-1]}
    unset 'stack[-1]'
    if [ -f "/proc/$p/status" ]; then
      rss=$(awk '/^VmRSS:/{print $2}' "/proc/$p/status" 2>/dev/null || echo 0)
      swap=$(awk '/^VmSwap:/{print $2}' "/proc/$p/status" 2>/dev/null || echo 0)
      sum=$((sum + ${rss:-0} + ${swap:-0}))
    fi
    if [ -f "/proc/$p/task/$p/children" ]; then
      for c in $(cat "/proc/$p/task/$p/children" 2>/dev/null); do
        case "$seen" in
          *":$c:"*) ;;
          *) seen="$seen$c:"; stack+=("$c") ;;
        esac
      done
    fi
  done
  echo "$sum"
}

# Stay in the caller's process group so the queue can reap this tree with
# kill -- -$pgid. Do not setsid here: a new session survives `timeout` and
# the queue's TERM (that is how combo_literal left yosys-abc running).
"$@" &
CMD_PID=$!
# Virtual-size backstop well above 9 GiB: Yosys can reserve a large VSZ
# even when RSS is modest, so a 9 GiB RLIMIT_AS would kill healthy jobs.
# 24 GiB still stops an unbounded mapping storm if the 1s watchdog lags.
AS_KIB=${MEMCAP_AS_KIB:-25165824}
if command -v prlimit >/dev/null 2>&1; then
  prlimit --as=$((AS_KIB * 1024)) --pid "$CMD_PID" 2>/dev/null || true
fi

# Collect pid + descendants from /proc (same walk as tree_kib).
tree_pids() {
  local root=$1 p
  local stack=("$root")
  local seen=":$root:"
  local out="$root"
  while [ "${#stack[@]}" -gt 0 ]; do
    p=${stack[-1]}
    unset 'stack[-1]'
    if [ -f "/proc/$p/task/$p/children" ]; then
      for c in $(cat "/proc/$p/task/$p/children" 2>/dev/null); do
        case "$seen" in
          *":$c:"*) ;;
          *) seen="$seen$c:"; stack+=("$c"); out="$out $c" ;;
        esac
      done
    fi
  done
  echo "$out"
}

kill_tree() {
  local sig=$1 root=$2 p pgid
  # Prefer the command's process group when it is a dedicated leader,
  # but never signal our own (queue/driver) group by mistake.
  pgid=$(awk '/^NSpgid:/{print $2; exit} /^Pgid:/{print $2; exit}' "/proc/$root/status" 2>/dev/null || true)
  if [ -n "${pgid:-}" ] && [ "$pgid" = "$root" ]; then
    kill -s "$sig" -- "-$pgid" 2>/dev/null || true
    return
  fi
  for p in $(tree_pids "$root"); do
    kill -s "$sig" "$p" 2>/dev/null || true
  done
}

fired=0
while kill -0 "$CMD_PID" 2>/dev/null; do
  used=$(tree_kib "$CMD_PID")
  if [ "${used:-0}" -gt "$CAP_KIB" ]; then
    echo "run_memcap: tree RSS+swap ${used} KiB exceeded cap ${CAP_KIB} KiB; sending TERM to tree of $CMD_PID" >&2
    if [ -n "${MEMCAP_STAMP:-}" ]; then
      mkdir -p "$(dirname "$MEMCAP_STAMP")"
      echo "cap_kib=$CAP_KIB used_kib=$used pid=$CMD_PID" > "$MEMCAP_STAMP"
    fi
    fired=1
    kill_tree TERM "$CMD_PID"
    sleep 2
    if kill -0 "$CMD_PID" 2>/dev/null; then
      kill_tree KILL "$CMD_PID"
    fi
    break
  fi
  sleep 1
done
wait "$CMD_PID"
rc=$?
if [ "$fired" -eq 1 ]; then
  exit 152
fi
exit "$rc"
