# OPTIMISE: clarity and simplicity, behavior frozen

Optimise means fewer concepts, clearer names, less code. It is not micro-performance: performance work happens only for a measured problem or a non-functional requirement in the spec.

Scope: the change's diff (`git diff <base>...HEAD` plus uncommitted work) and the code it directly touches. Nothing else.

## Pass, in order

1. **Simplify**: run the built-in `/simplify` on the diff (reuse, duplication, needless branches, dead code).
2. **Comments**: list the comments added by the change:

   ```bash
   git diff -U0 <base> -- . ':!*.md' | grep -E '^\+\s*(//|#\s|/\*|\*\s|\{\{--|<!--)'
   ```

   For each one, rename, extract a method whose name says it, or delete. Keep only:
   - a non-obvious *why*;
   - tool annotations (`@param` generics for Larastan, `@phpstan-ignore` with a reason, `eslint-disable-next-line` with a reason).
3. **Names**: a variable, method or class name that needs a comment is a wrong name. Name the domain concept, not the mechanics.
4. **Shape**: guard clauses over nesting. One level of abstraction per method. Remove parameters and options nobody passes. Inline single-use indirections.
5. **Patterns**: only where `/yass:craft` finds a smell. Removing an unneeded pattern counts as an optimisation too.
6. **Leftovers**: debug output (`dd`, `dump`, `ray`, `console.log`), unused imports, `*V2`/`*New` siblings, commented-out code.

## Prove nothing changed

Run the same suite as TEST, plus the project's linters (`vendor/bin/pint`, `vendor/bin/phpstan`, `npm run lint` when they exist). If anything turns red, revert that refactoring; do not fix forward inside OPTIMISE.

Gate line: `✅ OPTIMISE — <lines removed/added>, <comments removed>, suite green — next: DOCUMENTATE`.
