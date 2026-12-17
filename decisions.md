## 2026-12-17 · The next chapter starts only from an explicit control
- Decided by: Grok, default
- Why: The reader is a long vertical scroll with a previous and next chapter action, so the session is tempted to open the next chapter on its own.
- Rejected: Advancing when the scroll reaches the last page, because a new chapter would start without a choice.
- Rests on: docs/mvp-product-scope.md §3 Basic Reader

## 2026-12-17 · Notification permission, streaks, account prompts, countdowns, and unsourced counts stay out
- Decided by: Grok, default
- Why: A reader app is tempted to pull people back and to fill Home with popularity. The scope already leaves push, recommendations, accounts, and unsourced ratings out of this version. Naming the refusal keeps a later screen from adding them as polish.
- Rejected: Waiting until a screen proposes one of them.
- Rests on: docs/mvp-product-scope.md §5, §6, and §8; PRODUCT.md

## 2026-12-17 · Interface sentences name the state and the recovery, with no set personality
- Decided by: Grok, default
- Why: No voice is confirmed, and a network failure still has to be understandable.
- Rejected: A character voice, because none is confirmed.
- Rests on: PRODUCT.md Brand Commitments; docs/mvp-product-scope.md §8

## 2026-12-17 · The developer approves changes to the product record
- Decided by: the project rule
- Why: The product docs change only when the developer asks or approves the wording.
- Rejected: Landing stance or scope edits without that approval.
- Rests on: AGENTS.md

## 2026-12-17 · The next artifacts are a journey of reading, leaving, and resuming, then the words for its network failures
- Decided by: Grok, default
- Why: Success is that loop, and it has no flow. The words for a failure depend on what failed, so they follow the journey.
- Rejected: Another strategy brief, because the outcome is already stated. A visual pass, because look stays with the UI contract until a design pass is asked for. Repeating search and the title page, because that slice already has a spec.
- Rests on: docs/mvp-product-scope.md §7 and §8; docs/specs/01-search-to-manga-details.md; docs/intent/manga-reader.md
