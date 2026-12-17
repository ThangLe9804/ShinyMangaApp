# ADR-002: Main branch policy

## Status

Accepted

## Date

2026-12-08

## Context

This is a solo repository. GitHub does not let the author approve their own pull request.

From 2026-08-05T19:01:47Z until 2026-12-07T14:15:01Z, ruleset `20470695` version `45550399` required one approving review and a strict `unit-tests` check. Pull request #7 merged on 2026-12-06T07:30:09Z under that version. It had no reviews. The author and the merger were both ThangLe9804. Head `e59dc175f6be195e3074f8a16c017448c1f6b3db` already had a successful `unit-tests` run at 2026-12-04T08:38:16Z. The rule still open was the review. The test run had already succeeded.

Pull request #1 merged on 2026-08-05T02:04:55Z, before version `45545954` created the ruleset at 2026-08-05T18:11:48Z. Pull request #2 merged on 2026-08-05T18:59:52Z under version `45549106`, which already required zero approvals and did not require `unit-tests`. That run had succeeded at 2026-08-05T18:53:28Z. Those two merges are not the reason the approval count is now zero.

## Decision

Ruleset `20470695` (Protect main) is the gate for the default branch.

- A pull request is required.
- `required_approving_review_count` is 0. A pull request needs green `lint` and `unit-tests` checks, and the branch must be up to date with `main`.
- `require_extra_approval_for_unattributed_changes` is false. [GitHub’s ruleset docs](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets) say this setting has no effect when the required approval count is 0. It adds one approval when Copilot opens an unattributed pull request and the configured count is already greater than 0.
- `lint` and `unit-tests` are required GitHub Actions checks.
- Merge and squash are allowed. Rebase is off, in the ruleset and in the repository settings.
- Admin bypass stays `always` for repository admins (`actor_id` 5, `actor_type` RepositoryRole).

## Alternatives Considered

### A second GitHub account

Rejected. It would exist only to approve this account’s own pull requests. The required count is 0 instead.

### CODEOWNERS

Rejected. `require_code_owner_review` is false. A code-owner requirement would again demand an approval this account cannot give itself. The repository has no `CODEOWNERS` file and no `.github/CODEOWNERS` file.

### Bypass mode `pull_request`

Rejected. GitHub’s [“For pull requests only”](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository) bypass still enforces rules on a direct push, and the actor can still bypass rules when merging. A pull request is how changes reach `main`, so this mode still skips the required status checks on that merge. It does not limit bypass to a broken check.

### Bypass mode `exempt`

Rejected. Rules are not evaluated for that actor, and GitHub does not write a bypass audit entry.

Mode `always` is the one kept. It allows a bypass on a pull-request merge and on a later push. The limit on when to use it is written in `docs/ci.md`. The API does not enforce that limit.

## Consequences

- A new push on the same ref cancels the in-progress run. A pull-request ref and `refs/heads/main` are different lanes, so they do not cancel each other.
- Version updates for `github-actions` and `swift` are weekly, with `open-pull-requests-limit` 3 per ecosystem. That key limits version-update pull requests. `schedule.interval` is the version-update schedule.
- Dependabot security updates are enabled, and automated security fixes are enabled and not paused. Those pull requests are outside the weekly cap. GitHub’s [Dependabot options reference](https://docs.github.com/en/code-security/dependabot/dependabot-version-updates/configuration-options-for-the-dependabot.yml-file#open-pull-requests-limit) gives security-update pull requests a separate fixed limit of 10, which `open-pull-requests-limit` does not configure.
- A bypass applies to the action being taken. Merging with bypass skips the rules that gate that merge: the required status checks and the pull-request requirement. The merge does not force-push and does not remove `non_fast_forward`. Because the mode is `always`, an admin can bypass `non_fast_forward` on a later push. That push is a separate action. `docs/ci.md` says when either use is allowed.

## References

- Runbook: `docs/ci.md`
- [Available rules for rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)
- [Creating rulesets for a repository](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository)
- [Dependabot options reference](https://docs.github.com/en/code-security/dependabot/dependabot-version-updates/configuration-options-for-the-dependabot.yml-file#open-pull-requests-limit)
