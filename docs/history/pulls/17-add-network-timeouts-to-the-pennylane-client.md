# Add network timeouts to the Pennylane client

Pull request #17

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-12-04T21:26:50Z
- Mise à jour : 2026-12-04T21:33:00Z
- Fermée : 2026-12-04T21:32:58Z
- Fusionnée : 2026-12-04T21:32:58Z
- Fusionnée par : 4e4c52
- Branche : `fix/pennylane-timeouts` vers `master`
- Commit de fusion : `cf8df09be3d79d3e05056cca6edbd071a34a3e30`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/17
- Réactions : 👍 4e4c52

## Description

Closes #16.

## Why

The Pennylane client ran every request, the OAuth token refresh included, on Net::HTTP's defaults: 60 s per phase, and an idempotent request sent again after a read timeout. Topdiag is about to deposit TOP DIAG's own invoices on Pennylane from a job, and its rule is that every outbound call is bounded by named constants.

## What

- `Pennylane::Client.new(credentials:, sandbox:, open_timeout:, read_timeout:, write_timeout:)`, defaulting to `OPEN_TIMEOUT` (5), `READ_TIMEOUT` (30) and `WRITE_TIMEOUT` (30). `EInvoiceSubmitter` forwards them.
- One private `perform(uri, req)` opens every connection with the three bounds and `max_retries = 0`. A POST that timed out may have reached Pennylane, and sending it again could import the invoice twice.
- `Net::OpenTimeout`, `ReadTimeout` and `WriteTimeout` become `Pennylane::TimeoutError`, a `Pennylane::Error`. Its guard asks the module alone (`const_defined?(:TimeoutError, false)`), so a top-level `::TimeoutError` defined by a host app cannot hide it.
- Version 0.5.0, CHANGELOG, README section, en/fr message.

## Checks

- `bundle exec rspec`: 148 examples, 0 failures; line coverage 98.66 %, branch 76.03 %.
- `bundle exec rubocop`: no offenses.
- The 7 new examples failed before the change.

Publication of 0.5.0 on RubyGems happens after merge.

🤖 Generated with [Claude Code](https://claude.com/claude-code)


## Commentaires

**4e4c52** (2026-12-04T21:32:55Z)

Review Claude OK sur `e5b993c` (constat Ruby 3.2 du premier passage corrigé, CI verte).
