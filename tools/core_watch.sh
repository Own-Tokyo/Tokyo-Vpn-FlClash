#!/usr/bin/env bash
# Weekly: for each source in tools/cores.txt, look at upstream's default branch and open (or update) one issue
# listing the ones that moved. Run with:  bash tools/core_watch.sh
set -euo pipefail
cd "$(dirname "$0")/.."
body=""
while read -r name repo commit; do
  case "$name" in ''|'#'*) continue ;; esac
  head="$(gh api "repos/$repo/commits?per_page=1" --jq '.[0].sha' 2>/dev/null || true)"
  [ -n "$head" ] || { echo "could not read $repo"; continue; }
  case "$head" in "$commit"*) echo "$name: up to date"; continue ;; esac
  echo "$name: moved ($head)"
  body+="- **$name** ($repo): copied \`${commit:0:7}\`, upstream is now \`${head:0:7}\` (https://github.com/$repo/compare/${commit}...${head:0:12})"$'\n'
done < tools/cores.txt
[ -n "$body" ] || { echo "Nothing moved."; exit 0; }
title="Upstream sources have new commits"
note=$'These sources are copied into the repository. Review the changes, copy them in, run the test APK workflow, then update tools/cores.txt.\n\n'
existing="$(gh issue list --state open --search "\"$title\" in:title" --json number --jq '.[0].number' || true)"
if [ -n "$existing" ]; then gh issue edit "$existing" --body "$note$body"; else gh issue create --title "$title" --body "$note$body"; fi
