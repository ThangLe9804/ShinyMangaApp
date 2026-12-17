# ShinyMangaApp

## Users

The developer, on their own iPhone. The job is to find a MangaDex title, read an English chapter online, leave, and resume from the phone's library and saved position. [docs/intent/manga-reader.md]

A later sideload is possible. App Store submission is out of scope, and sideload publishing waits. [PRODUCT.md]

The session depends on a network. Chapter images load from MangaDex, and resume needs that network until downloads exist. A session runs long enough that the screen stays awake and an approximate page position is still there after the app is left. Titles and chapters are English. Visible titles stay within MangaDex content ratings `safe` and `suggestive` until a preference exists. [docs/mvp-product-scope.md]

## Product

ShinyMangaApp is a personal iOS manga reader: an unofficial MangaDex client that hosts and redistributes nothing. Find, read, save, and resume with no account. The phone is the source of truth for the library and the reading progress. Chapter pages load from MangaDex. Nothing is sold. [PRODUCT.md] [docs/mvp-product-scope.md]

The catalog is MangaDex, plus the existing seasonal list. The app is three tabs: Home, Search, and Library. Home is the launch tab until preferences exist. Search opens one title page. That page holds the cover, title, synopsis, author and artist when available, tags, publication status, add or remove from the library, and the chapter list. A chapter row shows number, title, language, publication date, and read or unread, with newest or oldest sort and pagination. Reading is vertical: pages in order, a position indicator, tap to show or hide controls, previous and next chapter, retry for a failed page, and the screen kept awake. The library lists saved titles, the last-read chapter, and Continue Reading. Progress stores read chapters, the current chapter, an approximate page or scroll position, and a last-read timestamp. [PRODUCT.md]

Neko is a picture of a possible later workflow. [docs/intent/manga-reader.md]

The personalized username in the earlier draft is placeholder content. Sentences name the state and the recovery. [docs/mvp-product-scope.md] [PRODUCT.md]

## Constraints

iOS 26 or later, iPhone-sized layout, iOS only. [docs/mvp-product-scope.md]

API calls go to `https://api.mangadex.org` with an identifying User-Agent, `ShinyMangaApp/<version> (iOS)`. Lists stay within MangaDex collection caps. A 429 is shown, the client backs off, and the person retries. Cover and page images load from MangaDex's upload hosts without a proxy. Ads and paid access to MangaDex content are refused. When the reader ships, scanlation removal rules are honored. [docs/decisions/ADR-001-ios-architecture.md]

Dark appearance only. Native system controls, asset-catalog colors, and Dynamic Type. `docs/ui-contract.md` wins over the Figma draft. [docs/ui-contract.md]

Cover-only controls and icon buttons have a label that names the manga. Primary titles stay intact as Dynamic Type grows. Primary text sits on the background and card surfaces. Text placed on artwork uses a scrim. [docs/ui-contract.md]

The app is named ShinyMangaApp. MangaDex is credited in an About or Settings surface before any public build. [PRODUCT.md]

The build order is search to the title page, then the chapter list and the reader, then progress and the library, then Home, then failure states on slow networks, missing images, and API limits. [docs/mvp-product-scope.md]

Out of scope: chapter downloads, MangaDex login, sync, other reader modes, richer filters, library management beyond add and remove, an update feed, sharing, preferences, trackers, extra sources, recommendations, push, social features, advanced downloads, cloud backup, tablet or dual-page layouts, App Store submission, and sideload publishing. Downloads are the start of the following version. Sync, when it exists, runs only after login and an explicit choice of direction: MangaDex onto the device, the device onto MangaDex, or both. [docs/intent/manga-reader.md]

## Ethical stance

Library and reading progress stay on the phone. The app runs no analytics. [docs/mvp-product-scope.md]

The next chapter starts from an explicit control (Autoplay Chains). Search results and title lists are paginated (Infinite Scroll).

A list names its source (Opaque Personalization). "Most Popular" appears only when the ranking comes from MangaDex. A view count, rating, or activity line appears only with a MangaDex field behind it (Fake Social Proof). [docs/mvp-product-scope.md]

The app does not ask for notification permission (Permission Harassment, Notification Spam). It has no streak (Streak Manipulation), no prompt to log in, rate, or create an account (Nagging), and no countdown or scarcity line (Fake Countdown Timers, Fabricated Scarcity).

## Success

On the developer's iPhone, with no account: find a title, open an available chapter, finish a reading session, save at least one title, come back and resume, and understand and recover from an ordinary network failure. A later sideload build is judged the same way. [docs/mvp-product-scope.md]

That use is the SwiftUI practice this project is for. [docs/intent/manga-reader.md]

## Open questions

When a title is removed from the library, does its reading progress stay on the phone?
