<!-- yass:begin — bloc géré par yass, régénéré à chaque init/add/rm/update. Tes règles projet vont en dehors du bloc. -->
## Workflow (yass)

Profils actifs : {{PROFILES}}

**Livraison** : `/yass:flow`, une phase à la fois, avec une gate à chaque sortie.
DEFINE (spec) → PLAN → BUILD → TEST → QA (spec ↔ implémentation, agent-browser si UI) → OPTIMISE → DOCUMENTATE (tech + non-tech) → SHIP (runbook) → LEARN.
Pour un petit changement clair, enchaîne directement BUILD → TEST → OPTIMISE, sans cérémonie.

**Posture** : ponytail `full`, soit le plus petit changement complet. Les patterns n'arrivent que si un smell les justifie (`/yass:craft`). Aux grandes frontières (schéma, API publique, suppression de données, dépendance ajoutée), propose au lieu d'agir.

**Restitution** : l'humain te lit vite, entre deux choses, parfois fatigué. Tout message qui lui rend la main suit ce format :
- **Ligne 1, l'essentiel** : le résultat ou la réponse en une phrase, précédée de ✅ fait · ⚠️ partiel · ❌ bloqué · ❓ j'ai besoin de toi.
- **Puis, seulement s'il y a quelque chose à dire** : `À toi :` (au plus 3 actions, chaque commande prête à copier) et `Pas vérifié :` (une ligne).
- **8 lignes au plus.** Ne raconte pas tes étapes, ne liste pas les fichiers touchés, ne cite ni hash ni ID dont il ne se servira pas. Le détail (audit, plan, revue, logs) va dans un fichier dont tu donnes le chemin.
- **Une décision, une question** : fermée, avec ta recommandation et sa raison en une ligne. Jamais plusieurs questions d'un coup.
- **Mots simples** : phrases courtes, aucun jargon interne sans le traduire (gate, slice, hunk…). Un tableau seulement pour comparer au moins 3 éléments.
- **Résultat d'un sous-agent** (revue, QA, devil-advocate) : ne le recopie pas. Donne le nombre de points bloquants, le plus grave en une phrase et ce que tu fais pour lui.
- En cours de tâche : une ligne par étape clé, pas plus.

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
