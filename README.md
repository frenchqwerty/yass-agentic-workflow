# yass-agentic-workflow

Un environnement Claude Code **léger, portable projet par projet**, orienté dev (Laravel d'abord), construit sur [dstoic agent-skills](https://github.com/digital-stoic-org/agent-skills) et sa posture : *persister l'intention, guider aux grandes frontières, challenger la réponse trop sûre d'elle*.

Principe : peu de choses chargées en permanence, le reste activé par profil, là où ça sert.

```
┌─ Global (~/.claude) ─ toujours chargé, minimal ─────────────────────┐
│  dstoic (save/load-context, commit, devil's advocate) · cognitive    │
│  toolsmith · yass                                                    │
└──────────────────────────────────────────────────────────────────────┘
┌─ Projet (.claude/settings.json, commité) ─ via `yass init` ─────────┐
│  core    : + openspec (dstoic) · ponytail · Stack Overflow MCP       │
│  laravel : + Laravel Boost (MCP + guidelines) · phpstorm-plugin      │
│  front   : + ux-ui-agent-skills                                      │
└──────────────────────────────────────────────────────────────────────┘
┌─ Perso (.claude/settings.local.json) ─ à la demande ────────────────┐
│  seo     : + claude-seo   →  `yass add seo` … `yass rm seo`          │
└──────────────────────────────────────────────────────────────────────┘
```

## Installation

```bash
git clone <ce-repo> ~/projects/yass-agentic-workflow
ln -s ~/projects/yass-agentic-workflow/bin/yass ~/.local/bin/yass   # ou n'importe quel dossier du PATH

yass global            # montre ce qui changerait dans ~/.claude/settings.json
yass global --apply    # applique (avec sauvegarde) + installe le plugin yass
```

Dans un projet :

```bash
cd ~/projects/mon-app
yass init              # core, + laravel si composer.json requiert laravel/framework
                       #   → propose d'installer Laravel Boost (composer + boost:install)
yass init --yes        # idem, sans confirmation
yass add front         # interfaces
yass add seo           # SEO ponctuel, perso, non commité
yass rm seo
yass status
```

`yass init` écrit `.claude/settings.json` (marketplaces + plugins activés : un coéquipier qui clone le projet se voit proposer l'installation), `.mcp.json` (Stack Overflow) et un bloc géré dans `CLAUDE.md`, le routeur du workflow. Tes règles projet vont **en dehors** du bloc `<!-- yass:begin/end -->`.

Requis : `jq`. Ponytail utilise `node` pour ses hooks.

Les profils peuvent déclarer des **étapes de setup** idempotentes (`setup` : `unless` / `run`). Une étape déjà en place est sautée ; sinon elle est confirmée une à une, ou lancée d'office avec `--yes`. Hors terminal (par exemple quand Claude lance `yass`), elles sont seulement affichées.

## Le workflow (le bloc injecté dans CLAUDE.md)

| Situation | Move |
|---|---|
| Petit changement clair | le faire directement (ponytail) |
| Problème flou | `/frame-problem` → `/brainstorm` / `/investigate` |
| Feature > ~1 h | `/openspec-plan` → `/openspec-design` (+ `/yass:craft`) → `/openspec-develop` → `/openspec-review` → `/openspec-test` |
| Découpable en tranches | `/yass:squad` |
| Bug | `/yass:bug-hunt` → `/troubleshoot` si bloqué |
| Avant merge | `yass:reviewer` + devil-advocate en parallèle |
| Fin de session | `/save-context` ; reprise : `/load-context` |

## Le plugin `yass`

| Élément | Rôle |
|---|---|
| `/yass:craft` | Smell → refactoring → pattern (vocabulaire refactoring.guru). SOLID en questions diagnostiques, forme Laravel native d'abord (container, Pipeline, events, Manager), signale aussi la sur-ingénierie. |
| `/yass:laravel` | Pack de conventions (placement, règles, Pest, Pint/Larastan, smells). S'appuie sur le MCP Laravel Boost (`search-docs`, schéma, routes, tinker) pour tout ce qui est versionné. Section **House rules** à toi. |
| `/yass:bug-hunt` | Capture → preuves locales → **Stack Overflow MCP** (requêtes anonymisées) → test rouge → fix à la racine. |
| `/yass:squad` | Orchestration multi-agents : scouts (Explore), builders en worktrees isolés, critiques en contexte frais (reviewer + devil-advocate), le thread principal intègre. Avec des gates pour ne pas lancer d'agents inutilement. |
| agent `yass:reviewer` | Revue lecture seule : correctness hors diff, sécurité, N+1, tests manquants, agent smells, cut list. |
| agent `yass:implementer` | Builder d'une tranche, borné à ses `owned_paths`, rapport en 10 lignes. |

## Décisions, et leur avocat du diable

| Source | Verdict | Pourquoi |
|---|---|---|
| [dstoic](https://github.com/digital-stoic-org/agent-skills) | Base, **amincie** | 18 plugins actifs en global = les descriptions de ~120 skills dans chaque session. Socle global à 4 plugins ; les domaines (philosopher, gtd, coach, biz…) s'activent par projet si besoin. |
| [OpenSpec](https://openspec.dev/) | Plugin **dstoic `openspec`** | Choix explicite plutôt que le CLI officiel `/opsx:*`, pour ne pas faire doublon. ⚠️ `openspec-init` ne détecte pas PHP : le préciser (« stack Laravel, composer.json ») au premier `init`. |
| [ponytail](https://github.com/dietrichgebert/ponytail) | **Installé tel quel**, mode `full` | Discipline « plus petit changement complet », hooks légers, mesurée (-50 % de code, plus de tests sur la logique risquée). |
| [clean-code-skills](https://github.com/btseee/clean-code-skills) | **Extrait**, non installé | Même échelle YAGNI que ponytail, déclenché sur *toute* tâche de code, 21 packs de langages, scripts Python, dossier `.clean/`. Deux disciplines « always-on » se contrediraient. Le pack Laravel et la liste d'agent smells sont repris dans `yass:laravel` et `yass:reviewer`. |
| [refactoring.guru](https://refactoring.guru/) | Skill **`craft`** | Le modèle n'a pas besoin qu'on lui réexplique le GoF ; il lui manque le *jugement* : quand un pattern se justifie, et sa forme Laravel. Le catalogue est rédigé à part (le contenu du site est protégé) et renvoie vers le site. |
| [Stack Overflow MCP](https://agents.stackoverflow.com/mcp) | Profil `core`, utilisé par `bug-hunt` | MCP HTTP + OAuth (`/mcp` la première fois). Règle : on n'envoie que des messages d'erreur généralisés, jamais de code projet. |
| [Sloppy](https://github.com/TeamSloppy/Sloppy) | **Écarté** | C'est un runtime multi-agents en Swift (daemon, dashboard, AGPL) : un control plane de plus, pas un skill. Ce que tu cherches, des sous-agents qui collaborent, Claude Code le fait nativement (sous-agents parallèles, worktrees). Il manquait un protocole qui se déclenche sans le demander dans le prompt : c'est `squad`. |
| [claude-seo](https://github.com/AgricIDaniel/claude-seo) | Profil **`seo` local** | 26 skills et 19 agents : trop lourd pour être permanent. Activé le temps d'un audit, puis retiré. |
| [Laravel Boost](https://github.com/laravel/boost) | **Standard** du profil `laravel` | Docs versionnées, schéma, routes, logs et tinker via MCP, plus des guidelines maintenues par l'équipe Laravel. `yass:laravel` ne duplique pas ce qu'elles couvrent. |
| [ux-ui-agent-skills](https://github.com/plugin87/ux-ui-agent-skills) | Profil **`front`** | Il a un hook SessionStart et 15 skills : seulement sur les projets avec de l'UI. |

**Tension assumée, ponytail vs craft** : ponytail décide *si* du code doit exister, craft décide *comment* le structurer une fois la complexité réelle. Un pattern sans smell prouvé (`file:line`, au moins deux cas présents) est refusé, et craft peut conclure « supprime l'abstraction ».

## Structure

```
.claude-plugin/marketplace.json   marketplace « yass »
plugins/yass/                     le plugin (skills + agents)
profiles/*.json                   fragments de settings par profil (+ global.json)
templates/CLAUDE.md               bloc workflow injecté dans les projets
bin/yass                          installeur (bash + jq)
```

Ajouter un profil = déposer un `profiles/<nom>.json` (`target`, `settings`, `mcp`, `setup`, `notes`) ; `yass` le prend en charge sans autre modification.

## Crédits

dstoic agent-skills (MIT) · ponytail (MIT) · clean-code-skills (MIT, pack Laravel adapté) · claude-seo (MIT) · ux-ui-agent-skills · refactoring.guru (référence, non copié).
