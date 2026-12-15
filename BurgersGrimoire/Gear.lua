-- WoW Forever 1.60.1. Shared registration and the original Alliance guides.
local _, G = ...
function G.loadGear()
G.items, G.slots, G.runs, G.set = {}, {}, {}, {}
local items = G.items
local function registerDrop(zone,id)
    G.runs[zone] = G.runs[zone] or {}
    table.insert(G.runs[zone], id)
end
local function item(id, name, source, zone, note, trade)
    local i = {id=id, name=name, source=source, zone=zone, note=note, trade=trade}
    items[id] = i
    if zone then registerDrop(zone,id) end
    return i
end
G.add = item
local S, L, D, U, B, R, M, H, O = "Scholomance","Stratholme Live","Stratholme Undead","Upper Blackrock Spire","Lower Blackrock Spire","Blackrock Depths","Dire Maul","Hyjal Summit","Onyxia's Lair"
-- Only include level-60 farming runs. Other sources are shown on gear pages.
G.runOrder = {S,U,L,D,B,R,M,"Blackmaw Hold"}
G.instance = {[289]=S,[229]=U,[329]=L,[230]=R,[429]=M,[2974]="Blackmaw Hold"}
local function group(name, ids)
    for _,id in ipairs(ids) do G.set[id] = name end
end
G.profile=G.warrior and {
    t0="Valor",t05="Heroism",t1="Glory",token="Harbinger",pvp="Premier Plate",
    baseTitle="Battlegear of Valor",title="Battlegear of Heroism",raidTitle="Battleplate of Glory",
    six="+20 Strength",skill="Intercept",cooldown=5,exchange={84154,84170,84186,84202}
} or {
    t0="Magister",t05="Sorcerer",t1="Manaflare",token="Warden",pvp="Premier Silk",
    baseTitle="Magister's Regalia",title="Sorcerer's Regalia",raidTitle="Manaflare Regalia",
    six="+23 spell power",skill="Blink",cooldown=1.5,exchange={84149,84165,84181,84197}
}
local profile=G.profile
local av="Alterac Valley  •  Stormpike Guard  •  Exalted"
local function vendorItem(...)
    local i=item(...)
    i.vendor=true
    return i
end
local function reals(id,name,n)
    vendorItem(id,name,"Pix Xizzix, Booty Bay  •  "..n.." Reals").reals=n
end
local function slot(name,pos,pve,pvp,raid)
    local s={name=name,pos=pos,PvE=pve,PvP=pvp,raid=raid}
    table.insert(G.slots,s)
    if raid then items[raid].phase=true end
    for _,list in ipairs({pve,pvp,{raid}}) do
        for _,id in ipairs(list) do items[id].slot=s end
    end
end
G.bosses={}
local function encounter(id,display,name,...)
    local boss={id=id,display=display,name=name,loot={...}}
    G.bosses[id]=boss
    for _,drop in ipairs(boss.loot) do
        local i=items[drop]
        if i.boss then i.sharedBoss=true else i.boss=id end
    end
end
G.artisan={}
G.seedPod=vendorItem(274379,"Rousing Seed Pod","Rhylin Stonethorn  •  Guardians of Hyjal  •  Revered",nil,
    "Use the pod to raise your crafted tier limit from one piece to two.")
G.seedPod.spell=1293805
if G.general then return G.loadClass(slot,encounter,reals,vendorItem) end
vendorItem(274445,"Greater Insignia of the Alliance","Master Sergeant Biggins  •  Champions' Hall",nil,"Break crowd control. Keep this equipped in PvP.")
vendorItem(19325,"Don Julio's Band",av)
vendorItem(272698,"Premier Sergeant's Cloak","Stormwind • Rank 3",nil,"Balanced stats. Choose the cape for extra Stamina and armor.")
vendorItem(272699,"Premier Sergeant's Cape","Stormwind • Rank 3",nil,"Defensive choice against physical damage.")
vendorItem(274969,"Premier Master Sergeant's Insignia","Stormwind • Rank 4",nil,"Necklace with 16 Stamina. Keep your control trinket equipped.")
if not G.warrior then group("Dreadmist",{16698,16699,16700,16701,16702,16703,16704,16705}) end
G.tier = {}
local function tier(stage, base, part, source, zone, reward, title)
    local i=item(base,G.warrior and part.." of Valor" or "Magister's "..part,source,zone,nil,stage<=2)
    local j=item(reward,G.warrior and title.." of Heroism" or "Sorcerer's "..(title or part),"Deliana, Ironforge  •  Stage "..stage)
    i.stage,i.reward,j.stage,j.base=stage,reward,stage,base
    G.set[base],G.set[reward]=profile.t0,profile.t05
    table.insert(G.tier,base)
end
local function sharedDrop(id,zones)
    items[id].zones=zones
    for _,z in ipairs(zones) do registerDrop(z,id) end
