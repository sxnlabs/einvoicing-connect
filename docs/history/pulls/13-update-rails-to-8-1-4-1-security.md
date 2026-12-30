# Update Rails to 8.1.4.1 (security)

Pull request #13

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-11-04T20:48:55Z
- Mise à jour : 2026-11-04T20:55:49Z
- Fermée : 2026-11-04T20:55:47Z
- Fusionnée : 2026-11-04T20:55:47Z
- Fusionnée par : 4e4c52
- Branche : `fix/rails-security-8.1.4.1` vers `master`
- Commit de fusion : `4225573688e55178855f256dc5b125ec4ea5bad9`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/13
- Réactions : 👍 chatgpt-codex-connector

## Description

<!-- CURSOR_AGENT_PR_BODY_BEGIN -->
Montée du lock de développement sur la release de sécurité Rails du 2026-11-04 (8.1.4.1, 21 advisories). Seul `Gemfile.lock` change. Le gemspec n'est pas modifié. Aucune release.

Ce dépôt ne verrouille pas la gem `rails`. Le seul composant Rails du lock est `activesupport`, tiré par `rubocop-rails`. Avant : 8.1.3.1, vulnérable. Après : 8.1.4.1. `ruby rails_cve.rb check --project . --advisories advisories.json` sort 0 (`OK 8.1.4.1`).

## Advisories

### Critical

- GHSA-f3w6-w445-fwh9 — activestorage — Possible arbitrary file write and read in Active Storage image analysis

### High

- GHSA-wm3x-v3qw-4jh3 — actionpack — Possible Strong Parameters bypass in Parameters#each_key in Action Pack
- GHSA-v924-7rp8-4mxh — activestorage — Possible arbitrary file read and remote code execution in Active Storage video previews, analysis and image processing
- GHSA-2gff-2mmg-m73p — actionpack — Possible IP spoofing in Action Dispatch RemoteIp
- GHSA-8474-xrp6-wh69 — activesupport — Possible DoS vulnerability in Active Support safe_constantize

### Medium

- GHSA-2586-8ghr-69fj — actionpack — Possible restoration of destroyed sessions in Action Dispatch CacheStore
- GHSA-p2pm-g2h6-7j5j — activestorage — Possible DoS vulnerability in Active Storage filename handling
- GHSA-r9jg-fmfx-2gv6 — actionpack — Possible cache poisoning in Action Pack content negotiation
- GHSA-rwvh-fw6r-pwvp — actionpack — Possible DoS vulnerability in Action Controller Live streaming
- GHSA-4v2w-w6g6-f8f8 — activestorage — Possible DoS vulnerability in Active Storage proxy mode via storage errors during streaming
- GHSA-v6rj-xm57-3p59 — actionview — Possible XSS vulnerability in Action View highlight helper
- GHSA-2w9f-fxwj-w2qf — activesupport — Possible XSS vulnerability in Active Support MessagePack serializer
- GHSA-x6mj-8jx9-qhqv — actionpack — Possible sensitive session information leak in Active Storage proxy mode
- GHSA-hfr4-8rjc-97m2 — activestorage — Possible circumvention of file size limits in Active Storage direct uploads to Google Cloud Storage
- GHSA-2p2f-4rq4-gjwc — actionview — Possible XSS vulnerability in Action View text helpers
- GHSA-rq8q-p985-fjq7 — actionview — Possible XSS vulnerability in Action View strip_tags
- GHSA-68p9-83h6-5wpj — actionview — Possible XSS vulnerability in Action View tag helpers
- GHSA-3w93-6hmw-whh4 — activestorage — Unsigned Content-Type in Active Storage GCS direct uploads with cache_control

### Low

- GHSA-gmj8-hvj3-49mw — actionpack — Missing SameSite attribute on session cookies from Action Pack session stores
- GHSA-5957-c7qm-m469 — actionmailbox — Possible signature replay in Action Mailbox Mailgun ingress
- GHSA-3f4q-8x5m-76v8 — activestorage — Possible local file disclosure in Active Storage video previews and analysis

Le lock ne contenait qu'`activesupport` 8.1.3.1, touché par GHSA-8474-xrp6-wh69 (high) et GHSA-2w9f-fxwj-w2qf (medium). Les autres advisories visent des composants absents de ce lock.

