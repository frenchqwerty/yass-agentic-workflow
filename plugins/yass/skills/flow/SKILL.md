---
name: flow
description: 'Gated delivery workflow, from spec to ship. Use for a feature or change > 1 h, to resume one, or for a phase: define, spec, plan, build, test, QA, recette, aligné, optimise, simplifier, nettoyer, doc, documenter, ship, livrer, mise en prod, runbook, learn, où en est-on, next step.'
argument-hint: "[define|plan|build|test|qa|optimise|docs|ship|learn] [change-id]"
---

# Flow

One change, eight phases, a gate at each exit. The OpenSpec change folder `openspec/changes/<id>/` is the single source of truth: every phase reads it and writes its artifact there.

```mermaid
flowchart LR
  D[DEFINE] --> P[PLAN] --> B[BUILD] --> T[TEST] --> Q[QA] --> O[OPTIMISE] --> DOC[DOCUMENTATE] --> S[SHIP] --> L[LEARN]
  Q -- spec gap --> D
  Q -- wrong design --> P
  T -- bug --> B
  O -- red test --> B
```

## Routing

- `/yass:flow` with no phase: find the active change (`openspec/changes/*`, excluding `archive/`; ask if several), infer the phase from the artifacts present (table below), state `phase X → next Y`, and continue.
- `/yass:flow <phase> [id]`: run that phase only.
- No `openspec/` folder: run `/openspec-init` first.
- **Small, clear change** (one area, < ~1 h, no schema/API change): skip the ceremony and do BUILD → TEST → OPTIMISE inline. Use QA only if the behavior is user-visible. Ceremony on a one-liner is waste.

## Phases

| # | Phase | Do | Artifact | Exit gate |
|---|---|---|---|---|
| 1 | DEFINE | `/openspec-plan proposal`: what, why, out of scope; requirements as `#### Scenario:` GIVEN/WHEN/THEN; tag user-visible scenarios `[ui]` | `proposal.md`, `specs/*.md` | Every requirement has ≥1 observable scenario. **User approves the scope.** |
| 2 | PLAN | `/openspec-design` (patterns only through `/yass:craft` when a smell justifies them; with a code graph, an **Impact** section from `graphify affected`) → `/openspec-plan tasks` → `/openspec-review` | `design.md`, `tasks.md`, `tests.md` | Review gate passed. Every task names the scenario it serves and its test. Migrations, queues, config, env and flags are listed under **Ship notes** in `design.md`. |
| 3 | BUILD | `/openspec-develop`; ≥2 disjoint slices → `/yass:squad`. In Laravel, `yass:laravel` applies | code, `tasks.md` ticked | It compiles, lint is clean, and no comment-sensor warning is left. |
| 4 | TEST | `/openspec-test`; one test per scenario at least (Pest feature for HTTP, unit for Actions) | `test-logs/` | Suite green. Each scenario maps to a test that would fail without the change; for money, auth and state logic, prove it (stash the fix, see red). |
| 5 | QA | `yass:qa` agent in a fresh context → [references/qa.md](references/qa.md) | `qa.md` | Verdict `aligned`. |
| 6 | OPTIMISE | [references/optimise.md](references/optimise.md) | — | Tests still green; the diff is smaller or clearer; no new comments. |
| 7 | DOCUMENTATE | [references/docs.md](references/docs.md) | `docs/…`, `release-note.md` | A dev who did not build it can run and debug it; a non-tech reader can explain it. |
| 8 | SHIP | [references/ship.md](references/ship.md) | `runbook.md` | Every step has a check and the rollback is written. **The user approves**: the agent never deploys. |
| — | LEARN | [references/learn.md](references/learn.md) | `.claude/learnings.md` | Lessons recorded, promoted or pruned. |

Phase inference: no `proposal.md` → DEFINE; no `tasks.md` → PLAN; unticked tasks → BUILD; no green `test-logs/` → TEST; no `qa.md` or verdict ≠ aligned → QA; no `release-note.md` → OPTIMISE then DOCUMENTATE; no `runbook.md` → SHIP; otherwise LEARN, then `/openspec-sync` and archive.

## Gate protocol

At each exit, print one line and go on:

`✅ <PHASE> — <evidence: command → result, or artifact path> — next: <PHASE>`

- Stop and wait for the user only after DEFINE (scope) and SHIP (go/no-go). Also stop when a gate fails twice.
- A failed gate goes back to the phase that owns the defect, never forward:
  - a spec gap or ambiguity goes to DEFINE;
  - a design that does not fit goes to PLAN;
  - a defect goes to BUILD through `/yass:bug-hunt`.
- Never claim a gate without having run the command that proves it. Say what did not run.
- Irreversible or wide-blast-radius work gets a devil-advocate pass before the gate. This covers data deletion, schema changes, public APIs, money, and auth. Run it on the proposal (DEFINE) or the design (PLAN).

## Talking to the human

Every message that hands back control follows the **Restitution** rule of the project's yass block: outcome first, 8 lines at most, one question. The artifacts hold the detail; the chat holds the decision. At the stops:

- **DEFINE**: what changes for the user, in ≤ 5 bullets of plain words (no class or file names); what is out of scope, in one line; then `❓ Je valide ce périmètre ?`
- **SHIP**: what goes live, the riskiest step and its rollback, one line each, plus the path to `runbook.md`; then `❓ Go ?`
- **Failed twice**: what is blocked, in user terms; the two things you tried, one line each; your recommendation as one question. Logs stay in `test-logs/`; never paste a stack trace.

## Rules for every phase

- **Comments**: code explains itself. Rename, extract a well-named method, or delete. A comment survives only for a non-obvious *why* (workaround with link, invariant, external constraint) or a tool annotation (`@param array<int, User>`, `@phpstan-ignore … (reason)`, `eslint-disable-next-line … reason`). The `yass` comment sensor flags the rest after each edit.
- **Diagrams**: Mermaid in every `.md` (design, docs, runbook, QA). Never ASCII art.
- **Code graph**: when `graphify-out/graph.json` exists, ask it before grep or opening source files. It drives the touchpoints in DEFINE, the Impact section in PLAN, and the call chains in DOCUMENTATE: [references/graph.md](references/graph.md).
- **Tokens**: for long output (tests, logs, big diffs), prefix the command with `rtk` when it is installed (`rtk test <cmd>`, `rtk log <file>`, `rtk git diff`); run everything else as is. If the compressed output hides what you need, re-run narrower (one test file, `--filter`, `tail -n 50`); never dump raw logs whole. Ask the code graph and the Laravel Boost MCP before reading large files or guessing.
- **Subagents** only where `yass:squad`'s gate says so; the main thread integrates and owns the gates.
- **Learning is continuous**: user corrections, recurring sensor catches and non-obvious causes go to LEARN right away, not only at the end.