end
if G.warrior then
    tier(1,16735,"Bracers","Spire trash or AH",nil,226865,"Wristguards")
    tier(2,16736,"Belt","Spire or Stratholme trash or AH",nil,226866,"Waistguard")
    tier(2,16737,"Gauntlets","Ramstein the Gorger",D,226870,"Handguards")
    tier(3,16734,"Boots","Kirtonos the Herald",S,226871,"Sabatons")
    tier(3,16732,"Legplates","Baron Rivendare",D,226868,"Legguards")
    tier(3,16733,"Spaulders","Warchief Rend Blackhand",U,226867,"Pauldrons")
    tier(4,16731,"Helm","Darkmaster Gandling",S,226869,"Faceguard")
    tier(4,16730,"Breastplate","General Drakkisath",U,226872,"Chestguard")
    sharedDrop(16736,{B,L,D})
    sharedDrop(16735,{B})
else
tier(1,16683,"Bindings","Blackrock Spire trash or AH",nil,226929)
tier(2,16685,"Belt","Scholomance, Stratholme or Blackrock Spire trash or AH",nil,226934)
tier(2,16684,"Gloves","Krastinov, trash or AH",S,226930,"Gauntlets")
tier(3,16682,"Boots","Hearthsinger Forresten",L,226931,"Sandals")
tier(3,16687,"Leggings","Baron Rivendare",D,226933)
tier(3,16689,"Mantle","Ras Frostwhisper",S,226936)
tier(4,16686,"Crown","Darkmaster Gandling",S,226935)
tier(4,16688,"Robes","General Drakkisath",U,226932)
sharedDrop(16685,{S,L,D,U,B})
sharedDrop(16683,{U,B})
end

G.raid = {}
local function token(part,mage,tank,source,zone,quest,run)
    local id,result,title,qid=unpack(G.warrior and tank or mage)
    local t=item(id,"Corrupted "..part.." of the "..profile.token,source,zone)
    local r=item(result,title,"Loren Ravenlock  •  Mount Hyjal")
    t.quest,t.run,t.qid,t.reward=quest,run,qid,result
    t.token,r.token=id,id
    G.set[result]=profile.t1
    table.insert(G.raid,id)
end
token("Helm",{279031,280455,"Manaflare Crown",98970},{279033,280910,"Greathelm of Glory",98969},
    "Onyxia",O,"The Eyes of the Spire","UBRS: Rend and Drakkisath")
token("Pauldrons",{279028,280454,"Manaflare Mantle",99004},{279030,280909,"Pauldrons of Glory",98981},
    "Kathris the Haunted",H,"The Weight of the World","Both Stratholme wings")
token("Boots",{279040,280452,"Manaflare Boots",99042},{279042,280906,"Sabatons of Glory",99036},
    "Tracker Stillwind",H,"The Path of Frost",S)
token("Chestguard",{279024,280450,"Manaflare Robes",99020},{279026,280908,"Chestguard of Glory"},
    "The Wild King",H,"Heart of Flesh, Heart of Stone","Shaper's Terrace")
token("Gloves",{279034,280451,"Manaflare Gloves"},{279036,280905,"Handguards of Glory"},
    "Drop unconfirmed",nil,"Blood Pact","Dire Maul West")
token("Leggings",{279037,280453,"Manaflare Pants"},{279039,280907,"Legguards of Glory"},
    "Drop unconfirmed",nil,"A Kingly Tribute","Dire Maul North")

-- Base armor and its upgrade are a single slot. Marks pay for the base only.
G.silk,G.honorGear,G.seals={},{},{}
G.markNames={[20558]="Warsong Gulch",[20559]="Arathi Basin",[20560]="Alterac Valley",[274895]="Darkspear Islands"}
local function armor(mage,plate,cost,marks,bg,seal,upgrade,rank)
    local id,part,epic,title=unpack(G.warrior and plate or mage)
    local i=vendorItem(id,profile.pvp.." "..part,"Captain Dirgehammer, Stormwind")
    local j=vendorItem(epic,"Premier "..title,"Rank "..rank.."  •  Emboldened Seal")
    i.epic,j.blue=epic,id
    i.honor,i.marks,i.bg=cost,marks,bg
    j.honor,j.seal,j.rank=upgrade,seal,rank
    G.seals[seal]=j
    table.insert(G.honorGear,id)
    if seal~=275240 and seal~=275244 then
        G.set[id],G.set[epic]="Premier","Field Marshal"
        table.insert(G.silk,id)
    end
end
armor({272724,"Spaulders",272753,"Marshal's Silk Spaulders"},
    {272741,"Pauldrons",272789,"Marshal's Plate Shoulderguards"},6350,10,20559,275229,2250,12)
armor({272703,"Gloves",272749,"Lieutenant Commander's Silk Gloves"},
    {272717,"Gauntlets",272793,"Lieutenant Commander's Plate Gauntlets"},7500,10,20558,275239,2250,10)
armor({272725,"Crown",272750,"Field Marshal's Silk Coronet"},
    {272738,"Helm",272787,"Field Marshal's Plate Helm"},9000,15,20560,275241,2650,13)
armor({272722,"Raiment",272752,"Field Marshal's Silk Vestments"},
    {272739,"Chestguard",272786,"Field Marshal's Plate Armor"},9350,15,20559,275238,2650,13)
