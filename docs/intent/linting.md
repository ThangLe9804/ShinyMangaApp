# Intent: Linting

Status: Confirmed 2026-12-15

This is the intent behind `docs/specs/lint.md`. The spec carries the commands, the rule list, and the CI placement. This file records who the gate is for and what it is not.

## Statement

- **Outcome:** SwiftLint defaults, warnings failing as errors, plus four project bans: no `DispatchQueue` under `Features/`, no `ScrollViewReader`, every `fatalError` / `preconditionFailure` flagged, and any `swiftlint:disable` fails. `swift-format` lint uses its default style.
- **User:** The developer, reviewing Swift that agents hand back.
- **Why now:** `AGENTS.md` already tells agents to run SwiftLint, and nothing is installed. CI only runs unit tests.
- **Success:** Both commands exit 0 on the whole tree, including tests and code already committed. CI runs them and fails the job before the simulator tests. An agent cannot hand work back while either command is red.
- **Constraint:** No Xcode Run Script build phase, and no new app dependency. The tools are command-line checks, installed in CI and documented for local runs, inside the 90-second hand-back budget. A real `fatalError` later needs an exception row in `CONSTRAINTS.md`.
- **Out of scope:** `force_unwrapping` and empty `catch` as lint rules (empty `catch` stays a floor item in `CONSTRAINTS.md`). Also out: failing the compile, a custom formatting style, and linting the rule that views never decode MangaDex payloads.

## Settled

- The rule list is SwiftLint’s built-in defaults plus the four bans above. It is not the short list alone, and it does not opt in to `force_unwrapping`.
- A SwiftLint warning fails the check the same way an error does.
- The whole tree is green on the day the gate lands, including tests and Swift that is already committed. There is no baseline of ignored old violations.
- The check runs at agent hand-back and in CI. It does not run as an Xcode build phase.
- `DispatchQueue` is banned only under `ShinyMangaApp/Features/`, matching the feature-code rule in `AGENTS.md`. The other three bans apply to every Swift file the gate lints.
- A linter cannot tell a stub `fatalError` from a deliberate one, so every `fatalError` and `preconditionFailure` fails. A later real use needs an exception row in `CONSTRAINTS.md` before the code can land.
- Empty `catch` stays a floor item reviewed on the diff. This gate does not flag it.

## Related

- Spec: `docs/specs/lint.md`
- CI today: `docs/ci.md`
- Quality bar: `CONSTRAINTS.md`
- Agent hand-back: `AGENTS.md`
