# feat: Pennylane e-invoice connector (Factur-X import)

Pull request #3

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-03-16T20:12:41Z
- Mise à jour : 2026-03-16T20:12:56Z
- Fermée : 2026-03-16T20:12:53Z
- Fusionnée : 2026-03-16T20:12:53Z
- Fusionnée par : 4e4c52
- Branche : `feat/pennylane-einvoice` vers `master`
- Commit de fusion : `f152fa1d830d76cb169f6b23af63aff86c9c64c1`
- Checks : aucun
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/3

## Description

## Summary

- Adds `Connect::FR::Pennylane` with full Factur-X e-invoice submission to Pennylane
- `EInvoiceSubmitter`: generates CII XML → embeds into PDF (Factur-X PDF/A-3) → multipart upload to `/customer_invoices/e_invoices/imports`
- `Credentials`: `ApiKey` (static token) and `OAuth` (access+refresh token pair, mutable for token rotation persistence)
- `Client`: multipart upload, invoice status lookup, automatic OAuth token refresh
- Drops the original `Adapter`/`submit_invoice` path — the Pennylane v2 JSON API requires a pre-existing `customer_id` and proprietary field formats; the Factur-X import endpoint is the correct integration path (verified live)
- VCR integration test with recorded cassette (token scrubbed), re-record with `PENNYLANE_API_KEY=xxx bundle exec rspec spec/integration/`
- README with usage docs for all connectors

## Test plan

- [x] 96 unit + integration examples, 0 failures
- [x] Integration test verified live against Pennylane API (complex invoice: 5 lines, mixed VAT rates 0/10/20%, discount line, IBAN/BIC)
- [x] VCR cassette committed with token scrubbed — CI runs without credentials
