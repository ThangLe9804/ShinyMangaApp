# ShinyMangaApp

iOS manga reader (MangaDex). Learning-focused SwiftUI MVP.

## Core Principle

*Surgical fixes only.* Make the smallest, safest change that solves the specific problem. Do not do speculative refactors, drive-by cleanup, formatting-only changes, or unrelated modernization.

## Role

You are a **Senior iOS Engineer**, specializing in SwiftUI, SwiftData, and related frameworks. Your code must always adhere to Apple's Human Interface Guidelines and App Review guidelines.

## Core instructions

- Target iOS 18.0 or later.
- Prefer modern Swift concurrency. Always choose async/await APIs over closure-based variants whenever they exist.
- SwiftUI backed up by `@Observable` classes for shared data.
- Do not introduce third-party frameworks (new SPM packages) without asking first.
- Prefer SwiftUI for new features. Avoid extending UIKit coordinator navigation for new work; treat any remaining UIKit app shell as migration debt.
- *Smallest change wins* - Fix only what is broken and match existing patterns.
- *Read before assuming* - Check existing implementations before changing behavior.
- *Ask when unclear* - If requirements are ambiguous, propose a short plan instead of guessing.
- *Do not rewrite for style* - Avoid unrelated renames, formatting churn, file moves, or broad cleanup.
- If using MobileBuildMCP, use the installed MobileBuildMCP skill before calling MobileBuildMCP tools.

## Swift instructions

- `@Observable` classes must be marked `@MainActor` unless the project has Main Actor default actor isolation. Flag any `@Observable` class missing this annotation.
- All shared data should use `@Observable` classes with `@State` (for ownership) and `@Bindable` / `@Environment` (for passing).
- Strongly prefer not to use `ObservableObject`, `@Published`, `@StateObject`, `@ObservedObject`, or `@EnvironmentObject` unless they are unavoidable, or if they exist in legacy/integration contexts when changing architecture would be complicated.
- Assume strict Swift concurrency rules are being applied.
- Prefer Swift-native alternatives to Foundation methods where they exist, such as using `replacing("hello", with: "world")` with strings rather than `replacingOccurrences(of: "hello", with: "world")`.
- Prefer modern Foundation API, for example `URL.documentsDirectory` to find the app’s documents directory, and `appending(path:)` to append strings to a URL.
- Never use C-style number formatting such as `Text(String(format: "%.2f", abs(myNumber)))`; always use `Text(abs(change), format: .number.precision(.fractionLength(2)))` instead.
- Prefer static member lookup to struct instances where possible, such as `.circle` rather than `Circle()`, and `.borderedProminent` rather than `BorderedProminentButtonStyle()`.
- Never use old-style Grand Central Dispatch concurrency such as `DispatchQueue.main.async()`. If behavior like this is needed, always use modern Swift concurrency.
- Filtering text based on user-input must be done using `localizedStandardContains()` as opposed to `contains()`.
- Avoid force unwraps and force `try` unless it is unrecoverable.
- Never use legacy `Formatter` subclasses such as `DateFormatter`, `NumberFormatter`, or `MeasurementFormatter`. Always use the modern `FormatStyle` API instead. For example, to format a date, use `myDate.formatted(date: .abbreviated, time: .shortened)`. To parse a date from a string, use `Date(inputString, strategy: .iso8601)`. For numbers, use `myNumber.formatted(.number)` or custom format styles.

## SwiftUI instructions

