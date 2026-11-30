#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

# A fake upstream: baseline has edited.md, kept.md, and doomed.md. HEAD edits
# the first two, deletes the third, and adds fresh.md and an executable script.
UP="$TMP/upstream"; mkdir -p "$UP/pstack/skills"
git -C "$UP" init -q
printf 'baseline\n' > "$UP/pstack/skills/edited.md"
printf 'one\ntwo\nthree\n' > "$UP/pstack/skills/kept.md"
printf 'goes away\n' > "$UP/pstack/skills/doomed.md"
git -C "$UP" add -A
git -C "$UP" -c user.email=t@t -c user.name=t commit -qm base
BASE=$(git -C "$UP" rev-parse HEAD)
printf 'baseline changed\n' > "$UP/pstack/skills/edited.md"
printf 'one\ntwo\nTHREE\n' > "$UP/pstack/skills/kept.md"
rm "$UP/pstack/skills/doomed.md"
printf 'brand new\n' > "$UP/pstack/skills/fresh.md"
mkdir -p "$UP/pstack/skills/tool"
printf '#!/bin/sh\n' > "$UP/pstack/skills/tool/run.sh"
chmod +x "$UP/pstack/skills/tool/run.sh"
# Enough new files that the diff passes the 40 KB cut and the report passes
# GitHub's PR body limit, the two sizes the weekly job hit.
mkdir -p "$UP/pstack/skills/bulk"
for i in $(seq 1 200); do
  head -c 400 /dev/zero | tr '\0' 'x' > "$UP/pstack/skills/bulk/file-$i.md"
done
git -C "$UP" add -A
git -C "$UP" -c user.email=t@t -c user.name=t commit -qm head

PORT="$TMP/port"; mkdir -p "$PORT/.agents/skills" "$PORT/scripts"
cp "$ROOT/scripts/sync-upstream.sh" "$PORT/scripts/"
printf 'baseline\n' > "$PORT/.agents/skills/edited.md"
printf 'one, rewritten for the port\ntwo\nthree\n' > "$PORT/.agents/skills/kept.md"
printf 'goes away\n' > "$PORT/.agents/skills/doomed.md"
cat > "$PORT/.sync-baseline.json" <<JSON
{ "baseline_sha": "$BASE" }
JSON
git -C "$PORT" init -q
git -C "$PORT" remote add upstream "$UP"
git -C "$PORT" add -A
git -C "$PORT" -c user.email=t@t -c user.name=t commit -qm port

# The script fetches upstream/main; the fake upstream's branch may be master.
git -C "$UP" branch -M main 2>/dev/null || true

( cd "$PORT" && ./scripts/sync-upstream.sh --dry-run >/dev/null )
REPORT="$PORT/sync-report.md"
BODY="$PORT/sync-pr-body.md"

BEFORE_BRANCH=$(git -C "$PORT" branch --show-current)
( cd "$PORT" && ./scripts/sync-upstream.sh >/dev/null )
AFTER_BRANCH=$(git -C "$PORT" branch --show-current)
[ "$BEFORE_BRANCH" = "$AFTER_BRANCH" ] || { echo "FAIL default mode changed the current branch"; exit 1; }

fail=0
check() { if grep -q "$2" "$REPORT"; then echo "  ok   $1"; else echo "  FAIL $1"; fail=1; fi; }

echo "sync-upstream report classification:"
check "upstream delete is called a delete"        'skills/doomed.md` — \*\*upstream DELETED this file\*\*'
check "upstream add is called new"                'skills/fresh.md` — \*\*new upstream file\*\*'
check "ordinary edit still classifies mechanical" 'skills/edited.md` — identical to upstream at baseline'
check "portable catalog is included"              '\.agents/skills/edited.md` — identical to upstream at baseline'
if grep -A0 'doomed.md' "$REPORT" | grep -q 'apply the hunk'; then
  echo "  FAIL deletion still reads as 'apply the hunk'"; fail=1
else
  echo "  ok   deletion never reads as 'apply the hunk'"
fi
check "report reaches its footer past a 40 KB diff" '^_Diff truncated at 40 KB'
if [ "$(wc -c < "$BODY")" -le 65536 ] && grep -q 'longer than a PR body allows' "$BODY"; then
  echo "  ok   PR body fits GitHub's limit and says where the rest is"
else
  echo "  FAIL PR body is missing, too long, or does not point at the full report"; fail=1
fi

APPLY_OUT=$(cd "$PORT" && ./scripts/sync-upstream.sh --apply)
HEAD=$(git -C "$UP" rev-parse HEAD)
applied() { if eval "$2"; then echo "  ok   $1"; else echo "  FAIL $1"; fail=1; fi; }
echo "sync-upstream --apply:"
applied "an upstream edit merges with a port rewrite" '[ "$(cat "$PORT/.agents/skills/kept.md")" = "$(printf "one, rewritten for the port\ntwo\nTHREE")" ]'
applied "an unchanged file takes the upstream edit" '[ "$(cat "$PORT/.agents/skills/edited.md")" = "baseline changed" ]'
applied "an upstream delete removes the file"      '[ ! -e "$PORT/.agents/skills/doomed.md" ]'
applied "an upstream add copies the file"          '[ "$(cat "$PORT/.agents/skills/fresh.md")" = "brand new" ]'
applied "an added script stays executable"        '[ -x "$PORT/.agents/skills/tool/run.sh" ]'
applied "the baseline moves to upstream HEAD"      'grep -q "\"baseline_sha\": \"$HEAD\"" "$PORT/.sync-baseline.json"'
applied "a clean merge reports no conflicts"       'grep -q "^0 files have conflict markers" <<< "$APPLY_OUT"'

[ "$fail" -eq 0 ] && echo "PASS" || { echo "FAIL"; exit 1; }
