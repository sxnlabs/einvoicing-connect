<!-- codex-review-kiss-yagni:start -->
## Code Review Rules

- Prioritize concrete, reachable regressions in current functional flows and security trust boundaries. Do not report hypothetical future requirements.
- Apply KISS and YAGNI: do not request abstractions, generalized compatibility, configurability, or defensive branches without a current caller, accepted input, existing data, explicit contract, observed incident, or exposed trust boundary.
- Report P1 only for a blocking issue with severe impact and demonstrated reachability or exploitability. Prefer a few well-evidenced findings over an open-ended architecture audit.
<!-- codex-review-kiss-yagni:end -->

<!-- trunk:begin -->
## trunk workflow

This repository is a **trunk** repository: no pull requests, no `@codex review`, no push to `main` by hand. A finished change goes through the local gate (`trunk gate ci`, `trunk gate codescene`, a review, a change record in `docs/changes/`) and lands with `trunk land`; anything that needs a go from Nathan is pushed as `hold/<slug>` only. Read `~/Workspace/SXN-Labs/trunk/docs/AGENTS.md` (or run `trunk help agents`) for the full sequence, the `--json` contract and the exit codes; `docs/progress/` is generated, never edit it.
<!-- trunk:end -->