armor({272723,"Leggings",272751,"Marshal's Silk Leggings"},
    {272740,"Leggings",272788,"Marshal's Plate Legguards"},9000,15,20558,275242,2650,12)
armor({272701,"Boots",272746,"Knight-Champion's Silk Footwraps"},
    {272716,"Boots",272792,"Knight-Champion's Plate Boots"},7500,10,274895,275243,1500,9)
armor({272702,"Cuffs",272747,"Knight-Captain's Silk Bracers"},
    {272828,"Wristguards",272790,"Knight-Captain's Plate Bracers"},4500,10,20558,275240,1200,8)
armor({272700,"Sash",272748,"Knight-Captain's Silk Sash"},
    {273325,"Girdle",272791,"Knight-Captain's Plate Girdle"},6000,10,20559,275244,1500,8)
-- A familiar face identifies each run even when all of its drops are collected.
G.runBoss={[S]=1853,[U]=10363,[L]=10813,[D]=10440,[B]=9196,[R]=9019,[M]=11486,["Blackmaw Hold"]=247231}

if G.warrior then
    G.register={slot=slot,encounter=encounter,reals=reals,vendor=vendorItem}
    return
end
local craft="Tailoring or AH"
reals(272406,"Channeler's Ring",75)
reals(272411,"Arcanoweave Cloak",75)
reals(272438,"Weakness Analyzer",125)
reals(272393,"Magician's Cord",100)
items[272393].note="19 spell power and 24 Intellect. A guaranteed alternative to crafting Belt of the Archmage."
item(22267,"Spellweaver's Turban","General Drakkisath",U,"33 spell power even when you need no hit.")
item(18727,"Crimson Felt Hat","Magistrate Barthilas",D)
item(280072,"Cowl of Dark Ambition","Unbound Spirit","Blackmaw Hold")
item(22403,"Nacreous Shell Necklace","Cannon Master Willey",L,"Hit and spell power.")
item(12103,"Star of Mystaria","Balnazzar",L)
item(279833,"Courier's Clasp","Shaw Needs To Know",nil,"Useful against humanoids.")
item(18681,"Burial Shawl","Lower-floor bosses",S,"Close to the costly Timbermaw craft.")
item(19050,"Mantle of the Timbermaw",craft,nil,"Strong standalone shoulders.",true)
item(13374,"Soulstealer Mantle","Ramstein the Gorger",D,"Boss hit option.")
item(11623,"Spritecaster Cape","Houndmaster Grebmar",R)
item(15421,"Shroud of the Exile","In Dreams  •  Western Plaguelands")
item(14152,"Robe of the Archmage","Tailoring 295  •  Personal craft",nil,"40 spell power, 1% crit and a mana restore. Fits the six-piece Sorcerer setup.")
item(14513,"Pattern: Robe of the Archmage","Firebrand Pyromancer or AH",B,"Learn at Tailoring 295.",true).pattern=true
item(280057,"Robes of Dark Summons","Impaan the Imprisoner","Blackmaw Hold")
item(13314,"Alanna's Embrace","Ras Frostwhisper",S)
item(18497,"Sublime Wristguards","North: Mol'dar, Fengus or Slip'kik",M)
vendorItem(19595,"Dryad's Wrist Bindings","Warsong Gulch  •  Silverwing Sentinels  •  Exalted")
item(14146,"Gloves of Spell Mastery",craft,nil,"2% crit. Keep Sorcerer's Gauntlets if changing would break a set bonus.",true)
item(13253,"Hands of Power","Quartermaster Zigris",B)
item(18405,"Belt of the Archmage",craft,nil,"20 spell power and 1% crit. Keep Ban'thok Sash while you need its hit.",true)
item(11662,"Ban'thok Sash","Arena: Ok'thor the Breaker",R)
item(13170,"Skyshroud Leggings","Highlord Omokk",B)
item(22231,"Kayser's Boots of Precision","War Master Voone",B,"Use for raid hit before the timed run.")
item(18102,"Dragonrider Boots","Warchief Rend Blackhand",U)
item(12543,"Songstone of Ironforge","The Princess's Surprise",R)
item(22339,"Rune Band of Wizardry","Lord Valthalak",U)
item(22433,"Don Mauricio's Band of Domination","Darkmaster Gandling",S,"11 spell power and 1% crit. Pair with Songstone for dungeons.")
item(13345,"Seal of Rivendare","Baron Rivendare",D)
item(13001,"Maiden's Circle","World drop or AH",nil,"Get Songstone before spending gold.",true)
item(17045,"Blood of the Martyr","Aurius' Reckoning",D)
item(13968,"Eye of the Beast","General Drakkisath's Demise",U,"Start with the orders from Wyrmthalak in LBRS. Use for 7% spell hit during a 20-second burst.")
item(22268,"Draconic Infused Emblem","General Drakkisath",U,"Especially strong against dragonkin.")
item(19812,"Rune of the Dawn","The Active Agent",D,"Swap in against undead.").special="Anti-undead"
item(12930,"Briarwood Reed","Jed Runewatcher",U,"Best in marsh and swamp areas.").special="Swamp trinket"
item(18468,"Royal Seal of Eldre'Thalas","The Arcanist's Cookbook",M,"21 Arcane damage and 4 mana every 5 sec.")
item(260205,"Highborne Research Tablet","Your Final Reward",nil,"Use against naga and satyrs.").special="Naga and satyrs"
item(22383,"Sageblade","Blacksmithing or AH",nil,"Pair with Therazane's Touch or Obsidian Bauble. A staff can save you the crafting cost.",true)
vendorItem(20070,"Sageclaw","Arathi Basin  •  League of Arathor  •  Exalted")
item(13964,"Witchblade","Darkmaster Gandling",S,"Pair with Tome of the Lost or Obsidian Bauble. Keep it for a Scroll of Wit.")
item(277504,"Scroll of Wit","Mage scrolls",nil,"Use on Witchblade for Wit's Edge.").special="Witchblade upgrade"
item(276632,"Wit's Edge","Witchblade + Scroll of Wit",nil,"Situational AoE option.")
item(18396,"Mind Carver","West: Prince Tortheldrin",M)
item(274647,"Farraki Kris","Sergeant Bly","Zul'Farrak","Keep Revelation until you can replace the full setup.")
item(13937,"Headmaster's Charge","Darkmaster Gandling",S,"A dungeon option with a party Intellect buff.")
item(22335,"Lord Valthalak's Staff of Command","Lord Valthalak • Tier 0.5 summon",U,"Join a group summoning him in The Beast's room.")
vendorItem(20069,"Ironbark Staff","Arathi Basin  •  League of Arathor  •  Exalted",nil,"2% crit. A strong staff if already Exalted. Try Gandling before starting the grind.")
item(18534,"Rod of the Ogre Magi","North: tribute chest",M)
item(944,"Elemental Mage Staff","World drop or AH",nil,"School damage only benefits Frost and Fire.",true)
vendorItem(19102,"Crackling Staff","Alterac Valley  •  Stormpike Guard  •  Revered")
vendorItem(19315,"Therazane's Touch",av,nil,"Flexible across specs.")
item(18316,"Obsidian Bauble","East: Pusillin",M,"A quick alternative to grinding Alterac Valley.")
item(22253,"Tome of the Lost","General Drakkisath",U,"18 spell power. Drakkisath also drops Draconic Infused Emblem.")
vendorItem(19308,"Tome of Arcane Domination",av)
vendorItem(19310,"Tome of the Ice Lord",av)
vendorItem(19311,"Tome of Fiery Arcana",av)
item(13938,"Bonecreeper Stylus","Darkmaster Gandling",S)
item(18761,"Oblivion's Touch","Death Knight Darkreaver",S,"Requires a class quest summon.")
item(249385,"Brilliant Wand","Enchanting only  •  Binds on pickup",nil,"For a dungeon wand, try Baron Rivendare in Stratholme.")
item(22408,"Ritssyn's Wand of Bad Mojo","Baron Rivendare",D,"Matches Bonecreeper Stylus at 11 spell power. Trades Intellect for Stamina.")
item(287036,"Satyr's Touch","Trash or AH","Blackmaw Hold","Keep for hit and Stamina.",true)
item(942,"Freezing Band","World drop or AH",nil,"Frost damage only.",true)
item(19108,"Wand of Biting Cold","Alterac Valley  •  Hero of the Stormpike",nil,"One-time Alliance reward. Check your quest log for Korrak the Bloodrager.")
item(20036,"Fire Ruby","Destroy Morphaz","Sunken Temple","Shares a reward choice with Arcane Crystal Pendant.")
vendorItem(19086,"Stormpike Sage's Cloak","Alterac Valley  •  Stormpike Guard  •  Honored")
vendorItem(19098,"Stormpike Sage's Pendant","Alterac Valley  •  Stormpike Guard  •  Honored")
vendorItem(19094,"Stormpike Cloth Girdle","Alterac Valley  •  Stormpike Guard  •  Honored")
-- Phase 1 targets stay separate so raid loot never crowds out dungeon options.
item(278495,"King's Covenant","Phase 1  •  Source unconfirmed",nil,"Use Nacreous Shell Necklace from Cannon Master Willey until the source is confirmed.")
item(278539,"Astral Veil","Time-Lost Battalion • Vaelorian",H)
item(278210,"Moonwake Bands","Bandalar, Summit Guardian",H)
item(278389,"Wildweave Pants","Tracker Stillwind",H,"Wear these with the other five Manaflare pieces to keep the Arcane Power bonus.")
item(278395,"Band of the Bound Wyrm","Nythus the Dreambound",H)
item(278304,"Prism of Duality","Anara Chillwind",H,"Pair with Draconic Infused Emblem. The Prism's damage effect triples against elves.")
item(17067,"Ancient Cornerstone Grimoire","Onyxia",O)
item(278226,"Wand of Forgotten Wails","Old Gloomlurker",H)

