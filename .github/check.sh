#!/bin/sh
# Run after committing, before a push: the repo stays content-only, and the "README Refreshed <Mon YYYY>"
# badge (URL and alt) matches the month README.md was last committed.
set -eu
cd "$(dirname "$0")/.."
export LC_ALL=C
fail() { printf 'check: %s\n' "$*" >&2; exit 1; }
bad=$(git ls-files | grep -E '(^|/)(package\.json|package-lock\.json|bun\.lockb?|pnpm-lock\.yaml|yarn\.lock|Makefile|tsconfig[^/]*\.json|(vite|webpack|rollup|esbuild|biome)\.config\.[a-z]+|node_modules/.*)$|^(src|docs)/' || true)
[ -z "$bad" ] || fail "content-only repo, remove: $bad"
month() { git log -1 --format=%cd --date=format:"$1" -- README.md; }
short=$(month '%b %Y')
url=$(grep -o 'README-Refreshed%20[A-Za-z]*%20[0-9]*' README.md | sed 's/.*Refreshed%20//; s/%20/ /' || true)
[ "$url" = "$short" ] || fail "badge says '$url', README.md last changed in '$short'"
alt="README refreshed in $(month '%B %Y')"
grep -q "alt=\"$alt\"" README.md || fail "badge alt must say '$alt'"
echo ok
