# feat: Connect::FR::Directory — PPF e-invoicing directory lookup

Pull request #4

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-06-11T21:51:17Z
- Mise à jour : 2026-10-25T19:45:05Z
- Fermée : 2026-06-12T08:01:00Z
- Fusionnée : 2026-06-12T08:01:00Z
- Fusionnée par : 4e4c52
- Branche : `claude/state-directories-billing-wh2gg5` vers `master`
- Commit de fusion : `cfa104ae2cee28a5b2677024c6423bd4e84fdf34`
- Checks : aucun
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/4

## Description

## Contexte

Question initiale : *« comment savoir à qui envoyer la facture pour une entreprise ? »*

Sous la réforme 2026, le routage d'une facture B2B passe par **l'annuaire central de l'État (PPF / AIFE)** : la plateforme émettrice l'interroge avec le **SIREN/SIRET du destinataire** pour obtenir sa **plateforme de réception agréée (PDP)** et son **code de routage** technique.

Jusqu'ici, notre seul « annuaire » était `Connect::FR::SiretLookup`, qui interroge la base **Sirene** (SIREN → SIRET) et ne donne **pas** d'information de routage. Cette PR comble cet écart.

## Changements

- **`Connect::FR::Directory`** (`lib/einvoicing/connect/fr/directory.rb`)
  - `.lookup(identifier)` — SIREN (9) ou SIRET (14) → `{ identifier:, level:, routing_code:, platform_id:, platform_name:, status: }`, ou `nil` sur erreur / non trouvé.
  - `.route(party)` — résout depuis un `Party` (priorité SIRET, repli SIREN).
  - Endpoint et schéma de réponse **configurables** (`Directory.api_url=` ou `api_url:` par appel), résilient aux erreurs (retourne `nil`, comme `SiretLookup`).
- Spec WebMock complète (10 exemples) alignée sur `siret_lookup_spec`.
- README + CHANGELOG.

> **Nommage** : identifiants en anglais (`Directory`, `level`), conformément à la convention du repo. Les **noms de champs de l'API externe** (`codeRoutage`, `nomPlateforme`, `maille`…) restent dans leur forme d'origine, exactement comme `SiretLookup` conserve les clés Sirene (`nom_complet`, `siege`).

## ⚠️ Statut « preview »

La **spécification officielle de l'API de l'annuaire (DGFiP/AIFE) n'est pas encore définitive** (phase pilote ouverte le 2026‑02‑27, généralisation le 2026‑09‑01). L'endpoint (`DEFAULT_API_URL`) et les clés JSON parsées suivent le cadre d'interopérabilité publié et sont **destinés à évoluer** — d'où leur configurabilité. À finaliser dès que l'AIFE confirme l'endpoint de production et le format de réponse exact.

## Tests

- `directory_spec` : 10 exemples, 0 échec.
- RuboCop : 0 offense sur les fichiers ajoutés.

> Note : la suite complète ne tourne pas dans cet environnement car le `Gemfile` référence un chemin local `../einvoicing` absent du conteneur. Les specs FR (directory + siret_lookup) passent en pointant temporairement sur la gem publiée.

https://claude.ai/code/session_01F7mPDqmGN1A9SE5zr5Ntqm

## Fils de revue

### lib/einvoicing/connect/fr/directory.rb:84 (résolu, obsolète)

**chatgpt-codex-connector** (2026-06-12T07:53:12Z) sur le commit `f898c09bee4fca53e234a5317c6663814ee7a481`

```diff
@@ -0,0 +1,99 @@
+# frozen_string_literal: true
+
+require "net/http"
+require "uri"
+require "json"
+
+module Einvoicing
+  module Connect
+    module FR
+      # Consultation of the central French e-invoicing directory (the PPF
+      # directory operated by DGFiP/AIFE).
+      #
+      # Given a French SIREN or SIRET, resolves the recipient's e-invoicing
+      # routing information: the registered reception platform (PDP) and its
+      # technical routing code. This is the lookup an issuing platform performs
+      # to know *where* to deliver an invoice for a company.
+      #
+      # NOTE: The official DGFiP/AIFE directory API specification is not yet
+      # final. The reform pilot opened on 2026-02-27, with general availability
+      # on 2026-09-01. The endpoint and response shape below follow the published
+      # interoperability framework and are expected to evolve — point
+      # +Directory.api_url=+ at the production endpoint once it is confirmed.
+      module Directory
+        # Placeholder endpoint, overridable via Directory.api_url= or per call.
+        DEFAULT_API_URL = "https://annuaire.facturation.gouv.fr/api/v1/destinataires" unless defined?(DEFAULT_API_URL)
+
+        class << self
+          attr_writer :api_url
+
+          def api_url
+            @api_url ||= DEFAULT_API_URL
+          end
+        end
+
+        # Look up the routing information for a recipient identified by SIREN
+        # (9 digits) or SIRET (14 digits).
+        #
+        # Returns a Hash on success, or nil on any error / no match:
+        #   {
```
(tronqué : 45 lignes de plus)

**<sub><sub>![P2 Badge](https://img.shields.io/badge/P2-yellow?style=flat)</sub></sub>  Preserve SIREN/SIRET-level directory entries without codes**

When a recipient is registered at the SIREN/SIRET maille without a code-routage sub-address, the directory entry can still provide the platform to deliver invoices to while `codeRoutage` is blank. This check turns those valid routable entries into `nil`, so callers will treat the buyer as not found and fail to route invoices that only need the platform/SIREN/SIRET address. Consider returning the entry with a nil `routing_code` or requiring the platform fields instead.

Useful? React with 👍 / 👎.

## Revues

**chatgpt-codex-connector** : COMMENTED (2026-06-12T07:53:11Z)


### 💡 Codex Review

Here are some automated review suggestions for this pull request.

**Reviewed commit:** `f898c09bee`
    

<details> <summary>ℹ️ About Codex in GitHub</summary>
<br/>

[Your team has set up Codex to review pull requests in this repo](https://chatgpt.com/codex/cloud/settings/general). Reviews are triggered when you
- Open a pull request for review
- Mark a draft as ready
- Comment "@codex review".

If Codex has suggestions, it will comment; otherwise it will react with 👍.




Codex can also answer questions or update the PR. Try commenting "@codex address that feedback".
            
</details>
