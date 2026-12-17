# Spec: Lint

## Status

Accepted for implementation (2026-12-16). Amended the same day: SwiftLint is the 0.65.1 zip with a checksum, and CI runs it in a `lint` job that `unit-tests` waits on. The ruleset must require both checks.

## Objective

Turn the confirmed lint intent into a gate an agent must pass before handing work back, and that CI runs before the simulator tests.

The developer is the reviewer. The failure this gate exists to stop is an agent handing back Swift that would not pass review: default SwiftLint findings, formatting drift, or a violation of a rule already written in `AGENTS.md` or `CONSTRAINTS.md`.

Aligned with:

- Intent: `docs/intent/linting.md`
- Quality bar: `CONSTRAINTS.md`
- CI and the required check name: `docs/ci.md`, `docs/decisions/ADR-002-main-branch-policy.md`
- Agent hand-back: `AGENTS.md`

## Assumptions

Correct these before coding if wrong:

1. SwiftLint is **0.65.1**, taken from the portable macOS zip: `https://github.com/realm/SwiftLint/releases/download/0.65.1/portable_swiftlint.zip`. CI and local runs use that zip. CI verifies its SHA-256 before unzipping. The hash is recorded from the downloaded asset during implementation. Homebrew is not an install path.
2. `swift-format` is the copy inside the selected Xcode, invoked as `xcrun swift-format`. There is no `.swift-format` config file. Default style means the tool’s built-in configuration.
3. CI selects Xcode **27.2** with `sudo xcode-select -s /Applications/Xcode_27.2.app` on the `xcode-27` runner. The formatter that must pass is that Xcode’s `swift-format`. Another local Xcode is not the source of truth. Format and lint with Xcode 27.2 selected.
4. A `lint` job on `xcode-27` runs both commands. `unit-tests` keeps its name and its current steps, and sets `needs: lint`. The ruleset is updated so `main` requires both `lint` and `unit-tests`. The jobs do not run in parallel, and SwiftLint does not move to a Linux runner.
5. `.swiftlint.yml` keeps SwiftLint’s default rules, sets `strict: true`, enables no opt-in rules, and adds only the four custom rules in this spec. There is no baseline file.
6. The gate lints `ShinyMangaApp/`, `ShinyMangaAppTests/`, and `ShinyMangaAppUITests/` only.
7. This change may rewrite existing Swift so both commands exit 0. Those rewrites are formatting and rule fixes. They are not a license to rename, move, or restructure unrelated code.
8. Approving this spec approves the doc wording in [Doc updates](#doc-updates). Those files are edited in implementation, not before approval.

## Success criteria

- [ ] From the repo root, `xcrun swift-format lint --strict --recursive` on the three Swift roots exits 0.
- [ ] From the repo root, `swiftlint lint --strict` exits 0 with SwiftLint 0.65.1.
- [ ] A SwiftLint warning fails that command. `strict: true` is set in `.swiftlint.yml`, and the command also passes `--strict`.
- [ ] `force_unwrapping` is not enabled. `force_cast` and `force_try` stay at their defaults.
- [ ] An identifier `DispatchQueue` under `ShinyMangaApp/Features/` fails SwiftLint. The same identifier outside `Features/` does not fail that rule.
- [ ] An identifier `ScrollViewReader` in any linted file fails SwiftLint.
- [ ] An identifier `fatalError` or `preconditionFailure` in any linted file fails SwiftLint.
- [ ] A comment containing `swiftlint:disable` in any linted file fails SwiftLint. That includes `swiftlint:disable:next`, `:this`, and `:previous`.
- [ ] The tree contains no `swiftlint:disable` comment and no SwiftLint baseline.
- [ ] The workflow has a `lint` job on `xcode-27` that selects Xcode 27.2, verifies the 0.65.1 zip checksum, and runs both commands.
- [ ] `unit-tests` sets `needs: lint` and is not renamed. Its existing steps stay as they are. A failed `lint` job does not start the simulator.
- [ ] The ruleset requires `lint` and `unit-tests`.
- [ ] The Xcode project has no Run Script build phase for SwiftLint or `swift-format`. No Swift package is added. SwiftLint is not installed with Homebrew.
- [ ] `AGENTS.md`, `docs/ci.md`, `CONSTRAINTS.md`, and `docs/decisions/ADR-002-main-branch-policy.md` match the wording in [Doc updates](#doc-updates).
- [ ] During implementation, a scratch file that violates each ban is shown to fail, then deleted. The scratch file is not committed.

## Out of scope

- An Xcode Run Script build phase, or any setup that makes the app fail to compile because the linter is missing.
- A Swift package, CocoaPod, Mint, or Bazel dependency for SwiftLint.
- Running `lint` and `unit-tests` in parallel, or running SwiftLint on a Linux runner.
- Folding the lint commands back into the `unit-tests` job, or renaming `unit-tests`.
- Homebrew or `SwiftLintPlugins` as the SwiftLint install.
- A `.swift-format` configuration file or any formatting choice other than the tool default.
- Opt-in SwiftLint rules, including `force_unwrapping`.
- An empty-`catch` lint rule. That stays a floor item in `CONSTRAINTS.md`.
- A custom rule that views never decode MangaDex payloads.
- `swiftlint analyze` (type-checked rules). The gate is `swiftlint lint`.
- A baseline that exempts existing violations.
- GitHub annotation reporters, a pre-commit hook framework, or a wrapper script. The hand-back is the two commands.
- Reformatting or restyling files in a later change that is not itself a lint fix.

## Tech stack

| Tool | Source | Version |
| ---- | ------ | ------- |
| SwiftLint | Official portable zip | 0.65.1 |
| swift-format | Selected Xcode via `xcrun swift-format` | The version shipped with that Xcode. CI uses Xcode 27.2 |
| Config | `.swiftlint.yml` at the repo root | — |

SwiftLint custom rules in this spec are regex rules in the YAML config. Official SwiftLint builds run those. A compiled Swift custom rule is not required.

Sources checked while writing this spec:

- SwiftLint command line, `strict`, and regex custom rules: [SwiftLint README](https://github.com/realm/SwiftLint/blob/main/README.md)
- SwiftLint 0.65.1 asset `portable_swiftlint.zip`: [SwiftLint 0.65.1 release](https://github.com/realm/SwiftLint/releases/tag/0.65.1)
- `swift-format lint --strict --recursive` and `swift-format format --in-place --recursive`: the `swift-format` shipped with the selected Xcode (`xcrun swift-format lint --help`)

## Commands

Hand-back and CI, from the repo root. Both must exit 0:

```bash
xcrun swift-format lint --strict --recursive \
  ShinyMangaApp ShinyMangaAppTests ShinyMangaAppUITests

swiftlint lint --strict
```

One-time, while making the current tree green. CI does not run the format command:

```bash
sudo xcode-select -s /Applications/Xcode_27.2.app   # when that Xcode is installed
xcrun swift-format format --in-place --recursive \
  ShinyMangaApp ShinyMangaAppTests ShinyMangaAppUITests
```

CI install, in the `lint` job, after Xcode is selected and before the lint commands. The step downloads the 0.65.1 portable zip, checks its SHA-256, and puts its `swiftlint` binary on `PATH` for the rest of that job:

```bash
curl -fsSL -o /tmp/swiftlint.zip \
  https://github.com/realm/SwiftLint/releases/download/0.65.1/portable_swiftlint.zip
echo "<sha256 recorded in implementation>  /tmp/swiftlint.zip" | shasum -a 256 -c -
unzip -j /tmp/swiftlint.zip -d /tmp/swiftlint
# invoke /tmp/swiftlint/swiftlint (confirm this path against the zip)
```

The angle-bracket hash is a placeholder. Implementation replaces it with the SHA-256 of that asset. A mismatch fails the job. If the zip layout differs, the step still invokes the 0.65.1 `swiftlint` binary from that asset. It does not fall forward to `latest`.

Local install is the same zip. `swiftlint version` must print `0.65.1`.

## Project structure

```text
.swiftlint.yml                 # defaults, strict, four custom rules
.github/workflows/ci.yml       # lint job; unit-tests needs it
docs/intent/linting.md         # confirmed intent
docs/specs/lint.md             # this spec
AGENTS.md                      # hand-back commands, edited per Doc updates
docs/ci.md                     # edited per Doc updates
CONSTRAINTS.md                 # edited per Doc updates
docs/decisions/ADR-002-main-branch-policy.md  # required checks, edited per Doc updates
```

No new source directory. Fixes required to make the tree green stay in the existing Swift files.

## Code style

`.swiftlint.yml` enables the default rules and adds four regex rules. Shape:

```yaml
included:
  - ShinyMangaApp
  - ShinyMangaAppTests
  - ShinyMangaAppUITests

strict: true

custom_rules:
  no_dispatch_queue_in_features:
    included: "ShinyMangaApp/Features/.*\\.swift"
    name: "No DispatchQueue in features"
    regex: "\\bDispatchQueue\\b"
    match_kinds: identifier
    message: "Feature code uses async/await and does not add Grand Central Dispatch."
    severity: error
  no_scroll_view_reader:
    name: "No ScrollViewReader"
    regex: "\\bScrollViewReader\\b"
    match_kinds: identifier
    message: "Use ScrollPosition and defaultScrollAnchor."
    severity: error
  no_fatal_error_stub:
    name: "No fatalError or preconditionFailure"
    regex: "\\b(fatalError|preconditionFailure)\\b"
    match_kinds: identifier
    message: "Unimplemented stubs are not allowed. A real use needs an exception row in CONSTRAINTS.md."
    severity: error
  no_swiftlint_disable:
    name: "No swiftlint:disable"
    regex: "swiftlint:disable"
    match_kinds: comment
    message: "Suppression comments are not allowed."
    severity: error
```

The `included` regex on the DispatchQueue rule is an implementation detail. The behavior in the success criteria wins if SwiftLint reports absolute paths and the pattern needs a prefix.

This fails:

```swift
struct FeatureScreen: View {
    var body: some View {
        ScrollViewReader { proxy in
            Text("Chapter")
        }
    }
}
```

This is outside the DispatchQueue rule, and the other rules still apply:

```swift
// ShinyMangaApp/AppDelegate.swift
DispatchQueue.main.async {}
```

`swiftlint:disable` is still a failure in that file. `ScrollViewReader` is still a failure there.

## Testing strategy

| Level | What |
| ----- | ---- |
| Gate | The two lint commands exit 0 on the committed tree |
| Negative check | A deleted scratch file shows each ban failing. Not a unit test and not committed |
| Unit tests | Unchanged. This spec does not add Swift tests. The existing `unit-tests` job still runs after lint |

## Boundaries

**Always**

- Run both lint commands before handing this work back.
- Keep the `unit-tests` job name. Run lint in the `lint` job, and make `unit-tests` need it.
- Fix a violating line in the Swift, or stop and ask. Do not silence it.
- Keep custom rules to the four bans in the intent.

**Ask first**

- Disabling or relaxing a default SwiftLint rule because the current tree cannot satisfy it.
- An exception row in `CONSTRAINTS.md` for a real `fatalError` or `preconditionFailure`.
- Changing the pinned SwiftLint version or its checksum.
- Requiring a GitHub check other than `lint` and `unit-tests`.
- Editing `CONSTRAINTS.md`, `docs/ci.md`, `AGENTS.md`, or `docs/decisions/ADR-002-main-branch-policy.md` beyond the wording in [Doc updates](#doc-updates).

**Never**

- Add a `swiftlint:disable` comment, including to get the first run green.
- Add a SwiftLint baseline.
- Add an Xcode Run Script build phase for either tool.
- Add a Swift package or other app dependency for the linter.
- Install SwiftLint with Homebrew or `SwiftLintPlugins`.
- Opt in to `force_unwrapping`.
- Rename `unit-tests`, run it in parallel with `lint`, or move SwiftLint to a Linux runner.
- Reformat or rewrite a file that neither command flags, beyond what `swift-format format` itself changes.

## Doc updates

Implementation applies this wording. It is part of accepting the spec.

`AGENTS.md`, replace the PR bullet “If installed, make sure SwiftLint returns no warnings or errors before committing.” with:

> Before handing work back, from the repo root, both commands must exit 0. SwiftLint 0.65.1 must be on `PATH`, installed from the portable zip in `docs/specs/lint.md`. There is no Xcode build phase for this.
>
> `xcrun swift-format lint --strict --recursive ShinyMangaApp ShinyMangaAppTests ShinyMangaAppUITests`
>
> `swiftlint lint --strict`

`docs/ci.md`, in “What runs”, add:

> A `lint` job on `xcode-27` selects Xcode 27.2, verifies the SwiftLint 0.65.1 zip checksum, and runs the lint commands from `docs/specs/lint.md`. `swift-format` is `xcrun swift-format` from that Xcode. `unit-tests` sets `needs: lint`. A failed `lint` job does not start the simulator.

In the merge-gate section, name `lint` and `unit-tests` wherever the file currently says only `unit-tests` must pass. That includes the opening requirement, the auto-merge wait, and the bypass examples. Do not rewrite the bypass policy.

`CONSTRAINTS.md`, add a row to “Already blocking”:

| Dimension | Rule | Checked by | Runs at |
| --------- | ---- | ---------- | ------- |
| Lint | Both lint commands exit 0. Warnings fail. The rule list is `docs/specs/lint.md`. | `xcrun swift-format lint --strict --recursive` on the three Swift roots, then `swiftlint lint --strict` | Hand-back, and the CI `lint` job. `unit-tests` needs that job |

The hand-back commands have to finish inside the existing 90-second budget once `swiftlint` is already on `PATH`. Downloading it is not part of that budget.

`docs/decisions/ADR-002-main-branch-policy.md`, in the decision list, replace the claim that a green `unit-tests` check is enough to merge. A pull request needs green `lint` and `unit-tests` checks, and the branch must still be up to date with `main`. State that `lint` is required alongside `unit-tests`. Leave the approval count, merge methods, and admin bypass as they are.

## Decisions

| # | Question | Decision |
| - | -------- | -------- |
| 1 | Rule list | SwiftLint defaults, warnings as errors, plus the four project bans. No `force_unwrapping`. |
| 2 | Where it fails | Hand-back, and a CI `lint` job that `unit-tests` waits on. Not the Xcode build. |
| 3 | Existing code | The whole tree is green on day one. No baseline. |
| 4 | SwiftLint install | Portable zip 0.65.1, checksum verified in CI. Not Homebrew. Not a package. |
| 5 | Formatter | `xcrun swift-format` from the selected Xcode. No config file. CI’s Xcode 27.2 is the source of truth. |
| 6 | CI jobs | `lint` on `xcode-27`. `unit-tests` needs it and keeps its name. The ruleset requires both checks. |
| 7 | `DispatchQueue` scope | `ShinyMangaApp/Features/` only. |
| 8 | `fatalError` | Every identifier fails. A real use needs a `CONSTRAINTS.md` exception row first. |

## Open questions

None. The assumptions section is the list to correct before implementation.