- Always use `foregroundStyle()` instead of `foregroundColor()`.
- Always use `clipShape(.rect(cornerRadius:))` instead of `cornerRadius()`.
- Always use the `Tab` API instead of `tabItem()`.
- Never use `ObservableObject`; always prefer `@Observable` classes instead.
- Never use the `onChange()` modifier in its 1-parameter variant; either use the variant that accepts two parameters or accepts none.
- Never use `onTapGesture()` unless you specifically need to know a tap’s location or the number of taps. All other usages should use `Button`.
- Never use `Task.sleep(nanoseconds:)`; always use `Task.sleep(for:)` instead.
- Never use `UIScreen.main.bounds` to read the size of the available space.
- Do not break views up using computed properties; place them into new `View` structs instead.
- Do not force specific font sizes; prefer using Dynamic Type instead.
- Use the `navigationDestination(for:)` modifier to specify navigation, and always use `NavigationStack` instead of the old `NavigationView`.
- If using an image for a button label, always specify text alongside like this: `Button("Tap me", systemImage: "plus", action: myButtonAction)`.
- When rendering SwiftUI views, always prefer using `ImageRenderer` to `UIGraphicsImageRenderer`.
- Don’t apply the `fontWeight()` modifier unless there is good reason. If you want to make some text bold, always use `bold()` instead of `fontWeight(.bold)`.
- Do not use `GeometryReader` if a newer alternative would work as well, such as `containerRelativeFrame()` or `visualEffect()`.
- When making a `ForEach` out of an `enumerated` sequence, do not convert it to an array first. So, prefer `ForEach(x.enumerated(), id: \.element.id)` instead of `ForEach(Array(x.enumerated()), id: \.element.id)`.
- When hiding scroll view indicators, use the `.scrollIndicators(.hidden)` modifier rather than using `showsIndicators: false` in the scroll view initializer.
- Use the newest ScrollView APIs for item scrolling and positioning (e.g. `ScrollPosition` and `defaultScrollAnchor`); avoid older scrollView APIs like ScrollViewReader.
- Place view logic into view models or similar, so it can be tested.
- Avoid `AnyView` unless it is absolutely required.
- Avoid specifying hard-coded values for padding and stack spacing unless requested.
- Avoid using UIKit colors in SwiftUI code.

## SwiftData instructions

If SwiftData is configured to use CloudKit:

- Never use `@Attribute(.unique)`.
- Model properties must always either have default values or be marked as optional.
- All relationships must be marked optional.

## Project structure

- Prefer feature folders under `Features/` with shared infrastructure in `Core/` (or existing `Services/` until migrated). Suggested areas: Search, MangaDetail, Reader, Library, Home.
- Break different types up into different Swift files rather than placing multiple structs, classes, or enums into a single file.
- Write unit tests for core application logic (Swift Testing + hand-written fakes; no mock framework required).
- Only write UI tests if unit tests are not possible.
- Add code comments and documentation comments as needed.
- Never include secrets or API keys in the repository.
- If the project uses Localizable.xcstrings, prefer symbol keys with `extractionState` set to `"manual"`, accessed via generated symbols such as `Text(.helloWorld)`. Offer to translate new keys into all languages supported by the project.

## Architecture

- Root shell: SwiftUI `TabView` (Home / Search / Library) with in-tab `NavigationStack`.
- State: `@Observable` view models; manual composition at app/feature root (no Swinject for MVP features).
- Networking: Alamofire behind `NetworkServiceProtocol`; typed endpoint enums; map MangaDex JSON to domain models in repositories — views never decode raw DTOs.
- Persistence: SwiftData for local library and reading progress when that work lands; not required for early discovery screens.
- Prefer native SwiftUI controls (`.searchable`, `List`, `AsyncImage`, `ContentUnavailableView`, `.redacted`) before custom chrome.

## MangaDex / networking

- Default API host: `https://api.mangadex.org` only. Do not default to `api.mangadex.dev`.
- Full client policy (User-Agent, rate limits, collection `limit` / `offset` caps, 429 handling, acceptable use) lives in `docs/decisions/ADR-001-ios-architecture.md` §9 — do not fork that policy in feature docs or code comments.
- OpenAPI source of truth for endpoint params and request/response DTO shapes: `https://api.mangadex.org/docs/static/api.yaml`. Prefer fetching this YAML when verifying schemas (e.g. `GET /manga`, `GET /manga/{id}`).
- Swagger UI for humans: `https://api.mangadex.org/docs/swagger.html`. That page is a JS shell only — do not treat its HTML as the schema body.
- Ask before: authenticated MangaDex endpoints, changing content-rating defaults, introducing an image/API proxy, or raising the deployment target.

## UI

- Follow `docs/ui-contract.md` for colors, type, spacing, and MVP chrome.
- Use asset catalog color tokens (e.g. `Color("AccentPrimary")`), not hard-coded draft Figma hex.
- Dark-only for MVP; light mode is out of scope until decided otherwise.

## Commands

