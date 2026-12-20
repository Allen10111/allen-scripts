# Allen Scripts Hub unified interface

Classic is the default and restores the original black-and-white palette, white accent and compact layout. Choose Helluva Boss under Customization → Interface → Theme to enable its colors and artwork. Existing profiles from the forced Helluva rollout return to Classic once; later explicit theme selections remain saved. The legacy Black preference maps to Classic.

The Helluva Boss preset uses original online artwork: SpindleHorse portraits, logos and promotional background/cast images, plus the Stolas series render cataloged by Hellaverse Wiki. Image sources are recorded in [assets/helluva/SOURCES.md](assets/helluva/SOURCES.md). Customization → Characters contains the cast selector and decoration switch. Images load asynchronously and cache locally only when the Helluva Boss theme is selected; gameplay controls do not wait for artwork. Switching back restores the Classic header, removes artwork and releases its page/sidebar spacing.

Run `node ui/build_helluva_ui.mjs` from the repository root after changing the Helluva components or shared library. It embeds the component sources and synchronizes the backend's bundled `AllenInterface` with the standalone library.

allen_scripts_hub.lua detects the game and opens its game entry script directly. Generic games use top-level tabs from the shared runtime. Forsaken and Hajime Rising entries now prepare their original backend source with explicit UI control metadata, then display the same MoroElite-based Allen Scripts Hub interface via ui/dedicated_game_interface.lua. Their gameplay adapters remain unchanged.

The preparation is idempotent and validates its source anchors before executing anything. Original standalone backend files remain preserved. Their game entry files provide the unified interface when launched through the universal loadstring.

The Allen10111 title, watermark, silent cat/startup sounds, right-click camera movement, top-level tabs, profile/configuration actions and cleanup are retained.

UI source: https://github.com/Morozhka144/GUI2222, upstream c4173cd6c63bd836d626583289d0785808a24287. Source attribution and Lucide MIT notice remain.

Checks: both prepared game scripts compile with Luau; repeated preparation does not duplicate the interface; mocked Forsaken/Hajime controls update settings, actions execute, dropdown changes propagate, and unload clears the interface and backend. Generic Ink Game UI and dispatcher routes were previously tested. Live Forsaken/Hajime game behavior and physical Android/iOS testing remain pending.
