# Allen Scripts Hub

A searchable Roblox script library with in-hub ON/OFF switches.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Allen10111/allen-scripts/main/allen_scripts_hub.lua"))()
```

## Library

Ink Game's feature pages are restored, including Auto Dash and its timing
control. The hub now uses Rayfield Gen2's stable official library across shared,
dedicated, and Fearless Contract interfaces. Script Users remains removed, and
Universal remains limited to unsupported games.

Dalgona's hub page now contains only **Auto-complete Dalgona**. Lighter and Anti-crack are no
longer registered as hub features, so saved hub configurations cannot enable
them. Historical standalone implementations remain archived in the repository.

Rayfield uses its own themes, mobile controls, and configuration files; old
MoroElite theme artwork and saved files are not automatically migrated.
This interface migration is not a verified fix for Potassium freezes.
The hub opens directly to the current experience with a Rayfield Gen2 sidebar.
Use Rayfield Settings for themes and configurations, and Hub Settings to save,
load, or unload. The official external stable library is loaded from
`https://sirius.menu/gen2`; this is a third-party runtime dependency.
Feature controls retain their existing backend implementations.
The integration sets Rayfield's explicit analytics opt-out before creating a
window. Script Users' UI, configuration, and `services/presence` source files
have been removed. Removing source does not delete an already deployed Worker.

## Included

- Sky Fighters Combat: Kill Aura supports the six native fighting styles: Fists, Pole, Katana, Scythe, Striker and Gun. It identifies equipped styles by their native PowerId/MoveId and uses their normal activation events, respecting states and cooldowns. Radius, minimum attack interval, target facing, line of sight and team filtering are configurable. Optional Auto Timing forecasts native contact using each style’s windup and relative movement; Advanced Prediction also uses bounded acceleration from recent samples. Auto Timing starts OFF, and the attack interval remains a minimum request delay alongside native cooldowns. Its local reaction checks are adjustable from 1–100 ms (default 5 ms), with coalesced native-event wakes; frame rate limits the actual check cadence. Kill Aura starts OFF and pauses while Full Auto Combat is enabled. The former opponent-body Hitbox Expander and its controls are removed; active copies restore their changes when this update loads. Actual attack-box dimensions are fixed in the game's server handlers, so this client script does not offer an attack-size slider.
- Sky Fighters Auto Dodge: predicts native contact timing for Fists, Pole, Katana, Scythe, Striker and Gun, and listens to replicated pre-impact power cues for Prism Warden Refraction Beam, Shadow Monarch thrown rocks/daggers and owned Magmaborn leap warnings. Its local reaction interval is adjustable from 1–100 ms (default 5 ms), while native threat events can wake standalone Auto Dodge immediately. The snapshot reports the measured periodic interval; server latency and cooldowns can exceed the configured check interval. It filters self/team, expired and obstructed threats and keeps the native Flowstate Dodge item, cooldowns and state restrictions. Unowned projectiles and prolonged immobilizing effects are not treated as confirmed dodge opportunities. These new power paths were checked against native source and fixtures; live use of every power remains unverified.

- Fearless Contract: Aim, Weapons, ESP and Movement pages with seven switches and 26 settings. Aimbot aligns the visible camera after native camera updates, without adding the gun's recoil offsets. Aimbot and Silent Aim have separate head, torso, chest, stomach, arm, leg and root selectors; mesh limbs are mapped to the game's native hit regions. Silent Aim preserves the shot origin and uses native weapon-function stack identity, with getcallingscript as a fallback. Its status shows when 0% redirect chance disables redirection. No Recoil suppresses native camera kick; switching it OFF restores the original handler. No Spread is explicitly local: it suppresses the client's spread calculation, while server spread and hit validation still apply. Auto Reload uses the native requestReload handler, reserve/ammunition checks, a remaining-round threshold, delay and rate limit; it does not grant ammunition or bypass reload timing. These native controls require getgc/debug.info, a writable camera API and, for local spread, hookfunction. Native calls restore their caller's thread context. ESP and Infinite Jump retain their configurable display, filtering, velocity and interval settings. All seven start OFF on a fresh load. The universe route covers maps including Kasbah. Settings apply to the current session. Regression fixtures cover camera recoil-offset isolation, native body regions, function restoration, reload guards, jump throttling and context restoration.

