#!/usr/bin/env bash
# Repo checks, hook cases and CLI scenarios on throwaway projects. `claude` is always a stub here.
set -u
R="$(cd "$(dirname "$0")/.." && pwd -P)"; Y="$R/bin/yass"
T="$(mktemp -d)"; T="$(cd "$T" && pwd -P)"; trap 'rm -rf "$T"' EXIT
cd "$R" || exit 1
pass=0; fail=0
ok() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL $1"; fi; }

mkdir -p "$T"/{bin,yass,mention,fake,old,custom,nomcp,plain,perms,wp,php}
for d in fake old custom nomcp perms wp php; do git -C "$T/$d" init -q; done
cat > "$T/bin/claude" <<STUB
#!/usr/bin/env bash
echo "\$*" >> "$T/calls"
case "\$*" in
  "plugin list --json") echo '[{"id":"yass@yass","version":"0.2.0","scope":"user"},{"id":"yass@yass","version":"0.0.1","scope":"project","projectPath":"$T/old"},{"id":"yass@yass","version":"0.1.0","scope":"local","projectPath":"/elsewhere"},{"id":"ponytail@ponytail","version":"1","scope":"project","projectPath":"/elsewhere"}]' ;;
  "plugin update"*) [ -z "\${STUB_FAIL:-}" ] ;;
esac
STUB
chmod +x "$T/bin/claude"
export PATH="$T/bin:$PATH"

# --- repo ---
for f in bin/yass plugins/yass/hooks/*.sh tests/run.sh; do ok "bash -n $f" "bash -n $f"; done
ok "json files parse" 'jq empty profiles/*.json plugins/yass/hooks/hooks.json .claude-plugin/*.json plugins/yass/.claude-plugin/*.json'
ok "hook scripts exist" '[ -z "$(grep -o "hooks/[a-z-]*\.sh" plugins/yass/hooks/hooks.json | sort -u | while read -r s; do [ -x "plugins/yass/$s" ] || echo "$s"; done)" ]'
ok "hooks never rewrite a call" '! grep -rq updatedInput plugins/yass/hooks'
ok "manifest versions agree" '[ "$(jq -r .version plugins/yass/.claude-plugin/plugin.json)" = "$(jq -r ".plugins[0].version" .claude-plugin/marketplace.json)" ]'
ok "template carries the reporting rule" 'grep -q "^\*\*Restitution\*\*" templates/CLAUDE.md'
for f in plugins/yass/skills/*/SKILL.md; do
  ok "$f under 150 lines" "[ \"\$(grep -c '' $f)\" -lt 150 ]"
  ok "$f description under 300 chars" "[ \"\$(grep -m1 '^description:' $f | wc -m)\" -lt 315 ]"
done
ok "wordpress profile re-enables exactly what global hides" '[ "$(jq -c ".settings.skillOverrides | keys" profiles/global.json)" = "$(jq -c ".settings.skillOverrides | keys" profiles/wordpress.json)" ]'

# --- hooks ---
echo '<!-- yass:begin -->' > "$T/yass/CLAUDE.md"
echo 'A yass project contains `<!-- yass:begin`.' > "$T/mention/CLAUDE.md"
hook() { CLAUDE_PROJECT_DIR="$T/${PROJ:-yass}" "$R/plugins/yass/hooks/$1.sh" 2>&1; } # stdin = payload
edit() { jq -nc --arg f "$1" --arg n "$2" --arg o "${3:-}" '{tool_input:{file_path:$f,new_string:$n,old_string:$o}}' | hook comment-sensor; }
flags() { if edit "$1" "$2" >/dev/null; then r=1; else r=0; fi; ok "sensor flags: $2" "[ $r = 0 ]"; }
passes() { if edit "$1" "$2" >/dev/null; then r=0; else r=1; fi; ok "sensor accepts: $2" "[ $r = 0 ]"; }

flags a.php '// increment the counter'
flags a.php '$i++; // next one'
flags a.php ' * Explains the method.'
flags a.css '/* header */'
flags a.php '// ask bob@example.com about this'
flags a.js '// thanks to @someone for the idea'
flags a.php ' * @author Someone'
flags a.blade.php '{{-- the header --}}'
flags a.py '# loop over users'
passes a.css '* { box-sizing: border-box; }'
passes a.scss '  * + * { margin-top: 1rem; }'
passes a.php ' * @param array<int, string> $names'
passes a.php '/** @var User $user */'
passes a.php '// @phpstan-ignore argument.type (vendor bug)'
passes a.ts 'run(); // @ts-expect-error upstream types'
passes a.php ' * {@inheritDoc}'
passes a.js '// eslint-disable-next-line no-console'
passes a.md '# Title'
flags a.html '<!-- the header -->'
passes a.html '<!--{"path":"/x/","title":"Page"}-->'
passes a.html '<!--[if IE]><p>old</p><![endif]-->'
passes vendor/../x/vendor/a.php '// vendored'

