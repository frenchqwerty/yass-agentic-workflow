---
name: squad
description: 'Run a task as a small team of parallel sub-agents: scouts explore, builders implement disjoint slices in isolated worktrees, critics (reviewer + devil-advocate) challenge in fresh context, the main thread integrates. Use when: "squad", "en équipe", "parallélise", "déploie des agents", "fan out", a feature with ≥2 independent slices, openspec tasks marked parallel, a large audit or migration.'
argument-hint: "[task or openspec change-id]"
---

# Squad

The main thread is the **lead**: it decomposes, briefs, integrates and owns the result. Sub-agents start cold and cost a full context each, so a squad must beat one focused agent. Default answer: **no squad** unless a gate below passes.

## Gate — use a squad only if one is true

- ≥2 slices with **disjoint write paths** that can be built in parallel.
- Exploration across ≥3 independent areas (modules, services, repos).
- A plan or diff that deserves adversarial review in a fresh context (always true before merging a non-trivial change).

Otherwise do it solo, and say so in one line.

## Roles (no new runtime: Claude Code native agents)

| Role | Agent type | Writes | When |
|---|---|---|---|
| Scout | `Explore` (built-in) | nothing | parallel mapping of areas, returns conclusions not dumps |
| Architect | `Plan` (built-in) | nothing | only for a contested design; else the lead plans |
| Builder | `yass:implementer`, `isolation: worktree` | its `owned_paths` only | one per disjoint slice, max 4 |
| Reviewer | `yass:reviewer` | nothing | after integration, on the full diff |
| Devil | `dstoic:devil-advocate:devil-advocate` | nothing | on the plan (before build) and on risky diffs |

## Protocol

1. **Decompose** (lead). Write the split: per slice → goal, `owned_paths`, contract it relies on. Shared contracts (migrations, interfaces, DTOs, route names, enums) are built **first, sequentially, by the lead** — builders never negotiate a contract between themselves. With a code graph, start the cut from its communities (`GRAPH_REPORT.md`) and check it: `graphify affected` on each slice's entry symbols must not reach another slice's `owned_paths` except through a listed contract.
2. **Gate the plan** — one checkpoint with the human: show the split in ≤10 lines. In parallel, send the plan to the Devil. Fold its strongest objection into the plan or reject it with a reason.
3. **Fan out** — all builders in **one message** (parallel tool calls), each with the brief below.
4. **Integrate** (lead) — merge worktree branches one by one, run the test suite and linters after each merge. Conflicts mean the split was wrong: fix it in the lead, note it.
5. **Critique** — Reviewer on the full diff and Devil on the risky parts, in parallel, one message.
6. **Close** — apply must-fix findings, rerun tests, report: what was built, what was cut, what was not verified.

## Builder brief (fill every field, send verbatim)

```
goal:              <one sentence, observable outcome>
not_yours:         <what is explicitly out of scope>
owned_paths:       [absolute paths; you write only here]
contracts:         [files you read but never modify: migrations, interfaces, enums]
read_first:        [closed list, in order; ask before opening anything else that is large]
done_when:         <test command that must pass + acceptance criteria>
stop_if:           scope is wrong · a contract must change · you need to write outside owned_paths
what_i_dont_know:  <never empty>
report:            ≤10 lines: done / files touched / tests run + result / skipped / risks
```

## Rules

- Two agents never write the same path. If unavoidable, it is one slice.
- No nested squads; builders do not spawn agents.
- Briefs carry context explicitly: a builder has not seen this conversation. With a code graph, scout and builder briefs include the graph line from `yass:flow`'s `references/graph.md`.
- Model choice: scouts and builders on routine slices may run `sonnet`; reviewer and devil inherit the lead's model.
- Never relay a sub-agent's claim as verified: the lead re-runs the tests itself.

## With OpenSpec

In `/openspec-develop`, group tasks from `tasks.md` whose files are disjoint into slices; tasks touching shared contracts run first in the lead. One squad per change, not per task.
