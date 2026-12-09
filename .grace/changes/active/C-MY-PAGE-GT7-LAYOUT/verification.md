# My Page verification — 2026-12-09

## Implementation
Native game-layout My Page now has the account sidebar, cover/driver artwork when supplied by the existing lookup, real account name and About Me, collector/licence/DR/SR, marathon and monthly distance chart, and grouped API statistics. Custom icons are SVG. Fuel economy uses km/L; lifetime hours are not truncated above 99. Unavailable artwork and statistics remain honest placeholders.

User refinement: DG-Edge results now live in a separate local Race Results entry in the sidebar and in the mobile My Page menu. Profile no longer includes the race list at its bottom. External GT7 integrations remain explicitly labelled as website links.

Independent monthly history caches by account and month, coalesces requests, retains good content on failure, rejects stale responses across logout/account changes, and does not replace the toolbar's current-month history. Future days are excluded from aggregates.

## Automated checks
Dart MCP run_tests: 93 tests passed across gt7_my_page_test, profile_dashboard_test, gt7_stats_test, profile_bloc_test, profile_repository_test, toolbar_player_stats_test and toolbar_test. The last combined run passed 92 tests and exposed one outdated same-account cache expectation after strengthening account isolation; the corrected dashboard suite subsequently passed all 5 tests, without changing production code after the combined run.

UI tests cover 320/390/844/1280/1920 logical widths, RU/EN, text scaling 1/1.5, complete scrolling, close callback, local Profile/Race Results navigation, unavailable statistics and official account links. Repository tests cover month ordering/coalescing, failures/retry, future month rejection and logout/account epoch isolation.

Targeted Dart analysis of profile widgets, page, repository and new tests: no issues. The API service retains its pre-existing unawaited_return_in_try_block warning at the token refresh replay.

## Native Mac
Existing authenticated debug app, 1280x820 logical window. Real account loaded: collector 66, 99138 points, S licence, DR D, SR S, 243 purchased cars, 44853.90 km, driving 151:58:25, playtime 567:01:44, 188 races. November history selected without changing today's toolbar workout. Close returned to home, GT menu reopened My Page. Race Results showed real DG-Edge Grand Valley, Spa, Tsukuba and other entries with positions and times. App left open on Race Results.

Current artwork lookup returned no cover/avatar/driver URLs in this session; native screen uses neutral placeholders. No credentials were transferred from the browser.

## Native narrow iPhone
Visible iPhone 17e simulator, 390 logical px. A temporary clearly labelled fixture entrypoint exercised actual native layout, mobile local navigation, scrolling, marathon at 53 km, monthly bars and aggregate values. Captures: my-page-iphone-profile.png and my-page-iphone-workout.png in the chat visualization directory. Real iPhone account statistics were not verified: its login session is separate from Mac. Temporary fixture was removed and the ordinary main_demo online app was rebuilt and launched on the simulator afterwards.

## GRACE
Target lint: 0 errors; 60 existing overlap/heuristic warnings. Durable profile module paths and verification scenarios reconciled. Spec/plan remain approved until explicit apply/archive confirmation; no commit or push.

## Follow-up correction — missing artwork and fidelity
User rejected the prior screenshot: no photos and insufficient visual fidelity. The old assumption that UGC image hashes required WebView scraping was incorrect. Inspection of the official public companion bundle `eu` function showed MD5(decimal photo ID + filename), with types 22 avatar_x2.jpg, 23 body.png and 24 cover.jpg. All three derived filenames matched the account page. The profile model now derives these directly, respects hidden/absent photos, and the API replaces artwork with current photo IDs rather than carrying stale URLs. Login no longer waits for or navigates a WebView to scrape images.

Native Mac after full hot restart: real avatar, cover and driver rendered successfully. Header height reduced from 230 to 190 logical px; rating row made compact and translucent; menu entries compacted and active row rounded; About Me aligned lower beside the chart; statistics restored to heading gutter + vertical rule with right-aligned values. Russian Car Life heading wraps between words, not inside a word. Background texture and cover are less prominent; DR/SR vectors refined.

Native visible iPhone 17e at 390px: temporary preview with clearly labelled fixture identity and public photo IDs rendered the actual cover and driver, with no identity overlap. Capture: my-page-iphone-artwork-fixed.png. Ordinary main_demo online build restored afterwards. No account session transferred.

Dart MCP: 97 tests passed across artwork, responsive My Page, monthly dashboard, statistics, profile BLoC/repository and toolbar suites. Targeted analysis of modified profile/model/login code: no issues. API retains its pre-existing unawaited_return_in_try_block warning on the token retry branch. GRACE target lint: 0 errors, 60 existing warnings. No commit/push. Apply/archive remains pending.

## Compact statistics refinement — 2026-12-10
Official manual text still lists Gameplay, Social and Sport; the screenshot only shows the top of the scrollable list. Per user request, the default app view now matches that visible composition: Car Life, Driving, World Circuits and the first Gameplay row (credits earned). Other Gameplay, Social and Sport values remain in an initially collapsed Detailed statistics disclosure. No model or fetch behavior changed. RU/EN copy added.

Dart MCP: 38 profile layout and statistics tests passed, including expanding/collapsing details at 320/390/844/1280/1920 widths and text scales 1/1.5 in both locales. Targeted analysis: no issues. GRACE target lint: 0 errors, 60 existing warnings.

Native Mac: restarted authenticated application restored its session through the existing login flow. Expanded details showed actual 567:01:44 play time and gameplay/social/sport rows. During the final collapse/return check the user navigated to Home; computer-use reported that the user changed the app. Further navigation was stopped to avoid interfering. Collapsing remains verified by the responsive widget tests.
