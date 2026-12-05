#!/usr/bin/env bash
# PostToolUse(Edit|Write|MultiEdit) sensor, yass projects only: reports comment lines the edit added to code.
# Exit 2 feeds stderr back to the model; the edit itself is kept.
set -u
in="$(cat)"
proj="${CLAUDE_PROJECT_DIR:-$PWD}"
grep -qs '^<!-- yass:begin' "$proj/CLAUDE.md" || exit 0
command -v jq >/dev/null 2>&1 || exit 0

file="$(jq -r '.tool_input.file_path // empty' <<<"$in")"
case "$file" in
  */vendor/*|*/node_modules/*|*/storage/*|*/bootstrap/cache/*) exit 0 ;;
  *.php|*.js|*.mjs|*.cjs|*.ts|*.jsx|*.tsx|*.vue|*.svelte|*.css|*.scss|*.html|*.py|*.rb|*.go|*.rs|*.sh) ;;
  *) exit 0 ;;
esac

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
# The patch holds only what changed; a new file has none, so its whole content counts.
hunks='[.tool_response | objects | .structuredPatch | arrays | .[].lines[]]'
jq -r "$hunks"' as $h | if ($h | length) > 0 then [$h[] | select(startswith("+")) | .[1:]]
  else [.tool_input.content, .tool_input.new_string, (.tool_input.edits[]?.new_string)] | map(select(. != null)) end | join("\n")' <<<"$in" > "$tmp/new"
jq -r "$hunks"' as $h | if ($h | length) > 0 then [$h[] | select(startswith("-")) | .[1:]]
  else [.tool_input.old_string, (.tool_input.edits[]?.old_string)] | map(select(. != null)) end | join("\n")' <<<"$in" > "$tmp/old"

star='|\*([[:space:]]|$)'
case "$file" in *.css|*.scss) star='' ;; esac
tags='param|returns?|var|type|typedef|template[a-z-]*|throws|extends|implements|mixin|use|property[a-z-]*|method|deprecated|internal|api|see|inheritDoc|test|group|dataProvider|covers[A-Za-z]*|codeCoverageIgnore[A-Za-z]*|(phpstan|psalm|phan)-[a-z-]+|ts-(ignore|expect-error|nocheck|check)|vite-ignore|jsx[A-Za-z]*|formatter|license|preserve'

added="$(awk 'NR==FNR { old[$0]=1; next } !($0 in old)' "$tmp/old" "$tmp/new" \
  | grep -E -e '^[[:space:]]*(//|/\*'"$star"'|#([[:space:]]|$)|\{\{--|<!--)' -e '[;{}),][[:space:]]+//[[:space:]]' \
  | grep -vE '(//|/?\*+|#|\{\{--|<!--)[[:space:]]*\{?@('"$tags"')([^[:alnum:]_]|$)|<!--[[:space:]]*[{[]|eslint-|prettier-ignore|phpcs:|noqa|type: ignore|istanbul|c8 |biome-ignore|SPDX|^[[:space:]]*(/\*\*|\*/|\*)[[:space:]]*$' \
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
