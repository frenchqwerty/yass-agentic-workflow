---
name: bug-hunt
description: 'Fix a bug or error fast and cheap: capture the error, ask the Stack Overflow MCP for known causes BEFORE digging deep, then read local evidence, prove with a failing test, fix the root cause once. Use when: an error message, stack trace, failing test, "ça plante", "bug", "erreur", "exception", "doesn''t work", "500", "why does X happen", troubleshooting, dependency or upgrade breakage.'
argument-hint: "[error message or symptom]"
---

# Bug hunt

Cheapest evidence first. A known cause found with one query saves the deep dig, so the Stack Overflow search comes **before** reading code at length. If after **2 falsified hypotheses** the cause is still unknown, stop guessing and escalate to `/troubleshoot` (cognitive, Cynefin-routed) or `/frame-problem`.

```mermaid
flowchart LR
  C[1 Capture] --> K[2 Known causes<br/>Stack Overflow MCP] -->|match| P[4 Prove + fix]
  K -->|no match| L[3 Local dig] --> P --> X[5 Close + learn]
  L -->|2 hypotheses falsified| T[/troubleshoot/]
```

## 1. Capture (cheap, < 5 commands)

- The exact error text, the top project frame, and how to reproduce it (command, URL, test).
- Versions: `composer.lock` / `package-lock.json`, plus PHP/Node. Use Boost `application-info` when present.
- What changed: `git log --oneline -15`, `git diff --stat`.

## 2. Known causes: Stack Overflow MCP first

If the `stackoverflow` MCP is connected (run `/mcp` once to authenticate), query it now, before reading logs or code in depth.

- **Query** = the error **generalized**: exception class + the stable part of the message + framework/library + major version. Strip paths, hostnames, IDs, customer data, secrets and proprietary code. Never paste project code into a query.
- **Qualify each hit**: accepted answer or score, date against the installed version, and whether its root cause fits what you captured. Cite the link.
- **Fallback** when there is no relevant hit or no MCP: official docs (Boost `search-docs` for Laravel), then WebSearch, then the library's GitHub issues.
- Skip this step only for a pure project-logic failure with no framework or library signature, such as a wrong value from our own code. Say that you skipped it.

## 3. Local dig: only what step 2 did not settle

- **Logs**: `storage/logs/laravel.log` (tail, not cat) and `php artisan queue:failed`.
- **Laravel Boost**: `last-error`, `read-log-entries`, `browser-logs`, `database-schema`, `tinker`.
- **UI bug**: reproduce with `agent-browser` (`console`, `errors`, `snapshot`).
- **Callers**: with a code graph (`graphify-out/graph.json`), use `graphify affected "<function>"`, and `graphify path "<entry point>" "<function>"` for the route the data took. Otherwise grep every caller of the failing function. The bug often lives where the data is produced, not where it explodes.
- **Regressions**: `git log -S'<symbol>'` or `git bisect run <test command>`.

## 4. Prove, then fix

1. Write the smallest **failing test** that reproduces the bug (Pest feature or unit). If no test is possible, state a reproducible command instead.
2. Fix the **root cause** in the shared code, once. No symptom patches at call sites, no swallowed exceptions, no comment explaining the fix in the code: the test name and the commit body carry it.
3. Get the test green and the related suite green, then run the linters. Report what you did not run.

## 5. Close and learn

- Write one line: `cause → fix → evidence (test name) → source (SO link | docs | local)`. Put it in the commit body.
- If the cause was non-obvious, or a variant has already been seen, record it per `yass:flow` LEARN (`.claude/learnings.md`). If a sensor would have caught it (arch test, Larastan rule), propose that sensor.
