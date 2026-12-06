#!/usr/bin/env bash
set -eou pipefail

usage() {
  echo "usage: ${UTILITIES_SCRIPT_NAME:-$0} [options]... <name> <size>"
  echo
  echo "creates a new encrypted container and formats it using cryptsetup."
  echo
  echo "options:"
  column -t -s '|' < <(
    cat <<EOF
|--filesystem|the filesystem to format the container (e.g. ext4)
EOF
  )
}

filesystem="ext4"
while [[ $# -gt 0 ]]; do
  case $1 in
  --filesystem)
    filesystem="$2"
    shift 2
    ;;
  --filesystem=*)
    filesystem="${1#*=}"
    shift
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

if [[ "$filesystem" != "ext4" ]]; then
  echo "unsupported filesystem." >&2
  exit 1
fi

name="${1:-}"
size="${2:-}"
if [[ -z "$name" ]] || [[ -z "$size" ]]; then
  usage >&2
  exit 1
fi

username=$(whoami)
src="$DATA_PATH/$1.img"
if [[ -f "$src" ]]; then
  echo "a container with that name already exists." >&2
  exit 1
fi

tmp_container_name="container-$(date +'%Y%m%d%H%M%S')"

(
  set -x
  fallocate -l "$size" "$src"
  sudo cryptsetup luksFormat "$src"

  sudo cryptsetup luksOpen "$src" "$tmp_container_name"
  sudo mkfs.ext4 "/dev/mapper/$tmp_container_name"

  sudo mount "/dev/mapper/$tmp_container_name" /mnt
  sudo chown -R "$username:$username" /mnt
  sudo umount /mnt

  sudo cryptsetup luksClose "$tmp_container_name"
)
