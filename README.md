# Kelvora Tint Meter

**A free, standalone police window tint meter for FiveM, with a handheld prop, reach animation and a realistic LCD readout.**

Equip the meter, walk up to a stopped vehicle, and press **E** next to any window. The officer reaches out, the glass is "inserted" into the device, and the LCD reads the real light transmission (VLT %) for that window. Results are checked against configurable legal limits (front vs rear) and flagged as **Tint passed** or **Illegal tint**, along with the plate.

## Features

- Reads all four windows (driver / passenger, front / rear) and detects broken or missing glass
- Separate legal limits for front and rear windows (default 50% / 35%)
- Handheld radio prop, carry animation and a reach-to-the-glass animation
- Animated LCD with seven-segment digits, sound effects, and a result popup with the plate
- Cancels if the officer or vehicle moves during the reading
- **Framework support:** optional job, grade and on-duty restrictions for **QBox, QBCore and ESX**, auto-detected
- Optional ACE permission lock (`kelvora.tint`) for standalone servers
- **No dependencies**: works standalone out of the box, no ox_lib needed
- Lightweight: scans for nearby windows 5x per second and only runs per-frame logic while a window is in reach; idle cost is ~0.00ms
- Fully configurable: tints, limits, prop, animations, timings, messages

## Installation

1. Download the latest release and drop the `kelvora_tint` folder into your `resources` directory.
2. Add to your `server.cfg`:
   ```
   ensure kelvora_tint
   ```
3. In game, use `/tintmeter` to equip / put away. Players can bind a key under **Settings > Key Bindings > FiveM > Tint meter**, or set `Config.Key` for a default.

## Restricting access (optional)

By default **anyone** can use the meter. To restrict it, set `Config.Jobs` and/or `Config.RequireAce` in `config.lua`. If both are set, a player needs **either one**.

### Jobs (QBox / QBCore / ESX)

The framework is auto-detected (`qbx_core` > `qb-core` > `es_extended`). List the jobs that may use the meter, each with a minimum grade (`0` = any grade):

```lua
Config.Jobs = { police = 0, sheriff = 0, bcso = 2 }
Config.RequireOnDuty = true   -- QBCore / QBox only
```

If `Config.Jobs` is set but no supported framework is running, the meter denies everyone (and prints a warning in the server console) instead of silently opening up.

### ACE permission (standalone)

```lua
Config.RequireAce = true
```
```
add_ace group.police kelvora.tint allow
add_principal identifier.license:xxxxxxxx group.police
```

Need something else (a whitelist, a custom duty system)? Edit `isAllowed(src)` in `server.lua`.

## Configuration

Everything lives in `config.lua`:

| Option | Default | Description |
| --- | --- | --- |
| `Config.Command` | `tintmeter` | Command to equip / put away |
| `Config.Key` | `''` | Default key binding (blank = player chooses) |
| `Config.LegalLimit` | `front 50, rear 35` | Minimum legal light transmission (%) |
| `Config.Tint` | see file | Maps GTA tint index to VLT % |
| `Config.ReadTime` | `2000` | Reading duration (ms) |
| `Config.Distance` | `1.3` | Max distance to the window (m) |
| `Config.Framework` | `'auto'` | `'auto'`, `'qbox'`, `'qb'`, `'esx'` or `'none'` |
| `Config.Jobs` | `{}` | Allowed jobs and minimum grades. Empty = no job restriction |
| `Config.RequireOnDuty` | `false` | Require on-duty (QBCore / QBox only) |
| `Config.RequireAce` | `false` | Allow players with ACE `kelvora.tint` |
| `Config.TestCommand` | `false` | Enables `/settint 0-6` for testing. Keep off in production |
| `Config.Text` | | In-game help messages |

### Default tint values

| GTA tint | Name | VLT % |
| --- | --- | --- |
| 0 / -1 | None | 88 |
| 4 | Stock | 72 |
| 6 | Green | 62 |
| 3 | Light smoke | 45 |
| 2 | Dark smoke | 20 |
| 5 | Limo | 12 |
| 1 | Pure black | 5 |

## Testing

Set `Config.TestCommand = true`, sit in a vehicle and run `/settint 0` to `/settint 6`, then step out and measure each window.

## Credits

- Font: [Oswald](https://github.com/googlefonts/OswaldFont), licensed under the SIL Open Font License 1.1.

## License

Released under the [GNU General Public License v3.0 or later](https://www.gnu.org/licenses/gpl-3.0.html). See `LICENSE`.

You're free to use, modify and share this resource. If you distribute a modified version, it must also be released under the GPL with its source code available, and the original copyright notice must be kept.