item(279047,"Black Court Bindings","Onyxia",O)
item(278659,"Webwoven Sash","Khalith the Dreadspinner","Barrow Deeps")
-- Alliance alternatives checked against the three Forever mage lists. The
-- catalog is shared by slots, dungeon lists, search and tooltip matching.
local T="Shaper's Terrace"
item(18720,"Shroud of the Nathrezim","Balnazzar",L)
item(10248,"Master's Bracers","World drop",nil,"Only consider the Fiery Wrath suffix. Compare its tooltip.",true).variant=true
item(18408,"Inferno Gloves",craft,nil,"Fire damage.",true)
item(3075,"Eye of Flame","World drop or AH",nil,"Fire damage.",true)
item(10033,"Red Mageweave Headband",craft,nil,nil,true)
item(270099,"Magister Cowl","Divino-matic Rod","Zul'Farrak","Not part of Magister's Regalia.")
item(19059,"Argent Shoulders",craft,nil,nil,true)
item(22412,"Thuzadin Mantle","Baron Rivendare",D)
item(17732,"Rotgrip Mantle","Rotgrip","Maraudon")
item(13185,"Sunderseer Mantle","Crystal Fang",B)
item(13867,"Runecloth Shoulders",craft,nil,nil,true)
item(18385,"Robe of Everlasting Night","West • Immol'thar",M)
item(11924,"Robes of the Royal Crown","Emperor Dagran Thaurissan",R)
item(254123,"Runecloth Cuffs",craft,nil,nil,true)
item(11962,"Manacle Cuffs","The Love Potion",R)
item(287018,"Compound Gloves","Trash or AH","Alcaz Prison",nil,true)
item(13863,"Runecloth Gloves",craft,nil,nil,true)
vendorItem(22752,"Sentinel's Silk Leggings","Warsong Gulch  •  Silverwing Sentinels  •  Exalted")
item(280025,"Leggings of Curation","Nanaya",T)
item(270127,"Incanter's Pantaloons","East • Pusillin and the Elder Azj'Tordin",M)
item(10009,"Red Mageweave Pants",craft,nil,nil,true)
item(13865,"Runecloth Pants",craft,nil,nil,true)
item(11822,"Omnicast Boots","Golem Lord Argelmach",R)
item(22311,"Ironweave Boots","The Beast",U)
item(254129,"Ghostweave Boots",craft,nil,nil,true)
item(12929,"Emberfury Talisman","Pyroguard Emberseer",U)
item(20037,"Arcane Crystal Pendant","Destroy Morphaz","Sunken Temple","16 spell power. Shares a reward choice with Fire Ruby.")
item(22149,"Beads of Ogre Mojo","Falrin's Vendetta",M)
item(12926,"Flaming Band","Pyroguard Emberseer",U)
item(275738,"Jereman's Bauble","Mount Hyjal • Return to Jereman")
item(13213,"Smolderweb's Eye","Mother Smolderweb",B)
item(270276,"Cleansed Vilebranch Icon","Hinterlands • Saving Sharpbeak",nil,"For forests and grasslands.")
item(219345,"Infernal Lasso","Brought to Heel")
item(274615,"Heart of the Primeval","Primeval Elemental","The Drowned City")
item(269741,"Scented Runewood Brooch","Open Season",nil,"Against furbolgs.")
item(280082,"Staff of Sorrow","Mopes","Blackmaw Hold","Useful while short on hit. Compare both hands before switching.")
item(280023,"Nanaya's Control Spire","Nanaya",T)
item(18353,"Stoneflower Staff","West • Tendris Warpwood",M)
item(287034,"Grove Subjugator's Blade","Random drop or AH","Blackmaw Hold",nil,true)
vendorItem(271928,"Clever Expeditionary's Spellblade","Darkspear Islands • Theramore Expeditionary Force • Revered")
item(11904,"Spirit of Aquementas","Un'Goro • It's Dangerous to Go Alone")
item(22329,"Scepter of Interminable Focus","Jarien and Sothos • Tier 0.5 summon",L)
item(221344,"Personal Spellbook","Mage quest • A Lesson in Literacy")
item(275837,"Felflick's Fire Flicker","Mount Hyjal • A Revenge Now Bitter")
item(11748,"Pyric Caduceus","Pyromancer Loregrain",R)
item(11782,"Boreal Mantle","Warder Stilgiss",R)
item(14340,"Freezing Lich Robes","Ras Frostwhisper",S)
item(18307,"Riptide Shoes","East • Hydrospawn",M)

