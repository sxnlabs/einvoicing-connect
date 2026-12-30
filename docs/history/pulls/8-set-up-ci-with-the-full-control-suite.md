# Set up CI with the full control suite

Pull request #8

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-08-31T09:11:44Z
- Mise à jour : 2026-08-31T10:11:35Z
- Fermée : 2026-08-31T09:56:20Z
- Fusionnée : 2026-08-31T09:56:20Z
- Fusionnée par : 4e4c52
- Branche : `claude/setup-ci` vers `master`
- Commit de fusion : `d2d48e0b6f4f21d46a2361fe3d291f111fd98518`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/8

## Description

> Basée sur `claude/declare-runtime-deps` ([#7](https://github.com/sxnlabs/einvoicing-connect/pull/7)). GitHub rebasera la base sur `master` au merge de celle-ci.

Ce dépôt n'avait **aucune CI**. Cinq jobs, calqués sur ceux d'einvoicing : `test` sur Ruby 3.2 et 4.0, `lint`, `audit`, `lock`, `isolation`.

## Le blocage à lever d'abord

Le Gemfile faisait `gem "einvoicing", path: "../einvoicing"`. Ce chemin n'existe pas sur un runner : `bundle install` mourait avant le premier test — et un clone nu de ce dépôt était déjà cassé par là. `einvoicing` se résout maintenant depuis RubyGems, comme chez n'importe quel consommateur, ce qui est aussi la seule manière pour le job `isolation` de tester ce que les gens installent vraiment.

Pour travailler sur les deux gems en même temps, il faut désormais éditer le Gemfile localement sans committer l'édition.

## Les deux jobs qui portent le sujet

**`lock`** — `bundle update` résout contre la machine qui le lance : sur un poste en 4.0 il choisit une gem exigeant `>= 3.3` et le lockfile cesse d'installer sur le plancher déclaré. Une gem que le script n'a pas pu lire compte comme un échec, pas comme un succès.

**`isolation`** — c'est le job qui aurait attrapé le `base64` non déclaré. Il part de la **gem construite**, pas du répertoire de travail : une source `path` n'applique jamais `s.files`. Concrètement, retirer `Dir["config/locales/*.yml"]` du gemspec produirait un paquet sans aucune traduction et les neuf `I18n.t` de `lib/` renverraient « translation missing » chez le consommateur — avec une CI entièrement verte si le job travaillait sur le checkout.

## bundler-audit a trouvé de vraies vulnérabilités

Trois advisories `activesupport`, une **high** sur `addressable`, quatre sur `mcp` (tiré par rubocop 1.85, que rubocop 1.90 abandonne). Le lockfile est rafraîchi ici, il n'en reste aucune.

## Le reste

- `BUNDLE_FROZEN` posé pour tout le workflow : `bundler-cache` lance un `bundle install` non gelé, donc sans ça chaque job validait un lockfile qu'il venait de réécrire.
- `ci-guard.yml` et `ci-timeout-guard.py` viennent d'einvoicing — ils refusent un job sans `timeout-minutes`, après seize jobs figés sur `apt-get` en août pour 5834 minutes facturées. Deux trous sont fermés au passage : un `timeout-minutes` d'**étape** satisfaisait le contrôle du job, et une indentation à quatre espaces faisait ne voir aucun job.
- SimpleCov, cliquet sur ce que la suite atteint déjà. Appliqué au seul run complet et au seul leg `COVERAGE_GATE`.
- i18n-tasks essayé puis abandonné : zéro clé détectée (wrapper `I18n.t` préfixé), donc `missing` faussement parfait et `unused` faussement total, pour railties plus quarante gems dont `rbs 4.x` qui cassait le plancher 3.2. Remplacé par `spec/locales_spec.rb`, sans dépendance.
- Un `.gitignore` — le dépôt n'en avait pas, d'où les `.gem` construits qui traînent à la racine. Il n'ignore pas `Gemfile.lock` : le lock est committé exprès, et le job `lock` existe pour le garder installable.

## État connu

Le job `isolation` est **rouge** tant qu'einvoicing corrigée n'est pas publiée : il résout `einvoicing` depuis RubyGems, où 0.9.2 lève encore `cannot load such file -- bigdecimal`. Sur le leg 3.2 il est déjà vert, bigdecimal y étant encore une default gem. À merger après [einvoicing#22](https://github.com/sxnlabs/einvoicing/pull/22) et sa publication.

## Vérifications

`rspec` 140 / 0 · `rubocop` 32 fichiers / 0 offense · `bundle-audit` aucune vulnérabilité · `check_lock_ruby` OK sur 3.2 · `ci-timeout-guard` OK · `BUNDLE_FROZEN=true bundle check` satisfait. Clone nu vérifié installable sur 4.0.6 et 3.2.11.

## À trancher, hors périmètre

Quatre clés de traduction sont définies dans les deux locales et référencées nulle part dans `lib/` : `pennylane.invalid_invoice`, `ppf.missing_technical_account`, `fr.siret_api_error`, `fr.siret_not_found`. Supprimer des traductions dans une PR d'outillage serait du scope creep — dis-moi si tu veux que je les retire.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Fils de revue

### script/check_isolated_load.rb:145 (résolu)

**chatgpt-codex-connector** (2026-08-31T09:21:16Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

```diff
@@ -0,0 +1,164 @@
+#!/usr/bin/env ruby
+# frozen_string_literal: true
+
+# Builds the gem, installs the built package into a bundle that contains
+# nothing else, and loads it.
+#
+# The development bundle is a liar: it carries every gem the tooling needs, so a
+# `require` the gemspec forgot to declare resolves anyway and the suite stays
+# green. A consumer gets a LoadError instead. This script reproduces the
+# consumer's bundle.
+#
+# It works from the built package rather than the working directory on purpose.
+# A `path:` source exposes the checkout as it is and never applies `s.files`, so
+# it cannot see a file that the published gem leaves behind — an asset added
+# under lib/ and read at runtime would ship broken with a green check.
+#
+# What it does NOT cover: a `require` that only runs at call time. base64 in
+# einvoicing-connect and rexml here both sit inside method bodies and never fire
+# during a load. spec/runtime_dependencies_spec.rb reads lib/ statically and
+# covers those. Neither check replaces the other.
+#
+#   ruby script/check_isolated_load.rb [--project PATH]
+#
+# Exit status: 0 when the gem loads, 1 when it does not, 2 on a usage error.
+
+require "fileutils"
+require "tmpdir"
+
+project = Dir.pwd
+if (i = ARGV.index("--project"))
+  project = ARGV[i + 1] or abort("--project needs a path")
+end
+project = File.expand_path(project)
+
+gemspec_path = Dir[File.join(project, "*.gemspec")].first
+abort("no gemspec in #{project}") unless gemspec_path
+
+spec = Dir.chdir(project) { Gem::Specification.load(gemspec_path) }
+abort("cannot load #{gemspec_path}") unless spec
```
(tronqué : 84 lignes de plus)

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Verify packaged locale assets after loading**

If `s.files` later omits `config/locales/*.yml`, this check still succeeds: requiring the entry point merely adds the package's matching locale files to `I18n.load_path`, and an empty glob does not raise. The locale specs inspect the checkout rather than the built package, so both controls would remain green while consumers receive `translation missing` results. After loading, assert that the expected locale files or representative translations exist in the unpacked gem.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T09:30:59Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

Vérifié et corrigé en 25b95a5. Reproduit en retirant `Dir["config/locales/*.yml"]` du gemspec : le script sortait bien en 0. Il compare maintenant les assets runtime entre le checkout et le paquet construit, et sort en 1 avec `missing runtime assets: config/locales/*.yml`.

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

### .github/workflows/ci-guard.yml:19 (résolu)

**chatgpt-codex-connector** (2026-08-31T09:21:16Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

```diff
@@ -0,0 +1,38 @@
+name: Garde-fou CI
+
+# Ne se declenche que lorsqu'un workflow est touche. Le reste du temps il ne
+# consomme rien : c'est un garde-fou, pas une etape de build.
+#
+# Ce qu'il empeche : qu'un job reparte sans `timeout-minutes`. GitHub applique
+# alors 360 minutes, et facture les 360. Les 19 et 20 aout 2026, seize jobs se
+# sont figes sur `apt-get` dans deux depots : 5 834 minutes, 35 $. Le meme
+# incident sur un runner macOS avait coute 67 $ en debut de mois.
+#
+# C'est la deuxieme des quatre defenses. La premiere est le `timeout-minutes`
+# lui-meme ; la troisieme la sentinelle Hermes, qui annule ce qui tourne trop
+# longtemps quel que soit le depot ; la quatrieme le plafond de depense de
+# l'org. Voir Hermes : ci_couts_github_actions.md
+
+on:
+  pull_request:
+    paths:
+      - ".github/workflows/**"
```

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Run the guard when its checker changes**

When a PR changes only `script/ci-timeout-guard.py`, this workflow is skipped because the path filter covers only `.github/workflows/**`, and the main CI workflow does not invoke the checker. A broken or deliberately weakened checker can therefore merge unvalidated and allow subsequent workflow changes to bypass timeout enforcement; include the checker path in both trigger filters.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T09:31:01Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

Corrigé en 25b95a5 : `script/ci-timeout-guard.py` est ajouté aux deux path filters de ci-guard.yml. Affaiblir le vérificateur déclenche désormais son propre workflow.

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

### spec/spec_helper.rb:22 (résolu, obsolète)

**chatgpt-codex-connector** (2026-08-31T09:21:16Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

```diff
@@ -1,5 +1,30 @@
 # frozen_string_literal: true
 
+# Must load before anything under lib/, or the files already required by the
+# time SimpleCov starts are reported as entirely uncovered.
+require "simplecov"
+SimpleCov.start do
+  add_filter "/spec/"
+  enable_coverage :branch
+
+  # A ratchet, not a target: these are the numbers this suite already reaches,
+  # rounded down. Raise them when coverage improves, never lower them to make a
+  # branch pass — an uncovered line is a missing test, not a threshold problem.
+  #
+  # It only applies to a full run. Running one file — in a TDD loop, from an
+  # editor, in a pre-commit hook — would otherwise exit non-zero on coverage
+  # with every test passing.
+  #
+  # And in CI only on the leg that sets COVERAGE_GATE. The branch table the
+  # Coverage module produces is not identical across Ruby versions, and with
+  # four branches of headroom the 3.2 leg could drop under the floor without a
+  # line of code changing.
+  full_run = ARGV.none? { |argument| argument.start_with?("spec/") }
```

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Disable coverage gate for filtered RSpec runs**

When a developer runs a filtered subset such as `bundle exec rspec -e 'example name'`, or an editor supplies an absolute spec path, no argument starts with `spec/`, so `full_run` remains true and the local coverage gate is enforced against only that subset. The command can therefore exit nonzero despite all selected examples passing, contrary to the stated TDD behavior; detect RSpec filtering options and absolute spec paths as partial runs as well.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T09:31:02Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

Vérifié et corrigé en 25b95a5. `bundle exec rspec -e "..."` sortait bien en 2 avec tous les exemples sélectionnés au vert. Tout argument compte maintenant comme run partiel (`ARGV.empty?`), ce qui couvre aussi `-t @tag` et les chemins absolus.

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

### script/ci-timeout-guard.py:73 (résolu, obsolète)

**chatgpt-codex-connector** (2026-08-31T09:21:16Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

```diff
@@ -0,0 +1,140 @@
+#!/usr/bin/env python3
+"""Refuse un workflow dont un job n'a pas de `timeout-minutes`.
+
+Un job sans timeout explicite tourne jusqu'au plafond de 6 h de GitHub, et
+chaque minute est facturee. Les 19 et 20 aout 2026, seize jobs se sont figes
+sur l'etape `apt-get` de deux depots : 5 834 minutes, 35 $. Le meme incident sur
+un runner macOS en debut de mois avait coute 67 $. Aucun de ces jobs n'avait de
+`timeout-minutes` — GitHub applique alors 360 minutes par defaut.
+
+Ce garde-fou echoue si un seul job du depot repasse dans cet etat. Il ne depend
+que de la bibliotheque standard : il tourne en premiere etape, avant toute
+installation, pour que la CI casse en deux secondes et pas en six heures.
+
+    python3 script/ci-timeout-guard.py [--max N] [chemin ...]
+
+Analyse ligne a ligne, pas de PyYAML : c'est le prix de « zero dependance, des
+la premiere etape ». Le format vise est celui que GitHub impose de toute facon
+(cle de job indentee de deux espaces sous `jobs:`).
+"""
+from __future__ import annotations
+
+import re
+import sys
+from pathlib import Path
+
+JOBS_RE = re.compile(r"^jobs:[ \t]*(#.*)?$")
+# L'indentation sous `jobs:` n'est pas imposee par YAML : deux espaces est
+# l'usage, quatre est accepte par GitHub. Le motif se construit sur ce que le
+# fichier utilise vraiment, sinon aucun job n'est vu et tout passe au vert.
+JOB_KEY_TEMPLATE = r"^{indent}([A-Za-z0-9_-]+):[ \t]*(#.*)?$"
+TIMEOUT_RE = re.compile(r"^([ \t]*)timeout-minutes:[ \t]*(\S+)")
+# Un job qui delegue a un workflow reutilisable ne porte pas son propre
+# `runs-on` : le timeout vit dans le workflow appele, pas ici.
+USES_WORKFLOW_RE = re.compile(r"^\s+uses:[ \t]*\S+\.ya?ml(@\S+)?[ \t]*$")
+RUNS_ON_RE = re.compile(r"^\s+runs-on:")
+
+
+def audit(path: Path, ceiling: int) -> list[str]:
+    lines = path.read_text(encoding="utf-8").splitlines()
```
(tronqué : 34 lignes de plus)

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Restrict reusable-workflow detection to job level**

If a normal `runs-on` job contains a block-scalar script line such as `uses: generated.yml`, this unrestricted search classifies the whole job as a reusable-workflow call and skips its timeout check. A job with no `timeout-minutes` then passes the guard, so inspect only a job-level `uses` key at the expected indentation rather than matching arbitrary lines in steps or script bodies.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T09:31:03Z) sur le commit `9451951d2f2bc69548156b6f922fb96d4b5d3de2`

Vérifié et corrigé en 25b95a5. Reproduit avec un job dont un bloc de script contient `uses: generated.yml` : le garde-fou passait au vert. `uses:` et `runs-on:` sont maintenant lus à la seule indentation des clés du job.

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

### .github/workflows/ci.yml:7 (non résolu)

**chatgpt-codex-connector** (2026-08-31T09:37:58Z) sur le commit `25b95a5ec9e2db4531388974f749d520399aae11`

```diff
@@ -0,0 +1,105 @@
+name: CI
+
+on:
+  push:
+    branches: [master]
+  pull_request:
+    branches: [master]
```

**<sub><sub>![P1 Badge](https://img.shields.io/badge/P1-orange?style=flat)</sub></sub>  Target the repository's main branch**

The repository’s existing integration branch is `main` (the reviewed commit is based directly on the local `main` ref), but both event filters select only `master`. Consequently, PRs targeting `main` and pushes merged into `main` never run this full test, lint, audit, lock, or isolation workflow; add `main` to both branch filters.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T09:43:42Z) sur le commit `25b95a5ec9e2db4531388974f749d520399aae11`

Vérifié, et non : la branche par défaut de ce dépôt est `master`, pas `main`.

- `gh api repos/sxnlabs/einvoicing-connect --jq .default_branch` → `master`
- `git ls-remote --symref origin HEAD` → `ref: refs/heads/master`
- Aucune branche `main`, ni locale ni distante.

Les cinq PRs de cette série ont été mergées sur `master`. Le filtre est correct, rien changé. (Le `[main, master]` de `ci-guard.yml` est un reste du template, sans effet ici.)

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

### script/ci-timeout-guard.py:98 (résolu)

**chatgpt-codex-connector** (2026-08-31T09:37:58Z) sur le commit `25b95a5ec9e2db4531388974f749d520399aae11`

```diff
@@ -0,0 +1,147 @@
+#!/usr/bin/env python3
+"""Refuse un workflow dont un job n'a pas de `timeout-minutes`.
+
+Un job sans timeout explicite tourne jusqu'au plafond de 6 h de GitHub, et
+chaque minute est facturee. Les 19 et 20 aout 2026, seize jobs se sont figes
+sur l'etape `apt-get` de deux depots : 5 834 minutes, 35 $. Le meme incident sur
+un runner macOS en debut de mois avait coute 67 $. Aucun de ces jobs n'avait de
+`timeout-minutes` — GitHub applique alors 360 minutes par defaut.
+
+Ce garde-fou echoue si un seul job du depot repasse dans cet etat. Il ne depend
+que de la bibliotheque standard : il tourne en premiere etape, avant toute
+installation, pour que la CI casse en deux secondes et pas en six heures.
+
+    python3 script/ci-timeout-guard.py [--max N] [chemin ...]
+
+Analyse ligne a ligne, pas de PyYAML : c'est le prix de « zero dependance, des
+la premiere etape ». Le format vise est celui que GitHub impose de toute facon
+(cle de job indentee de deux espaces sous `jobs:`).
+"""
+from __future__ import annotations
+
+import re
+import sys
+from pathlib import Path
+
+JOBS_RE = re.compile(r"^jobs:[ \t]*(#.*)?$")
+# L'indentation sous `jobs:` n'est pas imposee par YAML : deux espaces est
+# l'usage, quatre est accepte par GitHub. Le motif se construit sur ce que le
+# fichier utilise vraiment, sinon aucun job n'est vu et tout passe au vert.
+JOB_KEY_TEMPLATE = r"^{indent}([A-Za-z0-9_-]+):[ \t]*(#.*)?$"
+TIMEOUT_RE = re.compile(r"^([ \t]*)timeout-minutes:[ \t]*(\S+)")
+# Un job qui delegue a un workflow reutilisable ne porte pas son propre
+# `runs-on` : le timeout vit dans le workflow appele, pas ici.
+USES_WORKFLOW_RE = re.compile(r"^([ \t]*)uses:[ \t]*\S+\.ya?ml(@\S+)?[ \t]*$")
+RUNS_ON_RE = re.compile(r"^([ \t]*)runs-on:")
+
+
+def audit(path: Path, ceiling: int) -> list[str]:
+    lines = path.read_text(encoding="utf-8").splitlines()
```
(tronqué : 41 lignes de plus)

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Stop parsing at the end of the jobs mapping**

When any top-level workflow key appears after `jobs`—which YAML permits—the final job’s `body` extends through that key, so this minimum becomes zero rather than the job-key indentation. The subsequent job-level checks then see neither `runs-on` nor `timeout-minutes` and silently skip the job; for example, an unbounded final job followed by a top-level `permissions:` mapping is reported as healthy. Bound each job, especially the last one, to the `jobs` mapping rather than EOF.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T09:43:43Z) sur le commit `25b95a5ec9e2db4531388974f749d520399aae11`

Vérifié, reproduit et corrigé en ff46a52. Un job non borné suivi de `permissions:` en premier niveau donnait bien `chaque job est borne`, exit 0 — le corps du dernier job courait jusqu`à EOF. Le mapping `jobs:` s`arrête maintenant à la première clé de premier niveau ; le cas est signalé et les workflows réels restent verts. Reporté sur einvoicing en [#25](https://github.com/sxnlabs/einvoicing/pull/25), le fichier étant partagé.

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

### script/check_isolated_load.rb:104 (résolu)

**chatgpt-codex-connector** (2026-08-31T09:53:29Z) sur le commit `ff46a52d4813402da10201f6e48df3df7935cea0`

```diff
@@ -0,0 +1,186 @@
+#!/usr/bin/env ruby
+# frozen_string_literal: true
+
+# Builds the gem, installs the built package into a bundle that contains
+# nothing else, and loads it.
+#
+# The development bundle is a liar: it carries every gem the tooling needs, so a
+# `require` the gemspec forgot to declare resolves anyway and the suite stays
+# green. A consumer gets a LoadError instead. This script reproduces the
+# consumer's bundle.
+#
+# It works from the built package rather than the working directory on purpose.
+# A `path:` source exposes the checkout as it is and never applies `s.files`, so
+# it cannot see a file that the published gem leaves behind — an asset added
+# under lib/ and read at runtime would ship broken with a green check.
+#
+# What it does NOT cover: a `require` that only runs at call time. base64 in
+# einvoicing-connect and rexml here both sit inside method bodies and never fire
+# during a load. spec/runtime_dependencies_spec.rb reads lib/ statically and
+# covers those. Neither check replaces the other.
+#
+#   ruby script/check_isolated_load.rb [--project PATH]
+#
+# Exit status: 0 when the gem loads, 1 when it does not, 2 on a usage error.
+
+require "fileutils"
+require "tmpdir"
+
+project = Dir.pwd
+if (i = ARGV.index("--project"))
+  project = ARGV[i + 1] or abort("--project needs a path")
+end
+project = File.expand_path(project)
+
+gemspec_path = Dir[File.join(project, "*.gemspec")].first
+abort("no gemspec in #{project}") unless gemspec_path
+
+spec = Dir.chdir(project) { Gem::Specification.load(gemspec_path) }
+abort("cannot load #{gemspec_path}") unless spec
```
(tronqué : 65 lignes de plus)

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Compare every packaged locale asset**

The current predicate only checks whether the package contains any file matching the glob, so a partial omission remains undetected: for example, changing `s.files` to package only `config/locales/en.yml` leaves this check green even though `fr.yml` is missing. The locale specs also remain green because they read both files from the checkout, and the isolated load succeeds with the remaining locale, leaving French consumers with missing translations. Fresh evidence after the prior fix is the use of `Dir[File.join(root, glob)].any?` rather than comparing the checkout and package file sets; compare their relative asset lists instead.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T10:11:35Z) sur le commit `ff46a52d4813402da10201f6e48df3df7935cea0`

Vérifié, reproduit et corrigé. Réduire `s.files` à `config/locales/en.yml` passait bien au vert. Le contrôle compare maintenant les listes de fichiers checkout/paquet et sort `FAIL — missing runtime assets: config/locales/fr.yml`.

La PR #8 étant déjà mergée, le correctif part dans [#9](https://github.com/sxnlabs/einvoicing-connect/pull/9), et sur einvoicing dans [einvoicing#26](https://github.com/sxnlabs/einvoicing/pull/26) où le fichier est partagé.

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

### script/ci-timeout-guard.py:43 (résolu)

**chatgpt-codex-connector** (2026-08-31T09:53:29Z) sur le commit `ff46a52d4813402da10201f6e48df3df7935cea0`

```diff
@@ -0,0 +1,165 @@
+#!/usr/bin/env python3
+"""Refuse un workflow dont un job n'a pas de `timeout-minutes`.
+
+Un job sans timeout explicite tourne jusqu'au plafond de 6 h de GitHub, et
+chaque minute est facturee. Les 19 et 20 aout 2026, seize jobs se sont figes
+sur l'etape `apt-get` de deux depots : 5 834 minutes, 35 $. Le meme incident sur
+un runner macOS en debut de mois avait coute 67 $. Aucun de ces jobs n'avait de
+`timeout-minutes` — GitHub applique alors 360 minutes par defaut.
+
+Ce garde-fou echoue si un seul job du depot repasse dans cet etat. Il ne depend
+que de la bibliotheque standard : il tourne en premiere etape, avant toute
+installation, pour que la CI casse en deux secondes et pas en six heures.
+
+    python3 script/ci-timeout-guard.py [--max N] [chemin ...]
+
+Analyse ligne a ligne, pas de PyYAML : c'est le prix de « zero dependance, des
+la premiere etape ». Le format vise est celui que GitHub impose de toute facon
+(cle de job indentee de deux espaces sous `jobs:`).
+"""
+from __future__ import annotations
+
+import re
+import sys
+from pathlib import Path
+
+JOBS_RE = re.compile(r"^jobs:[ \t]*(#.*)?$")
+# L'indentation sous `jobs:` n'est pas imposee par YAML : deux espaces est
+# l'usage, quatre est accepte par GitHub. Le motif se construit sur ce que le
+# fichier utilise vraiment, sinon aucun job n'est vu et tout passe au vert.
+JOB_KEY_TEMPLATE = r"^{indent}([A-Za-z0-9_-]+):[ \t]*(#.*)?$"
+TIMEOUT_RE = re.compile(r"^([ \t]*)timeout-minutes:[ \t]*(\S+)")
+# Un job qui delegue a un workflow reutilisable ne porte pas son propre
+# `runs-on` : le timeout vit dans le workflow appele, pas ici.
+USES_WORKFLOW_RE = re.compile(r"^([ \t]*)uses:[ \t]*\S+\.ya?ml(@\S+)?[ \t]*$")
+RUNS_ON_RE = re.compile(r"^([ \t]*)runs-on:")
+
+
+def audit(path: Path, ceiling: int) -> list[str]:
+    lines = path.read_text(encoding="utf-8").splitlines()
```
(tronqué : 4 lignes de plus)

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Reject unrecognized jobs mappings instead of passing**

When a valid YAML spelling such as `"jobs":` or `jobs :` is used, `JOBS_RE` does not match and this branch returns an empty problem list. An unbounded `runs-on` job beneath that mapping therefore makes the guard print that every job is bounded and exit successfully, even though GitHub parses the mapping as the ordinary `jobs` key. Recognize these valid spellings or fail closed when a workflow's jobs mapping cannot be parsed.

Useful? React with 👍 / 👎.

**4e4c52** (2026-08-31T10:11:37Z) sur le commit `ff46a52d4813402da10201f6e48df3df7935cea0`

Vérifié, reproduit et corrigé. `"jobs":` donnait bien `chaque job est borne`, exit 0, sans avoir examiné le job. Les quatre orthographes (`jobs:`, `"jobs":`, `'jobs':`, `jobs :`) sont reconnues, et un workflow dont le bloc `jobs` ne peut pas être analysé échoue désormais au lieu de passer.

Dans [#9](https://github.com/sxnlabs/einvoicing-connect/pull/9) et [einvoicing#26](https://github.com/sxnlabs/einvoicing/pull/26).

_🤖 Addressed by [Claude Code](https://claude.com/claude-code)_

## Revues

**chatgpt-codex-connector** : COMMENTED (2026-08-31T09:21:16Z)


### 💡 Codex Review

Here are some automated review suggestions for this pull request.

**Reviewed commit:** `9451951d2f`
    

<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review".

If Codex has suggestions, it will comment; otherwise it will react with 👍.




Codex can also answer questions or update the PR. Try commenting "@codex address that feedback".
            
</details>

**4e4c52** : COMMENTED (2026-08-31T09:30:59Z)

**4e4c52** : COMMENTED (2026-08-31T09:31:01Z)

**4e4c52** : COMMENTED (2026-08-31T09:31:02Z)

**4e4c52** : COMMENTED (2026-08-31T09:31:03Z)

**chatgpt-codex-connector** : COMMENTED (2026-08-31T09:37:58Z)


### 💡 Codex Review

Here are some automated review suggestions for this pull request.

**Reviewed commit:** `25b95a5ec9`
    

<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review".

If Codex has suggestions, it will comment; otherwise it will react with 👍.




Codex can also answer questions or update the PR. Try commenting "@codex address that feedback".
            
</details>

**4e4c52** : COMMENTED (2026-08-31T09:43:42Z)

**4e4c52** : COMMENTED (2026-08-31T09:43:44Z)

**chatgpt-codex-connector** : COMMENTED (2026-08-31T09:53:29Z)


### 💡 Codex Review

Here are some automated review suggestions for this pull request.

**Reviewed commit:** `ff46a52d48`
    

<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review".

If Codex has suggestions, it will comment; otherwise it will react with 👍.




Codex can also answer questions or update the PR. Try commenting "@codex address that feedback".
            
</details>

**4e4c52** : COMMENTED (2026-08-31T10:11:35Z)

**4e4c52** : COMMENTED (2026-08-31T10:11:37Z)

## Commentaires

**chatgpt-codex-connector** (2026-08-31T09:11:53Z)

<!-- codex-pull-request-review-summary -->

## Codex Review Summary

This comment shows the latest Codex review activity on this pull request.

| Review | Status | Commit | Review trigger |
| --- | --- | --- | --- |
| 📝 **Code Review** | ✅ **Completed** <relative-time datetime="2026-08-31T09:53:32.025313Z">2026-08-31T09:53:32.025313Z</relative-time> | `ff46a52` | New commits |



<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review" or "@codex security review".

Codex reacts with 👀 while any review is running, comments if it has suggestions, and reacts with 👍 once all reviews finish with no findings.

</details>
