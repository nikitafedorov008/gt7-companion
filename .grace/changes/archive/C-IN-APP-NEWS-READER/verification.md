# Native news reader verification — 2026-12-10

Implemented native news navigation within HomeShell, retaining the shared toolbar and return navigation. Editorial text, headings, lists, inline formatting and links, hero/body images, captions, galleries, horizontally scrollable tables, hero/body embedded media and an explicit source action are supported. Images open a zoomable in-app viewer. Articles use a ten-entry session cache with request coalescing; source URL and redirect validation happens before requesting each destination.

## Automated checks

- 37 deterministic tests passed across gt_news_test.dart, gt_news_article_test.dart and news_article_display_test.dart. One opt-in network test is skipped by default.
- The opt-in network test separately passed against three current official articles: ordinary Family Mode news, update 1.73 notice and Spec IV Part 2 with hero YouTube media.
- RU/EN widths 320/390/844/1280/1920 and text scales 1/1.5; gallery, table, unsupported media, image zoom/close, retry, explicit source action, home/shell/back navigation and cache reuse.
- Parser and repository checks cover source ordering, captions, hero video outside article body, unsafe and malformed URLs, foreign redirects, bounded cache and concurrent request coalescing.
- Changed-file Dart analysis: no errors. git diff --check: clean.
- Final GRACE assertion gate: 0 errors, 70 heuristic warnings (baseline 60; newly governed reader files add heuristic map warnings).

## Live application checks

- macOS debug app: actual MOZA news, update notice and Family Mode article opened internally with the shared toolbar. Family Mode hero image loaded; clicking it opened the full-size image; closing returned to the article. Closing the article and using Home returned to news. No framework exceptions in the inspected runtime log.
- Visible iPhone 17e simulator, 390 logical pixels: actual MOZA article title, image and text loaded; scrolled to regulation table and attribution. Table scrolls horizontally; end-of-article attribution remains above bottom navigation. Close returns to the home news list. No rendering/layout exceptions were observed. One later automation-only scrollTo error (target not found) was caused by the inspection command, not the application UI.
- Evidence: ~/.codex/visualizations/2026/10/24/01a16fa3-b3c5-7940-8ef0-df0224dab30a/news-reader/iphone-article.jpg and iphone-table.jpg. Mac screenshots were inspected directly through Computer Use.
- Hot reload completed on both Mac and iPhone after changes.

## Limits

Supported video uses the existing native WebView only after an explicit tap, with a close control and persistent source link; app backgrounding/tab hiding stops the player. A temporary development entrypoint opened the real Spec IV Part 2 article on Mac: tapping the media action loaded the embedded YouTube player with its real title, thumbnail and play control, inside the article. Starting actual video playback was not confirmed. The temporary entrypoint is outside the repository and the normal application launch was restored. Video availability remains subject to the source/provider and network. Unsupported interactive embeds have an explicit source link. Full article offline persistence is not provided; image/video access still requires a connection.

No commit or push performed. User confirmed apply/archive and commit/push.

## Follow-up: official news placeholders — 2026-12-10

Separately requested small direct fix: preserve the feed's defaultImageType through JSON/cache and select the site's exact information/sport/maintenance/update JPEGs, bundled locally (60,774 bytes total). Original article photos retain priority; loading/errors use the matching local default. Approved spec/plan were not rewritten.

Focused news suite: 38 passed, one opt-in network test skipped. Changed-file analysis and git diff --check pass. Tests cover all four types, unknown/legacy types, cache round-trip, and rendered update/maintenance/sport assets at 320/1280 with 1.5 text scaling. Rebuilt normal Mac app and refreshed the feed: update 1.73 card visibly shows the official pink update symbol. App left open on home news. Provenance: assets/images/news_placeholders_sources.md.

## Follow-up: older news access — 2026-12-10

User requested access to older publications. Added All news next to the home news heading. It opens NewsArchiveDisplay within HomeShell; the home retains three recent cards. The archive uses the same NewsCard and native reader, lazily displays items and loads official zero-based pages of 20 via an explicit Older news button. Supports refresh/pull-to-refresh, retry of a failed page, URL deduplication, locale fallback indication and stale-response protection on locale changes.

- Focused news suite: 44 passed, 1 opt-in network test skipped. Separate current official article network check passed.
- Added repository tests for full pages, concurrent load coalescing, home count unchanged, retry without advancing pages, cross-page deduplication, end-of-list and stale locale responses.
- RU/EN archive layouts passed at 320/1280 with 1.5 text scaling. Navigation test covers home → archive → article → archive → home with shared toolbar retained.
- Changed-file analysis: no errors. git diff --check: clean. Final GRACE assertion gate: 0 errors, 74 heuristic warnings.
- Actual Mac app: All news button opened page 0 containing December 2026 news; Older news fetched page 1 containing October 2026 publications. Opened update 1.72 dated 15 October inside the native reader, then closed it; archive returned to the same October scroll position. Ordinary Mac build is left open on the archive. No native iPhone archive run claimed; narrow layout was verified with widget tests.

No commit/push performed; apply/archive confirmed by the user.

## Publication verification

User confirmed apply/archive, commit and push. Final combined focused suite: 66 passed, one opt-in network test skipped. Both selected final GRACE gates passed with 0 errors and 76 heuristic warnings. Change marked applied and archived before commit.