-- Dungeon shortlists assume level 60-62 targets and full Precision.
-- Favor standalone damage, crit and sustain without assigning value to extra hit.
slot("One-hand",16,{22383,13964,20070},{22383,18396,13964})
slot("Staff",16,{20069,13937,18534},{19102,13937,20069})
slot("Off-hand",17,{19315,18316,22253},{19315,19308,18316},17067)
slot("Wand",18,{13938,22408,18761},{287036,13938,22408},278226)
slot("Ring",11,{12543,22433,13001},{19325,272406,13345},278395)
slot("Trinket",13,{22268,272438,18468},{274445,272438,13968},278304)
slot("Head",1,{22267,18727,226935},{272725,226935,22267},280455)
slot("Neck",2,{20037,22149,12929},{274969,22403,19098},278495)
slot("Shoulders",3,{19050,19059,18681},{272724,226936,18681},280454)
slot("Back",15,{272411,11623,15421},{272699,272411,272698},278539)
slot("Chest",5,{14152,18385,13314},{272722,14152,226932},280450)
slot("Wrists",9,{19595,18497,254123},{272702,226929,18497},278210)
slot("Hands",10,{13253,14146,226930},{272703,226930,13253},280451)
slot("Waist",6,{18405,272393,226934},{272700,226934,19094})
slot("Legs",7,{13170,22752,226933},{272723,226933,16687},278389)
slot("Feet",8,{226931,11822,18102},{272701,226931,22231},280452)
for _,s in ipairs(G.slots) do
    for _,id in ipairs(s.PvP) do
        if items[id].epic then items[items[id].epic].slot=s end
    end
    if s.name=="Ring" or s.name=="Trinket" then s.pair=true end
