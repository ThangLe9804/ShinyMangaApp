# Intent: Manga Reader

Status: Confirmed 2026-12-09

This is the product intent behind `docs/mvp-product-scope.md`. Scope and specs carry the detail. This file records who the app is for and which later ideas are not commitments.

## Statement

- **Outcome:** On the developer's iPhone, find a MangaDex title, read an English chapter online, leave, and pick up later from the phone's own library and stop position.
- **User:** The developer. Other people may sideload a build later. Putting it on AltStore or anywhere else waits.
- **Why now:** A reader the developer actually uses is the SwiftUI practice this project is for. Neko is a picture of a possible future, not a list to copy.
- **Success:** With no account, the developer can search, open a chapter, read it, save the title on the phone, come back, and continue. When the network fails, that failure is visible and retryable.
- **Constraint:** The phone owns the shelf and the progress. Pages still load from MangaDex until downloads exist. Vertical scrolling only. English. `safe` and `suggestive` only, until preferences exist. The app hosts nothing.
- **Out of scope for the MVP:** chapter downloads, MangaDex login, manual two-way sync, more reader modes, tablet layout, public distribution, trackers, other sources, recommendations. The next version (1.1 in the product scope) starts with downloads. Login and sync stay later, and only after someone logs in and explicitly chooses to sync. That later list can change.

## Settled

- The phone is the source of truth for the library and reading progress. Resume in the MVP still needs a network, because chapter images are not saved yet.
- Chapter downloads start version 1.1. They are not part of the MVP.
- MangaDex login does not sync by itself. A later sync runs only when the user is logged in and explicitly chooses a direction: MangaDex library to the device, device library to MangaDex, or both.
- Distribution is later. The current goal is a build that runs on the developer's iPhone. App Store submission is out of scope. An IPA other people can sideload can follow, with the same posture as Neko: an unofficial client that hosts no content.
- Default language is English. Default content rating is `safe` and `suggestive` until preferences exist.
- Trackers, extra sources, and recommendations stay optional futures and can be dropped.

## Related

- Product scope: `docs/mvp-product-scope.md`
- Architecture: `docs/decisions/ADR-001-ios-architecture.md`
- First slice: `docs/specs/01-search-to-manga-details.md`
