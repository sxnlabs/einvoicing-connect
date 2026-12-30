# feat: cpro-account header support for Chorus Pro technical account

Pull request #2

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-03-16T20:10:31Z
- Mise à jour : 2026-03-16T20:12:51Z
- Fermée : 2026-03-16T20:12:49Z
- Fusionnée : 2026-03-16T20:12:49Z
- Fusionnée par : 4e4c52
- Branche : `feat/cpro-account-header` vers `master`
- Commit de fusion : `bfc796588e07357ccac7db6caa2bffca145f672c`
- Checks : aucun
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/2

## Description

## Summary

- Adds `cpro-account` header support to `PPF::Client` for technical account (compte technique) submissions to Chorus Pro
- Credentials are Base64-encoded from `technical_login` / `technical_password` kwargs

## Test plan

- [x] Unit tests for header construction and encoding
- [x] Full test suite passes
