# Release 0.4.0

Pull request #11

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-08-31T12:15:23Z
- Mise à jour : 2026-08-31T12:23:00Z
- Fermée : 2026-08-31T12:16:33Z
- Fusionnée : 2026-08-31T12:16:33Z
- Fusionnée par : 4e4c52
- Branche : `claude/release-0.4.0` vers `master`
- Commit de fusion : `6af8ffee83c48aecd7af53ea14c4c1693394d251`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/11

## Description

Mineure plutôt que patch : le gemspec gagne deux dépendances runtime déclarées, quatre clés de traduction disparaissent, et le plancher `einvoicing` bouge — les trois sont visibles d'un consommateur.

## Le plancher einvoicing est un correctif, pas du confort

`~> 0.5` autorisait einvoicing **0.5.0**, qui ne déclare pas `bigdecimal` et lève `LoadError` sur `require "einvoicing"` sous Ruby 3.4+. Vérifié :

```ruby
Gem::Requirement.new("~> 0.5").satisfied_by?(Gem::Version.new("0.5.0"))  # => true
```

Publier le correctif `base64` en laissant cette porte ouverte aurait corrigé une instance du bug et gardé l'autre. Nouveau : `">= 0.9.3", "< 1.0"`.

## Contenu de la release

- `base64` et `i18n` déclarés en dépendances runtime — le bug qui cassait l'appel Chorus Pro en compte technique.
- Quatre clés de traduction orphelines retirées.
- Résolution client Pennylane (déjà dans `[Unreleased]`).

## Vérifications

`rspec` 140 / 0 · `rubocop` 32 fichiers / 0 offense · `bundle-audit` clean · `check_lock_ruby` OK sur 3.2 · `BUNDLE_FROZEN=true bundle check` satisfait.

Et `check_isolated_load` au vert : il construit le paquet, l'installe seul et le charge — c'est exactement ce que le consommateur recevra.

Aucun changement de code dans `lib/`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Fils de revue

### CHANGELOG.md:8 (non résolu)

**chatgpt-codex-connector** (2026-08-31T12:22:54Z) sur le commit `dca56bb34ab94ddbc55fdca110cc074c11c70cca`

```diff
@@ -5,7 +5,13 @@ All notable changes to this project will be documented in this file.
 The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
 and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
 
-## [Unreleased]
+## [0.4.0] - 2026-08-31
```

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Remove the already-released Pennylane fix from 0.4.0**

Promoting this entire section to 0.4.0 makes the Pennylane customer-resolution bullet on line 18 part of the new release notes, even though the same helpers and behavior are already documented under 0.3.0 on lines 20–33 and were shipped with that version. Consumers deciding whether to upgrade are therefore told that 0.4.0 contains a fix it does not introduce; remove that duplicate bullet from the 0.4.0 section.

Useful? React with 👍 / 👎.

## Revues

**chatgpt-codex-connector** : COMMENTED (2026-08-31T12:22:54Z)


### 💡 Codex Review

Here are some automated review suggestions for this pull request.

**Reviewed commit:** `dca56bb34a`
    

<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review".

If Codex has suggestions, it will comment; otherwise it will react with 👍.




Codex can also answer questions or update the PR. Try commenting "@codex address that feedback".
            
</details>

## Commentaires

**chatgpt-codex-connector** (2026-08-31T12:15:36Z)

<!-- codex-pull-request-review-summary -->

## Codex Review Summary

This comment shows the latest Codex review activity on this pull request.

| Review | Status | Commit | Review trigger |
| --- | --- | --- | --- |
| 📝 **Code Review** | ✅ **Completed** <relative-time datetime="2026-08-31T12:22:56.205697Z">2026-08-31T12:22:56.205697Z</relative-time> | `dca56bb` | PR opened |



<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review" or "@codex security review".

Codex reacts with 👀 while any review is running, comments if it has suggestions, and reacts with 👍 once all reviews finish with no findings.

</details>
