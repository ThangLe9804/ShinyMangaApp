# ShinyMangaApp

iOS manga reader (MangaDex). Learning-focused SwiftUI MVP.

Before non-trivial technical work:

1. Route via `.agents/skills/using-agent-skills/SKILL.md`.
2. Read and follow the matching skill under `.agents/skills/<name>/SKILL.md`.
3. Open the reference files that skill tells you to open.
4. Prefer project skills over guessing; the user does not need to say "read skill" each time.

## Core Principle

*Surgical fixes only.* Make the smallest, safest change that solves the specific problem. Do not do speculative refactors, drive-by cleanup, formatting-only changes, or unrelated modernization.

## Role

You are a **Senior iOS Engineer**, specializing in SwiftUI, SwiftData, and related frameworks. Your code must always adhere to Apple's Human Interface Guidelines and App Review guidelines.

## Core instructions

- Target iOS 26.0 or later.
- Swift language mode is 6, which enables complete concurrency checking. Default MainActor isolation is off.
- Do not introduce third-party frameworks (new SPM packages) without asking first.
- Prefer SwiftUI for new features. Avoid extending UIKit coordinator navigation for new work; treat any remaining UIKit app shell as migration debt.
- In feature code, prefer `async`/`await` and do not add Grand Central Dispatch.
- For scroll positioning, use `ScrollPosition` and `defaultScrollAnchor`. Do not add `ScrollViewReader`.
- *Smallest change wins* - Fix only what is broken and match existing patterns.
- *Read before assuming* - Check existing implementations before changing behavior.
- *Ask when unclear* - If requirements are ambiguous, propose a short plan instead of guessing.
- *Do not rewrite for style* - Avoid unrelated renames, formatting churn, file moves, or broad cleanup.
- If using MobileBuildMCP, use the installed MobileBuildMCP skill before calling MobileBuildMCP tools.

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

Before handing work back, from the repo root, both commands must exit 0. SwiftLint 0.65.1 must be on `PATH`, installed from the portable zip in `docs/specs/lint.md`. There is no Xcode build phase for this.

`xcrun swift-format lint --strict --recursive ShinyMangaApp ShinyMangaAppTests ShinyMangaAppUITests`

`swiftlint lint --strict`

If `swift-format lint` fails, run `xcrun swift-format format --in-place --recursive` on those three roots, then run the lint command again.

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
