# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Users

The user is the developer, on their own iPhone. The job is to find a MangaDex title, read an English chapter online, leave, and resume later from the phone’s own library and stop position.

Other people may sideload a build later. That is not a current audience. App Store submission is out of scope, and sideload publishing waits.

## Product Purpose

ShinyMangaApp is a personal manga reader. It exists so the developer can actually read with it, and so the project can practice SwiftUI on that real loop.

Success, with no account: search, open an available chapter, finish a reading session, save at least one title on the phone, come back and resume, and understand and recover from an ordinary network failure. A later sideload build is judged the same way.

## Positioning

An unofficial MangaDex client that hosts and redistributes nothing. The phone owns the saved shelf and the reading progress. No registration and no MangaDex login are required to find, read, save, and resume. Chapter pages still load from MangaDex.

Neko is workflow inspiration, not the scope. ShinyMangaApp does not claim Neko’s login, offline reading, tracker integrations, recommendations, synchronization, or multi-source chapter merging.

## Operating Context

Used on the developer’s iPhone. The catalog is MangaDex, plus the existing seasonal-list source. Chapter images load from MangaDex until downloads exist.

The app is three tabs: Home, Search, and Library. Home is the default tab until preferences exist. Search leads to one manga title page. That page holds the metadata and, when chapters ship, the chapter list on the same screen. Reading is a vertical session. Leaving and returning uses the on-phone library and the saved stop.

There is no account. The personalized username in the old draft is placeholder content. MangaDex must be credited in an About or Settings surface before any public build.

## Capabilities and Constraints

The current product proves one loop: find a title, open a chapter, read it, leave, and resume.

In that loop:

- One source: MangaDex, plus the existing seasonal list. No other providers.
- Search by title, with paginated results and loading, empty, error, and retry states.
- One title page: cover, title, synopsis, author and artist when available, tags, publication status, add or remove from the local library, and the chapter list on that same screen.
- Chapter rows: number, title, language, publication date, read or unread, newest or oldest sort, and pagination. Thumbnails are optional.
- One reader mode: vertical scrolling, pages in order, a position indicator, tap to show or hide controls, previous and next chapter, retry for failed pages, and the screen kept awake.
- Local library: add and remove titles, a saved list, the last-read chapter, and Continue Reading.
- Local progress: read chapters, current chapter, approximate page or scroll position, and a last-read timestamp. Resume still needs a network, because chapter images are not saved yet.
- Every network screen has loading, empty, error, retry, and offline or unavailable messaging.

Confirmed constraints:

- iOS 26 or later. iPhone-sized layout. The app does not host manga.
- English titles and chapters, and content ratings `safe` and `suggestive` only, until preferences exist.
- Dark appearance only, until a light-mode decision exists.
- Native system controls. The Figma draft is not binding. Visual UI follows `docs/ui-contract.md`.
- Client traffic follows `docs/decisions/ADR-001-ios-architecture.md` §9: production MangaDex host, User-Agent, rate limits, collection caps, and 429 handling.
- “Most Popular” stays only when the ranking is backed by real data.

Not current:

- Chapter downloads start version 1.1.
- MangaDex login and sync stay later than 1.1. Sync runs only when the user is logged in and explicitly chooses a direction: MangaDex onto the device, the device onto MangaDex, or both. Login alone does not sync.
- Further out: other reader modes, richer filters, library management, an update feed, sharing, preferences, trackers, extra sources, recommendations, push, social features, advanced downloads, cloud backup, and tablet or dual-page layouts.
- App Store submission is out of scope. Sideload distribution is later.

Undecided until a later decision: light mode, the preference set (language, content rating, reader defaults), and whether Home remains the launch tab once preferences exist.

## Brand Commitments

The product name is ShinyMangaApp. It is already the Xcode product name and the MangaDex User-Agent prefix (`ShinyMangaApp/`).

No voice, personality, or custom typography is confirmed.

The Figma file “Manga - Webtoon App (Community) - Copy” is an incomplete draft for inspiration only (Home and Chapters). It is not the implementation source of truth. `docs/ui-contract.md` wins when they conflict, including native system controls over draft chrome, and asset-catalog colors over the draft’s hex values.

The app is an unofficial client. It must not present itself as MangaDex, and it must not imply that it hosts the manga.

## Evidence on Hand

Confirmed product record:

- `docs/intent/manga-reader.md` (confirmed 2026-12-09)
- `docs/mvp-product-scope.md`
- `docs/ui-contract.md`
- `docs/decisions/ADR-001-ios-architecture.md`
- `docs/specs/01-search-to-manga-details.md`

Offline MangaDex fixtures: `ShinyMangaAppTests/Fixtures/`.

External reference, not a dependency: [Neko](https://github.com/nekomangaorg/Neko).

No testimonials, interviews, press, usage metrics, or marketing assets exist. Do not invent them.

## Product Principles

- Reading reliability comes before feature breadth and before visual completeness.
- The phone owns the shelf and the progress. An account is not required to find, read, save, or resume.
- One catalog and one reading mode until that loop is real.
- A network failure is shown and can be retried. The app does not paper over it.
- Neko is a picture of a possible future, not a list to copy.

## Accessibility & Inclusion

The commitment is the written floor:

- Meaningful accessibility labels on cover-only controls and icon buttons. The label names the manga.
- Dynamic Type must not clip primary titles.
- Primary text sits on the background and card surfaces. Text placed on artwork later needs a scrim.
- Apple’s `XCUIApplication.performAccessibilityAudit()` is the audit: contrast, clipped text, missing descriptions, and small hit targets.

A stronger standard was not requested.
