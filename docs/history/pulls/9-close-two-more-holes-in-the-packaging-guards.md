# Close two more holes in the packaging guards

Pull request #9

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-08-31T10:07:05Z
- Mise à jour : 2026-08-31T10:16:09Z
- Fermée : 2026-08-31T10:16:03Z
- Fusionnée : 2026-08-31T10:16:03Z
- Fusionnée par : 4e4c52
- Branche : `claude/tighten-packaging-guards` vers `master`
- Commit de fusion : `b9b4f87151889f6e1edc7ec5c01cfc192f63b399`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/9
- Réactions : 👍 chatgpt-codex-connector

## Description

Deux findings Codex arrivés après le merge de [#8](https://github.com/sxnlabs/einvoicing-connect/pull/8). Les deux reproduits avant correction, les deux du même type que les précédents : un garde-fou qui rend un verdict vert sur la forme qu'il existe pour refuser.

## Omission partielle des locales

`check_isolated_load` demandait si le glob matchait **quelque chose** dans le paquet, pas si **chaque fichier** y était. Réduire `s.files` à `config/locales/en.yml` en laissant tomber `fr.yml` passait au vert : le glob est non vide, la gem se charge, et les specs de locales lisent le checkout. Les consommateurs francophones, eux, reçoivent des chaînes non traduites.

Le contrôle compare maintenant les deux listes de fichiers et nomme ce qui manque :

```
FAIL — the built package is missing runtime assets: config/locales/fr.yml.
```

## Orthographes de la clé `jobs`

`ci-timeout-guard` ne reconnaissait que `jobs:` écrit exactement ainsi. YAML autorise aussi `"jobs":`, `'jobs':` et `jobs :`, et GitHub lit les quatre comme la même clé — un job non borné sous l'une des trois autres était déclaré sain.

Les trois orthographes sont reconnues, et un fichier de workflow dont le bloc `jobs:` ne peut pas être analysé **échoue** au lieu de passer. Un verdict vert sur un fichier jamais examiné est exactement ce que ce garde-fou doit empêcher — c'est le cinquième trou de cette nature, ce qui justifie le fail-closed plutôt qu'un correctif de plus au cas par cas.

## Vérifications

Chaque cas testé avant et après. `rspec` 140 / 0 · `rubocop` 32 fichiers / 0 offense · `check_lock_ruby` OK sur 3.2 · `ci-timeout-guard` 2 workflows bornés · `check_isolated_load` OK sur le gemspec réel.

Le même correctif part sur einvoicing, où les deux fichiers sont partagés.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Commentaires

**chatgpt-codex-connector** (2026-08-31T10:07:16Z)

<!-- codex-pull-request-review-summary -->

## Codex Review Summary

This comment shows the latest Codex review activity on this pull request.

| Review | Status | Commit | Review trigger |
| --- | --- | --- | --- |
| 📝 **Code Review** | ✅ **Completed** <relative-time datetime="2026-08-31T10:10:46.385350Z">2026-08-31T10:10:46.385350Z</relative-time> | `a0e6290` | PR opened |



<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review" or "@codex security review".

Codex reacts with 👀 while any review is running, comments if it has suggestions, and reacts with 👍 once all reviews finish with no findings.

</details>
