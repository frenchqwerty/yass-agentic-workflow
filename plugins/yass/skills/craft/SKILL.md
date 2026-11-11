---
name: craft
description: 'Design judgment for code structure: name the smell, pick the smallest refactoring, and reach for a design pattern or SOLID principle only when evidence justifies it, in its Laravel-native form first. Use when: "which pattern", "design pattern", "SOLID", "refactor this", "code smell", "this class is too big", "how should I structure", "is this over-engineered", openspec-design, reviewing an architecture or class design.'
argument-hint: "[file, class, or design question]"
---

# Craft — smells → refactorings → patterns

A pattern is a **destination you refactor toward** when a smell keeps coming back. It is never a starting point. Ponytail decides *whether* code should exist; craft decides *how* to shape it once complexity is real.

## Stance

- Evidence first: every claim cites `file:line`. No smell named → no refactoring proposed.
- Rule of three: one occurrence is code, two is a coincidence, three is a pattern candidate.
- Framework first: Laravel already ships Strategy (container bindings), Chain of Responsibility (Pipeline, middleware), Observer (events, observers), Template Method (base Jobs, Commands), Builder (query builder), Proxy (lazy collections, deferred providers), Decorator (`$this->app->extend()`), Manager/Factory (`Illuminate\Support\Manager`). Use the native form before writing a GoF class hierarchy.
- Every structural change states its cost: classes added, indirections added, what it removes. If it removes nothing, drop it.

## Procedure

1. **Read** the code and its callers (`graphify explain`/`affected` when `graphify-out/graph.json` exists, else grep usages). List the concrete forces: what varies, what changes together, who calls what.
2. **Name the smell(s)** using the catalog (`references/catalog.md`, section *Smells*). Quote the evidence. With a code graph, `GRAPH_REPORT.md` pre-flags candidates: god nodes (Large Class, Divergent Change), import cycles, and surprising cross-community edges (Feature Envy, Inappropriate Intimacy). They are leads, not verdicts: confirm each one in the code.
3. **Smallest refactoring** that removes the smell (Extract Method/Class, Move Method, Replace Conditional with Polymorphism, Introduce Parameter Object…). Most smells stop here.
4. **Pattern only if** the smell is about *variation* or *coupling* across **≥2 real, present cases** (not hypothetical ones). Pick from the catalog's *Patterns* table, Laravel-native column first.
5. **SOLID check** as diagnostic questions, not as goals:
   - **S**: can I describe this unit without "and"? Who are its actors (which humans/teams ask for its changes)?
   - **O**: did the last 3 changes to this file all edit the same `match`/`if` chain? Then extension points pay off. Otherwise, editing is fine.
   - **L**: does any subclass throw "not supported", narrow inputs, or need `instanceof` checks by callers?
   - **I**: do implementers leave methods empty? Do callers use 1 of 6 methods?
   - **D**: does domain/business code `new` an infrastructure class (HTTP client, mailer, Eloquent query) it should receive? Is there an interface with one implementation and no test seam need? (That is the opposite smell: speculative abstraction.)
6. **Verify**: tests green before and after; a refactor commit never changes behavior.

## Output

```
Smell:       <name> — <file:line evidence>
Refactoring: <name> — <one-line what moves where>
Pattern:     none | <name> (Laravel form: <native mechanism>) — justified by <the ≥2 present cases>
Cost:        +<n> classes, +<n> indirections / removes <what>
Verdict:     do it | not yet (trigger that would justify it) | leave it
```

For a design discussion (openspec-design), give at most 2 options and a recommendation, each with this cost line.

## Over-engineering to flag (the inverse smells)

- Repository wrapping Eloquent with a single implementation and no persistence swap planned.
- Interface + single implementation + no test double need.
- `*Service` class that is a bag of static methods, or a pass-through to one model.
- Factory for a single product; Strategy with one strategy; Event with one listener that must run synchronously.
- DTO mirroring a Form Request field-by-field with no transformation.
- Abstract base class created "for later".

Say so plainly and propose the deletion — that is a valid craft outcome.

## Reference

`references/catalog.md`: smells → refactorings, the 22 GoF patterns with Laravel-native equivalent, "use when" / "don't when". Read only the section you need.
