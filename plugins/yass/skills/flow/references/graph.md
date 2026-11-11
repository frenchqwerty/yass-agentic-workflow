# Code graph (graphify)

Applies when `graphify-out/graph.json` exists (installed by `yass init`). The graph is an AST map of the project: classes, methods, calls, imports, inheritance, and clusters of related code (communities). Each edge is `EXTRACTED` (parsed) or `INFERRED` (guessed: verify it in the file before relying on it).

The graph answers *where* and *what connects*. Files answer *what exactly*. Ask the graph first, then read only the lines it points to.

## Commands

| Question | Command |
|---|---|
| Where does X live, what touches it | `graphify query "<question>"` (add `--budget 1500` to cap output) |
| What is X, who are its neighbors | `graphify explain "X"` |
| How does A reach B | `graphify path "A" "B"` |
| What breaks if X changes | `graphify affected "X" --depth 3` |
| Architectural hubs | `graphify god-nodes --top 10` (ignore framework base classes) |
| Whole-project overview | `graphify-out/GRAPH_REPORT.md`: communities, god nodes, import cycles, surprising connections. Read it once per change, not per question. |

Exit codes: `3` means the name is ambiguous, so pick a listed candidate (`Class.method` or a file path). `4` means no match: fall back to grep and say so.

Freshness: the yass hook rebuilds the graph at session start. After BUILD, a branch switch or a pull, run `graphify update .` (AST only, no LLM, seconds). After a refactor that deletes code, run `graphify update . --force`.

## By phase

- **DEFINE**: before writing the proposal, `graphify query` the domain nouns of the request (model, action, screen). List the existing touchpoints under *Impact* in `proposal.md`. If the change reaches more than one community, say so: it is a candidate for splitting the change.
- **PLAN**: run `graphify affected` on each symbol the design modifies. Add an **Impact** section to `design.md`: a Mermaid `flowchart` from the changed nodes to their affected callers (depth 2 at most). Then:
  - Each affected caller that no scenario covers gets a regression-test task in `tasks.md`, or is written down as out of scope with a reason.
  - A god node or an import cycle in the impact set means a wide blast radius: run the devil-advocate pass on the design.
- **BUILD**: `/yass:squad` cuts slices along communities (see the squad skill). Run `graphify update .` before the gate.
- **QA and review**: run `graphify affected` on the symbols in `git diff`. Callers outside the diff that no test exercises are `UNTESTED` findings.
- **DOCUMENTATE**: `graphify path "<entry point>" "<last hop>"` gives the call chain, which is the skeleton of the `sequenceDiagram`. For a browsable architecture view, use `graphify export callflow-html` (it writes to `graphify-out/` and is never committed).

## Subagents

Every brief for an agent that explores code includes this line verbatim:

`Code graph available: run graphify query/explain/path/affected before grep or reading source files; read only the lines it points to.`
