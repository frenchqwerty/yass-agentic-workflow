# DOCUMENTATE: two readers, two documents

Docs live next to the product, not in code comments. Update what exists before creating anything: README, `docs/`, ADRs. New files go where the project already keeps docs, otherwise in `docs/tech/` and `docs/guide/`. Write in the project's language. Every diagram is Mermaid.

## Tech doc (developers, ops)

Path: `docs/tech/<capability>.md`, or the section of an existing doc that this change affects.

- **What and where**: one paragraph, then the entry points as file paths (route, controller, Action, job, command). Link files; do not paste code.
- **Flow**: a Mermaid `sequenceDiagram` or `flowchart` of the main path, including the async parts (queues, events, scheduler).
- **Data**: a Mermaid `erDiagram` when the schema changed. Also cover new columns, indexes, and invariants the code relies on.
- **Config**: new env keys (name, meaning, default, required in prod?), config files, feature flags.
- **Failure modes**: what can fail, how it shows (log line, failed job, HTTP code), how to recover.
- **How to test**: the test command, and the factories or states that matter.

## Non-tech doc (product, support, client)

Path: `docs/guide/<capability>.md` for lasting usage docs, plus `openspec/changes/<id>/release-note.md` for this delivery.

- What changes for the user, in one or two sentences, with no jargon (no "endpoint", "job", "migration").
- How to use it: numbered steps as the user sees them, with screen and button names.
- Limits and rules: who can do it (roles), quotas, what is not included.
- FAQ: the three questions support will get.
- Release note: 5 lines max. Say what is new, who it is for, and whether anything changes for existing users.

## Gate

Reread both documents as their reader.

- Can a dev who did not build it debug it?
- Can a support person explain it without asking a dev?

Remove every sentence that only restates the code.