write() { jq -nc --arg c "$1" --argjson r "$2" '{tool_input:{file_path:"a.php",content:$c},tool_response:$r}' | hook comment-sensor; }
OLD=$'<?php\n// existing\n$a = 2;'
out="$(write "$OLD" '{"type":"update","structuredPatch":[{"lines":[" // existing","-$a = 1;","+$a = 2;"]}]}')"; rc=$?
ok "Write ignores comments that were already there" "[ $rc = 0 ]"
out="$(write "$OLD" '{"type":"update","structuredPatch":[{"lines":[" // existing","+// brand new"]}]}')"; rc=$?
ok "Write reports only the new comment" '[ $rc = 2 ] && grep -q "1 comment line" <<<"$out" && grep -q "brand new" <<<"$out" && ! grep -q existing <<<"$out"'
out="$(write "$OLD" '{"type":"update","structuredPatch":[{"lines":["-// moved"," $a;","+// moved"]}]}')"; rc=$?
ok "a moved comment is not new" "[ $rc = 0 ]"
out="$(write "$OLD" '{"type":"create","structuredPatch":[]}')"; rc=$?
ok "Write on a new file checks all of it" "[ $rc = 2 ]"
out="$(write "$OLD" '"error text"')"; rc=$?
ok "a text tool_response falls back to the input" '[ $rc = 2 ] && ! grep -q "jq:" <<<"$out"'
out="$(PROJ=mention edit a.php '// comment')"; rc=$?
ok "sensor ignores a CLAUDE.md that only mentions the marker" "[ $rc = 0 ]"

learn() { jq -nc --arg p "$1" '{prompt:$p}' | hook learn-nudge; }
for p in "Non, utilise une Action" "non" "No, use an Action" "No." "Désormais, utilise Pest" "arrête de commenter" "Tu dois toujours lancer les tests" "tu ne dois jamais push" "From now on use Pest" "you forgot the test"; do
  r="$(learn "$p")"; ok "learn fires: $p" '[ -n "$r" ]'
done
for p in "No problem" "No worries, continue" "Le bouton doit toujours être visible" "Les factures doivent utiliser la TVA" "Notre page est lente" "Ajoute un export CSV"; do
  r="$(learn "$p")"; ok "learn stays silent: $p" '[ -z "$r" ]'
done
r="$(PROJ=mention learn "Non, pas comme ça")"; ok "learn ignores a mention of the marker" '[ -z "$r" ]'

printf '#!/usr/bin/env bash\necho "guard $*"\n' > "$T/bin/graphify"; chmod +x "$T/bin/graphify"
for d in yass mention; do mkdir -p "$T/$d/graphify-out"; echo '{}' > "$T/$d/graphify-out/graph.json"; done
graph() { CLAUDE_PROJECT_DIR="$T/$1" "$R/plugins/yass/hooks/graph.sh" search </dev/null; }
ok "graph guard runs in a yass project" '[ "$(graph yass)" = "guard hook-guard search" ]'
ok "graph guard ignores a mention of the marker" '[ -z "$(graph mention)" ]'

# --- CLI: documented chain ---
("$Y" init -C "$T/fake" && "$Y" add front seo -C "$T/fake" && "$Y" rm seo -C "$T/fake" && "$Y" update --no-plugins -C "$T/fake" && "$Y" status -C "$T/fake") > "$T/e2e.log" 2>&1 </dev/null; rc=$?
ok "init, add, rm, update, status" "[ $rc = 0 ]"
ok "active profiles after the chain" 'grep -q "^Profils actifs : core, front$" "$T/fake/CLAUDE.md"'

# --- CLI: retired MCP ---
SO='{"type":"http","url":"https://agents.stackoverflow.com/mcp"}'
"$Y" init -C "$T/old" >/dev/null </dev/null
echo "{\"mcpServers\":{\"laravel-boost\":{\"command\":\"php\"},\"stackoverflow\":$SO}}" > "$T/old/.mcp.json"
"$Y" update --no-plugins -C "$T/old" >/dev/null
ok "update removes the retired server only" '[ "$(jq -c .mcpServers "$T/old/.mcp.json")" = "{\"laravel-boost\":{\"command\":\"php\"}}" ]'
echo '{"mcpServers":{"stackoverflow":{"url":"https://proxy.example/mcp"}}}' > "$T/custom/.mcp.json"
"$Y" init -C "$T/custom" > "$T/custom.log" </dev/null
ok "a customised server is kept and reported" 'jq -e .mcpServers.stackoverflow "$T/custom/.mcp.json" >/dev/null && grep -q personnalisée "$T/custom.log"'
echo '{}' > "$T/nomcp/.mcp.json"; "$Y" init -C "$T/nomcp" > "$T/nomcp.log" 2>&1 </dev/null
ok ".mcp.json without mcpServers" '! grep -q "jq: error" "$T/nomcp.log"'
"$Y" update --no-plugins -C "$T/plain" >/dev/null 2>&1; rc=$?
ok "update refuses a non-yass project" "[ $rc = 1 ]"

