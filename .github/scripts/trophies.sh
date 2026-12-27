#!/usr/bin/env bash
# Saves the profile trophies into the repo. If every host is down, the last good copy stays.
set -uo pipefail
hosts=(
  https://trophy.ryglcloud.net
  https://github-profile-trophy-alpha.vercel.app
)
query='username=Dineth2006&no-frame=true&no-bg=true&column=4&margin-w=8&rank=-%3F'

save() { # theme, output file
  local tmp host
  tmp=$(mktemp)
  for host in "${hosts[@]}"; do
    if curl -fsSL -m 40 --retry 2 -o "$tmp" "$host/?$query&theme=$1" \
      && grep -q '<svg' "$tmp" && grep -q 'Commits' "$tmp" && ! grep -qi '<script' "$tmp"; then
      cat "$tmp" > "$2"; rm -f "$tmp"; echo "$2 from $host"; return 0
    fi
  done
  rm -f "$tmp"; echo "::warning::No trophy host answered, keeping the old $2"
}

save darkhub assets/trophies-dark.svg
save flat assets/trophies-light.svg