- Universal tab: Sword Flick starts OFF and requires third-person shift lock. When enabled and shift-locked, the equipped Tool's activation flicks the character and camera left, right, then centre. There is no sword-name, attribute or marker filter, so custom-named swords and other equipped Tools all trigger the effect. Flick Angle ranges from 1° to 180° per side and defaults to 45°; angle changes apply on the next activation. Flick Duration is the requested total left/right/centre cycle in milliseconds, from 1 to 2000 ms, defaulting to 240 ms; lower is faster. Very short durations are frame-rate limited: left and right endpoints each render before returning to centre, so a 1 ms setting does not guarantee a 1 ms visible cycle. Duration changes also work during a flick. Unlocking shift lock, turning it OFF, unequipping, dying or unloading restores normal rotation. It follows equipped Tools across respawns and binds newly equipped Tools automatically. Shift lock is detected from a centre-locked cursor, camera-relative rotation and third-person camera distance; a first-person locked cursor is excluded. Custom cameras must expose these states. The Universal tab is available in regular, dedicated and otherwise unsupported experiences. This changes local camera and character yaw; it adds no damage or hit registration.

- Blade Ball Auto Parry: disabled after a BAC anti-cheat kick during testing (Error Code 267). Not verified for use. The hub switch is unavailable; the standalone file stops before running.
- Blade Ball: Red Ball Beep sound notice. A short local beep plays once when the visible ball enters the native red/highlighted state, rearming after it stops being red. No automatic parry, keypress, movement, or remote requests. Includes main and training ball folders. Controlled by the hub under Alerts.
- Friday Night Partying: native note-hit scheduler for local taps, chords, and sustain segments. Skips notes marked shouldPress=false or with positive HealthLoss. Uses the native song clock; starts OFF and is controlled by the hub. Requires module access, getfenv, getconnections, debug.info, and debug.getupvalues. Mobile executor testing is pending.
- Basically FNF: Remix: native local-lane autoplay for taps, holds, and chords, with upscroll/downscroll and current keybinding support. Play Style offers Legit (default: 95% timing accuracy, 3% miss chance), Blatant (100% timing accuracy, 0% intentional misses), and Custom. Timing Accuracy and Miss Chance each range from 0% to 100%; changing either slider selects Custom. Accuracy controls how closely presses target the note center, rather than guaranteeing an exact final-song score. Misses are sampled once per note and leave the game's normal miss tracking intact; changing settings or toggling OFF/ON does not reroll an already planned note. Options work before Auto Play starts and remain available during playback. Supports the modular Core/Controls/Hit engine and the older engine layout. Requires module access, getfenv, debug.getupvalues, and getgc for the existing anti-AFK activity handler. Mobile executor gameplay is unverified.
- Universal: PC-only soft camera lock with shift-lock compensation and a red target highlight.
- Ink Game: auto-dodge using the available native dash. Red Light, Green Light Auto Stop preserves manual movement on green and unknown signals, and stops horizontal movement and jumping on confirmed red. It listens to the native TrafficLight event and traffic-light UI, and runs after the default PC/touch control update. It does not disable native controls, move toward a target, teleport, create standalone buttons or send remotes. Auto Stop releases after crossing the native sand.crossedover finish stripe, using startingcrossedover to determine the direction and checking stripe width and height. ReachedEnd remains a secondary signal. The finish exemption lasts until the round or character changes. The physical-stripe release was verified live during red with Finished=true and free-movement status. Switch OFF to remove red-light stopping. The previous autorun build was replaced at the user's request. Offline behavior/cleanup tests pass. Live testing confirmed manual green-light movement and two red-light stops at zero horizontal speed with health at 100. A complete round outcome for this revision has not been verified.
- Ink Game Dalgona (Minigames): three independent hub switches for Auto-complete, Lighter and Anti-crack. Auto-complete validates the native cookie frame and advances its progress once per cookie; the native controller then handles its completion request and cleanup. Lighter temporarily enables the client-side native lighter and removes the temporary effect on OFF. This does not purchase or permanently grant an item. Anti-crack suppresses native wrong-click cracking and holds the client fear value at zero; it does not remove the round deadline, undo cracks already reported, or guarantee protection from server-side failure. Requires getconnections, debug.info, debug.getupvalues and debug.setupvalue. The frame layout was matched against live Dalgona, but the round ended before functional testing; all three behaviors remain unverified in live gameplay. Starts OFF with no standalone buttons.
- Ink Game Glass Bridge (dedicated page): Finish Teleport, Reveal Safe / Fake Glass, Anti Fall, and Walk on Fake Glass. Reveal uses the native glasspart exploitingisevil marker: green safe, red fake. Walk on Fake Glass creates temporary client collision supports above fake panels without changing their native attributes or handlers. Anti Fall adds a local catch floor and can recover the living, non-ragdolled character to its last grounded bridge position. It cannot undo an already-triggered glass death or guarantee survival. Finish Teleport locates solid ground inside the native End model and attempts one teleport per character while ON; it waits if no suitable floor is found and does not spoof a completion request. Local support geometry is removed on OFF, round/map changes or hub destruction. Map structure and markers were inspected live. A separate local fixture verified reveal colors, fake supports and their removal, catch-floor cleanup, a valid finish landing, one-shot teleport behavior, refusal of missing landings and round cleanup. Live-round gameplay remains unverified. All four start OFF, with no separate buttons or executor-specific input injection.
- Ink Game Hide & Seek: Player ESP (blue hiders, red seekers) and Auto Dodge.
- Ink Game Auto QTE: one headless hub switch for native HBGQTE shrinking-ring combat/struggle prompts, available on the Auto QTE page. It reads the native ActiveButtons records and their StartedAt/Duration, waits near the middle of the native acceptance window (after Duration/2.15 and before Duration/1.75), then calls the native Pressed handler once. It skips expired, hidden, failed, already-pressed, dead-character and stale-character prompts. No simulated keypresses, timing edits, generic button clicks or raw remote replays. Native callback effects and result requests are still handled by the game. Keyboard, controller and mobile ring records use the same handler; this revision is not physically verified on mobile. Unrelated rotating arcade QTEs are not included. Starts OFF. Timing-policy checks and a synthetic UI fixture passed, with a substituted handler and no server calls. The live HBGQTE interface was confirmed; real-round QTE success is unverified.
- Shindo Life: automatic power guard using the native block request, short holds, caster-facing, manual input ownership, and dodge fallback if guarding fails, breaks, or damage gets through. Detected projectiles, jutsu casts, and modeled power hazards are guard candidates; melee dash combos keep using evasions. Guard-break/unguardable attacks are not guaranteed blocked. Native local movement dash triggered by nearby replicated combat/cast signals, incoming physical carriers, and supported area-power events. Long beams/waves are covered along their full axis. Actual touch carriers in ClientEffects are included; cosmetic effects alone are ignored. Supplementary visual-envelope profiles cover Grand Fireball, Almighty Push variants, Earth AoE, Water Pillar Dragon, and Senko teleport/flash cues. These are defensive approximations, not verified server damage volumes. Checks full dash paths against tracked attacks, projectiles, and occupied landing zones using continuous collision tests and two dash-speed estimates. Wall walking is unsupported. Cast ranges are heuristics, not verified server hitboxes. No guarantee of avoiding every attack; cooldown, stun, latency, and unobserved attacks still apply. Requires getconnections, debug.info, and thread identity APIs. Does not grant invulnerability. Mobile gameplay unverified.
- Funky Friday: autoplay with taps, holds, and chords.
- Funky Duels: native autoplay with taps, holds, chords, and hurt-note filtering. Requires debug.getupvalues, debug.info, and module access; mobile gameplay verification is pending.
- rosu!mania: autoplay with native lane presses and hold releases.
- Monday Morning Misery: native local-lane autoplay with tap and hold handling. Requires getgc, debug.getupvalues, and debug.info; mobile compatibility is unverified.

