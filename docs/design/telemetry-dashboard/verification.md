# GT7 telemetry dashboard verification — 2026-11-08

## Implemented
- HUD distributes its cockpit across the available width instead of scaling the whole assembly to 55%. The digital speed/gear block uses vector digits, a tapered panel and live rev strip. Speed/RPM gauges flank the MFD, vertical pedals, tyre silhouette and state indicators.
- Portrait and short windows reflow and scroll. Enlarged labels determine the pedal assembly width; overview/detail tabs wrap.
- Data overview uses a live session card and the existing MotionWorkspace at left, with speed/throttle/brake history and driven trajectory in the main area. Existing detailed telemetry remains under All data.
- Graph samples are copied from supplied telemetry at up to 10 Hz over 30 seconds; no additional telemetry subscription or timer is added. No replay comparison or official circuit geometry is invented.
- UDP acquisition, packet parsing, MotionWorkspace composition and music policy are unchanged. Motion dial captions now fit the reserved paint band; the 3D/axes calculations remain intact.
- The pedal graph reuses an already initialized BLoC on remount, preventing duplicate polling timers during HUD/Data and MFD transitions.

## Automated evidence
Pinned Flutter 3.47.5. Final Dart MCP run of:

```
.fvm/flutter_sdk/bin/flutter test test/telemetry_dashboard_test.dart test/telemetry_display_layout_test.dart test/motion_panel_layout_test.dart test/throttle_brake_clutch_test.dart test/music_navigation_test.dart test/music_service_test.dart
117 passed
```

Layout matrix: 1280×800, 1920×1080, 390×844, 844×390, 820×1180; EN/1.0 and RU/1.5 text scales; all ten MFD pages at phone/desktop widths; whole-screen H/Tab/arrows and repeated graph remounts; overview/details switching; A/B/C without route; accessible digits; empty/error states. A raster check verifies that Russian motion captions do not paint outside the instrument. Legacy detailed layout, motion, pedal/clutch and music navigation/service tests are included.

Changed-file Dart analysis: no issues. Full telemetry-folder analysis also has pre-existing warnings/information in untouched files; this is not a clean whole-folder baseline. The final post-test source edit removed an unreferenced private text helper only; analysis was repeated.

Initial failing runs exposed the fixed-width pedal rail, narrow tab/header rows, repeated graph initialization and a test fixture's disposal ordering. Fixed in the final pass. A raster test initially needed its native image conversion inside runAsync; it now completes normally. Dependency lockfile unchanged.

## Native verification
- macOS online debug build, supplied by the real app composition: 1280×800 HUD and Data; 1920×1080 Data; overview/detail transitions, live graph/trajectory, MFD keyboard and existing motion display. New source hot reloaded successfully. Dart runtime error query: none.
- iPhone 17e, iOS 26.5: 390×844 portrait and 844×390 landscape, displayed through a visible serve-sim IAB tab. Demo stream is explicitly simulated; the ordinary online app remains in use. HUD/Data, overview/details, scrolling to graphs and trajectory verified. Final Dart runtime error query: none.
- Native inspection caught the top-speed header overflow that component-only tests missed, trajectory painting outside its pane and localized motion captions escaping the reserved band. Final code fixes all three and whole-screen/raster regressions cover them.
- Screenshots: [Mac Data 1280](mac-data-1280.png), [iPhone portrait](iphone-data.png), [iPhone landscape HUD](iphone-landscape-hud.png). These are real application captures, not the HTML proposal.
- The Mac locked during the previous handoff. On 2026-11-09 it was unlocked; the window was raised and the updated Logger was captured. GRACE apply/archive has not been performed.

## Limits
No claim of pixel-identical whole-screen placement or original private font assets. Digit shapes are vectors; the layout deliberately fills a companion display. A physical PlayStation stream has not been tested in this pass.

## GRACE and working tree
Selected target and final assertions: 0 errors, 56 pre-existing heuristic warnings. Durable changes are limited to M-WIDGET-TELEMETRY and V-M-WIDGET-TELEMETRY. Change remains approved/active; apply/archive needs explicit confirmation after the final handoff. No commit or push. Existing uncommitted music work is preserved.

## 2026-11-09 — user screenshot review and Logger map correction
Compared the supplied HUD screenshot against the supplied annotated game HUD and local official Session Best / Data Logger references. Detailed findings: [hud-fidelity-review.md](hud-fidelity-review.md).

Logger has a separate map style: constant screen-space line width (including zoom), cyan current lap only, dim recorded session history, no implied comparison ghost, neutral top-down car marker. No fabricated track edges or car paint colour. Navigator keeps its existing visual style while its stroke widths also account for zoom. Actual road-edge geometry is absent from TrackCatalog and cannot be recovered from a single driving trajectory.

Verification: 95 tests passed across telemetry_logger_map_test, telemetry_dashboard_test, telemetry_display_layout_test and motion_panel_layout_test. Raster test checks cyan width at 1×/3× zoom; it accounts for premultiplied antialias coverage. Changed map files and new test: analyzer clean. Native Mac hot reload and screenshot verified; runtime errors: none. No native phone rerun in this refinement; responsive widget matrix remains covered. Screenshot: [Logger map](logger-map-refined.png).

## 2026-11-14 — Logger layout and rendering

The Logger overview uses the View 3 arrangement with a session and route overview at left, speed and lap gap above, and speed/RPM and driving line below. MotionWorkspace is accessible through All data. The graph snapshots and map widget revisions are published at most 10 times per second. The map appends new world points and isolates its grid in its own repaint boundary. The same trace rendered incrementally and from scratch produced identical pixels after a lap transition and a session reset.

96 targeted tests passed. Changed-file analysis and `git diff --check` are clean. The updated Logger was rendered on macOS with the demo feed, and Dart reported no runtime errors. Selected final GRACE assertions report 0 errors and 56 existing warnings. Frame timings have not been benchmarked.

## 2026-11-14 — macOS rendering benchmark

Flutter 3.47.5, macOS arm64, profile mode with Impeller. The native benchmark mounted the same Data Logger layout in a 1200 × 680 logical-pixel area at 2× scale. It replayed the same packets generated by the app's demo service, with roughly 3,500 trajectory points already accumulated. The pre-optimization logic was reconstructed from the preceding edits because there is no independent before commit. Both versions used the same layout, feed and paint counters in one build. Each version ran three times with 120 measured demo packets per run.

| Metric | Before | After |
| --- | ---: | ---: |
| Produced frames per second at 10 Hz input | 10.00 | 10.00 |
| Frame total span, median | 3.156 ms | 2.542 ms |
| Frame total span, p95 | 3.599 ms | 2.996 ms |
| UI build duration, median | 1.840 ms | 1.138 ms |
| Raster duration, median | 1.159 ms | 1.227 ms |
| Frames over 16.67 ms | 0 / 360 | 0 / 360 |

Each run included 120 parent rebuilds using the very same packet and viewport. Before, these caused 22 speed plot paints, 120 speed/RPM plot paints, 240 route paints and 240 map grid paints across the two maps. After, all four counters were zero in every run. The moving phase still produced 240 route paints per run after optimization, one per map per packet, and no grid paints at this stable map scale and origin. Geometry processed 837,960 point visits before and 242 after per moving phase, including both maps and the trailing update counted around the measurement boundary.

The duplicate-reading guard was added after the first profile run identified graph paints with a stationary feed. The final 52 targeted dashboard and map tests passed and changed-file analysis was clean. The measurement covers this Logger on Mac with 10 Hz demo packets, not the full application on a 60 Hz console feed.