end
-- The shared shortlist and school-specific options are always visible together.
-- Keep niche picks separate, so a school-only weapon cannot retire a general one.
local extra={
    PvE={[19308]=1,[944]=1,[19311]=1,[19310]=1,[19108]=1,[3075]=3,[18408]=3,
         [276632]=3,[18720]=2},
    PvP={[944]=1,[19311]=1,[19310]=1,[19108]=2,[942]=3}
}
function G.extraRank(id,mode) return extra[mode] and extra[mode][id] end
-- One-time Alliance rewards. A completed quest and a missing item mean
-- another run cannot award it again, even when the item still ranks highly.
local questRewards={
    [19108]={8271,7202},[18468]=7500,[12543]=4363,[13968]=5102,[15421]=5944,[17045]=5125,[19812]=5213,
    [11962]=4201,[270127]=7441,[270099]=2768,[20036]=8253,[20037]=8253,
    [275738]=99670,[275837]=96322,[11904]=3962,[219345]=81919,[269741]=91696,
    [221344]=82084,[260205]=89053,[22149]=8949,[270276]=2994,[279833]=95264
}
for id,q in pairs(questRewards) do items[id].rewardQuest=q end
local otherRaid={[279047]=true,[278659]=true,[280453]=true}
function G.raidTarget(i) return i.slot and (i.slot.raid==i.id or otherRaid[i.id]) end
local function pool(n,ids)
    local s=G.slots[n]
    s.pool=ids
    for _,id in ipairs(ids) do items[id].slot=s end
end
pool(1,{22383,20070,276632,13964,18396,271928,287034,274647})
pool(2,{944,20069,13937,22335,18534,280023,280082,18353,19102})
pool(3,{19315,18316,22253,11904,22329,19308,19310,19311,221344})
pool(4,{13938,18761,249385,22408,287036,19108,275837,11748})
pool(5,{272406,12543,22339,22433,275738,13345,17045,13001,19325,942,12926})
pool(6,{22268,13968,272438,13213,19812,12930,18468,270276,260205,20036,219345,274615,269741})
pool(7,{226935,22267,18727,280072,3075,10033,270099})
pool(8,{22403,12103,279833,20037,12929,22149,19098,274969})
pool(9,{226936,19050,18681,13374,18720,22412,13185,17732,19059,11782,13867})
pool(10,{272411,11623,15421,19086,272698,272699})
pool(11,{14152,280057,13314,226932,18385,11924,14340})
pool(12,{279047,226929,19595,18497,11962,254123,10248})
pool(13,{226930,14146,13253,18408,287018,13863})
pool(14,{278659,18405,11662,272393,226934,19094})
pool(15,{226933,16687,13170,22752,280025,270127,10009,13865,280453})
pool(16,{226931,22231,18102,11822,22311,18307,254129})
for id in pairs(otherRaid) do
    items[id].phase=true
end
-- Artisan's Tier shares the raid set, but is a separate, lower-level item.
-- Owning one must never mark the corresponding Warden hand-in complete.
local function artisan(id,raidID,pattern)
    local reward=items[raidID]
    local i=item(id,reward.name,"Tailoring 300 or AH",nil,pattern,true)
    i.raidVersion,i.slot=raidID,reward.slot
    reward.crafted=id
    G.set[id]=G.set[raidID]
    table.insert(i.slot.pool,id)
    table.insert(G.artisan,id)
end
artisan(273904,280453,"Pattern requires Friendly with Guardians of Hyjal and the quest Friendly Advice.")
artisan(273905,280451,"Pattern requires Guardians of Hyjal reputation and the Gloves specialization.")
artisan(273906,280454,"Pattern requires Guardians of Hyjal reputation and the Shoulders specialization.")
artisan(273907,280452,"Pattern requires Guardians of Hyjal reputation and the Boots specialization.")
for _,id in ipairs(G.tier) do
    local i=items[id]
    i.slot=items[i.reward].slot
    i.slot.base=id
