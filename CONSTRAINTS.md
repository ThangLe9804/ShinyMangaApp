# Constraints

Last reviewed: 2026-12-15

Sessions read this file before writing code. Do not weaken it to make a change pass. Tightening a number can land with the change that earned it. Loosening a number, skipping a check, or adding an exception needs an explicit approval.

A session stops when it would break the floor. Coverage, secret and dependency scans, and the accessibility audit warn until the command in that row has passed once on this repo. After that first green run, the check blocks where it runs.

Anything a session runs before handing work back must finish in about 90 seconds. Simulator tests and the accessibility audit take longer, so they run in CI, which has no time limit.

## Floor (always enforced)

- No new suppression comments (`swiftlint:disable` and the same kind of silence).
- No unimplemented stubs (`fatalError` / `preconditionFailure` standing in for real work, empty `catch`).
- No skipped or deleted tests (`XCTSkip`, `@Test(.disabled)`, `XCTExpectFailure`, a removed test) unless the commit message says why.
- No secrets in source.
- This file does not get weakened to make a change pass.

The floor is a diff review. It does not need a new tool, and it has to finish inside the 90-second hand-back budget.

## Already blocking

| Dimension | Rule | Checked by | Runs at |
|-----------|------|------------|---------|
| Unit tests | `ShinyMangaAppTests` passes | `xcodebuild test -workspace ShinyMangaApp.xcworkspace -scheme ShinyMangaAppTests -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' CODE_SIGNING_ALLOWED=NO` | CI |
| Lint | Both lint commands exit 0. Warnings fail. The rule list is `docs/specs/lint.md`. | `xcrun swift-format lint --strict --recursive` on the three Swift roots, then `swiftlint lint --strict` | Hand-back, and the CI `lint` job. `unit-tests` needs that job |

The command is the one in `docs/ci.md`. A session does not re-run it before handing work back. It does not fit in 90 seconds.

The hand-back commands have to finish inside the existing 90-second budget once `swiftlint` is already on `PATH`. Downloading it is not part of that budget.

## Warn until the command has passed once

| Dimension | Rule | Checked by | Runs at | Why this number |
|-----------|------|------------|---------|-----------------|
| Coverage of changed lines | Changed lines ≥ 80% covered | `xcodebuild test` with `-enableCodeCoverage YES`, then intersect the report with `git diff` | CI, once the intersect script exists | High enough to force a test on new code, low enough to allow a config line |
| Secrets | Any finding fails | `gitleaks dir . --redact --no-banner` | Task end, then CI | A leaked key must not land in the transcript. `--redact` is required |
| Dependencies | Nothing at high or above | `osv-scanner scan source -r .` | CI | Below high is mostly noise |
| Accessibility | Zero audit issues that are not an approved exception | One UI test that launches the app and calls `XCUIApplication.performAccessibilityAudit()` | CI only | Apple's audit covers contrast, clipped text, missing descriptions, and small hit targets. "The label names the manga" stays a written rule in `docs/ui-contract.md` |

`gitleaks` is the only one of these that should fit in the 90-second hand-back budget, and only after it is installed. The others stay in CI.

## Measured, not yet enforced

| Metric | Today | Direction |
|--------|-------|-----------|
| Project coverage | Not measured | Must not fall once a CI coverage report records a number |

Do not invent the percentage. The first real report sets it.

## Not a numbered gate

- Performance budgets. This app has no page URL to measure.
- Architecture boundaries. Views must not decode MangaDex payloads, and new screens stay in feature folders. That remains ADR-001 and `AGENTS.md`, until a Swift check exists.

## Exceptions

| ID | Rule | Path | Reason | Owner | Expires |
|----|------|------|--------|-------|---------|
| | | | | | |

An audit ignore or a scanner allow-comment needs a row here first: path, reason, owner, and an expiry. No row, no ignore.
