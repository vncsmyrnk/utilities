#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: ${UTILITIES_SCRIPT_NAME:-$0} [FILE]..."
  echo
  echo "when no FILE is set, read from STDIN."
}

while [[ $# -gt 0 ]]; do
  case $1 in
  -h | --help)
    usage
    exit 0
    ;;
  --)
    shift
    break
    ;;
  *)
    break
    ;;
  esac
done

(
  if [[ $# -gt 0 ]]; then
    exec cat "$@"
  fi
  exec cat
) |
  while read -r jwt; do
    payload=$(
      cut -d'.' -f2 <<<"$jwt"
    )
    decoded_payload=$(
      base64 -d <<<"$payload"
    )
    jq <<<"$decoded_payload"
  done
