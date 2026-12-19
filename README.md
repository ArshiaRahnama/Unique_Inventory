<p align="center"><img src="docs/screenshots/00-hero.jpg" alt="Unique Inventory"></p>

# Unique Inventory

A fast, tactical inventory for FiveM / VMP roleplay servers. English by default, with a Persian (RTL) option in Settings.

## Video
▶️ [Watch on WebSite](https://arshiahub.ir/?repo=Unique_Inventory)
▶️ [Watch on Aparat](https://aparat.com/v/oujheu7)
⬇️ [Download MP4](https://github.com/ArshiaRahnama/Unique_Inventory/releases/download/v1.0.0/Unique_Inventory.mp4)

## Features
- Drag & drop grid, weapon and replica slots, live weight meter, quick-use dock
- Vehicle trunk / glovebox, armory and generic stashes
- Clothing manager with live character preview
- Theme engine (Obsidian & Gold default + 5 presets), UI scale, custom colors, layout editor
- Language switch (English / Persian) in Settings

## Screenshots
| | |
|---|---|
| ![Inventory](docs/screenshots/01-main.jpg) | ![Containers](docs/screenshots/02-weapons.jpg) |
| ![Clothing](docs/screenshots/03-clothes.jpg) | ![Settings](docs/screenshots/04-settings.jpg) |

## Language
The UI is English by default. Open **Settings → Language** to switch to Persian. The choice is stored in the NUI browser's `localStorage` (`uinv.lang`). Translations live in `ui/assets/i18n.js` (`DICT` / `PATTERNS`).

## UI theme
The look lives in `ui/assets/theme.css`, loaded after the compiled stylesheet. Edit the tokens at the top (`--ac`, `--glass`, `--slot-bg`, ...) to re-skin everything.

## Frameworks

Set the framework in `config.lua`:

```lua
Config.Framework = 'auto'
```

| Value | Framework | Core resource |
| --- | --- | --- |
| `auto` | picks `qb-core`, then `es_extended`, then `essentialmode` (whichever is started) | - |
| `legacy` | the original target: essentialmode-based ESX-style base | `essentialmode` |
| `esx` | ESX Legacy (new ESX) | `es_extended` |
| `qb` | QBCore | `qb-core` |

The adapters live in `bridge/server.lua` and `bridge/client.lua`. They expose one ESX-style API to the rest of the resource, so the inventory logic is the same on every framework.

Per-framework options (`Config.QB`, `Config.ESX`, `Config.Legacy`, `Config.ResolveGang`) are documented inline in `config.lua`.

**Status:** `legacy` is the tested target. The `esx` and `qb` adapters are new and have not been run on a live server yet - treat them as a starting point and expect to adjust item names, weights and gang handling. Known limits there:

- Weapon serials, wear and expiry rely on a loadout that carries serial numbers. QBCore stores them in item `info.serie`; ESX Legacy has no native serials.
- Gangs are not part of ESX Legacy. Provide `Config.ResolveGang = function(xPlayer) return { name = '...', grade = 0 } end`.
- Calls to other resources (`Unique_Clothe`, `Unique_utils`, `Unique_jobs`, `gangs`, `Unique_robbery`, ...) fall back to harmless stubs when those resources are not running.
- Item data (labels, weights) comes from the framework: the `items` table on ESX, `QBCore.Shared.Items` on QBCore.

## Install
1. Put the folder in `resources/` and `ensure Unique_inventory` in `server.cfg`.
2. Requires `oxmysql`, `ox_lib` and one framework: `essentialmode`, `es_extended` or `qb-core`.
3. Pick the framework in `config.lua` (`Config.Framework`, default `auto`).

## License

Licensed under the **GNU Affero General Public License v3.0 or later** - see [LICENSE](LICENSE).

If you run a modified version on a server that players connect to, AGPL section 13 requires you to offer those players the corresponding source code.

Third-party parts keep their own licenses: `oxmysql`, `ox_lib` and the Inter / Vazirmatn fonts. Item icons and other game-related artwork may belong to their respective owners.
