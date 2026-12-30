---
status: closed
origin: github#16
created: 2026-12-04
closed: 2026-12-04
url: https://github.com/sxnlabs/einvoicing-connect/issues/16
---

# Add network timeouts to the Pennylane client

Auteur : 4e4c52
Créée : 2026-12-04T21:14:55Z

Tâche 1 du plan de facturation électronique de TOP DIAG (Spec et plan : sxnlabs/Specs, `Topdiag/facturation-electronique-top-diag/SPEC.md` et `PLAN.md`.). Ne dépend d'aucune réponse de Pennylane : peut partir tout de suite.

Le client Pennylane utilise les délais par défaut de Net::HTTP (60 s par phase, et un GET expiré est renvoyé). Topdiag exige des délais en constantes sur tout appel sortant.

- [ ] `Client.new(..., open_timeout:, read_timeout:, write_timeout:)`, constantes `OPEN_TIMEOUT = 5`, `READ_TIMEOUT = 30`, `WRITE_TIMEOUT = 30`, transmises par `EInvoiceSubmitter`
- [ ] Les trois délais posés sur chaque requête (`get`, `post`, `post_multipart`, `refresh_oauth_token!`), `max_retries = 0`
- [ ] Un délai dépassé lève `Pennylane::TimeoutError < Pennylane::Error`
- [ ] Tests contre un pair local muet (lecture et envoi multipart)
- [ ] Version 0.5.0 publiée sur RubyGems
