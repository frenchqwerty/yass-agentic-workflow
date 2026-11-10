#!/usr/bin/env bash
# PostToolUse(Edit|Write|MultiEdit) sensor, yass projects only: reports comment lines the edit added to code.
# Exit 2 feeds stderr back to the model; the edit itself is kept.
set -u
in="$(cat)"
proj="${CLAUDE_PROJECT_DIR:-$PWD}"
grep -qs 'yass:begin' "$proj/CLAUDE.md" || exit 0
command -v jq >/dev/null 2>&1 || exit 0

file="$(jq -r '.tool_input.file_path // empty' <<<"$in")"
case "$file" in
  */vendor/*|*/node_modules/*|*/storage/*|*/bootstrap/cache/*) exit 0 ;;
  *.php|*.js|*.mjs|*.cjs|*.ts|*.jsx|*.tsx|*.vue|*.svelte|*.css|*.scss|*.html|*.py|*.rb|*.go|*.rs|*.sh) ;;
  *) exit 0 ;;
esac

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
jq -r '[.tool_input.content, .tool_input.new_string, (.tool_input.edits[]?.new_string)] | map(select(. != null)) | join("\n")' <<<"$in" > "$tmp/new"
jq -r '[.tool_input.old_string, (.tool_input.edits[]?.old_string)] | map(select(. != null)) | join("\n")' <<<"$in" > "$tmp/old"

added="$(awk 'NR==FNR { old[$0]=1; next } !($0 in old)' "$tmp/old" "$tmp/new" \
  | grep -E -e '^[[:space:]]*(//|/\*|\*([[:space:]]|$)|#([[:space:]]|$)|\{\{--|<!--)' -e '[;{}),][[:space:]]+//[[:space:]]' \
  | grep -vE '@[a-zA-Z-]+|eslint-|prettier-ignore|phpcs:|noqa|type: ignore|istanbul|c8 |biome-ignore|SPDX|^[[:space:]]*(/\*\*|\*/|\*)[[:space:]]*$' \
  || true)"
[[ -z $added ]] && exit 0

n="$(grep -c '' <<<"$added")"
{
  echo "yass comment sensor: $n comment line(s) added to ${file#"$proj"/}:"
  head -n 5 <<<"$added" | sed 's/^[[:space:]]*/  /'
  echo "Make the code say it: rename, extract a well-named method, or delete."
  echo "Keep only a non-obvious why (workaround, invariant, external constraint) or tool annotations (@param generics, @phpstan-ignore + reason)."
} >&2
exit 2
