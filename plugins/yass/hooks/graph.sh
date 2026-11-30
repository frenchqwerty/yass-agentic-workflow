#!/usr/bin/env bash
# Wraps graphify's own guard instead of `graphify claude install`, which writes an absolute binary path into the committed settings.
proj="${CLAUDE_PROJECT_DIR:-$PWD}"
command -v graphify >/dev/null 2>&1 || exit 0
[[ -f $proj/graphify-out/graph.json ]] || exit 0
grep -qs '^<!-- yass:begin' "$proj/CLAUDE.md" || exit 0
cd "$proj" || exit 0

case ${1:-} in
  search|read) exec graphify hook-guard "$1" ;;
  session)
    in="$(cat)"
    (graphify update . </dev/null >/dev/null 2>&1 &)
    graphify hook-guard compact <<<"$in"
    ;;
esac
exit 0
