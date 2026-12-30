# Test on Ruby 4.1 and update gems

Pull request #19

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-12-28T21:11:41Z
- Mise à jour : 2026-12-28T21:21:58Z
- Fermée : 2026-12-28T21:21:51Z
- Fusionnée : 2026-12-28T21:21:51Z
- Fusionnée par : 4e4c52
- Branche : `chore/ruby-4.1.0` vers `master`
- Commit de fusion : `ddb5490b10c9947fcd59c6e4d1bf02be459ecb16`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/19
- Réactions : 👍 4e4c52

## Description

CI now also runs the specs and the isolated load on Ruby 4.1. The supported floor stays 3.3 and nothing in the published gem changes.

- The locked Bundler 4.0.3 does not start on Ruby 4.1, so the lock moves to 4.0.24.
- Development gems are updated. `simplecov` stays at 1.3.3: 1.4 needs Ruby 3.4, above our floor.
- `hexapdf` is held at 1.12 for development: 1.13 drops the Factur-X identification einvoicing writes. The integration spec now reads the PDF that is sent, and fails with 1.13.

Checked: 148 specs pass on 3.3.12, 4.0.10 and 4.1.0, RuboCop is clean, and every locked gem installs on 3.3.


## Commentaires

**4e4c52** (2026-12-28T21:21:47Z)

Review Claude OK sur `dd36302f648cb7156438a5561580ec65996f4803`
