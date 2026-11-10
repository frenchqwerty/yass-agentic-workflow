# LEARN: the harness improves itself

Every failure is a question about the harness, not about effort. Which **guide** (feedforward) was missing, so it happened? Which **sensor** (feedback) would have caught it earlier and more cheaply?

## Harness map

```mermaid
flowchart LR
  subgraph Guides["Guides (before acting)"]
    G1[CLAUDE.md + yass block]
    G2[.claude/learnings.md]
    G3[skills: laravel, craft, flow]
    G4[spec + design]
  end
  subgraph Sensors["Sensors (after acting)"]
    S1[computational: tests, Pint, Larastan, arch tests, comment hook]
    S2[inferential: yass:reviewer, yass:qa, devil-advocate, design-critic]
  end
  Guides --> Act((agent acts)) --> Sensors
  Sensors -- lesson --> G2
  G2 -- seen twice --> G1
  G1 -- broken again --> S1
```

Prefer computational to inferential: a check that runs every time costs less than a reminder that is read every time.

## Triggers

- The user corrects you or sets a lasting rule. The `yass` prompt hook nudges you when the wording suggests it.
- A sensor catches the same kind of defect twice in one change.
- A bug whose cause was non-obvious (from `/yass:bug-hunt`).
- The end of SHIP: one pass over the whole change. For long or hard sessions, run `/post-mortem` and extract its lessons.

## Ratchet

`.claude/learnings.md` is committed, so the team shares it. The yass block in `CLAUDE.md` imports it, so it is loaded every session. One line per lesson:

```
- [1×] <situation/trigger> → <rule, imperative> (YYYY-MM-DD)
```

1. **First time** → add the line. If a similar line exists, increment its count instead of adding a new one.
2. **Second time (2×)** → promote it to a rule:
   - Project-specific: add it to the project rules in `CLAUDE.md`, outside the yass block.
   - True for every project: tell the user, as a proposal for the `yass` plugin (House rules or a skill). Never edit the plugin from a project.

   Then delete the line from learnings.
3. **Rule broken after promotion** → build a sensor:
   - a Pest `arch()` test;
   - a Larastan level or rule;
   - a Pint or Rector rule;
   - a CI step;
   - a project hook in `.claude/settings.json`.

   Once the sensor exists, the rule can shrink to one line.

## Hygiene

- Keep learnings at 30 lines or fewer. Delete lessons that are stale, obvious, or already enforced by a sensor.
- Write a lesson as a rule you can act on next time ("Run `php artisan test --filter` before the full suite"), not as a story.
- Never store secrets, customer data or personal data in learnings.
