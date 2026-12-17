## 8.3.0

### Bug fixes and stability

- Fixed a tooltip error when hovering level 60 green or epic gear with disenchant estimates enabled on non-Mage characters.
- Fixed clicking the Timbermaw Hold reputation link on **Mantle of the Timbermaw** for Balance Druids, Shadow Priests, Warlocks and Horde Mages.
- Fixed equipment-set buttons in **Action bar presets** when a set's internal ID shifts or the equipment-set API is unavailable, and throttled pending spec-switch polling.
- Fixed paper-doll slot labels after switching between Protection and DPS roles (`Shield` ↔ `Off-hand`), adjusted the role switcher spacing below character info, and fixed `/burger ah` for Horde Mages and all Warriors.
- Unranked tooltip notices now follow each class's real armor, weapon, shield and wand proficiencies instead of flagging unusable plate or mail gear.
- Corrected Dire Maul North waypoints for **Beads of Ogre Might** and **Royal Seal of Eldre'Thalas**, and fixed Horde Dreadmist tooltips to reference Mokvar.

### Class, faction and WoW Forever data fixes

- **Horde parity**: Horde Mages now receive full spell power comparisons, Sorcerer 6-piece checks, Hypewire raid usage, **Eye of Orgrimmar**, Horde Rank 3/4 PvP gear and the **For The Horde!** quest flag. Horde Protection Warriors now share the full Protection guide, hit tags, Reals swaps, **The Immovable Object** and **Don Julio's Band**.
- **Guide accuracy**: Removed Fire Resistance raid items from Holy Priest shortlists; cleaned wrong-armor, wrong-role and wrong-school picks across Holy/Protection/Retribution Paladin, Restoration/Elemental/Enhancement Shaman, Holy/Shadow Priest, Balance/Restoration Druid, Warlock and Warrior; kept crafted Tier 1 pieces under Tier 1 rather than inside Restoration Druid slot rankings; updated Druid caster Tier 0.5 six-piece bonuses (`+23 spell power`) and verified Forever Tier 0, Tier 0.5, Tier 1 and PvP set bonuses for all nine classes.
- **Booty Bay Reals**: Removed Enchanting 300 BoP crafts (`228175`/`228176`) from Reals swap plans, moved **Redeemer's Waistcord** from Protection to Holy Paladin, and added guidance notes for every Reals reward.
- **Drop sources and rates**: Fixed misattributed dungeon bosses and Dire Maul North guard drops, added multi-boss attribution for Scholomance mini-bosses and Jarien/Sothos, filled missing drop rates and corrected boss portraits for King Gordok and Vectus.

### Performance and architecture

- Unified the addon's class catalogs, bosses, drop rates and recipes into a single lazy-loaded data module so only your active class guide loads at login (cutting unused class memory and shrinking shipped Lua by ~18%).
- Added pass-scoped evaluation caching, role-switch snapshot caching, viewport-diff scroll recycling and event change filtering so scrolling, switching gear roles and idle combat/bag/quest events run smoothly with minimal memory churn.

### Also included since 8.0.0

Keep the existing `BurgersGrimoire` folder when updating so WoW keeps your saved settings and action bar presets.
