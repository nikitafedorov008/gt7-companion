# HUD fidelity review — 2026-11-09

Evidence: user screenshots at 00:40 and attached annotated GT7 race HUD; docs/reference/gt7/gt7-mfd-session-best.jpg and gt7-data-logger-view3-speed-rpm-drivingline.jpg. This review compares component styling, retaining the agreed companion-screen placement rather than the game's empty road-view area.

| Component | Difference | Required correction |
|---|---|---|
| Speed/gear digits | Current outlined glyphs are taller/narrower and have different joins. Game numerals are broader, flatter and slightly slanted. | Rebuild vector glyph proportions, stroke weight, spacing and relative sizes. |
| Main panel | Flat top edge, rounded corner kinks and almost invisible outline differ from the game's dark filled, short tapered panel. | Trace the silhouette and translucent fill from the close-up reference. |
| Rev strip | Straight rectangular dots; reference uses fine vertical strokes along an arch. Pink illumination is driven differently. | Curved strip with finer inclined ticks, correct lit/inactive contrast and warning behaviour. |
| Recommended gear | UDP suggestedGear is parsed, but current UI shows generic chevrons instead of the game's red numeric box beside the gear. | Show a valid supplied suggested gear in a red box; hide if unknown. |
| Analog scales | App outer arcs are too thin, labels/needles and central hubs differ. Fuel subgauge has a static outline, no true needle. | Game-weight white arcs, matching ticks/labels and a live fuel needle. Preserve vehicle-dependent RPM limits. |
| MFD/pedals | Two text rows and small rails differ from game table cells, neutral index cells, LAST/BEST styling and tall flanking pedal scales. | Rebuild table/controls using available completed-lap data only. Do not fabricate sector rows or theoretical best. |
| Tyres/car | Rounded block silhouette and labelled boxes differ from game car silhouette and four vertical tyre rectangles. | Reproduce silhouette and outline treatment. Compounds/wear are unavailable and must not be invented. |
| Assist/status icons | Boxed ABS/TCS/ASM text differs from game circular pictograms. | Match pictograms and neutral/unavailable treatment; do not imply measured assist activation. |
| Vehicle identity and spacing | Full-width car card consumes a large strip; several gaps remain. Original uses a compact badge. | Compact the identity area and integrate timing without restoring the game's empty gameplay space. |

The game odometer is not supplied by UDP. Session distance may be displayed as session distance, never as the car's lifetime mileage. Boost has a packet value, but current code only draws the subgauge when boost is positive: vehicle capability needs to be distinguished from instantaneous boost before declaring an accurate always-visible turbo dial.

Data Logger road outlines are real course-edge geometry; local catalogue only provides scalar characteristics and route identification is inferred. Downloaded track artwork is not georeferenced world geometry. Drawing a constant-width buffer around the driver's path would fabricate road boundaries. The 2026-11-09 map correction improves recorded trajectory rendering but does not claim complete reproduction of the game's road layer.
