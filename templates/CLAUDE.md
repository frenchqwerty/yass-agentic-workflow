<!-- yass:begin — bloc géré par yass, régénéré à chaque init/add/rm/update. Tes règles projet vont en dehors du bloc. -->
## Workflow (yass)

Profils actifs : {{PROFILES}}

**Livraison** : `/yass:flow`, une phase à la fois, avec une gate à chaque sortie.
DEFINE (spec) → PLAN → BUILD → TEST → QA (spec ↔ implémentation, agent-browser si UI) → OPTIMISE → DOCUMENTATE (tech + non-tech) → SHIP (runbook) → LEARN.
Pour un petit changement clair, enchaîne directement BUILD → TEST → OPTIMISE, sans cérémonie.

**Posture** : ponytail `full`, soit le plus petit changement complet. Les patterns n'arrivent que si un smell les justifie (`/yass:craft`). Aux grandes frontières (schéma, API publique, suppression de données, dépendance ajoutée), propose au lieu d'agir.

| Situation | Move |
|---|---|
| Feature / changement > ~1 h, ou reprise | `/yass:flow` (sans argument : reprend à la bonne phase) |
| Problème flou, choix d'archi | `/frame-problem` → `/brainstorm` ou `/investigate` |
| Tranches indépendantes | `/yass:squad` |
| Où vit X, qui appelle Y, impact d'un changement | `graphify query "…"` · `explain X` · `path A B` · `affected X`, avant grep ; `graphify update .` après un BUILD |
| Bug, erreur, test rouge | `/yass:bug-hunt` : causes connues (docs, web, issues) **avant** de creuser ; après 2 hypothèses falsifiées → `/troubleshoot` |
| Avant merge | agents `yass:reviewer` + devil-advocate, en parallèle |
| Remettre en cause une décision | `/challenge` |
| UI (profil front) | `/design-screen`, `/design-component`, `/design-review` |
| SEO (à la demande) | `yass add seo`, redémarrer, `/seo` ; puis `yass rm seo` |
| Session | `/load-context` · `/save-context` · `/commit-repo` · longue session : `/post-mortem` |

**Règles**
- **Code sans commentaires** : nommer, extraire une méthode bien nommée, ou supprimer. Ne survivent que le *pourquoi* non évident et les annotations d'outils (`@param` génériques, `@phpstan-ignore` + raison). Un hook signale le reste.
- **Schémas dans les `.md`** : toujours en Mermaid.
- **Tokens** : pour une sortie longue (tests, logs, gros diff), préfixe la commande par `rtk` s'il est installé (`rtk test <cmd>`, `rtk log <fichier>`, `rtk git diff`) ; lance les autres telles quelles. S'il manque un détail, relance une commande plus ciblée, jamais un dump brut. Interroge le graphe de code (si `graphify-out/` existe) et le MCP Boost (Laravel) avant de lire de gros fichiers.
- **Vérification** : ne jamais annoncer « fait » sans commande lancée ; dire ce qui n'a pas tourné.
- **Apprendre** : une correction, un capteur qui se répète ou une cause non évidente donne une ligne dans `.claude/learnings.md`. Vu 2× : la ligne devient une règle projet. Règle encore violée : on en fait un capteur (test `arch()`, Larastan, hook).

@.claude/learnings.md
<!-- yass:end -->
