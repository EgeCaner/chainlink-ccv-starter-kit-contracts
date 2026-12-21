#!/usr/bin/env bash
# =============================================================================
#  lane-parity-check.sh — CI wrapper around LaneParityCheck.s.sol.
#
#  Runs the three legs and aggregates:
#     0  clean        — config parity and both chains agree with the lane config
#     1  mismatch     — at least one leg emitted DRIFT_DETECTED, whatever the others did
#     2  rpc-unavail  — no leg emitted DRIFT_DETECTED and at least one failed without it
#
#  The last line names the legs that failed without emitting the marker.
#
#  Usage: script/governance/lane-parity-check.sh <laneName> <sourceRpcUrl> <destRpcUrl>
# =============================================================================
set -uo pipefail

LANE="${1:?usage: lane-parity-check.sh <laneName> <sourceRpcUrl> <destRpcUrl>}"
SOURCE_RPC="${2:?usage: lane-parity-check.sh <laneName> <sourceRpcUrl> <destRpcUrl>}"
DEST_RPC="${3:?usage: lane-parity-check.sh <laneName> <sourceRpcUrl> <destRpcUrl>}"

SCRIPT="script/governance/LaneParityCheck.s.sol"
DRIFT=0
UNFINISHED_LEGS=""

run_leg() {
  local leg="$1" banner="$2" sig="$3"
  shift 3
  echo "== [lane-parity-check] leg $leg $banner =="
  local out
  out="$(forge script "$SCRIPT" --sig "$sig" "$LANE" "$@" 2>&1)"
  local code=$?
  echo "$out"
  [ $code -eq 0 ] && return 0
  if echo "$out" | grep -q "DRIFT_DETECTED"; then
    DRIFT=1
  else
    UNFINISHED_LEGS="$UNFINISHED_LEGS $leg"
  fi
}

run_leg 1/3 "runConfig: config files only, no RPC" 'runConfig(string)'
run_leg 2/3 "runSource: source chain via SOURCE_RPC" 'runSource(string)' --rpc-url "$SOURCE_RPC"
run_leg 3/3 "runDest: dest chain via DEST_RPC" 'runDest(string)' --rpc-url "$DEST_RPC"

if [ -n "$UNFINISHED_LEGS" ]; then
  echo "[lane-parity-check] INCOMPLETE: did not finish: leg$UNFINISHED_LEGS"
fi

if [ "$DRIFT" -eq 1 ]; then
  exit 1
fi
if [ -n "$UNFINISHED_LEGS" ]; then
  exit 2
fi
exit 0