# --- CLI: permissions ---
S="$T/perms/.claude/settings.json"; mkdir -p "$T/perms/.claude"
echo '{"permissions":{"allow":["Bash(npm test)"],"deny":["Read(private/**)","Read(.env)"],"defaultMode":"plan"}}' > "$S"
"$Y" init -C "$T/perms" >/dev/null </dev/null
ok "init keeps the project's own rules" 'jq -e ".permissions | .allow == [\"Bash(npm test)\"] and .defaultMode == \"plan\" and (.deny | index(\"Read(private/**)\")) != null" "$S" >/dev/null'
ok "init adds the yass rules without duplicates" 'jq -e ".permissions | (.deny | map(select(. == \"Read(.env)\")) | length) == 1 and (.ask | index(\"Bash(git push *)\")) != null" "$S" >/dev/null'
cp "$S" "$T/s1"; "$Y" update --no-plugins -C "$T/perms" >/dev/null
ok "update leaves an up-to-date file alone" 'cmp -s "$S" "$T/s1"'
jq 'del(.permissions) | .env.PONYTAIL_DEFAULT_MODE = "lite"' "$T/s1" > "$S"; "$Y" update --no-plugins -C "$T/perms" >/dev/null
ok "update adds new rules and keeps custom values" 'jq -e ".env.PONYTAIL_DEFAULT_MODE == \"lite\" and (.permissions.deny | length) > 0" "$S" >/dev/null'
cp "$T/s1" "$S"; "$Y" rm core -C "$T/perms" >/dev/null
ok "rm keeps the project's own rules" 'jq -e ".permissions == {allow: [\"Bash(npm test)\"], deny: [\"Read(private/**)\"], defaultMode: \"plan\"}" "$S" >/dev/null'
"$Y" init core laravel -C "$T/php" >/dev/null </dev/null
ok "laravel asks before migrate:fresh, core rules stay" 'jq -e ".permissions.ask | index(\"Bash(* artisan migrate:fresh*)\") != null and index(\"Bash(git push *)\") != null" "$T/php/.claude/settings.json" >/dev/null'

# --- CLI: wordpress profile ---
"$Y" init -C "$T/wp" >/dev/null </dev/null
echo '{"skillOverrides":{"mine":"off"}}' > "$T/wp/.claude/settings.local.json"
"$Y" update --no-plugins -C "$T/wp" >/dev/null
ok "wordpress is inactive by default" 'grep -q "^Profils actifs : core$" "$T/wp/CLAUDE.md"'
"$Y" add wordpress -C "$T/wp" >/dev/null </dev/null
ok "wordpress turns its skills on" 'grep -q "^Profils actifs : core, wordpress$" "$T/wp/CLAUDE.md" && jq -e ".skillOverrides[\"wp-rest-api\"] == \"on\"" "$T/wp/.claude/settings.local.json" >/dev/null'
"$Y" rm wordpress -C "$T/wp" >/dev/null
ok "rm wordpress keeps other overrides" 'jq -e ".skillOverrides == {mine: \"off\"}" "$T/wp/.claude/settings.local.json" >/dev/null'

# --- CLI: plugin updates ---
: > "$T/calls"; "$Y" update -C "$T/old" > "$T/upd.log" 2>&1; rc=$?
ok "update succeeds" "[ $rc = 0 ]"
ok "only yass, in this project's scopes" '[ "$(grep "^plugin update" "$T/calls" | sort | tr "\n" ";")" = "plugin update yass@yass --scope project;plugin update yass@yass --scope user;" ]'
ok "reports version drift" 'grep -q "⚠ yass 0.2.0 (user)" "$T/upd.log"'
ok "reports a plugin installed elsewhere as missing" 'grep -q "manquant : ponytail@ponytail.*--scope project" "$T/upd.log"'
STUB_FAIL=1 "$Y" update -C "$T/old" > "$T/f.log" 2>&1; rc=$?
ok "a failed plugin update exits 1" "[ $rc = 1 ] && grep -q 'échec de la mise à jour' '$T/f.log'"

echo "pass=$pass fail=$fail"
[ "$fail" = 0 ]
