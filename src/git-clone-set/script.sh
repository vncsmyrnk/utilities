#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE_PATH="$HOME/.gitrepos"
TARGET_BASE_PATH="${TARGET_BASE_PATH:-"$HOME"}"

usage() {
  echo "usage: ${UTILITIES_SCRIPT_NAME:-$0} [options]... [FILE]..."
  echo
  echo "clones git REPO at TARGET path:"
  echo "  git@domain:repo#branch@target"
  echo "  git@domain:repo@target (default branch)"
  echo "  git@domain:repo (default branch & target as the repo name at BASE PATH e.i. $TARGET_BASE_PATH)"
  echo
  echo "if no FILE is set, config is read from \$HOME/.gitrepos"
  echo
  echo "options:"
  column -t -s '|' < <(
    cat <<EOF
|-p,--base-path|override the base path for the relative target paths
|-o,--origin|the parent name to be set as the "origin" remote as any other is set as "upstream" (e.g. "parent/repo" with "-o other" -> remote "origin" as "other" and "upstream" as "parent")
EOF
  )
}

read_repo_entries() {
  if [[ -z "$*" ]] && [[ ! -f "$CONFIG_FILE_PATH" ]]; then
    echo "no FILE was found." >&2
    return 1
  fi
  awk 'match($0, /^git@([a-zA-Z0-9.-]+):([a-zA-Z0-9\-]+\/[a-zA-Z0-9\-]+)(#[a-zA-Z0-9\-]+)?(@[a-zA-Z0-9/~-]+)?$/, m) {
    sub(/^#/, "", m[3])
    sub(/^@/, "", m[4])
    print m[1] "|" m[2] "|" m[3] "|" m[4]
  }' <(
    if [[ -n "$*" ]]; then
      exec cat "$*"
    fi
    exec cat "$CONFIG_FILE_PATH"
  )
}

user_origin=
while [[ $# -gt 0 ]]; do
  case $1 in
  -p | --base-path)
    TARGET_BASE_PATH="$2"
    shift 2
    ;;
  -o | --origin)
    user_origin="$2"
    shift 2
    ;;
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

entries=$(read_repo_entries "$@")
while IFS='|' read -r domain repo branch target; do
  repo_name="$(cut -d'/' -f2 <<<"$repo")"
  if [[ -z "$target" ]]; then
    target="$repo_name"
  fi
  repo_parent=${repo/%\/$repo_name/}

  if [[ ! "$target" =~ ^(\/|~) ]]; then
    target="$TARGET_BASE_PATH/$target"
  fi
  target="${target/\~/$HOME}"

  if [[ -d "${target}" ]]; then
    continue
  fi

  git_clone_argv=("git@$domain:$repo" "$target")
  if [[ -n "$branch" ]]; then
    git_clone_argv+=(--branch "$branch")
  fi

  (
    set -x
    git clone "${git_clone_argv[@]}"
  )

  if [[ "$repo_parent" != "$user_origin" ]]; then
    (
      set -x
      git -C "$target" remote rename origin upstream
      git -C "$target" remote add origin "git@$domain:$user_origin/$repo_name"
    )
  fi
done <<<"$entries"