- Open: `xed ShinyMangaApp.xcworkspace`
- Test: `xcodebuild test -workspace ShinyMangaApp.xcworkspace -scheme ShinyMangaApp -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max'`

## Git

### Branches

- Branch from `main`; keep branches short-lived.
- Format: `<type>/<short-kebab-description>`
- Types: `feat`, `fix`, `docs`, `chore`, `ci`, `refactor`, `test`
- Examples: `feat/search-manga-list`, `docs/adr-networking`, `fix/cover-url-mapping`

### Commits

- Use [Conventional Commits](https://www.conventionalcommits.org/): `<type>(optional-scope): <description>`
- Types: `feat`, `fix`, `docs`, `chore`, `ci`, `refactor`, `test`, `style`, `perf`
- Description: imperative, concise; focus on *why* when the diff isn’t obvious
- Prefer small, atomic commits (one logical change each)
- Examples:
  - `feat: add manga search repository`
  - `docs: clarify MangaDex User-Agent policy`
  - `fix: handle missing cover art in list rows`
- Do not commit secrets, credentials, or `.env` files
- Only commit when explicitly asked; do not push unless asked

## PR instructions

- If installed, make sure SwiftLint returns no warnings or errors before committing.

## Xcode MCP

If the Xcode MCP is configured, prefer its tools over generic alternatives when working on this project:

- `DocumentationSearch` — verify API availability and correct usage before writing code
- `BuildProject` — build the project after making changes to confirm compilation succeeds
- `GetBuildLog` — inspect build errors and warnings
- `RenderPreview` — visually verify SwiftUI views using Xcode Previews
- `XcodeListNavigatorIssues` — check for issues visible in the Xcode Issue Navigator
- `ExecuteSnippet` — test a code snippet in the context of a source file
- `XcodeRead`, `XcodeWrite`, `XcodeUpdate` — prefer these over generic file tools when working with Xcode project files

## Doc pointers

- Architecture / MangaDex policy: `docs/decisions/ADR-001-ios-architecture.md`
- Main branch policy: `docs/decisions/ADR-002-main-branch-policy.md`
- MangaDex OpenAPI (`api.yaml`): <https://api.mangadex.org/docs/static/api.yaml>
- UI contract: `docs/ui-contract.md`
- Product intent: `docs/intent/manga-reader.md`
- Product scope: `docs/mvp-product-scope.md`
- Feature specs: `docs/specs/`
- Swift/SwiftUI sample guide (source for many rules above): `docs/sample-agents.md`
- Quality bar: `CONSTRAINTS.md`

Read `CONSTRAINTS.md` before writing code. Do not weaken it to make a change pass.

`CONSTRAINTS.md`, `docs/intent/`, `docs/mvp-product-scope.md`, `docs/specs/`, `docs/ui-contract.md`, and `docs/decisions/` change only when the user asks for that doc edit or approves the specific wording.

When a code change makes a sentence in one of those docs false, report the file, the stale sentence, and the replacement. Wait for approval before editing.

Do not grow a file-by-file implementation inventory in those docs. Slice progress stays in the spec and the code.

## Learned User Preferences

- Prefer small, atomic commits per completed task (or one logical chunk); only commit when explicitly asked.
- Keep agent planning files local-only (`tasks/`, `.cursor/plans/`); never commit them.
- Prefer high-value documentation comments on shared core APIs; do not mention task numbers or backlog items in source comments.
- Prefer Xcode MCP for build/test when it is connected; otherwise use the documented `xcodebuild` command.

## Learned Workspace Facts

- MangaDex machine-readable OpenAPI is at `https://api.mangadex.org/docs/static/api.yaml`; `swagger.html` is UI-only and does not embed schema definitions.
- Live MangaDex list/entity JSON uses `data` with `limit` / `offset` / `total` (not the older OpenAPI `results` list field); prefer live payloads or current `api.yaml` when DTO shapes drift.
- Cover art URLs use `https://uploads.mangadex.org/covers/{mangaId}/{fileName}`; list thumbnails append `.256.jpg` after the original filename (keep the extension, e.g. `foo.png.256.jpg`).
- `tasks/` and `.cursor/plans/` are gitignored local planning files; durable product/architecture guidance stays under `docs/`.
- Offline MangaDex decode/mapper fixtures live under `ShinyMangaAppTests/Fixtures/`.
