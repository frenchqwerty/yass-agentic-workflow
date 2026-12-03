# yass-agentic-workflow

Un environnement Claude Code **léger, portable projet par projet**, orienté dev (Laravel d'abord).

Principe : un socle minimal chargé partout, le reste activé par **profil**, uniquement dans les projets qui en ont besoin.

```mermaid
flowchart TB
  subgraph G["Global · ~/.claude · toujours chargé"]
    g1["contexte (save/load) · commits · devil's advocate<br/>résolution de problèmes (frame, troubleshoot, challenge…)<br/>outillage · yass"]
  end
  subgraph P["Projet · .claude/settings.json · commité · yass init"]
    p1["core : OpenSpec · ponytail · yass · graphe de code graphify"]
    p2["laravel : Laravel Boost (MCP + guidelines) · PhpStorm"]
    p3["front : ux-ui-agent-skills · agent-browser"]
  end
  subgraph L["Perso · .claude/settings.local.json · à la demande"]
    l1["seo : claude-seo · yass add seo … yass rm seo"]
    l2["wordpress : réactive les skills WordPress de ~/.claude/skills"]
  end
  G --> P --> L
```

## Installation (une fois)

Requis : `jq`, `node` (hooks de ponytail) et **uv** (installe graphify, le graphe de code : `brew install uv`). Optionnel : **RTK** (compresse les sorties longues : `brew install rtk`).

```bash
git clone git@github.com:frenchqwerty/yass-agentic-workflow.git ~/projects/yass-agentic-workflow
ln -s ~/projects/yass-agentic-workflow/bin/yass ~/.local/bin/yass   # ou tout dossier du PATH

yass global            # montre ce qui changerait dans ~/.claude/settings.json
yass global --apply    # applique (sauvegarde .bak-* à côté) + installe le plugin yass
```

Le socle global et le profil `core` règlent `"attribution": {"commit": "", "pr": ""}` : aucun `Co-Authored-By: Claude` ni mention Claude dans les commits et les PR, pour toi comme pour l'équipe.

RTK s'utilise à la demande : l'agent préfixe les commandes à sortie longue (`rtk test <cmd>`, `rtk log <fichier>`, `rtk git diff`). Aucun hook ne réécrit les commandes, car le mode auto bloque celles qui changent après leur contrôle. N'utilise donc pas `rtk init -g`, qui installe ce type de hook. `rtk gain` affiche les tokens économisés.

## Activer un projet

```bash
cd ~/projects/mon-app
yass init              # core (+ graphe de code), + laravel si composer.json requiert laravel/framework
                       #   → propose d'installer Laravel Boost (composer + boost:install)
yass init --yes        # idem, sans confirmation
yass status            # profils actifs, outils présents, versions de yass, plugins manquants
yass update            # met le projet à jour (voir plus bas)
yass profiles          # profils disponibles
```

`yass init` installe graphify et construit le graphe de code (voir plus bas), puis écrit quatre choses :

- `.claude/settings.json` : marketplaces, plugins et règles de permissions du projet (voir plus bas). Il est commité, donc un coéquipier qui clone le projet se voit proposer l'installation au démarrage de Claude Code.
- `.mcp.json` : les serveurs MCP des profils, s'ils en déclarent, et celui de Laravel Boost (ajouté par `boost:install`).
- `.claude/learnings.md` : la mémoire d'apprentissage du projet (commitée).
- un bloc géré dans `CLAUDE.md` : le routeur du workflow décrit plus bas. Tes règles projet vont **en dehors** du bloc `<!-- yass:begin/end -->`, qui est régénéré à chaque `init`/`add`/`rm`/`update`.

Redémarre ensuite Claude Code dans le projet.

## Mettre à jour un projet

```bash
git -C ~/projects/yass-agentic-workflow pull   # la version la plus récente de yass
cd ~/projects/mon-app && yass update
yass update --no-plugins                       # fichiers du projet seulement
```

`yass update` fait quatre choses :

- il ajoute les règles de permissions qui manquent pour les profils actifs, sans toucher aux tiennes ;
- il retire de `.mcp.json` les serveurs que yass ne fournit plus (`retired.mcp` dans les profils). Un serveur dont la config a été personnalisée est conservé et signalé ;
- il régénère le bloc yass de `CLAUDE.md` ;
- il met à jour le plugin `yass` dans chaque scope qui concerne ce projet, puis liste les écarts de version et les plugins manquants.

Les plugins tiers ne sont jamais mis à jour automatiquement : lis leurs changements, puis lance `claude plugin update <plugin>`. Redémarre ensuite Claude Code.

## Permissions

| Profil | Règle | Effet |
|---|---|---|
| core | `deny` | Claude ne lit pas `.env` (et `.local`, `.production`, `.staging`, `.backup`), `auth.json`, `*.pem`, `*.key`, ni les clés SSH. `.env.example` et `.env.testing` restent lisibles |
| core | `ask` | confirmation avant `git push`, y compris `git -C … push` et `rtk git push` |
| laravel | `ask` | confirmation avant `artisan migrate:fresh`, `migrate:refresh`, `migrate:reset` et `db:wipe`, y compris via Sail ou Docker |

Les confirmations s'appliquent aussi en mode auto. Les règles `deny` couvrent les outils de lecture et les commandes Bash que Claude Code reconnaît (`cat`, `head`, `sed`…). C'est un garde-fou, pas un bac à sable : un `grep -r` ou un script peut encore lire un `.env`, et une commande écrite autrement (`bash -c '…'`) échappe aux règles. Pour un vrai cloisonnement, active le sandbox de Claude Code.

`yass init`, `add` et `update` ajoutent leurs règles aux tiennes ; `yass rm` retire celles du profil.

## Le workflow : `/yass:flow`

Huit phases, une gate à chaque sortie. Le dossier OpenSpec `openspec/changes/<id>/` est la source de vérité : chaque phase le lit et y dépose son livrable.

```mermaid
flowchart LR
  D[DEFINE] --> P[PLAN] --> B[BUILD] --> T[TEST] --> Q[QA] --> O[OPTIMISE] --> DOC[DOCUMENTATE] --> S[SHIP] --> L[LEARN]
  Q -- écart de spec --> D
  Q -- design inadapté --> P
  T -- bug --> B
  L -. règles et capteurs .-> D
```

| Phase | Ce qui se passe | Livrable | Gate |
|---|---|---|---|
| **DEFINE** | `/openspec-plan` : quoi, pourquoi, hors périmètre ; scénarios GIVEN/WHEN/THEN, `[ui]` si visibles ; points de contact tirés du graphe | `proposal.md`, `specs/` | **tu valides le périmètre** |
| **PLAN** | `/openspec-design` (+ `/yass:craft`), section **Impact** (`graphify affected`), tâches, revue tech lead | `design.md`, `tasks.md` | chaque tâche → un scénario + son test |
| **BUILD** | `/openspec-develop`, ou `/yass:squad` si les tranches sont disjointes | code | lint propre, aucun commentaire signalé |
| **TEST** | un test Pest par scénario au minimum | `test-logs/` | suite verte |
| **QA** | agent `yass:qa` en contexte frais : matrice scénario → test → code ; **agent-browser** parcourt les scénarios UI | `qa.md` | verdict `aligned` |
| **OPTIMISE** | `/simplify`, suppression des commentaires, noms, formes ; comportement figé | — | tests verts, diff plus simple |
| **DOCUMENTATE** | doc tech (flux et données en Mermaid) + doc non-tech (usage, limites, FAQ) | `docs/…`, `release-note.md` | lisible par chacun des deux lecteurs |
| **SHIP** | runbook : pré-vol, déploiement, vérification, rollback, communication. L'agent ne déploie jamais | `runbook.md` | **tu donnes le go** |
| **LEARN** | leçons → règles → capteurs | `.claude/learnings.md` | — |

`/yass:flow` sans argument reprend le change en cours à la bonne phase ; `/yass:flow qa` lance une phase précise. Pour un petit changement clair, pas de cérémonie : BUILD → TEST → OPTIMISE.

### Restitution : lisible quand tu es fatigué

Le bloc yass impose un format à chaque message qui te rend la main : le résultat en une phrase sur la première ligne (✅ fait, ⚠️ partiel, ❌ bloqué ou ❓ besoin de toi), puis `À toi :` et `Pas vérifié :` s'il y a lieu, en 8 lignes au plus. Le détail reste dans les fichiers, et chaque décision arrive sous la forme d'une seule question avec une recommandation.

```text
✅ Export CSV des factures livré et testé (6 tests verts).
À toi : vérifier le fichier exporté sur la recette → php artisan serve, /invoices/export
Pas vérifié : volume > 10 000 factures.
```

### Exemple : une feature Laravel

```text
> /yass:flow Ajouter l'export CSV des factures, filtrable par période
  DEFINE   → proposal + 4 scénarios (dont 2 [ui]) ; tu valides
  PLAN     → Action ExportInvoices + Query object (craft) ; Impact : InvoiceQuery → 3 appelants, 1 sans test → tâche de non-régression
             Ship notes : index sur invoices.issued_at
  BUILD    → 2 tranches disjointes (export / UI filtres) : yass:squad, worktrees isolés
  TEST     → 4 scénarios ↔ 6 tests Pest, verts
  QA       → yass:qa : matrice OK, agent-browser filtre la période et télécharge → aligned
  OPTIMISE → -38 lignes, 3 commentaires supprimés, suite verte
  DOCUMENTATE → docs/tech/export-factures.md (sequenceDiagram) + docs/guide/export-factures.md
  SHIP     → runbook.md (migrate --force, queue:restart, smoke /invoices/export) ; tu donnes le go
  LEARN    → 1 leçon ajoutée
```

### Exemple : un bug

```text
> /yass:bug-hunt SQLSTATE[23000]: Integrity constraint violation sur la création d'abonnement
  → capture : erreur exacte, versions, git log
  → causes connues d'abord (docs via Boost, web, issues), avec l'erreur anonymisée : une piste ? on vérifie
  → seulement ensuite : logs, Laravel Boost (dernière erreur, schéma), appelants (graphify affected)
  → test Pest qui reproduit, fix à la racine, test vert ; cause non évidente → learnings
```

### Autres moves

| Situation | Move |
|---|---|
| Reprendre / clore une session | `/load-context` · `/save-context` · `/commit-repo` |
| Problème flou, choix d'archi | `/frame-problem` → `/brainstorm` ou `/investigate` |
| Bloqué après 2 hypothèses | `/troubleshoot` |
| Remettre en cause une décision | `/challenge` |
| Avant merge | agents `yass:reviewer` + devil-advocate, en parallèle |
| Longue session difficile | `/post-mortem`, puis ses leçons → learnings |

## Harness : guides, capteurs, apprentissage

Le système s'améliore tout seul en suivant un cliquet :

- une erreur vue une fois devient une **leçon** ;
- vue deux fois, elle devient une **règle** ;
- une règle violée malgré tout devient un **capteur** automatique.

```mermaid
flowchart LR
  subgraph Guides["Guides (avant d'agir)"]
    g1[CLAUDE.md + bloc yass]
    g2[.claude/learnings.md]
    g3[skills laravel · craft · flow]
  end
  subgraph Capteurs["Capteurs (après avoir agi)"]
    c1["calculés : tests, Pint, Larastan,<br/>tests arch(), hook commentaires,<br/>graphify affected"]
    c2["inférentiels : yass:reviewer, yass:qa,<br/>devil-advocate, design-critic"]
  end
  Guides --> A((agent)) --> Capteurs
  Capteurs -- leçon --> g2
  g2 -- vue 2× --> g1
  g1 -- violée encore --> c1
```

Les hooks du plugin `yass` :

| Hook | Rôle | Portée |
|---|---|---|
| `PostToolUse` Edit/Write → capteur commentaires | signale les commentaires ajoutés par l'édition, pas ceux déjà présents ; garde le *pourquoi* non évident et les annotations d'outils (`@param` génériques, `@phpstan-ignore`) | projets yass |
| `PreToolUse` Bash/Grep/Read/Glob → garde-fou graphe | avant un grep ou la lecture d'un fichier source, rappelle `graphify query` (rappel plafonné par agent, jamais bloquant) | projets yass avec `graphify-out/graph.json` |
| `SessionStart` → graphe frais | reconstruit le graphe en arrière-plan (incrémental, AST, sans LLM) ; après un compact, le rappelle | idem |
| `UserPromptSubmit` → relance d'apprentissage | si ton message ressemble à une correction ou à une règle durable (« non, … », « désormais… »), rappelle à l'agent de consigner la leçon | projets yass |

## Le graphe de code (embarqué)

Installé et construit par `yass init`, dans tous les projets. [graphify](https://github.com/Graphify-Labs/graphify) parse le code en local avec tree-sitter : classes, méthodes, appels, imports, héritage, regroupés en communautés. Il n'appelle aucun LLM et ne crée pas de base vectorielle. L'agent interroge ce graphe au lieu de faire des grep et de lire des fichiers entiers, et il voit l'impact d'un changement avant de l'écrire.

```bash
yass init
#   ? graphify (graphe de code, CLI via uv) → uv tool install --force graphifyy  [y/N]
#   ? graphify-out/ ignoré par git → printf 'graphify-out/\n' >> .gitignore  [y/N]
#   ? construction du graphe de code (AST, sans LLM) → graphify update .  [y/N]
```

Le plugin `yass` branche les hooks : rappel de `graphify query` avant un grep, graphe reconstruit en arrière-plan à chaque démarrage de session. Un coéquipier qui n'a pas encore graphify n'y perd rien : tout reste sans effet chez lui jusqu'à son `yass init`.

Où il sert :

| Moment | Ce que fait le graphe |
|---|---|
| DEFINE | `graphify query` sur les noms du domaine : points de contact existants dans `proposal.md` |
| PLAN | `graphify affected` sur chaque symbole modifié : section **Impact** (Mermaid) dans `design.md`, tâche de non-régression pour chaque appelant non couvert, devil-advocate si un god node est touché |
| BUILD (squad) | découpage des tranches selon les communautés, disjonction vérifiée avec `affected` |
| QA, revue | `affected` sur le diff : appelants hors diff sans test → `UNTESTED` |
| DOCUMENTATE | `graphify path A B` : squelette du `sequenceDiagram` |
| bug-hunt, craft | appelants et chemin des données ; god nodes et cycles d'imports comme pistes de smells |

```text
> graphify query "comment l'abonnement crée la facture ?"
> graphify affected "InvoiceQuery" --depth 3
> graphify path "SubscriptionController" "InvoiceMailer"
> open graphify-out/graph.html                 vue interactive
```

`graphify-out/` n'est pas commité : le graphe est réécrit en entier à chaque build, et chacun le reconstruit en quelques secondes. Ne lance pas `graphify claude install` dans un projet yass : cette commande écrit un chemin absolu dans `.claude/settings.json`, que l'équipe partage.

## Activer le front (interfaces)

Pour un projet avec de l'UI. Le profil est **partagé** : il est commité, et l'équipe l'a aussi. Il propose d'installer **agent-browser** (CLI + Chromium), qui donne des yeux à la phase QA.

```bash
yass add front
# ✓ front → .claude/settings.json
#   ? agent-browser (CLI + Chromium, pour la phase QA) → npm i -g agent-browser && agent-browser install  [y/N]
```

Redémarre Claude Code, puis :

```text
> /design-tokens        palette, typo, espacements en tokens DTCG
> /design-component     un composant (états, variantes, a11y)
> /design-screen        un écran complet à partir des composants
> /a11y-audit           audit WCAG 2.2
> /design-review        revue de l'UI ; l'agent design-critic juge le rendu
> /yass:flow qa         scénarios [ui] joués dans un vrai navigateur (URL locale uniquement)
```

Pour le retirer : `yass rm front`.

## Activer le SEO (à la demande)

Le profil est **local** : il va dans `.claude/settings.local.json`, n'est pas commité, et ne pèse que le temps de l'audit.

```bash
yass add seo
# ✓ seo → .claude/settings.local.json
#   → Redémarre Claude Code puis tape /seo. Certaines analyses demandent Python 3.
```

Redémarre Claude Code, puis :

```text
> /seo                                   liste des commandes
> /seo audit https://mon-site.fr         audit complet, agents en parallèle, plan d'action priorisé
> /seo technical https://mon-site.fr     crawl, indexation, Core Web Vitals
> /seo schema https://mon-site.fr/page   données structurées Schema.org
> /seo geo https://mon-site.fr           visibilité dans les recherches IA
```

Une fois fini :

```bash
yass rm seo
# ✗ seo retiré de .claude/settings.local.json
```

## Activer WordPress

Claude Code réserve environ 1 % du contexte à la liste des skills. Quand elle déborde, il retire d'abord la description des skills les moins utilisées, donc leurs déclencheurs. Le socle global masque pour cette raison les 14 skills WordPress de `~/.claude/skills` (réglage `skillOverrides`, aucun fichier déplacé). Elles se lancent toujours à la main avec `/<nom>`.

```bash
yass add wordpress     # les réactive dans ce projet (.claude/settings.local.json)
yass rm wordpress
```

## Le plugin `yass`

| Élément | Rôle |
|---|---|
| `/yass:flow` | Le workflow en 8 phases + LEARN, avec ses gates. Les références QA, OPTIMISE, DOCUMENTATE, SHIP et LEARN sont lues à la demande. |
| `/yass:craft` | Smell → refactoring → pattern. SOLID en questions diagnostiques, forme Laravel native d'abord ; signale aussi la sur-ingénierie. |
| `/yass:laravel` | Conventions Laravel (placement, règles, Pest, Pint/Larastan, smells). S'appuie sur le MCP Laravel Boost pour tout ce qui dépend de la version. Section **House rules** à personnaliser. |
| `/yass:bug-hunt` | Capture → **causes connues d'abord** (docs, web, issues) → fouille locale ciblée → test rouge → fix à la racine → leçon. |
| `/yass:squad` | Équipe de sous-agents : scouts, builders en worktrees isolés, critiques en contexte frais ; le thread principal intègre. Ne se lance que si le travail se découpe vraiment. |
| agent `yass:qa` | QA en contexte frais : alignement spec ↔ implémentation, agent-browser pour l'UI. |
| agent `yass:reviewer` | Revue en lecture seule : bugs hors diff, sécurité, N+1, tests manquants, code à couper. |
| agent `yass:implementer` | Builder d'une tranche, limité à ses fichiers, rapport en 10 lignes. |
| hooks | Capteur de commentaires, garde-fou et rafraîchissement du graphe de code, relance d'apprentissage (voir *Harness*). |

## Structure du repo

```mermaid
flowchart LR
  R[repo] --> M[".claude-plugin/marketplace.json<br/>marketplace « yass »"]
  R --> PL["plugins/yass/<br/>skills · agents · hooks"]
  R --> PR["profiles/*.json<br/>un fichier par profil + global.json"]
  R --> T["templates/CLAUDE.md<br/>bloc injecté dans les projets"]
  R --> B["bin/yass<br/>installeur bash + jq"]
  R --> TE["tests/run.sh<br/>lancé par la CI (Linux + macOS)"]
```

Ajouter un profil = déposer un `profiles/<nom>.json` (`description`, `target`, `settings`, `mcp`, `retired`, `setup`, `notes`) ; `yass` le prend en charge sans autre modification. Les étapes `setup` sont idempotentes (`unless` / `run`) : sautées si elles sont déjà faites, confirmées une à une sinon, lancées d'office avec `--yes`.

Après une modif du plugin : lancer `tests/run.sh`, pousser sur GitHub, puis lancer `yass update` dans chaque projet.
