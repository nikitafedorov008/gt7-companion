# Home section headings — 2026-12-10

Implemented the layout accepted by the user: News, Cars and Daily races use one SectionHeading component, centred text and equal fading side rules. Typography is 18px at desktop widths and 16px on narrow layouts, theme-derived colours, medium weight and consistent spacing. Text can wrap and carries heading semantics. Home-only RU/EN labels preserve existing standalone news/page titles and branded destination headers.

News metadata and All news/refresh controls occupy a separate utility row. At narrow widths the controls and metadata stack without changing the heading's centre. Main content ordering, news cards, archive/reader navigation and dealer destinations are preserved.

## Checks

- 58 tests passed: home_section_heading_test.dart, gt_news_test.dart, daily_races_display_test.dart, news_article_display_test.dart.
- 20 heading cases cover RU/EN, widths 320/390/844/1280/1920 and text scales 1/1.5. Assertions check text centres, equal side-rule widths, heading semantics and no overflow.
- Changed-file analysis: no errors. git diff --check: clean.
- macOS normal debug build: all three titles visibly share the same style, with separate news controls. App remains open on home.
- Visible iPhone 17e simulator, 390 logical pixels: News/Cars inspected above the fold; scrolled to Cars/Daily races and verified the shared hierarchy and fit. Hot restart and hot reload completed after edits.
- Local inspected screenshots: ~/.codex/visualizations/2026/10/24/01a16fa3-b3c5-7940-8ef0-df0224dab30a/home-headings/iphone-news.jpg and iphone-races.jpg. Native Mac screenshot inspected directly through Computer Use.
- Selected final GRACE lint: 0 errors, 76 heuristic warnings (74 before adding the governed heading component).

Implementation approved by the user's acceptance of the concrete design proposal. User confirmed apply/archive and commit/push. No commit/push performed.

## Publication verification

User confirmed apply/archive, commit and push. Final combined focused suite: 66 passed, one opt-in network test skipped. Both selected final GRACE gates passed with 0 errors and 76 heuristic warnings. Change marked applied and archived before commit.
