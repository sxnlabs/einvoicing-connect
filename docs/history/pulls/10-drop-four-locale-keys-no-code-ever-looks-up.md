# Drop four locale keys no code ever looks up

Pull request #10

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-08-31T12:11:20Z
- Mise à jour : 2026-08-31T12:14:00Z
- Fermée : 2026-08-31T12:12:27Z
- Fusionnée : 2026-08-31T12:12:27Z
- Fusionnée par : 4e4c52
- Branche : `claude/drop-orphan-locale-keys` vers `master`
- Commit de fusion : `befae39520806ed182b745e4e41a34c7486e49a9`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/10
- Réactions : 👍 chatgpt-codex-connector

## Description

`ppf.missing_technical_account`, `pennylane.invalid_invoice`, `fr.siret_api_error` et `fr.siret_not_found` sont définies dans les deux locales et référencées nulle part dans `lib/`.

## Pourquoi elles sont orphelines

Elles décrivent des erreurs que cette gem ne lève pas :

- [`siret_lookup.rb`](lib/einvoicing/connect/fr/siret_lookup.rb) retourne `nil` sur chacun de ses chemins d'échec — réponse non-200, résultat absent, et un `rescue StandardError` nu.
- [`ppf/client.rb:91`](lib/einvoicing/connect/fr/ppf/client.rb:91) fait `return nil unless @technical_login && @technical_password`.
- Le client Pennylane ne valide pas la facture avant de la soumettre.

Les clés ont été écrites pour un design qui n'a jamais été câblé.

## Pourquoi supprimer plutôt que câbler

Câbler le code changerait le contrat public de trois méthodes, `nil` → exception, et casserait tout appelant qui teste `if result.nil?`. Ce comportement est documenté dans les commentaires du code et couvert par les specs. C'est une décision séparée, pas un nettoyage d'avant-publication.

## Un détail qui compte

La section `fr:` sous `connect:` part avec les deux clés `siret_*` : elle ne contenait qu'elles, et resterait sinon un nœud vide — ce que `spec/locales_spec.rb` signale à juste titre comme une clé sans traduction. À ne pas confondre avec la racine `fr:` du fichier `fr.yml`, qui reste.

## Vérifications

`rspec` 140 / 0, dont `locales_spec` : parité des locales, aucune clé sans traduction, et chaque clé littérale que le code cherche résolue. `rubocop` 32 fichiers / 0 offense · `check_isolated_load` OK · `check_lock_ruby` OK sur 3.2 · `bundle-audit` clean.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

## Commentaires

**chatgpt-codex-connector** (2026-08-31T12:11:32Z)

<!-- codex-pull-request-review-summary -->

## Codex Review Summary

This comment shows the latest Codex review activity on this pull request.

| Review | Status | Commit | Review trigger |
| --- | --- | --- | --- |
| 📝 **Code Review** | ✅ **Completed** <relative-time datetime="2026-08-31T12:13:56.560316Z">2026-08-31T12:13:56.560316Z</relative-time> | `446a38e` | PR opened |



<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review" or "@codex security review".

Codex reacts with 👀 while any review is running, comments if it has suggestions, and reacts with 👍 once all reviews finish with no findings.

</details>
