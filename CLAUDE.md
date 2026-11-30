# yass-agentic-workflow — working on this repo

A Claude Code marketplace (`yass`) + per-project profile installer. Read `README.md` for the why.

## Rules

- Lightness is the product. Before adding a skill, ask: does an installed plugin already do it? Does it need to load in every session? Prefer a profile over a global plugin, a reference file over a longer SKILL.md.
- SKILL.md: English directives, < 150 lines, `description` carries the triggers (FR + EN keywords). Heavy material goes in `references/`, read on demand.
- No copied third-party content: adapt (with credit, if MIT) or link.
- Diagrams in any `.md` are Mermaid, never ASCII art.
- Hooks (`plugins/yass/hooks/`) are bash + jq, fast, silent no-op when their tool is missing, and scoped to yass projects (a line of `CLAUDE.md` starts with `<!-- yass:begin`). They never rewrite a tool call (`updatedInput`): in auto mode, a call changed after its review is blocked.
- A profile = `profiles/<name>.json` with `description`, `target` (`shared` | `local`), `settings`, `mcp`, `setup` (idempotent `unless`/`run` steps), `notes`. When a profile drops an MCP server, move its exact config to `retired.mcp` so `yass update` removes it from existing projects. Keep plugin sets and permission rules disjoint across profiles (`yass rm` deletes them). A profile needs at least one plugin or skill override to be detected as active. `profiles/wordpress.json` and the `skillOverrides` in `global.json` list the same skills.

## Verify before claiming done

```bash
claude plugin validate . && claude plugin validate plugins/yass
tests/run.sh   # syntax, manifests, hook cases, CLI scenarios on throwaway projects (stub claude); also run by CI
# end-to-end with the real claude, on a throwaway project (scratchpad, never a real project):
yass init -C <tmp>/fake && yass add front seo -C <tmp>/fake && yass rm seo -C <tmp>/fake && yass update --no-plugins -C <tmp>/fake && yass status -C <tmp>/fake
```

Any hook bug fix comes with its case in `tests/run.sh`. Bump `version` in both `.claude-plugin/marketplace.json` and `plugins/yass/.claude-plugin/plugin.json` on any plugin change.
