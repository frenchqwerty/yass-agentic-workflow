#!/usr/bin/env bash
# UserPromptSubmit, yass projects only: when the prompt reads like a correction or a lasting rule,
# remind the model to record the lesson (yass:flow LEARN). Prints nothing otherwise.
set -u
in="$(cat)"
proj="${CLAUDE_PROJECT_DIR:-$PWD}"
grep -qs '^<!-- yass:begin' "$proj/CLAUDE.md" || exit 0
command -v jq >/dev/null 2>&1 || exit 0

prompt="$(jq -r '.prompt // empty' <<<"$in")"
re="^[[:space:]]*((non|nope)([[:space:],.!]|$)|no([,.!]|[[:space:]]*$))|pas comme (ça|ca)|c'est (faux|pas (ce|ça|ca) que)|tu (t'es|t’es) tromp|tu as (oublié|encore)|je (t'|t’)ai (déjà )?(dit|demandé)|arr(e|ê)te de|ne (fais|mets|touche|rajoute) (pas|plus|jamais)|pourquoi (tu as|as-tu)|encore une fois|désormais|dorénavant|à partir de maintenant|toujours utiliser|tu (dois|devras) (toujours|utiliser)|tu ne (dois|devras) (pas|plus|jamais)|that's (wrong|not what)|you (forgot|ignored|broke)|i (told|asked) you|from now on|stop (doing|adding)|don't ever|always use|never use"
grep -qiE "$re" <<<"$prompt" || exit 0

echo "yass·learn: this prompt may correct you or set a lasting rule. If it does, act on it, then record the lesson in .claude/learnings.md (increment an existing line rather than duplicating; ratchet in yass:flow → references/learn.md). If it does not, ignore this note and do not mention it."
