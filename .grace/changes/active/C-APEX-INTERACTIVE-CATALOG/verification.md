# Beyond the Apex illustration verification

The Russian catalog contains 93 published article paths and 358 image placements. The review classifies 189 placements as interactive and 169 as static. One article has no image. The 189 interactive placements include four alignment graphics and 185 figures added in this change. Each has a matching English source: 118 use localized image IDs and 71 share the same URL across the two languages. The Russian image placement inventory and dispositions are in the accompanying TSV files.

Flutter tests passed, 68 total across the Apex suites. The tests check exact matching, catalog parity, normalized guide positions, phase direction, painting at 320 and 960 logical pixels, pause, reduced motion and switching within the same frame. The analyzer reported two pre-existing informational brace lints in the reader. GRACE final lint reported 0 errors and 87 warnings, including overlapping approved Apex bundles.

The live Mac demo showed the original strut with a guide and the independent suspension diagram at the same paused 57% position and frame bounds. The visible iPhone 17e simulator showed the original Wankel illustration and its rotary diagram at the same paused 64% position and 342×180 logical-pixel frame. The Dart tool reported no runtime errors on either device. Native checks sampled these articles. Automated painting covers the full set of diagram families at both widths.

The vector drawing and overlays describe qualitative motion. The percentages on these figures indicate playback progress. The four wheel alignment diagrams retain degree controls.

## Detailed interactive views

Replaced the shared line-only rendering with distinct technical illustrations, charts, vehicle trajectories, power transmission and flow views. The assembly drawings expose components through section hatching and part labels. Repeat concepts share a drawing family while the original illustration and source guides remain available in the same frame. The interactive drawing can now be pinched to zoom.

The updated tests rasterize all 185 catalog entries in both modes at 320 logical pixels and test every family at desktop width. The reader test exercises pinch zoom and checks frame and paused progress through a mode round trip. The four alignment views retain their separate tests. Native samples are the Mac suspension strut and solid axle and the iPhone 17e Wankel diagram.

## Independent accuracy and detail audit

Three independent reviews compared the rendering code, source figures and native samples. The prior raster test detected changing pixels. It did not establish geometry, source fidelity or text readability.

| Subject | Finding | Resolution |
| --- | --- | --- |
| Disc and drum brakes | Pads missed the rotor, drum shoes penetrated the friction surface and floating calipers used opposed pistons. | Bound travel to contact and distinguish the single-piston sliding caliper. |
| Cam and suspension | The follower lost lobe contact, the solid axle grew during articulation and both wheels moved together in the independent demonstration. | Compute lobe support from the rendered ellipse, rotate the fixed axle, move one independent wheel and keep the camber tyre on the road. |
| Heat engines and optics | Three cycles used one volume sequence and the optical center ray bent at the lens. | Use cycle-specific piston positions and show an unbent center ray. |
| Wankel and trajectories | The curved flanks crossed the housing in some phases. Both wheel tracks drew a separate car. | Keep the rotor within the housing and show wheel-track markers. Directional diagrams autoplay forward. |
| Composition | Some force, multi-panel, gearing, hybrid, suspension and airflow drawings replaced a material detail with a generic part. | Keep source artwork, animation and zoom for those placements. Hide the substitute until a source-specific vector is available. |
| Labels and registration | Leaders could cross captions, square sources were small on mobile, and guide alignment relied on approximate file ratios. | Position captions clear of leaders, offer more room on mobile and align guides using decoded image dimensions where available. |

The 189 interactive placements now comprise 117 with a selectable vector diagram and 72 with the annotated source as their interactive view. Those 72 are identified by source ID in the registry. The whole catalog has automated rendering coverage for available modes. Detailed visual and source correspondence checks were sampled, so catalog rendering success does not certify every original guide against every label and phase.

Final audit checks passed 75 Apex tests and targeted Dart analysis. GRACE reported 0 errors and 87 warnings. The Mac and iPhone builds reloaded with no runtime errors. The live iPhone switched modes at a fixed 64% and retained the same 342×250 logical-pixel frame.

## Guided studies for the 72 retained originals

All 72 entries from the preceding audit now have a guided study mode and a plain original mode in the same reader frame. Their 153 steps and normalized regions were checked against the corresponding source illustrations. Hybrid power paths, comparative heat diagrams and gear axes were checked against article context. The catalog review TSV lists each placement and its step count.

The study renderer uses the decoded source image geometry, so original labels, units and construction details remain visible. Motion paths show direction, a sweep compares values on the source chart, and a stationary highlight presents comparative states without implying continuous physical motion. The forward-only playback visits steps in article order. The slider and step buttons share progress and retain state on mode switching.

Automated checks verify the 72 source IDs and all 153 step records, range and order of their geometry, paint changes within every directional or sweep step, and the mobile reader path through both views. Native examples are sampled. The rendered studies retain source artwork under the interactive layer and do not introduce an independent physical simulation.

The final study suite passed 77 tests, with no targeted analyzer errors and no GRACE errors. Native checks exercised the damping panels on Mac and the Prius pull-away sequence on iPhone 17e. On iPhone, moving to the second step selected 50% and displayed the matching explanation. The final hot restart succeeded on both devices with no reported runtime errors.

## Moving assemblies in the 72-entry follow-up

35 sources now open a separate vector assembly with animated parts. The inventory identifies them with the moving-parts marker. The drawings cover timing, suspension, tyre deformation, cylinder layouts, valve timing, forced induction, hybrid powertrains, differentials, and hydraulic brakes. The 37 other sources retain guided comparison, graph or flow views. The original-button round trip preserves the frame, parameter and pause state.

Tests rasterized the available modes for all catalog entries and confirmed motion for all 35 assemblies. Geometry tests verify fixed connecting-rod length, distinct intake and exhaust phases, mean differential carrier speed and decreasing speed split under locking. The sample assemblies show qualitative motion. The final focused suites passed 82 tests and GRACE reported 0 errors.

## Motion audit against the sources

[The 35-entry audit](motion-audit.md) records the motion, corresponding original and relevant simplifications for each figure. Corrections cover the timing belt path, independent suspension masses, wheel inertia, common crank projection, blower rotors, hybrid power flow, the clutch cycle and the master-cylinder drawing.

The 82 focused tests passed again. The clutch regression samples the full cycle and checks forward travel of both outputs, equal speeds at maximum engagement and a continuous loop. Targeted Dart analysis reported no issues. GRACE final lint reported 0 errors.

In the native Mac reader the timing belt was set to 20% and 73%. The two-mass suspension was set to 17% and 73%, and the original was opened in the same frame before returning to the animation.
