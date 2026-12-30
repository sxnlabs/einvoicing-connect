# Update hexapdf to 1.10.0

Pull request #5

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-08-24T07:55:41Z
- Mise à jour : 2026-10-25T19:45:04Z
- Fermée : 2026-08-24T08:04:00Z
- Fusionnée : 2026-08-24T08:04:00Z
- Fusionnée par : 4e4c52
- Branche : `claude/bump-hexapdf-1.10.0` vers `master`
- Commit de fusion : `ca2dd7a979bac8d842eb73c7c0b54d7ab34f302c`
- Checks : aucun
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/5
- Réactions : 👍 chatgpt-codex-connector

## Description

Bumps `hexapdf` from 1.6.0 to 1.10.0, in step with the same bump in [einvoicing](https://github.com/sxnlabs/einvoicing/pull/20).

Here `hexapdf` is only a development dependency — it builds the source PDF used by the Pennylane e-invoice submitter integration spec. The gemspec constraint (`~> 1.0`) already allowed 1.10.0, so only `Gemfile.lock` changes. Transitive updates from the same resolve: `openssl` 4.0.1 → 4.0.2 and `strscan` 3.1.7 → 3.1.8.

## Compatibility

The only breaking change upstream between 1.6.0 and 1.10.0 is `HexaPDF::Document#unwrap` no longer unwrapping streams (1.7.0). It is not used in this repo.

## Verification

- `bundle exec rspec` — 132 examples, 0 failures (including the Pennylane submitter integration spec that builds a PDF through HexaPDF).
- `bundle exec rubocop` — 28 files, no offenses.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01Krp3RESHUUE3mkxaxx6eey