## Gems montées

Commit 1, Rails seul : `activesupport` 8.1.3.1 → 8.1.4.1 (`bundle update activesupport --patch --conservative`).

Commit 2, autres gems. Aucune gem retirée, aucun downgrade :

- addressable 2.9.0 → 2.9.2
- bigdecimal 4.1.2 → 4.1.3
- einvoicing 0.9.3 → 0.9.4
- hexapdf 1.10.0 → 1.11.2
- json 2.21.2 → 3.1.0
- parser 3.3.12.0 → 3.3.13.0
- rack 3.2.7 → 3.2.8
- regexp_parser 2.12.0 → 2.13.1
- rubocop 1.90.0 → 1.92.2
- rubocop-rails 2.37.0 → 2.38.0
- unicode-display_width 3.2.0 → 3.3.0
- unicode-emoji 4.2.0 → 4.3.0
- uri 1.1.1 → 1.1.2
- vcr 6.4.0 → 6.4.1
- webmock 3.26.4 → 3.34.0

## Portes

`bin/ci` est absent. Portes lancées localement sur Ruby 3.2.3, Bundler 4.0.3.

Après le commit Rails seul :

- `bundle exec rspec` : 140 examples, 0 failures (line 98.61 %, branch 76.47 %)
- `bundle exec rubocop` : 32 files, no offenses
- `bundle exec ruby script/check_lock_ruby.rb --project .` : OK, Ruby floor 3.2

Après le commit des autres gems :

- `bundle exec rspec` : 140 examples, 0 failures (line 98.61 %, branch 76.47 %)
- `bundle exec rubocop` : 32 files, no offenses
- `bundle exec ruby script/check_lock_ruby.rb --project .` : OK, Ruby floor 3.2

`bundle exec bundle-audit check --update` : aucune vulnérabilité (ruby-advisory-db du 2026-11-04, 1351 advisories). Aucune advisory restante hors Rails.

Non lancés : `script/check_isolated_load.rb`, les jobs GitHub Actions.

<!-- CURSOR_AGENT_PR_BODY_END -->

<div><a href="https://cursor.com/agents/bc-47d385cb-69d5-5c72-b7a1-4ea58832164b?cursor_ref=pr_footer&cursor_cta=open_in_web"><picture><source media="(prefers-color-scheme: dark)" srcset="https://cursor.com/assets/images/open-in-web-dark.png"><source media="(prefers-color-scheme: light)" srcset="https://cursor.com/assets/images/open-in-web-light.png"><img alt="Open in Web" width="114" height="28" src="https://cursor.com/assets/images/open-in-web-dark.png"></picture></a>&nbsp;<a href="https://cursor.com/background-agent?bcId=bc-47d385cb-69d5-5c72-b7a1-4ea58832164b&cursor_ref=pr_footer&cursor_cta=open_in_cursor"><picture><source media="(prefers-color-scheme: dark)" srcset="https://cursor.com/assets/images/open-in-cursor-dark.png"><source media="(prefers-color-scheme: light)" srcset="https://cursor.com/assets/images/open-in-cursor-light.png"><img alt="Open in Cursor" width="131" height="28" src="https://cursor.com/assets/images/open-in-cursor-dark.png"></picture></a>&nbsp;</div>



## Commentaires

**chatgpt-codex-connector** (2026-11-04T20:49:05Z)

<!-- codex-pull-request-review-summary -->
<!-- codex-review-state:v1 {"code_review":{"commit_sha":"2c230b9aea0e47ef7854500c09668d5f4c399b05","has_any_findings":false,"has_unresolved_findings":false,"status":"completed"},"security_review":{"commit_sha":null,"has_any_findings":null,"has_unresolved_findings":null,"status":null}} -->

## Codex Review Summary

This comment shows the latest Codex review activity on this pull request.

| Review | Status | Commit | Review trigger |
| --- | --- | --- | --- |
| 📝 **Code Review** | ✅ **Completed** <relative-time datetime="2026-11-04T20:50:22.362391Z">2026-11-04T20:50:22.362391Z</relative-time> | `2c230b9` | PR opened |



<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review" or "@codex security review".

Codex reacts with 👀 while any review is running, comments if it has suggestions, and reacts with 👍 once all reviews finish with no findings.

</details>
