# einvoicing-connect : import de l'historique GitHub (PR et issues)
- Date : 2026-12-30
- Auteur : Nathan
- SHA de base : ff825050fe0e0edf8a631772a0ff3c5e7b34fac8
- Risque : ordinaire (documentation seule, aucun code applicatif)
- Relu par : claude
- Statut: landed

## Pourquoi

einvoicing-connect est trunk depuis l'atterrissage de son passage en trunk : les PR et les issues GitHub, qui expliquent le code, vivent désormais dans le dépôt, comme pour les pilotes. Il faut les importer avant de désactiver les issues sur GitHub.

## Ce qui change (et ce qui disparaît)

- `docs/history/pulls/<n>-<slug>.md` : les 18 PR de `sxnlabs/einvoicing-connect` (description, commentaires, revues, fils de review, réactions, checks finaux).
- `docs/issues/gh-<n>-<slug>.md` : les 1 issues GitHub (0 ouvertes) avec commentaires et statut.
- Pièces jointes : Aucune image.
- Export brut (JSON de l'API GitHub) archivé hors dépôt dans `~/Backups/github-export/sxnlabs-einvoicing-connect/`.

## Décisions prises

- Import par `python3.15 -m trunk.gh_import sxnlabs/einvoicing-connect --assets-dir …`, comme pour GECOBAT.
- Comptes vérifiés contre `gh api search/issues` : 18 PR et 1 issues, identiques. PR #13 comparée à `gh pr view` : titre identique.
- Aucune PR ouverte au moment de l'import.

## Review
| Source | Constat | Sort | Preuve |
|--------|---------|------|--------|
| claude | Import GitHub : aucun motif de secret (jetons GitHub, Stripe, AWS, Scaleway, Slack, clés privées) ; comptes identiques à GitHub ; pièces jointes hors du dépôt | aucun bloquant | `grep -rnE` des motifs sur `docs/history` et `docs/issues` : 0 résultat ; `find docs/history docs/issues -type f ! -name '*.md'` : 0 |

## Porte
Les trailers du commit atterri (`Gate-CI`, `Gate-CodeScene`) donnent les lignes exactes.
- QA, captures : sans objet (aucun rendu).

## Issues fermées
Aucune.
