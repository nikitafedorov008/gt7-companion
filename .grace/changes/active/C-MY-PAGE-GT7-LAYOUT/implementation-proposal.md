# My Page in the GT7 layout

Reference: https://www.gran-turismo.com/us/gt7/manual/myprofile/01
Official screenshot: https://www.gran-turismo.com/images/c/i1e0zrvtIQyz5z.jpg

## Presentation

Keep the shared top toolbar and native macOS safe area. Rebuild the profile body around the game's dark diagonal background, left navigation rail with avatar/name, selected light Profile row and close action. Show the real cover as a darkened background, driver cutout, nickname, PSN ID, country and follower count in the upper account area. Under it place a single row of collector level, licence, DR and SR using vector emblems.

Below: About Me alongside a Driving Marathon panel and Daily Workout monthly bar chart, with the grouped statistic tables on the right. Match the reference's fine dividers, restrained blue values, orange marathon and pink collector accents. Use the existing official runner graphic; custom symbols are SVG. Retain the functional My Page route and GT menu entry.

At phone widths replace the fixed rail with a compact profile navigation control and stack the account, ratings, marathon, chart and statistic groups vertically. Preserve readable numbers at text scale 1.5, avoid horizontal page scrolling and preserve selected month on layout changes.

## Available information

| Block | Current source | Treatment |
| --- | --- | --- |
| Identity and artwork | get_user_profile + existing official UGC image lookup | Real nickname/PSN/country/avatar/cover/driver; neutral artwork fallback |
| Collector / licence / DR / SR | stats/get + get_sport_profile | Real level, earned points, licence and exact available DR ratio; no invented next-level threshold |
| Today's marathon | current-month stats/get_history | Exact current-day distance, target 42.195 km and clamped progress |
| Monthly workout | stats/get_history | Per-day bars, total, daily average and completed marathons; previous/next month; no future months |
| Car Life / Driving / World Circuits / Gameplay | stats/get | Existing verified counters; correct average fuel economy unit to km/L; retain untruncated hours above 99 |
| Sport | stats/get + get_sport_race | Clean races, fastest laps, poles, summed races/wins/top-5 and medals |
| Social | existing parsed social data | Followers/following/friends; detailed content share/like/repost counts are not yet parsed and will not be fabricated |
| DG-Edge race results | existing ProfileBloc / ProfileRepository | Keep as a clearly labelled secondary section below the GT7 statistics |

Average daily distance will mean total distance divided by calendar days elapsed in a current month, or the full day count for a past month; future days are excluded. This formula is an explicit application convention until verified against a non-empty official monthly display.

Month navigation must use independent keyed history state. Loading an old month must not replace the current-month history consumed by the global toolbar. Account change/logout must clear account-specific cached history. Distinguish unavailable/loading/failed data from a real zero and retain previous good content on transient failures.

## Navigation with unavailable integrations

Retain the game's sidebar labels Profile, Notifications, News Feed, Milestones, Gallery and Friends. Profile is local. The other five entries are clearly marked as opening the corresponding official GT7 account page, using the existing authenticated user ID. No fake local gallery, notifications or friend list. The Player Profile button opens the official profile; no in-game edit/follow/report actions are added.

## Validation

Verify actual account data on Mac after sign-in, today's zero/nonzero progress, independent month selection, failed requests, logout and return through GT menu. Responsive widget tests at 320/390/844/1280/1920 and text scales 1/1.5; RU/EN labels, native Mac and visible iPhone inspection. Do not copy browser cookies into the app or transfer tokens between devices. Record any account/device sign-in limitation explicitly.

## User refinement
DG-Edge race results move from the bottom of Profile into a local Race Results sidebar entry (mobile My Page menu), preserving the existing live race list and account identity. Explicitly requested during implementation.

## Corrective finding
Official companion app.js constructs profile UGC URLs using MD5(photoId + filename). Derive avatar/cover/driver directly from current IDs, respect hidden flags, remove WebView image scraping, and verify exact URL parity. Keep the approved game screenshot as target; compact desktop layout and restore heading gutters/right-aligned values. User explicitly requested correction after reviewing the native screenshot.
