---
name: bug-hunt
description: 'Fix a bug or error fast: reproduce, read local evidence, query the Stack Overflow MCP for known causes, prove with a failing test, fix the root cause once. Use when: an error message, stack trace, failing test, "ça plante", "bug", "exception", "doesn''t work", "500", "why does X happen", dependency or upgrade breakage.'
argument-hint: "[error message or symptom]"
---

# Bug hunt

Clear problems get a direct loop. If after **2 falsified hypotheses** the cause is still unknown, stop guessing and escalate to `/troubleshoot` (cognitive, Cynefin-routed) or `/frame-problem`.

## 1. Capture

- Exact error text, top project frame, and how to reproduce (command, URL, test).
- Versions from lock files (`composer.lock`, `package-lock.json`), PHP/Node version.
- What changed: `git log --oneline -15`, `git diff`, and `git log -S'<symbol>'` for the suspect symbol.

## 2. Local evidence first

- Logs: `storage/logs/laravel.log` (tail), queue failures (`php artisan queue:failed`), browser console.
- Laravel Boost MCP if present: `last-error`, `read-log-entries`, `browser-logs`, `database-schema`, `tinker`.
- Grep every caller of the failing function; the bug often lives where the data is produced, not where it explodes.

## 3. Known causes — Stack Overflow MCP

If the `stackoverflow` MCP server is connected (`/mcp` to authenticate on first use), search it **before** generic web search:

- Query = the error **generalized**: exception class + stable message part + framework/library + major version. Strip paths, hostnames, IDs, customer data, secrets and proprietary code. Never paste project code into a query.
- Qualify each hit: accepted/score, date vs installed version, whether the root cause matches your evidence. Cite the link.
- Fallback: official docs (Boost `search-docs` for Laravel), then WebSearch, then the library's GitHub issues.

## 4. Prove, then fix

1. Write the smallest **failing test** that reproduces the bug (Pest feature/unit). No test possible → a reproducible command, stated.
2. Fix the **root cause** in the shared code, once; no symptom patches at call sites, no swallowed exceptions.
3. Test green, related suite green, linters run. Report what you did not run.

## 5. Close

One line: `cause → fix → evidence (test name)`. If the cause was non-obvious, put that line in the commit body so the next hunt starts there.