All scripts start OFF. Individual script buttons are removed in the hub build. Press C to toggle the PC soft camera lock; its hub switch stays synchronized. Use the hub switches to control features, Right Shift to hide/show the hub, or AS to reopen it. Drag the title bar to move the window.

Game-specific controls are disabled in other games. Mingle and the scrapped auto-combat project are excluded.

The hub and bundled engines are readable, not obfuscated. Executor support is required; Funky Friday additionally requires Actor execution. Compatibility can change with game updates.

## Dalgona stability mitigation

**Current completion-only implementation:** The rollback reintroduced the known
outline-slot mismatch. Autocomplete now recognizes both the legacy and captured
live counter layouts, validates the live cookie models, current player and
character, native remote, visible native progress UI, and numeric counts, then
writes only the completion progress counter. It no longer requires lighter,
crack, or rework-helper captures. Descriptor `Connected` metadata is not treated
as proof of native liveness; the live UI and object identities are checked.
There is no artificial completion wait. Rejected captures report a diagnostic
code instead of the generic waiting message. Lighter and Anti-crack remain
absent from the hub. Successful end-to-end gameplay still requires live testing.

The notes below describe earlier implementations and their investigation.

The supplied Potassium v2.7.4 `DalgonaClient` / `DalgonaReworkV2` dumps were used
to update all three Dalgona modes and their bundled copies. **Tap to Complete**
now uses the native threshold `total - ceil(total * 0.05)`, validates the active
layout and round timer, then stops its one-shot request. Native completion
effects, cleanup, and server acceptance remain the game's responsibility; the
adapter does not fabricate rating samples or issue raw completion remotes.

