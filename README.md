<img src="docs/icon.png" width="88" height="88" alt="" align="right">

# Burger’s Guides

A level 60 gear, enchant and dungeon journal for **WoW Forever**.

Before anything else: yes, I'm aware there are already countless guide and BiS add-ons out there. This one is AI-coded and made for me (Burger Drater) and my friends to use on WoW Forever. I put it on CurseForge and GitHub mainly so my friends and I can install it and get auto-updates without passing ZIP files around. Anyone else is welcome to try it, just know going in that it's a small friend-group project built around how we play.

[CurseForge](https://www.curseforge.com/wow/addons/burgers-grimoire) · [Player guide](BurgersGrimoire/Read%20me.txt) · [How gear is ranked](docs/Research-8.0.md) · [Fire and Frost](docs/Research-8.1.md) · [Raid and dungeon comparison](docs/Research-8.4.md) · [December gear checks](docs/Research-8.9.9.md) · [Enchants](docs/Research-8.8.md) · [8.9.9 release notes](docs/Changes-8.9.9.md)

## Getting started

The addon keeps its original `BurgersGrimoire` folder so WoW can find your saved settings. Leave that folder name unchanged when installing an update.

Use the WoW Forever version in the CurseForge app for automatic updates. If you'd rather install manually, download [the 8.9.9 source](https://github.com/merchedits/BurgersGuides/archive/refs/tags/v8.9.9.zip) and copy **only the inner BurgersGrimoire folder** to `World of Warcraft/_forever_/Interface/AddOns/`. Restart the game, and make sure `BurgersGrimoire.toc` sits directly inside that folder.

Click the purple book on your minimap or type `/burger`. It detects your class and faction automatically, and you can click **Switch** above your character to cycle through roles. Visit your bank once so stored gear counts toward your progress.

- **Best items:** Click any slot on your character to check **PvE**, **Pre-raid**, **PvP** or **Endgame** picks.
- **Dungeons:** Ranks level 60 runs by drops and unfinished tier quests you still need. Hover a boss to see what you want from them.
- **Enchants:** Click equipped gear to see recommended enchants, alternatives, materials and vendor directions.
- **Party:** Scan your group or inspect nearby players against the mode you pick. Endgame items count toward PvE and Pre-raid readiness, while PvP stays separate.
- **Reputations:** Tracks faction progress and rewards, including The Watchers rings and Merchant’s Favor (balance and standing).
- **Tier sets:** Pairs each Tier 0.5 upgrade with its base piece and walks through each quest step.
- **Vendors:** Tracks remaining Reals, Honor, battleground marks and epic PvP upgrades.
- **Options > Action bars:** Save your current buttons as named presets and assign one to each spec (or type `/burger bars`).

Hold **Alt** on an item for more detail. Drop rates are rough estimates per kill before anyone rolls, and unknown rates stay blank. The addon never auto-rolls, buys, equips or disenchants anything for you.

### Supported guides

Both Alliance and Horde have the same 22 profile choices across nine classes. Specs that chase the same gear are grouped into one profile, and changing talents keeps your chosen guide.

| Class | Gear profiles |
| --- | --- |
| Druid | Restoration, Bear, Cat, Balance |
| Hunter | Ranged (all specs) |
| Mage | Arcane, Fire, Frost |
| Paladin | Holy, Protection, Retribution |
| Priest | Healing (Holy & Discipline), Shadow |
| Rogue | Combat, Daggers |
| Shaman | Restoration, Elemental, Enhancement |
| Warlock | Caster (all specs) |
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
