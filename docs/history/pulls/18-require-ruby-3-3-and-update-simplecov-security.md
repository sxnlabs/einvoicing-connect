# Require Ruby 3.3 and update simplecov (security)

Pull request #18

- Auteur : 4e4c52
- État : MERGED
- Créée : 2026-12-24T09:35:54Z
- Mise à jour : 2026-12-24T09:44:51Z
- Fermée : 2026-12-24T09:39:55Z
- Fusionnée : 2026-12-24T09:39:54Z
- Fusionnée par : 4e4c52
- Branche : `fix/security-20261224` vers `master`
- Commit de fusion : `5a22f1400391ca0d2a29fcb89646be12ad9ffa41`
- Checks : SUCCESS
- URL d'origine : https://github.com/sxnlabs/einvoicing-connect/pull/18
- Réactions : 👍 4e4c52

## Description

Raises the minimum Ruby from 3.2 to 3.3, then updates simplecov, whose fixed version needs Ruby 3.3.

## Versions

| Dependency | Before | After | Advisories |
|---|---|---|---|
| simplecov | 0.22.0 | 1.3.3 | **low**: [GHSA-v34c-wjr3-v6v9](https://github.com/simplecov-ruby/simplecov/security/advisories/GHSA-v34c-wjr3-v6v9) |

## What changes

- **Commit 1, Ruby 3.3:** `required_ruby_version`, both CI matrices, RuboCop's `TargetRubyVersion`, and an Unreleased changelog entry. Same change as sxnlabs/einvoicing#31. From the next release, applications on Ruby 3.2 stay on 0.5.x.
- **Commit 2, simplecov 0.22 to 1.3.3:** a major update of a development dependency. docile, simplecov-html and simplecov_json_formatter leave the lockfile, since simplecov now includes its formatters. `add_filter` becomes `skip`, with the same behaviour and no deprecation warning.

Nothing under `lib/` changes. The gem version is not bumped and nothing is released.

## Checks run locally on the head commit, with Ruby 4.0

- `bundle exec rspec`: 148 examples, 0 failures
- Coverage is the same before and after simplecov: 367 of 372 lines, 92 of 121 branches
- `bundle exec rubocop`: no offenses
- `bundle exec bundle-audit check --update`: no vulnerabilities found
- `script/check_lock_ruby.rb`: every locked gem installs on Ruby 3.3
- Not run locally: the suite on Ruby 3.3 and the isolated-bundle job (left to CI)


## Commentaires

**4e4c52** (2026-12-24T09:39:52Z)

Review Claude OK sur `306c5b2494bf2fc559f4387b9a7e17afd7e47610`
