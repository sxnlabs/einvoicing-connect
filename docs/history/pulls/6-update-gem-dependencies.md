# Update gem dependencies

Pull request #6

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-08-31T07:58:24Z
- Mise à jour : 2026-10-25T19:45:03Z
- Fermée : 2026-08-31T08:20:01Z
- Fusionnée : 2026-08-31T08:20:01Z
- Fusionnée par : 4e4c52
- Branche : `claude/update-gem-dependencies` vers `master`
- Commit de fusion : `b0aaa1e4c7db4407fb40992bcb174c9a31497b5e`
- Checks : aucun
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/6
- Réactions : 👍 chatgpt-codex-connector

## Description

Rafraîchit le `Gemfile.lock` : rubocop 1.85.1 → 1.90.0 (avec ses plugins rubocop-rails, rubocop-performance, rubocop-rspec), webmock, i18n, addressable, json, bigdecimal, activesupport, parser, rack. 20 gems montées, aucun downgrade. rubocop 1.90 a lâché sa dépendance `mcp`, donc `mcp` et `json-schema` quittent le lock.

## La borne `parallel < 2.0`

`bundle update` résout contre le Ruby de la machine (4.0.6 ici). Sans borne, il choisit `parallel 2.1.0`, dont le gemspec exige `ruby >= 3.3`, alors que cette gem déclare `required_ruby_version >= 3.2`. Le lock committé devient alors ininstallable sur le Ruby le plus bas qu'on prétend supporter — sans que les tests ni RuboCop ne le signalent, puisqu'ils tournent en 4.0.

Toute la série `parallel 2.x` (2.0.0, 2.0.1, 2.1.0) exige `>= 3.3`, d'où `< 2.0` et non `< 2.1`. La borne vit dans le `Gemfile`, pas dans le gemspec : la gem publiée ne doit pas porter de contrainte sur une dépendance qu'elle n'utilise pas — `parallel` arrive transitivement par rubocop.

## Vérifications

- Lock installé pour de vrai sous **Ruby 3.2.11** en `BUNDLE_FROZEN` : 52 gems, `rspec` 132 examples / 0 failure, `rubocop` 28 fichiers / 0 offense.
- `required_ruby_version` des 50 gems du lock relevé un par un : plancher maximum `>= 3.2.0`.
- Sous Ruby 4.0.6 : `rspec` 132/0, `rubocop` 0 offense.
- Diff strictement limité à `Gemfile` et `Gemfile.lock`.

## Hors périmètre, remonté à part

La review a trouvé un bug de production préexistant : `lib/einvoicing/connect/fr/ppf/client.rb:93` fait `require "base64"` sans que le gemspec déclare `base64`, qui n'est plus une default gem depuis Ruby 3.4. Reproduit en bundle isolé (`LoadError: cannot load such file -- base64`). La suite de tests ne l'attrape pas parce que `base64` arrive dans le lock de développement via activesupport. Non corrigé ici, ça n'a rien à voir avec ce diff.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Commentaires

**chatgpt-codex-connector** (2026-08-31T07:58:37Z)

<!-- codex-pull-request-review-summary -->

## Codex Review Summary

This comment shows the latest Codex review activity on this pull request.

| Review | Status | Commit | Review trigger |
| --- | --- | --- | --- |
| 📝 **Code Review** | ✅ **Completed** <relative-time datetime="2026-08-31T08:01:20.336930Z">2026-08-31T08:01:20.336930Z</relative-time> | `764a8d4` | PR opened |



<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review" or "@codex security review".

Codex reacts with 👀 while any review is running, comments if it has suggestions, and reacts with 👍 once all reviews finish with no findings.

</details>
