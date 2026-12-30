# einvoicing-connect passe en trunk : `bin/ci` pour la porte locale
- Date : 2026-12-30
- Auteur : Nathan
- SHA de base : ddb5490
- Risque : ordinaire (outillage CI et documentation, aucun code applicatif)
- Relu par : claude
- Statut: landed

## Pourquoi

Vague 2 du passage de tous les projets hors Manda en trunk (`~/Workspace/SXN-Labs/trunk/docs/specs/2026-12-29-migration-trunk/decisions.md`). La porte locale `trunk gate ci` exécute `bin/ci` sur la VM `ci` du Mac `server`.

## Ce qui change (et ce qui disparaît)

- `bin/ci` : en bash, les jobs de `.github/workflows/ci.yml` à la suite : garde-fou des timeouts, RSpec sur les trois Ruby de la matrice (3.3.14, 4.0.10, 4.1.0 ; `COVERAGE_GATE=1` sur la 4.0 seule, comme le workflow), RuboCop, bundle-audit, lock installable sur le plancher, chargement en bundle isolé sur les trois Ruby. `BUNDLE_FROZEN=true` partout, comme le workflow.
- `.ruby-version` : 4.0.10, le Ruby du toolcache qui tient la jambe « 4.0 » du workflow (seuil de couverture, linters).
- `.github/workflows/ci.yml` : `master` devient `main` (branche par défaut renommée sur GitHub le 30/12), le temps que le workflow soit désactivé.
- `AGENTS.md`, `CLAUDE.md` : paragraphe trunk partagé (`docs/agents-snippet.md` de trunk).
- `.gitignore` : `/docs/progress/`.
- Hors dépôt : entrée `einvoicing-connect` dans `trunk/repos.py`, hook `pre-push` de trunk, remote `server` (`~/Backups/git/einvoicing-connect.git`).

## Décisions prises

- Ruby 3.3.14 (plancher du gemspec, `>= 3.3`) ajouté au toolcache de la VM par `ci-prewarm-ruby`, le même mécanisme que les autres versions.
- Publication : `trunk deploy einvoicing-connect` construit et pousse la gem quand la version du gemspec change, rien sinon.

## Review
| Source | Constat | Sort | Preuve |
|--------|---------|------|--------|
| claude | `bin/ci` relu contre ce que le dépôt vérifiait avant (workflow, Rakefile, README) ; aucune vérification retirée | aucun bloquant | porte verte sur ce commit (trailers) |

## Porte
Les trailers du commit atterri (`Gate-CI`, `Gate-CodeScene`) donnent les lignes exactes.
- QA, captures : sans objet (aucun rendu).

## Issues fermées
Aucune.