The later live `DalgonaRuntimeLayout` report did not match the decompiler's
capture ordering. A second, explicitly validated layout now maps the outline
to slot 7, player to 10, character to 28, progress/total/allowance to 36/37/38,
and the native remote to 46. With the reported 20/30/2 values, Tap writes 28
to progress, not to the last-displayed progress counter.

That report ends with a numeric radius at slot 83; it does not identify the
trailing wrong-click guard. Consequently **Lighter and Anti-crack stop without
writes on this new layout** until their own live handlers can be validated.
The legacy layout remains separately recognized, with its previous controls.
No live radius or presumed guard slot is modified by the new Tap path.
These findings are not proof of the reported crash cause. The three modes use
the same manager version regardless of load order, and obsolete managers are
retired when a corrected mode is loaded.

Auto-complete now stops itself after one completion request, an already-finished
cookie, or an expired round timer. Press its button again for another cookie.
When Auto-complete is the only active Dalgona control, native-controller discovery
is limited to ten attempts, spaced at least one second apart. For a ready cookie,
**Tap** writes the completion threshold during activation, without the former
0.35-second wait. The game still performs its completion effects on its next
frame, and loading time or server confirmation cannot be guaranteed instant.
Lighter and Anti-crack
still require ongoing updates when enabled.

This reduces repeated executor introspection and avoids continuing to inspect a
cookie closure after requesting completion. It does not establish the cause of
reported random Potassium freezes or guarantee executor compatibility. A blocking
or crashing executor API cannot be interrupted by Lua `pcall`. Live Potassium
verification is still required.

## Mobile

Rayfield Gen2 owns responsive layout and the collapsed reopen control. Its
sidebar switches to icons on narrow screens. This migration has not been
physically tested on mobile or verified in live Roblox. The executor must still
support each gameplay feature's required APIs.

## Interface migration checks

Sky Fighters Auto Dodge now has **Auto Dodge Update Timing** with `PreRender`,
`PreSimulation`, `PostSimulation`, and `Heartbeat` (default). The choice saves
with the hub configuration and applies to defensive periodic checks, including
Full Auto Combat when it manages Auto Dodge. Native event-driven wakes, reaction
intervals, and game cooldowns are unchanged. Switching while ON replaces the
frame listener without restarting threat tracking; switching while OFF does not
start it. If a new event cannot connect, the old listener remains in place.
Offline scheduler/control tests pass; live gameplay timing remains unverified.

`luau tests/rayfield_bridge_fixture.lua` tests the compatibility layer with fake
controls and services, including silent setters, dropdown refreshes, configuration
bundles, the single status worker, and unload cleanup. It does not run Roblox or
the upstream library. The hidden legacy backend layout worker now exits once a
presentation interface is attached. This does not establish the cause of the
reported five-minute freezes; live soak testing is still needed.

## Auto Dodge engine

`ink_auto_dodge.lua` is the button-free native dodge engine for PC and mobile. It starts OFF and is controlled by the hub switch. It creates no standalone GUI or hotkeys. Requires a supported executor and an available native dash.

Script settings now save automatically after changes and restore on the next launch in the same experience, including across its places. Executor file support is required; Configs shows automatic-save failures. Named presets remain available.

Ink Game adds Ornament ESP for native Pickup Ornament prompts (excluding decorative lights) and Instant Interact, which removes local prompt hold delays while preserving normal interaction range and server validation. Disabling Instant Interact restores native hold durations. Both switches start OFF until enabled or restored from a saved configuration.



Obsolete Halloween controls (Candy ESP, Halloween Auto Shoot, Blood Moon Tracker and Candy Tracker) have been removed. Dalgona accepts executor connection descriptors without a Connected property while retaining native cookie validation.
