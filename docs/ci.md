# CI

Basic quality gate for ShinyMangaApp: unit tests on GitHub Actions.

## What runs

- Trigger: pull requests and pushes to `main`
- Runner: `macos-26`
- Xcode: `26.6` (pinned via `xcode-select`)
- Scheme: `ShinyMangaAppTests` (unit tests only; UITests excluded)
- Destination: iOS Simulator, iPhone 17, OS 26.5
- Job name: `unit-tests`
- A new push on the same ref cancels the in-progress run. A pull-request ref and `refs/heads/main` are different lanes, so they do not cancel each other.

## Merge gate

`main` requires a pull request. The `unit-tests` check must pass, and the branch must be up to date with `main`. Approving reviews are not required.

Merge commits and squash merges are both allowed. Pick one when you merge. Rebase merge is off.

Auto-merge can be enabled on a pull request. It waits for a green `unit-tests` check and an up-to-date branch. It does not merge every pull request by itself. If the branch is behind `main`, use **Update branch** and wait for `unit-tests` on the new head.

Admin bypass stays available for repository admins. GitHub will not enforce a narrower limit, because the bypass mode is `always`. Using bypass on a merge skips the rules that apply to that merge, including `unit-tests` and the pull-request requirement. It does not remove the force-push block. Bypass mode `always` also lets an admin bypass that block on a later push, which is a separate action. Why the gate is set up this way is recorded in `docs/decisions/ADR-002-main-branch-policy.md`. Use it only when a pull request cannot go green because the check itself is broken:

- `.github/workflows/ci.yml` is invalid, the Xcode path is wrong, or the `macos-26` label no longer exists, so the CI fix cannot pass `unit-tests` either
- the job was renamed, and the ruleset waits on a check named `unit-tests` that nothing reports
- Actions is stuck and a fix still has to reach `main`

Do not use bypass because tests failed, because the run is slow, or because the branch is behind `main`. A pull request with a passing `unit-tests` check merges without it.

## Local equivalent

```bash
sudo xcode-select -s /Applications/Xcode_26.6.app   # if multiple Xcodes
xcodebuild test \
  -workspace ShinyMangaApp.xcworkspace \
  -scheme ShinyMangaAppTests \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' \
  CODE_SIGNING_ALLOWED=NO
```

Adjust the simulator name/OS if your local Xcode does not include that runtime.

## Notes

- Deployment target remains iOS 18; CI runs on an iOS 26.5 simulator (no iOS 18 runtime on `macos-26`).
- Do not hit MangaDex from CI; unit tests use fakes/fixtures.
