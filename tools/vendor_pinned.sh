#!/usr/bin/env bash
# Replaces concord/ and plugins/prism_ui/ with the EXACT commits that FlClash pins (tools/cores.txt).
# Run it with:  bash tools/vendor_pinned.sh      (needs git and internet)
set -euo pipefail
cd "$(dirname "$0")/.."
fetch() {   # <dir> <github repo> <commit sha>
  local dir="$1" repo="$2" sha="$3" tmp
  tmp="$(mktemp -d)"
  git init -q "$tmp"
  git -C "$tmp" remote add origin "https://github.com/$repo.git"
  git -C "$tmp" fetch -q --depth 1 origin "$sha"
  git -C "$tmp" -c advice.detachedHead=false checkout -q FETCH_HEAD
  rm -rf "$tmp/.git" "$dir"
  mkdir -p "$(dirname "$dir")"
  mv "$tmp" "$dir"
  echo "$dir -> $repo @ ${sha:0:7}"
}
# read the pins from tools/cores.txt (name repo commit)
while read -r name repo commit; do
  case "$name" in
    concord) fetch concord "$repo" "$commit" ;;
    prism_ui) fetch plugins/prism_ui "$repo" "$commit" ;;
  esac
done < <(grep -v '^[[:space:]]*#' tools/cores.txt | grep -v '^[[:space:]]*$')
