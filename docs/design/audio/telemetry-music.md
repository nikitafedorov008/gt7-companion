# Telemetry music policy

HUD and Data are presentations of TelemetryDetailsScreenRoute. A central
MusicNavigatorObserver reads the visible route after nested tab/stack updates.
Entering telemetry fades the music to zero and pauses; leaving resumes the
current track and fades back to the configured volume. This temporary policy does
not change or persist the user's enabled preference. Popups keep the underlying
page policy; a full settings page follows its own visible route.

MusicService interpolates from the current volume over the existing 600 ms fade,
with generation cancellation on rapid route/preference/lifecycle changes. Hidden
windows still pause immediately. The native player resumes only its selected
track, not older tracks prepared during rotation.

Validation (2026-11-08): 64 audio/navigation tests passed; targeted analysis clean.
Real AutoTabsRouter tests cover tab selection, swipe, cached return, popup and
root settings push/pop. Service tests cover descending/ascending fade steps,
mid-fade reversal, disabled preference, hidden/resumed while suppressed and late
native preparation. Native Mac launched successfully; user confirmed both modes
and transitions work. The user's music setting was not changed during checking.