end
for _,id in ipairs({3075,18408,10248,12926,20036,19311,11748,279047}) do items[id].school="Fire" end
for _,id in ipairs({11782,14340,942,19108,19310,18307}) do items[id].school="Frost" end
items[19308].school="Arcane"
items[18468].school="Arcane"
items[944].school="Fire / Frost"
G.schoolIcons={Arcane="Spell_Arcane_Arcane01",Fire="Spell_Fire_FlameBolt",Frost="Spell_Frost_FrostBolt02"}
function G.schoolTag(i)
    if not i.school then return "" end
    return (i.school:gsub("%a+",function(name)
        return "|TInterface\\Icons\\"..G.schoolIcons[name]..":15:15:0:0|t "..name
    end)).."  •  "
end
-- Base spell power from the Forever tooltips, December 13. School-specific
-- bonuses are compared only for the applicable school. No enchants or procs.
local power={
    [22383]=94,[20070]=88,[13964]=72,[276632]=74,[18396]=72,[271928]=72,[287034]=68,[274647]=54,
    [20069]=88,[13937]=90,[22335]=72,[18534]=72,[280023]=72,[280082]=66,[18353]=70,[19102]=74,
    [19315]=29,[18316]=15,[22253]=18,[11904]=21,[22329]=0,[221344]=16,[17067]=20,
    [944]={Fire=100,Frost=100,["Fire / Frost"]=100},[19308]={Arcane=31},[19310]={Frost=31},[19311]={Fire=37}
}
function G.power(id,school)
    local v=power[id]
    if type(v)=="table" then return school and v[school] or nil end
    return v
end

-- NPC IDs match the unit GUID. Model display IDs are only for portraits.
-- Direct boss drops only. Quest rewards and shared trash stay in the journal.
encounter(9319,9212,"Houndmaster Grebmar",11623)
encounter(9030,11538,"Ok'thor the Breaker",11662)
encounter(9024,8762,"Pyromancer Loregrain",11748)
encounter(9041,9089,"Warder Stilgiss",11782)
encounter(8983,8759,"Golem Lord Argelmach",11822)
encounter(9019,8807,"Emperor Dagran Thaurissan",11924)
encounter(14354,7552,"Pusillin",18316)
encounter(13280,5489,"Hydrospawn",18307)
encounter(247206,130432,"Impaan the Imprisoner",280057)
encounter(247231,131644,"Unbound Spirit",280072)
encounter(247412,130499,"Mopes",280082)
encounter(9196,11565,"Highlord Omokk",13170)
encounter(9237,9733,"War Master Voone",22231)
encounter(10596,9929,"Mother Smolderweb",13213)
encounter(10376,9755,"Crystal Fang",13185)
encounter(9736,9738,"Quartermaster Zigris",13253)
encounter(14326,11561,"Guard Mol'dar",18497)
encounter(14321,11561,"Guard Fengus",18497)
encounter(14323,11561,"Guard Slip'kik",18497)
encounter(11489,14383,"Tendris Warpwood",18353)
encounter(11496,14173,"Immol'thar",18385)
encounter(11486,11256,"Prince Tortheldrin",18396)
encounter(14516,14591,"Death Knight Darkreaver",18761)
encounter(10508,7919,"Ras Frostwhisper",13314,16689,14340)
encounter(10505,11069,"Instructor Malicia",18681)
encounter(11261,10901,"Doctor Theolen Krastinov",16684,18681)
encounter(10901,11492,"Lorekeeper Polkelt",18681)
encounter(10507,10433,"The Ravenian",18681)
encounter(10504,11072,"Lord Alexei Barov",18681)
encounter(10502,11835,"Lady Illucia Barov",18681)
encounter(1853,11070,"Darkmaster Gandling",13937,16686,22433,13938,13964)
encounter(10558,10482,"Hearthsinger Forresten",16682)
encounter(10997,10674,"Cannon Master Willey",22403)
encounter(10813,10691,"Balnazzar",12103,18720)
encounter(16102,nil,"Sothos",22329)
encounter(16101,16018,"Jarien",22329)
encounter(10435,10433,"Magistrate Barthilas",18727)
encounter(10439,12818,"Ramstein the Gorger",13374)
encounter(10440,10729,"Baron Rivendare",22412,13345,22408,16687)
encounter(9816,143803,"Pyroguard Emberseer",12929,12926)
encounter(10509,9686,"Jed Runewatcher",12930)
encounter(10429,9778,"Warchief Rend Blackhand",18102)
encounter(10430,10193,"The Beast",22311)
encounter(10363,10115,"General Drakkisath",22267,22268,22253,16688)
encounter(16042,14308,"Lord Valthalak",22335,22339)

-- Passive Equip lines in the Forever item tooltips. The live total already
-- accounts for set bonuses, talents and temporary effects, never add them here.
G.raidHit={
    [11662]=1,[12103]=1.3,[13213]=1,[13374]=1,[16687]=0.9,[19325]=1,
    [22231]=1,[22267]=1,[22311]=1,[22329]=0.5,[22335]=1,[22339]=1,
    [22383]=1,[22403]=1,[226930]=1,[226933]=1,[272406]=1,[272411]=1,
    [273905]=0.9,[273906]=0.9,[278304]=1.2,[278210]=1,[278389]=1.5,[278395]=1.3,[278495]=0.6,
    [278539]=1.1,[278659]=1,[279047]=1,[280057]=1.8,[280082]=1.5,[280450]=1.1,
    [280451]=1,[280454]=1,[287018]=1,[287036]=0.5,
}

