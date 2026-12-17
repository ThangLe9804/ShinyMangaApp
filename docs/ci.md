# CI

Lint, then unit tests, on GitHub Actions.

## What runs

- Trigger: pull requests and pushes to `main`
- Runner: `xcode-27`
- Xcode: `27.2` (pinned via `xcode-select`)
- A new push on the same ref cancels the in-progress run. A pull-request ref and `refs/heads/main` are different lanes, so they do not cancel each other.

Two jobs run in order. `unit-tests` sets `needs: lint`. A failed `lint` job does not start the simulator.

### `lint`

Selects Xcode 27.2, verifies the SwiftLint 0.65.1 zip checksum, and runs the lint commands from `docs/specs/lint.md`. `swift-format` is `xcrun swift-format` from that Xcode.

### `unit-tests`

- Scheme: `ShinyMangaAppTests` (unit tests only; UITests excluded)
- Destination: iOS Simulator, iPhone 17, OS 27.2

## Merge gate

`main` requires a pull request. The `lint` and `unit-tests` checks must pass, and the branch must be up to date with `main`. Approving reviews are not required.

Merge commits and squash merges are both allowed. Pick one when you merge. Rebase merge is off.

Auto-merge can be enabled on a pull request. It waits for green `lint` and `unit-tests` checks and an up-to-date branch. It does not merge every pull request by itself. If the branch is behind `main`, use **Update branch** and wait for `lint` and `unit-tests` on the new head.

Admin bypass stays available for repository admins. GitHub will not enforce a narrower limit, because the bypass mode is `always`. Using bypass on a merge skips the rules that apply to that merge, including `lint`, `unit-tests`, and the pull-request requirement. It does not remove the force-push block. Bypass mode `always` also lets an admin bypass that block on a later push, which is a separate action. Why the gate is set up this way is recorded in `docs/decisions/ADR-002-main-branch-policy.md`. Use it only when a pull request cannot go green because the check itself is broken:

- `.github/workflows/ci.yml` is invalid, the Xcode path is wrong, or the `xcode-27` label no longer exists, so the CI fix cannot pass `lint` or `unit-tests` either
- the job was renamed, and the ruleset waits on a check named `lint` or `unit-tests` that nothing reports
- Actions is stuck and a fix still has to reach `main`

Do not use bypass because tests failed, because the run is slow, or because the branch is behind `main`. A pull request with passing `lint` and `unit-tests` checks merges without it.

## Local equivalent

```bash
sudo xcode-select -s /Applications/Xcode_27.2.app   # if multiple Xcodes
xcodebuild test \
  -workspace ShinyMangaApp.xcworkspace \
  -scheme ShinyMangaAppTests \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' \
  CODE_SIGNING_ALLOWED=NO
```

Adjust the simulator name/OS if your local Xcode does not include that runtime.

## Notes

- Deployment target is iOS 26. CI runs on an iOS 27.2 simulator, the runtime available on the `xcode-27` image.
- Do not hit MangaDex from CI; unit tests use fakes/fixtures.
