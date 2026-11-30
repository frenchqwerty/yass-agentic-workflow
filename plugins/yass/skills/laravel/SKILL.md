---
name: laravel
description: 'Laravel conventions pack: where code goes, framework rules, testing, enforcement tools and smells, checked against the installed versions. Use when writing, placing, reviewing or testing code in a Laravel project (composer.json requires laravel/framework): controllers, models, migrations, jobs, actions, policies, Form Requests, Blade/Livewire/Inertia, Pest tests.'
---

# Laravel pack

Priority on conflict: project `CLAUDE.md` > **House rules** below > Laravel Boost guidelines (framework/package API for the installed versions) > this pack > general habits. Boost owns *how an API works in this version*; this pack owns *where code goes and what smells*.

## 0. Laravel Boost first, memory last

Laravel Boost is standard on every Laravel project (installed by `yass init` / `yass add laravel`). Use its MCP before guessing. Its tools change between versions: call only those exposed in this session, never one from memory. If none covers the need, use the fallback.

| Need | Fallback without a Boost tool |
|---|---|
| Docs for the installed version (Boost `search-docs`), before any API you are not sure of | official docs for the version in `composer.lock` |
| App and package versions | `php artisan about`, `composer.lock` |
| Routes · commands | `php artisan route:list` · `php artisan list` |
| One config value | `php artisan config:show <file>.<key>`: never a whole file, never a secret |
| Schema | `php artisan db:show`, `php artisan db:table <table>` |
| Behavior and data, read-only and local only | `php artisan tinker --execute='…'` |
| Last error, logs (see `yass:bug-hunt`) | `tail -n 50 storage/logs/laravel.log` |

Boost MCP missing → say so once and propose `composer require laravel/boost --dev && php artisan boost:install`; meanwhile read `composer.lock` for versions.

## 1. Placement

| Path | Role | Never |
|---|---|---|
| `app/Http/Controllers` | translate HTTP → call an Action/service → response | queries, business rules |
| `app/Http/Requests` | `authorize()` + `rules()` for one request shape | business logic |
| `app/Http/Resources` | shape output | queries (eager-load upstream) |
| `app/Actions` | one use case, one public method (`handle`/`__invoke`), callable from controller, job, command | HTTP objects in signature |
| `app/Models` | relations, casts, scopes, accessors | multi-model business rules |
| `app/Jobs` | queued work, small payload | fat constructors |
| `app/Policies` | authorization per model | — |
| `app/Events` + `app/Listeners` | decoupled side effects | transactional must-run logic |
| `app/Enums` | backed enums with behavior | magic strings |
| `app/Providers` + `bootstrap/app.php` | wiring only | domain logic |
| `routes/*.php` | path, controller, middleware, name | closures with logic |

New file only when no cohesive home exists; never `Helpers.php` junk drawers, never `*V2` siblings.

## 2. Rules

- Validate via Form Request; never `Model::create($request->all())`.
- `$fillable` explicit; `$guarded = []` is not a decision.
- Authorize with Policies / `can` middleware / `Gate`, never inline role-string checks.
- Eager-load what Resources/views touch; enable `Model::preventLazyLoading(! app()->isProduction())`.
- Wrap multi-write use cases in `DB::transaction()`; dispatch jobs/events `afterCommit`.
- Money: integer minor units or a money cast, never float. Dates: `CarbonImmutable`.
- Config via `config()`, never `env()` outside `config/`.
- Migrations: forward-only in prod, one concern each; index foreign keys and filter columns.
- Queues: idempotent jobs, explicit `$tries`/`backoff`, `ShouldBeUnique` when duplicates hurt.

## 3. Tests (Pest)

- Feature tests drive HTTP; unit tests hit Actions as plain PHP.
- Factories with states, never hand-inserted rows; `RefreshDatabase` / `LazilyRefreshDatabase`.
- Fake the edges: `Queue::fake()`, `Mail::fake()`, `Event::fake()`, `Http::fake()`, `$this->travelTo()`.
- Bug fix → failing test first. Risky logic (money, auth, state transitions, parsing) always gets a test.
- `arch()` tests pin boundaries: controllers don't use models' query builder directly, no `dd`/`dump`, enums in `App\Enums`.

## 4. Enforce

Run what the project has, report what you did not run: `vendor/bin/pint --test` · `vendor/bin/phpstan` (Larastan) · `php artisan test --parallel` (or `vendor/bin/pest`). Rector if configured.

## 5. Smells to flag

N+1 in a loop · fat controller (validate + query + format) · business `@if` chains in Blade · `$guarded = []` · static-method "Service" bag · Form Request rules duplicating a DB constraint · `env()` in app code · job carrying a whole collection · listener doing transactional work · Repository over Eloquent with one implementation (see `yass:craft`).

## House rules

Edit this section to encode your own conventions; it overrides sections 1–5.

- Actions: `app/Actions/{Domain}/{Verb}{Noun}.php`, method `handle()`.
- Strict types (`declare(strict_types=1);`), `final` classes by default.
- Pest over PHPUnit syntax.
- No comments, and no stub docblocks such as `/** Run the migrations. */`. Docblocks only carry types that PHP cannot express (`@param Collection<int, User>`, `@return array{id: int}`) for Larastan.

---
Adapted in part from the Laravel pack of [clean-code-skills](https://github.com/btseee/clean-code-skills) (MIT).
