<!-- yass:begin — bloc géré par yass, régénéré à chaque init/add/rm. Tes règles projet vont en dehors du bloc. -->
## Workflow (yass)

Profils actifs : {{PROFILES}}

**Posture par défaut** : ponytail `full`, soit le plus petit changement complet. Les patterns n'arrivent que si un smell les justifie (`/yass:craft`). Propose, n'agis pas, aux grandes frontières (schéma, API publique, suppression de données, dépendance ajoutée) ; ailleurs, avance.

| Situation | Move |
|---|---|
| Petit changement clair | le faire directement, tests compris |
| Problème flou, choix d'archi | `/frame-problem` → `/brainstorm` ou `/investigate` |
| Feature / changement > ~1 h | `/openspec-plan` → `/openspec-design` (+ `/yass:craft`) → `/openspec-develop` → `/openspec-review` → `/openspec-test` |
| Travail découpable en tranches indépendantes | `/yass:squad` |
| Bug, erreur, test rouge | `/yass:bug-hunt` (Stack Overflow MCP avant le web) ; bloqué après 2 hypothèses → `/troubleshoot` |
| Avant merge | agent `yass:reviewer` + agent devil-advocate, en parallèle |
| Remettre en cause une décision | `/challenge` |
| UI (profil front) | `/design-screen`, `/design-component`, `/design-review` |
| SEO (à la demande) | `yass add seo`, redémarrer, `/seo` ; puis `yass rm seo` |
| Fin / reprise de session | `/save-context` / `/load-context` ; commit : `/commit-repo` |

**Vérification** : ne jamais annoncer « fait » sans avoir lancé une commande ; dire ce qui n'a pas tourné.
<!-- yass:end -->
