<img src="docs/icon.png" width="88" height="88" alt="" align="right">

# Burger’s Guides

A level 60 gear journal for **WoW Forever**. Find a dungeon worth running, see what a boss can drop for your build and check which tier piece to keep for the next turn-in.

[CurseForge](https://www.curseforge.com/wow/addons/burgers-grimoire) · [Player guide](BurgersGrimoire/Read%20me.txt) · [How gear is ranked](docs/Research-8.0.md) · [8.0.0 release notes](docs/Changes-8.0.0.md)

## Getting started

The addon keeps its original `BurgersGrimoire` folder so WoW can find your saved settings. Leave that folder name unchanged when installing an update.

Use the WoW Forever version in the CurseForge app for automatic updates. If the listing is still awaiting approval, download [the 8.0.0 source](https://github.com/merchedits/BurgersGuides/archive/refs/tags/v8.0.0.zip) and copy **only the inner BurgersGrimoire folder** to `World of Warcraft/_forever_/Interface/AddOns/`. Restart the game. The folder directly inside AddOns should contain BurgersGrimoire.toc.

Click the purple tome on your minimap or type `/burger`. The journal detects your class and faction. Select **Change role** below your character where available. Visit your bank once so stored gear counts toward your progress.

- **Dungeons** ranks runs by useful drops and unfinished tier quests. Hover a boss for a shorter list of items you still need.
- **PvE, Raid and PvP** show separate rankings for each slot. Raid focuses on gear to bring into raids. For drops inside the raid, open **Tier sets → Raid boss loot**.
- **Tier sets** pairs each upgrade with its original piece. Select a quest step for directions.
- **Vendors** shows what you still need to spend in Reals, Honor and battleground marks.

Hold **Alt** on an item for more detail. A drop rate is the estimated chance per kill, before the group rolls. Unknown chances stay blank.

### Supported guides

Both Alliance and Horde have the same 20 profile choices across nine classes. Changing talents keeps your chosen guide.

| Class | Gear profiles |
| --- | --- |
| Druid | Restoration, Bear, Cat, Balance |
| Hunter | Ranged |
| Mage | Arcane |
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
sh tests/classes.sh
LEGACY=1 sh tests/classes.sh
```

## Publishing an update

On the official repository, pushing a higher version to `main` starts the [release checks](https://github.com/merchedits/BurgersGuides/actions/workflows/curseforge.yml). Update the version in the addon manifest and player guide, then include `docs/Changes-X.Y.Z.md` in the same push. Use the new three-part version in the filename. Keep the MIT notice in the player guide.

After the tests pass, GitHub submits just the addon folder to CurseForge as a WoW Forever release. A successful submission creates a matching Git tag. CurseForge handles approval and delivery to players. A manual workflow run only checks the build and connection. It never publishes.

If a run failed during upload, check the CurseForge file list before rerunning it. If the file is already there, avoid submitting it twice. If only the tagging step failed, rerun that step alone.

## License

Burger’s Guides, including version 8.0.0, is available under the [MIT License](LICENSE). Keep the copyright and license notice with copies and substantial portions of the addon. World of Warcraft and its in-game assets belong to their respective owners.
