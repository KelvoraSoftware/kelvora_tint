## Kelvora Tint Meter v1.1.0

Free standalone FiveM police window tint meter. Equip handheld device, walk up to a stopped vehicle, and press E at any window to ready its real light transmission (VLT %) on an animated LCD. Checks front and rear legal limits, shows the plate, and flags legal or illegal tint. No framework needed. Fully configurable.

### Features
- Reads all 4 windows and detects broken/missing glass
- Separate legal limits for front and rear windows (default 50% / 35%)
- Handheld prop, carry animation and reach-to-glass animation
- Animated seven-segment LCD, sound effects and result popup
- Cancels the reading if the officer or vehicle moves
- Optional ACE permission lock (`kelvora.tint`) plus an easy hook for job/duty checks
- **Standalone**: no ESX, QBCore or ox_lib needed
- Lightweight: near-zero idle cost
- Fully configurable (tints, limits, prop, animations, timings, messages)

### Install
1. Drop `kelvora_tint` into your `resources` folder
2. Add `ensure kelvora_tint` to your `server.cfg`
3. Use `/tintmeter` in game (or bind a key in Settings > Key Bindings > FiveM)

### Restrict to police (optional)
Set `Config.RequireAce = true` and run `add_ace group.police kelvora.tint allow`.

### Credits & License
Made by Kelvora Software. Licensed under GPL v3. Font: Oswald (SIL OFL 1.1).
