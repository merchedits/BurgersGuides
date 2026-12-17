<img src="docs/icon.png" width="88" height="88" alt="" align="right">

# Burger’s Guides

A level 60 gear journal for **WoW Forever**. Find a dungeon worth running, see what a boss can drop for your build and check which tier piece to keep for the next turn-in.

[CurseForge](https://www.curseforge.com/wow/addons/burgers-grimoire) · [Player guide](BurgersGrimoire/Read%20me.txt) · [How gear is ranked](docs/Research-8.0.md) · [Fire and Frost](docs/Research-8.1.md) · [Raid and dungeon comparison](docs/Research-8.4.md) · [December gear checks](docs/Research-8.9.9.md) · [Enchants](docs/Research-8.8.md) · [8.9.9 release notes](docs/Changes-8.9.9.md)

## Getting started

The addon keeps its original `BurgersGrimoire` folder so WoW can find your saved settings. Leave that folder name unchanged when installing an update.

Use the WoW Forever version in the CurseForge app for automatic updates. If the listing is still awaiting approval, download [the 8.9.9 source](https://github.com/merchedits/BurgersGuides/archive/refs/tags/v8.9.9.zip) and copy **only the inner BurgersGrimoire folder** to `World of Warcraft/_forever_/Interface/AddOns/`. Restart the game. The folder directly inside AddOns should contain BurgersGrimoire.toc.

Click the purple tome on your minimap or type `/burger`. The journal detects your class and faction. Use **Switch** above your character to cycle between roles. Visit your bank once so stored gear counts toward your progress.

- **Dungeons** ranks runs by useful drops and unfinished tier quests. Hover a boss for a shorter list of items you still need.
- **Best items** separates dungeon, Pre-raid, PvP and Endgame targets. Choose Pre-raid for a first raid and Endgame for selected raid drops.
- **Enchants** shows your current enchant and recommends upgrades for each equipped item.
- **Party** compares a group or target against the selected mode. Endgame targets count toward PvE and Pre-raid readiness. PvP scores only PvP picks.
- **Reputations** shows progress and rewards. Open Merchant’s Favor to track both currency and standing.
- **Tier sets** pairs each upgrade with its original piece. Select a quest step for directions.
- **Vendors** shows what you still need to spend in Reals, Honor and battleground marks.
- **Options → Action bars** lets you save your current buttons as a named preset and choose a preset for each spec. Type `/burger bars` to open it directly.

Hold **Alt** on an item for more detail. A drop rate is the estimated chance per kill, before the group rolls. Unknown chances stay blank.

### Supported guides

Both Alliance and Horde have the same 22 profile choices across nine classes. Changing talents keeps your chosen guide.

| Class | Gear profiles |
| --- | --- |
| Druid | Restoration, Bear, Cat, Balance |
| Hunter | Ranged |
| Mage | Arcane, Fire, Frost |
| Paladin | Holy, Protection, Retribution |
| Priest | Healing, Shadow |
| Rogue | Combat, Daggers |
| Shaman | Restoration, Elemental, Enhancement |
| Warlock | Caster |
| Warrior | Protection, Fury, Arms |

[Auctionator](https://www.curseforge.com/wow/addons/auctionator) supplies local prices for crafting and disenchant estimates. [TomTom](https://www.curseforge.com/wow/addons/tomtom) adds a navigation arrow. Both are optional.

## Reporting a problem

[Open an issue](https://github.com/merchedits/BurgersGuides/issues) with your addon version, class, role, faction and the item or quest involved. For a ranking correction, include a link or an in-game tooltip if possible. Crop character names and chat out of screenshots.

## Checking the source

Run these offline checks from the repository root with Lua 5.1. They simulate WoW's interface and cover both tooltip systems. Live behavior still needs checking in WoW Forever.

```sh
lua5.1 tests/check.lua BurgersGrimoire
LEGACY=1 lua5.1 tests/check.lua BurgersGrimoire
GRIMOIRE_CLASS=WARRIOR lua5.1 tests/check.lua BurgersGrimoire
lua5.1 tests/audit830.lua BurgersGrimoire
lua5.1 tests/enchants.lua BurgersGrimoire
lua5.1 tests/inspect.lua BurgersGrimoire
sh tests/classes.sh
LEGACY=1 sh tests/classes.sh
```

## Publishing an update

On the official repository, pushing a higher version to `main` starts the [release checks](https://github.com/merchedits/BurgersGuides/actions/workflows/curseforge.yml). Update the version in the addon manifest and player guide, then include `docs/Changes-X.Y.Z.md` in the same push. Use the new three-part version in the filename. Keep the MIT notice in the player guide.

After the tests pass, GitHub submits just the addon folder to CurseForge as a WoW Forever release. A successful submission creates a matching Git tag. CurseForge handles approval and delivery to players. A manual workflow run only checks the build and connection. It never publishes.

If a run failed during upload, check the CurseForge file list before rerunning it. If the file is already there, avoid submitting it twice. If only the tagging step failed, rerun that step alone.

## License

Burger’s Guides, including version 8.0.0, is available under the [MIT License](LICENSE). Keep the copyright and license notice with copies and substantial portions of the addon. World of Warcraft and its in-game assets belong to their respective owners.
