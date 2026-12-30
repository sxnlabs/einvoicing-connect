# feat: add cpro-account header support for Chorus Pro API (technical account)

Pull request #1

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-03-14T23:45:23Z
- Mise à jour : 2026-03-16T20:12:51Z
- Fermée : 2026-03-15T15:56:21Z
- Fusionnée : 2026-03-15T15:56:21Z
- Fusionnée par : 4e4c52
- Branche : `feat/cpro-account-header` vers `master`
- Commit de fusion : `06a1eebecc14a62dd894a2bcd603409d0d872161`
- Checks : aucun
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/1

## Description

## Summary

- Adds `technical_login` and `technical_password` kwargs to `PPF::Client#initialize`
- New private `#cpro_account_header` method returns `Base64.strict_encode64("login:password")`, or `nil` when credentials are absent
- Every API request now includes `cpro-account: <encoded>` alongside the PISTE OAuth Bearer token when credentials are configured
- Adds `missing_technical_account` i18n keys to `en.yml` and `fr.yml`

## Test plan

- [ ] `bundle exec rspec` — 55 examples, 0 failures
- [ ] `bundle exec rubocop` — no offenses
- [ ] New specs cover: nil header when no credentials, correct Base64 encoding, header present on requests with credentials, header absent without credentials

🤖 Generated with [Claude Code](https://claude.com/claude-code)