-- Weapon crit helps explain why a lower spell power weapon can rank higher.
G.weaponCrit={[20069]=2,[20070]=1,[18534]=1,[18353]=1,[287034]=1,[18316]=0.5,[22329]=1}

-- Phase 1 endgame tags are for loot, never prerequisites for the first raid.
for _,id in ipairs({280455,278495,280454,278539,280450,278210,280451,18405,278389,
                    280452,272406,278395,22268,278304,22383,17067,278226}) do
    items[id].raidBiS=true
end
-- Arcane against level 63 bosses, without requiring raid loot. Ordered
-- per equipment position, with a modest preference for hit among comparable
-- items. Stable ranks avoid reordering the list during trinket procs.
-- The six Sorcerer slots are the long-term set target. Rank alternatives
-- by performance, usage and access. Gandling offers both practical weapons
-- in one run, while Ironbark needs Arathi Basin Exalted. Slot 16 covers both.
G.raidPicks={
    [16]={22383,13937,13964,22335,20069,20070,280082,18534,280023,18396,18353,276632,19102,271928,287034},
    [17]={19315,22253,18316,11904,19308,221344,22329},
    [18]={13938,22408,18761,249385,287036,275837},
    [11]={272406,12543,22339,22433,275738,13001,17045,13345},
    [13]={22268,13968,272438,260205,18468,13213,12930,19812,270276},
    [1]={226935,22267,18727,280072,10033},
    [2]={22403,12103,20037,22149,12929,279833},
    [3]={226936,19050,18681,13374,19059,22412,18720,13185},
    [15]={272411,11623,15421,19086},
    [5]={14152,280057,18385,13314,226932,11924},
    [9]={226929,19595,18497,254123,11962},
    [10]={226930,14146,13253,287018,13863},
    [6]={18405,272393,11662,226934,19094},
    [7]={226933,13170,22752,280025,270127,13865},
    [8]={226931,22231,11822,18102,22311,254129},
}
-- Unconditional spell power only, from the Forever equip effects. Leave
-- unknown or conditional effects out of the six-piece swap calculation.
G.armorPower={
    [226935]=21,[22267]=33,[18727]=30,[10033]=19,
    [226936]=7,[19050]=17,[19059]=25,[18681]=20,[18720]=7,[22412]=15,[13185]=8,
    [226932]=16,[14152]=40,[280057]=21,[18385]=27,[13314]=23,[11924]=18,
    [226929]=7,[19595]=22,[18497]=12,[254123]=11,[11962]=7,
    [226930]=12,[13253]=23,[14146]=9,[287018]=11,[13863]=12,
    [226934]=11,[18405]=20,[272393]=19,[11662]=12,[19094]=18,
    [226933]=19,[13170]=30,[22752]=28,[280025]=22,[270127]=14,[13865]=14,
    [226931]=21,[22231]=4,[11822]=20,[18102]=18,[254129]=16,
}

-- Arcane raid usage (generated by tools/refresh_raid_usage.py)
G.raidUsage={
    topDate="2026-12-13",topCount=195,hyjalChecked="2026-12-15",hyjalCount=5195,
    top={
        [12103]=6,[12543]=40,[13170]=2,[13253]=2,[13314]=4,[13937]=15,
        [13938]=80,[13964]=15,[13968]=69,[14152]=82,[16682]=2,[16683]=1,
        [16684]=2,[16687]=4,[18316]=21,[18405]=16,[18720]=3,[18727]=4,
        [18761]=3,[19315]=26,[22149]=3,[22231]=4,[22253]=14,[22267]=18,
        [22268]=72,[22339]=14,[22383]=40,[22403]=87,[22408]=11,[22412]=3,
        [226929]=97,[226930]=96,[226931]=91,[226932]=8,[226933]=92,[226934]=28,
        [226935]=75,[226936]=91,[272393]=42,[272406]=94,[272411]=99,[272438]=26,
    },
    hyjal={
        [11623]=1.3,[11662]=12.7,[11822]=6.5,[12103]=11.9,[12543]=76.9,[13170]=10.9,
        [13253]=4.6,[13938]=71.5,[13964]=21.4,[13968]=63.6,[14152]=61.5,[16683]=6.0,
        [16684]=9.6,[16687]=11.9,[16689]=8.8,[18316]=11.4,[18681]=7.9,[18727]=7.9,
        [19315]=17.1,[20037]=8.5,[22231]=12.5,[22253]=20.0,[22267]=39.9,[22268]=58.8,
        [22335]=17.1,[22339]=19.3,[22383]=20.3,[22403]=76.4,[22408]=17.3,[226929]=93.5,
        [226930]=87.8,[226931]=70.0,[226932]=8.7,[226933]=70.2,[226934]=41.8,[226935]=47.2,
        [226936]=68.6,[272393]=32.3,[272406]=88.5,[272411]=100.0,[272438]=31.0,[272747]=1.9,
        [280057]=16.6,
    },
}
-- End raid usage
end
