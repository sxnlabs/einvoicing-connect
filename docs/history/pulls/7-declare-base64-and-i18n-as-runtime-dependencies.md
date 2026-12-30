# Declare base64 and i18n as runtime dependencies

Pull request #7

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-08-31T08:28:21Z
- Mise à jour : 2026-10-25T19:45:02Z
- Fermée : 2026-08-31T09:38:51Z
- Fusionnée : 2026-08-31T09:38:51Z
- Fusionnée par : 4e4c52
- Branche : `claude/declare-runtime-deps` vers `master`
- Commit de fusion : `6bb0da793859e30a61b777fce658e6b95a615994`
- Checks : aucun
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/7
- Réactions : 👍 chatgpt-codex-connector

## Description

## Le bug

[`client.rb:93`](lib/einvoicing/connect/fr/ppf/client.rb:93) fait `require "base64"` sans que le gemspec le déclare. `base64` n'est plus une default gem depuis Ruby 3.4 : chez un consommateur qui ne l'a pas dans son propre lock, `cpro_account_header` lève

```
LoadError: cannot load such file -- base64
```

Chemin réel : uniquement en compte technique Chorus Pro, en production, au premier `post`.

`i18n` a la même forme — [`connect/i18n.rb`](lib/einvoicing/connect/i18n.rb) le `require` directement et 8 sites appellent `::I18n.t`, alors qu'il n'arrivait que par la gem `einvoicing`. Hygiène plutôt que bug vivant : le retirer ne casse rien aujourd'hui.

## Pourquoi les tests ne l'ont pas vu

`spec/.../client_spec.rb:98` couvre bien `#cpro_account_header` et passe, parce que `activesupport` — via `rubocop-rails` — met `base64` dans le lock de développement. Le test vert prouvait l'inverse de ce qu'il avait l'air de prouver.

## Le garde-fou

`spec/runtime_dependencies_spec.rb` lit `lib/` au lieu de charger la gem : il doit échouer sur une machine où la bibliothèque **est** installée. Charger la gem ne suffirait pas non plus — le `require` fautif est dans un corps de méthode et ne s'exécute jamais au chargement.

L'extraction passe par `Ripper.lex`, pas par une regexp. `require("x")`, `Kernel.require "x"` et un `require` après un `;` sont du Ruby ordinaire qu'un motif ancré en début de ligne laisse passer — précisément la forme du bug corrigé ici. Un troisième exemple garde l'extracteur contre cette régression.

## Vérifications

- Le spec échoue sans le correctif (`lib/ requires base64, i18n, which the gemspec does not declare`) et passe avec.
- Bundle isolé ne contenant que les deux gems : `cpro_account_header` retourne `"dTpw"` là où il levait `LoadError`.
- Les 5 entrées de `stdlib` vérifiées une par une dans un bundle dont le lock ne les contient pas, sur Ruby 3.2.11 et 4.0.6. Pour `cgi`, seul `CGI.escape` est utilisé et il survit en 4.0.
- `rspec` 135 examples / 0 failure, `rubocop` 29 fichiers / 0 offense.

## À savoir

Le job d'isolation de la CI à venir tirera `einvoicing` depuis RubyGems, où 0.9.2 n'a pas encore le correctif [bigdecimal/rexml](https://github.com/sxnlabs/einvoicing/pull/22). Cette PR-là se merge et se publie en premier.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Commentaires

**chatgpt-codex-connector** (2026-08-31T08:28:32Z)

<!-- codex-pull-request-review-summary -->

## Codex Review Summary

This comment shows the latest Codex review activity on this pull request.

| Review | Status | Commit | Review trigger |
| --- | --- | --- | --- |
| 📝 **Code Review** | ✅ **Completed** <relative-time datetime="2026-08-31T08:30:49.178118Z">2026-08-31T08:30:49.178118Z</relative-time> | `02a58b0` | PR opened |



<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review" or "@codex security review".

Codex reacts with 👀 while any review is running, comments if it has suggestions, and reacts with 👍 once all reviews finish with no findings.

</details>
