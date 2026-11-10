# SHIP: a runbook a tired human can follow

The agent writes the runbook; it never deploys. Write it to `openspec/changes/<id>/runbook.md`.

## Gather first

- **Deploy method**: read the repo, don't guess.
  - Envoyer/Forge/Ploi: `envoy.blade.php`.
  - Deployer: `deploy.php`.
  - Vapor: `vapor.yml`.
  - Docker: `Dockerfile` / `docker-compose*.yml`.
  - CI: `.github/workflows/*` / `.gitlab-ci.yml`.

  Nothing found → ask once how they deploy.
- **Ship notes** from `design.md`: migrations, queues, scheduler, config, env, flags, backfills, third parties.
- `git diff <base> --stat` for anything the notes missed: `database/migrations`, `config/`, `routes/console.php`, `composer.json`, `package.json`.

## Laravel checklist (keep what applies)

- New env keys set in prod **before** deploy; `php artisan config:cache` afterwards.
- `composer install --no-dev --optimize-autoloader`; `npm ci && npm run build` when assets changed.
- `php artisan migrate --force`. Check every migration:
  - Does it lock a big table? If so, deploy off-peak or split it.
  - Is it destructive? If so, take a backup first and use expand → migrate → contract over two deploys.
- `php artisan optimize` (config, route, view, event caches).
- Queues: `php artisan queue:restart`, or `horizon:terminate`. Payload shape changed? Drain old jobs first.
- Scheduler entries added or changed, and backfill jobs (when they run, and that they are idempotent).
- Feature flags (Pennant or other): default state and who gets it first.

## Runbook template

```markdown
# Runbook — <change-id>

**Ships**: <one line> · **Risk**: low | medium | high (<why>) · **Downtime**: none | <estimate> · **Owner**: <who presses the button>

## Pre-flight
- [ ] CI green on <commit/tag>  ·  QA aligned (qa.md)  ·  review done
- [ ] Prod env keys set: <KEY=…>
- [ ] Backup taken (if destructive migration): <command>

## Deploy
1. <exact command or button> → expect: <observable result>
2. …

## Verify (smoke, < 10 min)
- [ ] <URL or command> → <expected>
- [ ] Logs clean: <where to look> · failed jobs: `php artisan queue:failed`

## Rollback
Trigger: <which signal means roll back>
1. <code rollback step>
2. <data: migration down safe? or forward fix> → expect: <result>

## Communicate
<who to tell, before/after> · release note: release-note.md
```

When steps branch (flag on/off, migration slow or not), add a Mermaid `flowchart` of deploy → verify → rollback decisions.

## Gate

Every deploy step has an expected result. Rollback is written, including the data side. Unknowns are listed at the top, not hidden. Then **stop**: the user gives go/no-go.
