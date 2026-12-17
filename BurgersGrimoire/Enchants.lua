-- WoW Forever 1.60.1 Phase 1 BiS enchants, armor kits, arcanums and scopes across all 9 classes / 22 roles.
local _,G=...

local ENCHANT_ICON="Interface\\Icons\\INV_Enchant_FormulaGood_01"
local slotOrder={16,17,18,1,2,15,5,9,10,7,8,3}
local slotLabels={
    [1]="Head",[2]="Neck",[3]="Shoulders",[5]="Chest",[7]="Legs",[8]="Feet",
    [9]="Wrists",[10]="Hands",[15]="Back",[16]="Main weapon",[17]="Off-hand",[18]="Ranged",
}

local extraReagents={
    [2775]="Silver Ore",[6048]="Shadow Protection Potion",[7075]="Core of Earth",[7077]="Heart of Fire",
    [7079]="Globe of Water",[7081]="Breath of Wind",[7909]="Aquamarine",[7972]="Ichor of Undeath",
    [8153]="Wildvine",[8411]="Lung Juice Cocktail",[8831]="Purple Lotus",[10940]="Strange Dust",
    [11082]="Greater Astral Essence",[11083]="Soul Dust",[11084]="Large Glimmering Shard",
    [11135]="Greater Mystic Essence",[11137]="Vision Dust",[11174]="Lesser Nether Essence",
    [11175]="Greater Nether Essence",[11176]="Dream Dust",[11177]="Small Radiant Shard",
    [11178]="Large Radiant Shard",[11563]="Crystal Force",[11733]="Libram of Constitution",
    [11737]="Libram of Voracity",[11754]="Black Diamond",[11951]="Whipper Root Tuber",
    [11952]="Night Dragon's Breath",[12735]="Frayed Abomination Stitching",[12938]="Blood of Heroes",
    [13180]="Stratholme Holy Water",[16202]="Lesser Eternal Essence",[16206]="Arcanite Rod",
    [16207]="Runed Arcanite Rod",[18332]="Libram of Rapidity",[18333]="Libram of Focus",
    [18335]="Pristine Black Diamond",[248819]="Fel Crystal",[249274]="Stranglevine",
    [249391]="Pyrite",[249399]="Frilled Lichen",[249424]="Rosecap",[249425]="Bauxite",
}
local bopReagents={
    [8411]="Blasted Lands quest (Bloodmage Drazial)  •  Binds on pickup",
    [11563]="Un'Goro Crater power crystals  •  Binds on pickup",
    [11951]="Felwood cleansed whipper roots  •  Binds on pickup",
    [11952]="Felwood cleansed night dragons  •  Binds on pickup",
    [12735]="Stratholme Undead  •  Binds on pickup",
    [12753]="Scholomance  •  Binds on pickup",
    [12938]="Eastern & Western Plaguelands  •  Binds on pickup",
    [13180]="Stratholme supply crates  •  Binds on pickup",
    [16207]="Enchanting 290  •  Binds on pickup",
}

-- Permanent enchant IDs from Forever 1.60.1.71427 SpellEffect (effect 53).
-- Item links carry these IDs even when the localized tooltip is unavailable.
local catalog={
    -- AH-buyable self-usable kits & scopes (no Enchanting needed)
    mysticKit={
        enchant=8492,name="Mystic Rugged Armor Kit",bonus="+6 Spell Power, +40 Armor",kind="kit",item=252487,buyItem=true,
        where="Leatherworking  •  Buy on AH and right-click to apply",
        note="Works on Chest, Legs, Hands and Feet (item level 35+). No Enchanting needed.",
    },
    forceKit={
        enchant=8491,name="Forceful Rugged Armor Kit",bonus="+10 Attack Power, +40 Armor",kind="kit",item=252488,buyItem=true,
        where="Leatherworking  •  Buy on AH and right-click to apply",
        note="Works on Chest, Legs, Hands and Feet (item level 35+). No Enchanting needed.",
    },
    ruggedKit={
        enchant=8490,name="Rugged Armor Kit",bonus="+5 Stamina, +40 Armor",kind="kit",item=15564,buyItem=true,
        where="Leatherworking  •  Buy on AH and right-click to apply",
        note="Buffed in Forever (+5 Stamina and +40 Armor). Budget tank alternative to Wild Leather Armor Kit.",
    },
    wildKit={
        enchant=8719,name="Wild Leather Armor Kit",bonus="+4 Defense, +10 Stamina",kind="kit",item=279258,buyItem=true,
        where="Leatherworking 300  •  Buy on AH and right-click to apply",
        note="Top defensive kit for Chest, Legs, Hands and Feet (item level 45+). No Enchanting needed.",
    },
    saftScope={
        enchant=8720,name="SAF-T Ultra Precision Scope",bonus="+2% Ranged Crit",kind="kit",item=279272,buyItem=true,
        where="Engineering 300  •  Buy on AH and right-click to apply",
        note="Permanent bow, gun or crossbow scope. Usable without Engineering.",
    },
    sniperScope={
        enchant=664,name="Sniper Scope",bonus="+7 Ranged Damage",kind="kit",item=10548,buyItem=true,
        where="Engineering  •  Buy on AH and right-click to apply",
        note="Adds flat damage to bows, guns and crossbows.",
    },

    -- AH-buyable attachments applied by a Blacksmith via trade window
    thoriumSpike={
        enchant=1704,name="Thorium Shield Spike",bonus="20-30 block damage",kind="bs",item=12645,buyItem=true,
        where="Blacksmithing 250  •  Buy on AH, attach via trade window",
        note="Strong AoE and dungeon threat on shields. Requires a Blacksmith to attach.",
    },
    counterweight={
        enchant=34,name="Iron Counterweight",bonus="+3% 2H Attack Speed",kind="bs",item=6043,buyItem=true,
        where="Blacksmithing 165  •  Buy on AH, attach via trade window",
        note="Works on two-handed swords, maces, axes and polearms. Budget speed option.",
    },

    -- Dire Maul & Burning Steppes Libram turn-ins (Head & Legs)
    arcanumFocus={
        enchant=2544,name="Arcanum of Focus",bonus="+8 Spell Power & Healing",kind="libram",item=18330,pin="dm",
        where="Lorekeeper Lydros  •  Dire Maul Library (West/North)",
        note="Repeatable Libram of Focus turn-in. Applies to Head or Legs.",
        parts={{18333,1},{18335,1},{14344,4},{12753,2}},
    },
    arcanumRapidity={
        enchant=2543,name="Arcanum of Rapidity",bonus="+1% Haste",kind="libram",item=18329,pin="dm",
        where="Lorekeeper Lydros  •  Dire Maul Library (West/North)",
        note="Repeatable Libram of Rapidity turn-in. Applies to Head or Legs.",
        parts={{18332,1},{18335,1},{14344,2},{12938,2}},
    },
    voracityStr={
        enchant=1506,name="Lesser Arcanum of Voracity",bonus="+8 Strength",kind="libram",item=11645,pin="flame",fee=30,
        where="Mathredis Firestar  •  Flame Crest, Burning Steppes",
        note="Choose Strength when turning in Libram of Voracity (30g fee).",
        parts={{11737,1},{11754,1},{11951,4},{11563,4}},
    },
    voracityStam={
        enchant=1507,name="Lesser Arcanum of Voracity",bonus="+8 Stamina",kind="libram",item=11646,pin="flame",fee=30,
        where="Mathredis Firestar  •  Flame Crest, Burning Steppes",
        note="Choose Stamina when turning in Libram of Voracity (30g fee).",
        parts={{11737,1},{11754,1},{11951,4},{11563,4}},
    },
    voracityAgi={
        enchant=1508,name="Lesser Arcanum of Voracity",bonus="+8 Agility",kind="libram",item=11647,pin="flame",fee=30,
        where="Mathredis Firestar  •  Flame Crest, Burning Steppes",
        note="Choose Agility when turning in Libram of Voracity (30g fee).",
        parts={{11737,1},{11754,1},{11951,4},{11563,4}},
    },
    voracitySpi={
        enchant=1510,name="Lesser Arcanum of Voracity",bonus="+8 Spirit",kind="libram",item=11649,pin="flame",fee=30,
        where="Mathredis Firestar  •  Flame Crest, Burning Steppes",
        note="Choose Spirit when turning in Libram of Voracity (30g fee).",
        parts={{11737,1},{11754,1},{11951,4},{11563,4}},
    },
    constitution={
        enchant=1503,name="Lesser Arcanum of Constitution",bonus="+150 Health",kind="libram",item=11642,pin="flame",fee=30,
        where="Mathredis Firestar  •  Flame Crest, Burning Steppes",
        note="Buffed to +150 Health in Forever. Turn in Libram of Constitution (30g fee).",
        parts={{11733,1},{11754,1},{8411,1},{11952,4}},
    },

    -- Argent Dawn shoulder mantles
    chromaticMantle={
        enchant=2488,name="Chromatic Mantle of the Dawn",bonus="+5 All Resistances",kind="mantle",item=18182,pin="ad",
        where="Quartermaster Miranda Breechlock  •  Argent Dawn Exalted",
        note="Only all-round shoulder enchant available in Phase 1. Optional for non-tanks.",
    },
    natureMantle={
        enchant=2486,name="Nature Mantle of the Dawn",bonus="+5 Nature Resistance",kind="mantle",item=18172,pin="ad",
        where="Quartermaster Miranda Breechlock  •  Argent Dawn Revered",
        note="Cheaper Revered option before Exalted.",
    },
    shadowMantle={
        enchant=2487,name="Shadow Mantle of the Dawn",bonus="+5 Shadow Resistance",kind="mantle",item=18173,pin="ad",
        where="Quartermaster Miranda Breechlock  •  Argent Dawn Revered",
        note="Cheaper Revered option for Hyjal/Shadow encounters.",
    },

    -- WoW Forever Commerce Vendor Enchanting formulas (BoP — Alynsia / Beneris)
    revelation={
        enchant=8217,name="Weapon - Revelation",bonus="Chance to guarantee a spell crit",kind="commerce",skill=140,item=249481,pin="commerce",
        note="A non-periodic spell that fails to crit can guarantee a crit on your next non-periodic spell. Higher crit reduces the proc chance.",
        parts={{11083,8},{11084,6},{11082,2},{249409,2},{249410,4}},
    },
    insight={
        enchant=8216,name="Weapon - Insight",bonus="Chance to double Spirit for 10 seconds",kind="commerce",skill=140,item=249479,pin="commerce",
        note="Spell casts can double Spirit for 10 seconds to help regenerate mana.",
        parts={{10940,10},{11084,4},{11082,4},{249391,4},{249399,4}},
    },
    recovery={
        enchant=8721,name="Weapon - Recovery",bonus="Heal 5% of maximum health",kind="commerce",skill=140,item=249480,pin="commerce",
        note="Triggers when an enemy dodges or parries your attack. 10 second cooldown.",
        parts={{11083,6},{11084,4},{11082,6},{249391,4},{2775,4}},
    },
    neckSP={
        enchant=8218,name="Necklace - Spell Power",bonus="+6 Spell Power",kind="commerce",skill=210,rep="Friendly",item=249502,pin="commerce",
        parts={{11175,5},{11178,2},{11176,8},{249409,2},{249430,2}},
    },
    neckHeal={
        enchant=8219,name="Necklace - Healing Power",bonus="+11 Healing, +4 Spell Power",kind="commerce",skill=210,rep="Friendly",item=249503,pin="commerce",
        parts={{11175,3},{11178,2},{11176,4},{249391,4},{249424,4}},
    },
    neckStr={
        enchant=856,name="Necklace - Strength",bonus="+5 Strength",kind="commerce",skill=210,rep="Friendly",item=249496,pin="commerce",
        parts={{11175,4},{11178,2},{11176,10},{249410,4},{249425,4}},
    },
    neckAgi={
        enchant=904,name="Necklace - Agility",bonus="+5 Agility",kind="commerce",skill=210,rep="Friendly",item=249504,pin="commerce",
        parts={{11175,2},{11178,2},{11176,6},{249410,4},{249430,2}},
    },
    neckDef={
        enchant=925,name="Necklace - Deflection",bonus="+5 Defense",kind="commerce",skill=210,rep="Friendly",item=249505,pin="commerce",
        parts={{11175,8},{11178,2},{11176,2},{249409,2},{249430,2}},
    },
    bootsSpeed={
        enchant=8737,name="Boots - Speed",bonus="+8% Movement Speed",kind="commerce",skill=280,rep="Honored",item=289560,pin="commerce",
        note="Doubles Classic Minor Speed (+4% -> +8%). Does not stack with Paladin Pursuit of Justice.",
        parts={{11178,2},{11176,8},{11175,2},{12361,1}},
    },
    spellblasting={
        enchant=7662,name="2H Weapon - Spellblasting",bonus="+65 Spell Power",kind="commerce",skill=300,rep="Honored",rod=true,item=274394,pin="commerce",
        note="Top staff/2H caster enchant in Phase 1. Requires 1 soulbound Blood of Heroes from Plaguelands.",
        parts={{20725,3},{16204,24},{12938,1},{8831,6}},
    },
    mightySP={
        enchant=8211,name="2H Weapon - Mighty Spell Power",bonus="+55 Spell Power",kind="commerce",skill=300,rep="Honored",rod=true,item=249525,pin="commerce",
        note="Alternative 2H caster enchant without Blood of Heroes.",
        parts={{248819,2},{16203,6},{7076,4},{12808,4},{20725,2},{248820,2}},
    },
    mightyHeal={
        enchant=8212,name="2H Weapon - Mighty Healing Power",bonus="+100 Healing, +34 Spell Power",kind="commerce",skill=300,rep="Honored",rod=true,item=249526,pin="commerce",
        note="Highest raw healing throughput on a staff.",
        parts={{248819,4},{16203,6},{249726,4},{249274,4},{20725,4},{248820,4}},
    },
    offInt={
        enchant=7659,name="Off-Hand - Superior Intellect",bonus="+9 Intellect",kind="hyjal",skill=300,rod=true,item=274391,
        parts={{20725,2},{16204,18},{7082,2}},
    },
    offSpirit={
        enchant=7660,name="Off-Hand - Excellent Spirit",bonus="+12 Spirit",kind="hyjal",skill=300,rod=true,item=274392,
        parts={{20725,2},{16204,18},{7080,2}},
    },
    shieldExcellent={
        enchant=7663,name="Shield - Excellent Stamina",bonus="+12 Stamina",kind="hyjal",skill=300,rod=true,item=274395,
        parts={{14344,6},{16204,18},{7076,2}},
    },
    shieldCrit={
        enchant=7664,name="Shield - Critical Strike",bonus="+1% Critical Strike",kind="hyjal",skill=300,rod=true,item=274400,
        parts={{14344,5},{16204,15},{12938,1}},
    },
    offhandWisdom={
        enchant=7661,name="Off-Hand - Wisdom",bonus="+6 Intellect, +5 Spirit",kind="commerce",skill=300,rep="Honored",rod=true,item=274393,pin="commerce",
        note="Confirmed Phase 1 off-hand enchant for casters and healers.",
        parts={{14344,6},{16204,18},{7082,1},{7080,1}},
    },
    bracerSP={
        enchant=7665,name="Bracer - Greater Spellpower",bonus="+16 Spell Power",kind="commerce",skill=300,rep="Honored",rod=true,item=274401,pin="commerce",
        parts={{16203,3},{16204,9},{12808,12},{8831,2}},
    },
    bracerInt={
        enchant=1901,name="Bracer - Superior Intellect",bonus="+9 Intellect",kind="commerce",skill=300,rep="Honored",item=249538,pin="commerce",
        parts={{16203,10}},
    },
    bracerDef={
        enchant=8214,name="Bracer - Superior Deflection",bonus="+9 Defense",kind="commerce",skill=300,rep="Honored",item=249539,pin="commerce",
        parts={{14344,3}},
    },
    glovesArcane={
        enchant=7647,name="Gloves - Arcane Power",bonus="+20 Arcane Damage",kind="commerce",skill=300,rep="Honored",rod=true,item=249534,pin="commerce",
        note="Requires 1 soulbound Skin of Shadow from Scholomance.",
        parts={{20725,2},{14344,5},{12753,1}},
    },
    glovesNature={
        enchant=8213,name="Gloves - Natural Power",bonus="+20 Nature Damage",kind="commerce",skill=300,rep="Honored",rod=true,item=249535,pin="commerce",
        parts={{20725,2},{14344,5},{248822,4}},
    },
    glovesHoly={
        enchant=7646,name="Gloves - Holy Power",bonus="+20 Holy Damage",kind="commerce",skill=300,rep="Honored",rod=true,item=249536,pin="commerce",
        note="Requires Stratholme Holy Water and 1 Frayed Abomination Stitching.",
        parts={{20725,2},{14344,5},{13180,2},{12735,1}},
    },
    glovesSupStr={
        enchant=2563,name="Gloves - Superior Strength",bonus="+15 Strength",kind="commerce",skill=300,rep="Honored",rod=true,item=274398,pin="commerce",
        parts={{20725,4},{16203,8},{7076,2}},
    },
    cloakAgi={
        enchant=7667,name="Cloak - Agility",bonus="+5 Agility",kind="commerce",skill=300,rep="Honored",rod=true,item=274399,pin="commerce",
        parts={{16203,3},{16204,9},{7078,1}},
    },

    -- BoP Reputation, Dungeon Drop & City Vendor Enchanting formulas
    bracerSupAgi={
        enchant=7656,name="Bracer - Superior Agility",bonus="+9 Agility",kind="drop",skill=295,item=249524,pin="strat",
        where="Thuzadin Acolyte  •  Stratholme Undead (5.8% BoP drop)",
        parts={{16204,3},{16203,3},{14344,1}},
    },
    bracerHeal={
        enchant=2566,name="Bracer - Healing Power",bonus="+24 Healing, +8 Spell Power",kind="rep",skill=300,rep="Revered",rod=true,item=19447,pin="ad",
        where="Quartermaster Miranda Breechlock  •  Argent Dawn Revered (BoP)",
        parts={{14344,2},{16204,20},{16203,4},{12803,6}},
    },
    weaponAgi={
        enchant=2564,name="Weapon - Agility",bonus="+15 Agility",kind="rep",skill=290,rep="Honored",rod=true,item=19445,pin="timber",
        where="Meilosh  •  Timbermaw Hold Honored (BoP)",
        parts={{14344,6},{16203,6},{16204,4},{7082,2}},
    },
    weapon2HAgi={
        enchant=2646,name="2H Weapon - Agility",bonus="+25 Agility",kind="rep",skill=290,rep="Friendly",rod=true,item=22392,pin="timber",
        where="Meilosh  •  Timbermaw Hold Friendly (BoP)",
        parts={{14344,10},{16203,6},{16204,14},{7082,4}},
    },
    weaponStr={
        enchant=2563,name="Weapon - Strength",bonus="+15 Strength",kind="rep",skill=290,rep="Friendly",rod=true,item=19444,pin="brd",
        where="Lokhtos Darkbargainer  •  Thorium Brotherhood Friendly (BRD, BoP)",
        parts={{14344,6},{16203,6},{16204,4},{7076,2}},
    },
    shieldGStam={
        enchant=1886,name="Shield - Greater Stamina",bonus="+9 Stamina",kind="drop",skill=265,item=16217,pin="shieldVendor",
        note="Limited-supply vendor formula (BoP).",
        parts={{11176,6}},
    },

    -- BoE Formula drops (buy formula on AH, or ask a 300 Enchanter) & Trainer recipes
    crusader={
        enchant=1900,name="Weapon - Crusader",bonus="+100 Str & heal proc",kind="boe",skill=300,rod=true,item=16252,boeFormula=true,
        where="BoE formula on AH  •  Scarlet Spellbinder (0.24% drop)",
        parts={{14344,4},{12811,2}},
    },
    fiery={
        enchant=803,name="Weapon - Fiery Weapon",bonus="40 Fire damage proc",kind="boe",skill=265,item=11207,boeFormula=true,pin="brd",
        where="BoE formula on AH  •  Pyromancer Loregrain, BRD (18.7% drop)",
        parts={{11177,2},{7078,1}},
    },
    impact2H={
        enchant=1896,name="2H Weapon - Superior Impact",bonus="+9 Weapon Damage (2H)",kind="boe",skill=295,rod=true,item=16247,boeFormula=true,
        where="BoE formula on AH  •  Blackhand Elite, UBRS (4.8% drop)",
        parts={{14344,4},{16204,10}},
    },
    chestStats={
        enchant=1891,name="Chest - Greater Stats",bonus="+4 All Stats",kind="boe",skill=300,rod=true,item=16253,boeFormula=true,
        where="BoE formula on AH  •  Rare level 55+ world drop",
        parts={{14344,4},{16204,15},{16203,10}},
    },
    chestInt={
        enchant=1893,name="Chest - Major Intellect",bonus="+10 Intellect",kind="boe",skill=290,item=16242,boeFormula=true,
        where="BoE formula on AH  •  Scarlet Enchanter, WPL (0.79% drop)",
        note="Reworked from +100 Mana to +10 Intellect in Forever.",
        parts={{16203,3},{14343,1}},
    },
    chestStam={
        enchant=1892,name="Chest - Major Stamina",bonus="+10 Stamina",kind="boe",skill=275,item=16221,boeFormula=true,
        where="BoE formula on AH  •  Blackrock Sorcerer (1.3% drop)",
        note="Reworked from +100 Health to +10 Stamina in Forever.",
        parts={{16204,6},{14343,1}},
    },
    cloakDef={
        enchant=1889,name="Cloak - Superior Defense",bonus="+70 Armor",kind="boe",skill=285,item=16224,boeFormula=true,
        where="BoE formula on AH  •  Gordok Mage-Lord / Lorelae Wintersong",
        parts={{16204,8}},
    },
    cloakRes={
        enchant=1888,name="Cloak - Greater Resistance",bonus="+5 All Resistances",kind="boe",skill=265,item=16216,boeFormula=true,
        where="BoE formula on AH  •  Atal'ai Witch Doctor (2.25% drop)",
        parts={{16202,1},{7077,1},{7075,1},{7079,1},{7081,1},{7972,1}},
    },
    bracerStr={
        enchant=1885,name="Bracer - Superior Strength",bonus="+9 Strength",kind="boe",skill=295,item=16246,boeFormula=true,
        where="BoE formula on AH  •  Deadwind Warlock (0.81% drop)",
        parts={{16204,6},{16203,6}},
    },
    bracerStam={
        enchant=1886,name="Bracer - Superior Stamina",bonus="+9 Stamina",kind="boe",skill=300,item=16251,boeFormula=true,
        where="BoE formula on AH  •  World drop",
        parts={{16204,15}},
    },
    glovesAgi={
        enchant=8206,name="Gloves - Greater Agility",bonus="+10 Agility",kind="boe",skill=270,item=16219,boeFormula=true,
        where="BoE formula on AH  •  World drop",
        note="Buffed to +10 Agility in Forever.",
        parts={{16202,2},{16204,2}},
    },
    glovesStr={
        enchant=8207,name="Gloves - Greater Strength",bonus="+10 Strength",kind="boe",skill=295,item=16244,boeFormula=true,
        where="BoE formula on AH  •  Spirestone Mystic, LBRS (9.1% drop)",
        note="Buffed to +10 Strength in Forever. Budget option before Superior Strength (+15).",
        parts={{16203,4},{16204,4}},
    },
    glovesHaste={
        enchant=931,name="Gloves - Minor Haste",bonus="+1% Attack & Cast Speed",kind="trainer",skill=250,
        where="Enchanting trainer (Artisan — Annora in Uldaman, skill 250)",
        note="Buffed in Forever to increase both attack and casting speed by 1%.",
        parts={{11178,1},{8153,1}},
    },
    bootsAgi={
        enchant=1887,name="Boots - Greater Agility",bonus="+7 Agility",kind="boe",skill=295,item=16245,boeFormula=true,
        where="BoE formula on AH  •  World drop",
        parts={{16203,8}},
    },
    bootsStam={
        enchant=929,name="Boots - Greater Stamina",bonus="+7 Stamina",kind="boe",skill=260,item=16215,boeFormula=true,
        where="BoE formula on AH  •  World drop",
        parts={{11176,6}},
    },
    bootsSpi={
        enchant=851,name="Boots - Spirit",bonus="+5 Spirit",kind="boe",skill=275,item=16220,boeFormula=true,
        where="BoE formula on AH  •  World drop",
        parts={{16203,2},{16202,1}},
    },
    bootsMinorSpeed={
        enchant=911,name="Boots - Minor Speed",bonus="+4% Movement Speed",kind="trainer",skill=225,
        where="Enchanting trainer (skill 225)",
        note="Budget speed option before Boots - Speed (+8% at Honored).",
        parts={{11177,1},{7909,1},{11174,1}},
    },
    shieldBlock={
        enchant=863,name="Shield - Lesser Block",bonus="+2% Block Chance",kind="boe",skill=195,item=11168,boeFormula=true,
        where="BoE formula on AH  •  World drop",
        parts={{11135,1},{11137,1},{11139,1}},
    },
}

local function merge(base,over)
    local out={}
    for k,v in pairs(base) do out[k]=v end
    for k,v in pairs(over or {}) do out[k]=v~=false and v or nil end
    return out
end

-- Archetype templates keep all 22 roles accurate and compact.
local casterShield={"shieldCrit","shieldExcellent","shieldGStam"}
local casterBase={
    [1]={"arcanumFocus"},[2]={"neckSP"},[3]={"chromaticMantle","shadowMantle","natureMantle"},
    [15]={"cloakRes","cloakDef"},[5]={"mysticKit","chestInt"},[9]={"bracerSP","bracerInt"},
    [10]={"mysticKit","glovesHaste"},[7]={"arcanumFocus","mysticKit"},[8]={"mysticKit","bootsSpeed","bootsMinorSpeed"},
    [16]={"revelation","insight"},w2h={"spellblasting","mightySP","revelation"},[17]={"offhandWisdom","offInt","offSpirit"},
    optional={[3]=true},
}
local healerBase={
    [1]={"voracitySpi","arcanumFocus"},[2]={"neckHeal","neckSP"},[3]={"chromaticMantle","natureMantle"},
    [15]={"cloakRes","cloakDef"},[5]={"chestStats","mysticKit","chestInt"},[9]={"bracerHeal","bracerInt"},
    [10]={"mysticKit","glovesHaste"},[7]={"voracitySpi","arcanumFocus"},[8]={"bootsSpeed","mysticKit","bootsSpi"},
    [16]={"insight"},w2h={"mightyHeal","insight"},[17]={"offhandWisdom","offInt","offSpirit"},
    optional={[3]=true},
}
local tankBase={
    [1]={"voracityStam","voracityStr","constitution"},[2]={"neckDef","neckAgi","neckStr"},[3]={"chromaticMantle","natureMantle"},
    [15]={"cloakDef","cloakAgi","cloakRes"},[5]={"wildKit","chestStam","chestStats","ruggedKit"},
    [9]={"bracerDef","bracerStam","bracerStr"},[10]={"wildKit","glovesSupStr","glovesAgi","ruggedKit"},
    [7]={"wildKit","voracityStam","voracityStr","ruggedKit"},[8]={"wildKit","bootsSpeed","bootsStam","bootsAgi"},
    [16]={"crusader","weaponAgi","recovery","fiery"},[17]={"shieldExcellent","shieldGStam","thoriumSpike","shieldBlock","shieldCrit"},
}
local meleeStrBase={
    [1]={"arcanumRapidity","voracityStr"},[2]={"neckStr"},[3]={"chromaticMantle","natureMantle"},
    [15]={"cloakAgi"},[5]={"chestStats","forceKit"},[9]={"bracerStr"},
    [10]={"glovesSupStr","glovesStr","glovesHaste"},[7]={"arcanumRapidity","voracityStr"},[8]={"bootsSpeed","bootsAgi"},
    [16]={"crusader","weaponStr"},w2h={"crusader","impact2H","counterweight"},optional={[3]=true},
}
local meleeAgiBase={
    [1]={"voracityAgi","arcanumRapidity"},[2]={"neckAgi"},[3]={"chromaticMantle","natureMantle"},
    [15]={"cloakAgi"},[5]={"chestStats","forceKit"},[9]={"bracerSupAgi","bracerStr"},
    [10]={"glovesAgi"},[7]={"voracityAgi","arcanumRapidity","forceKit"},[8]={"bootsSpeed","bootsAgi"},
    [16]={"crusader","weaponAgi"},[17]={"crusader","weaponAgi"},optional={[3]=true},
}

local rolePlans={
    ["MAGE:Arcane"]=merge(casterBase,{[10]={"mysticKit","glovesArcane","glovesHaste"}}),
    ["MAGE:Fire"]=casterBase,
    ["MAGE:Frost"]=casterBase,
    ["WARLOCK:Caster"]=merge(casterBase,{[8]={"bootsSpeed","mysticKit","bootsMinorSpeed"}}),
    ["PRIEST:Shadow"]=merge(casterBase,{[3]={"shadowMantle","chromaticMantle"}}),
    ["DRUID:Balance"]=merge(casterBase,{[10]={"mysticKit","glovesArcane","glovesNature","glovesHaste"}}),
    ["SHAMAN:Elemental"]=merge(casterBase,{shield=casterShield,[10]={"glovesNature","mysticKit","glovesHaste"}}),
    ["PRIEST:Healing"]=merge(healerBase,{[1]={"arcanumFocus","voracitySpi"},[7]={"arcanumFocus","mysticKit","voracitySpi"}}),
    ["DRUID:Restoration"]=merge(healerBase,{[7]={"mysticKit","voracitySpi","arcanumFocus"}}),
    ["SHAMAN:Restoration"]=merge(healerBase,{shield=casterShield,
        [1]={"arcanumFocus","voracitySpi"},[7]={"arcanumFocus","mysticKit","voracitySpi"},[5]={"chestInt","mysticKit","chestStats"},
    }),
    ["PALADIN:Holy"]=merge(healerBase,{shield=casterShield,
        [1]={"arcanumFocus"},[7]={"arcanumFocus","mysticKit"},[5]={"chestInt","mysticKit","chestStats"},
        [8]={"mysticKit","bootsSpeed"},[16]={"revelation"},w2h={"mightyHeal","revelation"},
    }),
    ["WARRIOR:Protection"]=merge(tankBase,{
        [1]={"constitution","voracityStam","voracityStr"},[2]={"neckAgi","neckDef","neckStr"},
        [15]={"cloakAgi","cloakDef","cloakRes"},[9]={"bracerStam","bracerDef","bracerStr"},
        [7]={"wildKit","constitution","voracityStam","ruggedKit"},
    }),
    ["PALADIN:Protection"]=merge(tankBase,{
        [1]={"constitution","arcanumFocus","voracityStam"},[2]={"neckDef","neckSP","neckAgi"},
        [5]={"wildKit","chestStam","mysticKit","chestStats"},[9]={"bracerDef","bracerSP","bracerStam"},
        [10]={"wildKit","glovesHoly","mysticKit","ruggedKit"},[7]={"wildKit","voracityStam","arcanumFocus"},
        [8]={"wildKit","mysticKit","bootsStam","bootsSpeed"},
    }),
    ["DRUID:Bear"]=merge(tankBase,{
        [8]={"wildKit","ruggedKit","bootsSpeed","bootsStam"},[16]={"recovery","crusader"},w2h={"recovery","weapon2HAgi","crusader","impact2H"},[17]=false,
    }),
    ["WARRIOR:Fury"]=merge(meleeStrBase,{[17]={"crusader","weaponStr"}}),
    ["WARRIOR:Arms"]=meleeStrBase,
    ["PALADIN:Retribution"]=merge(meleeStrBase,{
        [1]={"arcanumRapidity","arcanumFocus","voracityStr"},[2]={"neckSP","neckStr"},
        [9]={"bracerSP","bracerStr"},[10]={"glovesHaste","glovesHoly","glovesSupStr","glovesStr"},
        [7]={"arcanumRapidity","arcanumFocus","voracityStr"},[8]={"bootsAgi","mysticKit"},
        w2h={"crusader","spellblasting","counterweight"},
    }),
    ["SHAMAN:Enhancement"]=merge(meleeStrBase,{shield=casterShield,
        [1]={"arcanumRapidity","arcanumFocus"},[2]={"neckStr","neckSP"},[9]={"bracerStr","bracerSP"},
        [7]={"arcanumRapidity","forceKit"},[8]={"bootsSpeed","bootsAgi","forceKit"},
        [10]={"glovesHaste","glovesSupStr","glovesStr"},w2h={"crusader","spellblasting","impact2H"},
    }),
    ["ROGUE:Combat"]=meleeAgiBase,
    ["ROGUE:Daggers"]=meleeAgiBase,
    ["DRUID:Cat"]=merge(meleeAgiBase,{[16]={"weaponAgi","crusader"},w2h={"impact2H","weapon2HAgi","crusader"},[8]={"bootsAgi","bootsSpeed"},[17]=false}),
    ["HUNTER:Ranged"]=merge(meleeAgiBase,{
        [9]={"bracerSupAgi"},[10]={"glovesAgi","glovesHaste"},[8]={"bootsAgi","bootsSpeed"},
        [16]={"weaponAgi","crusader"},w2h={"weapon2HAgi","crusader"},[17]={"weaponAgi"},[18]={"saftScope","sniperScope"},
    }),
}

-- Observed permanent enchants, December 15. These are context, never a score.
local raidNotes={
    ["MAGE:Arcane"]={
        [10]="61% used Mystic Rugged. Arcane Power gives +20 Arcane for stationary fights. The kit also benefits Fire and Frost.",
        [8]="55% used Mystic Rugged and 35% used Speed. Pick Speed when movement costs casts.",
        [9]="97% used Greater Spellpower.",
        [16]="81% used Revelation across all main hands. Spellblasting requires a two-hander.",
    },
    ["MAGE:Fire"]={[16]="58% used Spellblasting and 41% used Revelation. Only a two-hander can take Spellblasting."},
    ["MAGE:Frost"]={[16]="65% used Revelation and 33% used Spellblasting. Only a two-hander can take Spellblasting."},
    ["WARLOCK:Caster"]={[16]="81% of Affliction used Spellblasting. 65% of both Demonology and Destruction used Revelation. Weapon types differ."},
    ["PRIEST:Shadow"]={[10]="92% used Mystic Rugged. Its spell power benefits Shadow spells."},
    ["PRIEST:Healing"]={[10]="55% of Holy used Mystic Rugged. Discipline leaned toward Minor Haste (43%) for faster casts."},
    ["PALADIN:Holy"]={[5]="Major and Superior Intellect each saw 44% use. Major gives two more Intellect."},
    ["PALADIN:Retribution"]={[2]="76% used Spell Power. Choose Strength for a physical build.",[9]="90% used Greater Spellpower. Strength favors physical damage."},
    ["SHAMAN:Restoration"]={[16]="81% used Insight for mana recovery. A two-hander can trade that proc for +100 healing."},
    ["SHAMAN:Enhancement"]={[10]="70% used Minor Haste. It speeds up both attacks and casts."},
    ["SHAMAN:Elemental"]={[10]="42% used Mystic Rugged and 25% used Natural Power. Natural Power gives more Nature damage."},
    ["DRUID:Restoration"]={[7]="34% used Mystic Rugged and 20% used Spirit. Consider Spirit for longer fights."},
    ["DRUID:Balance"]={[10]="42% used Mystic Rugged and 26% used Arcane Power. Choose a school enchant for a single-school rotation."},
    ["DRUID:Cat"]={[16]="71% of Feral DPS used Superior Impact on a two-hander."},
    ["HUNTER:Ranged"]={[18]="67–83% used Sniper Scope across the three specs. SAF-T trades flat damage for crit."},
    ["ROGUE:Combat"]={[17]="97% used Crusader off hand. Agility gives a steady bonus instead of a proc."},
    ["ROGUE:Daggers"]={[17]="Off-hand Crusader appeared on 95% of Assassination and 93% of Subtlety. These specs include other weapon builds."},
    ["WARRIOR:Arms"]={[16]="98% used Crusader. It can heal you and grant 100 Strength for 15 seconds."},
    ["WARRIOR:Fury"]={[16]="Crusader appeared on 100% of sampled main hands and off hands."},
    ["WARRIOR:Protection"]={
        [17]="57.7% used Greater Stamina and 29% used Thorium Spike. Pick the spike for threat against packs.",
        [16]="88.2% used Crusader. Recovery heals when an enemy dodges or parries your attack.",
        [9]="63.9% used Superior Stamina and 17.3% used Superior Deflection.",
    },
    ["PALADIN:Protection"]={[17]="37.9% used Greater Stamina and 31.2% used Thorium Spike. The spike deals damage when you block."},
    ["DRUID:Bear"]={[16]="38% used Crusader and 35.9% used Recovery. Recovery favors self-healing over threat."},
}

local function regItem(id,name,source,gather)
    local i=G.items[id]
    if i then
        if gather and not i.gather then i.gather,i.trade=true,false end
        return i
    end
    i=G.add(id,name or G.reagents[id] or extraReagents[id] or "Material",source or "Craft or buy",nil,nil,not gather)
    i.material=true
    if gather then i.gather,i.trade=true,false end
    return i
end

local function pinOf(e) return e.pin and G.enchantPins[e.pin] or nil end
local function whereOf(e)
    if e.where then return e.where end
    if e.kind=="hyjal" then return "Dust to Dust  •  Aisarra Nightmeadow, Mount Hyjal" end
    if e.kind=="commerce" then
        local v=G.horde and "Beneris, The Barrens" or "Alynsia, Redridge Mountains"
        local rep=e.rep and ("  •  "..e.rep.." (Merchant's Favor)") or "  •  Merchant's Favor"
        return v..rep
    end
    if e.pin=="shieldVendor" then
        return G.horde and "Daniel Bartlett, Undercity  •  Limited supply (BoP)"
            or "Mythrin'dir, Darnassus  •  Limited supply (BoP)"
    end
    return "Enchanting"
end
local sources={
    hyjal="Hyjal quest",kit="Auction House",bs="Blacksmith",mantle="Argent Dawn",commerce="Merchant's Favor",
    trainer="Trainer",boe="Auction House",drop="Dungeon drop",rep="Reputation",
}
local function source(e)
    if e.kind=="libram" then return e.pin=="dm" and "Dire Maul" or "Burning Steppes" end
    if e.pin=="shieldVendor" then return "Vendor" end
    return sources[e.kind]
end

function G.isTwoHanded(id)
    if not id then return false end
    local i=G.items[id]
    if i and i.staff then return true end
    local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if info then return select(4,info(id))=="INVTYPE_2HWEAPON" end
    return false
end

local function choices(plan,pos,twoHand,id)
    if pos==16 and twoHand and plan.w2h then
        local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
        if info and plan.w2h[#plan.w2h]=="counterweight" then
            local _,_,_,_,_,_,sub=info(id)
            if sub~=1 and sub~=5 and sub~=6 and sub~=8 then return {unpack(plan.w2h,1,#plan.w2h-1)} end
        end
        return plan.w2h
    end
    local list=plan[pos]
    if pos==18 and id and list then
        local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
        if info then
            local _,_,_,_,_,class,sub=info(id)
            if class==2 and sub and sub~=2 and sub~=3 and sub~=18 then return nil end
        end
    end
    if pos==17 and id and (list or plan.shield) then
        local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
        if info then
            local _,_,_,slot=info(id)
            if slot=="INVTYPE_SHIELD" then return plan.shield or (list and list[1]=="shieldExcellent" and list or nil) end
            if not list or (slot and list[1]=="shieldExcellent") then return nil end
            if slot=="INVTYPE_HOLDABLE" and list[1]~="offhandWisdom" then return nil end
            if (slot=="INVTYPE_WEAPON" or slot=="INVTYPE_WEAPONOFFHAND") and list[1]=="offhandWisdom" then return nil end
        end
    end
    return list
end

local function slotChoices(plan,pos)
    return choices(plan,pos,pos==16 and G.isTwoHanded(G.worn(16)),G.worn(pos))
end

local function slotLabel(pos)
    if pos==17 and (G.role.role=="Protection" or slotChoices(G.enchants.plan,pos)==casterShield) then return "Shield" end
    if pos==16 and G.isTwoHanded(G.worn(16)) then return "Two-hand weapon" end
    return slotLabels[pos]
end

function G.enchantingSkill()
    if GetProfessions and GetProfessionInfo then
        local a,b=GetProfessions()
        for _,idx in pairs({a,b}) do
            if idx then
                local name,_,rank,maxRank,_,_,skillLine=GetProfessionInfo(idx)
                if skillLine==333 or name=="Enchanting" then return rank,maxRank or 300 end
            end
        end
    end
    if GetNumSkillLines and GetSkillLineInfo then
        local target=(C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(7411))
            or (GetSpellInfo and GetSpellInfo(7411)) or "Enchanting"
        for n=1,GetNumSkillLines() do
            local name,header,_,rank,_,_,maxRank=GetSkillLineInfo(n)
            if not header and (name==target or name=="Enchanting") and type(rank)=="number" then return rank,maxRank or 300 end
        end
    end
end

local bonusById={[928]="+3 All Stats",[109]="+7 Strength",[350]="+8 Intellect"}
local weaponById={}
for _,e in pairs(catalog) do
    bonusById[e.enchant]=e.bonus
    if e.name:find("Weapon %-") then weaponById[e.enchant]=e.name end
end

local function evaluate(plan,pos,id,link,twoHand)
    local list=choices(plan,pos,twoHand,id)
    if not list or #list==0 then return "skip" end
    if pos==17 and twoHand then return "twohand",list end
    if not id then return "empty",list end
    if type(link)~="string" or (issecretvalue and issecretvalue(link)) then return "unknown",list end
    local item,field=link:match("item:(%d+):(%d*):")
    if tonumber(item)~=id then return "unknown",list end
    local eid=tonumber(field) or 0
    if eid==0 then return "none",list end
    for idx,key in ipairs(list) do
        local e=catalog[key]
        if e.enchant==eid then return idx==1 and "bis" or "alt",list,e,e.bonus end
    end
    return bonusById[eid] and "other" or "enchanted",list,nil,(pos==16 or pos==17) and weaponById[eid] or bonusById[eid]
end

function G.evalUnitEnchant(class,roleName,pos,id,link,twoHand)
    local plan=rolePlans[class..":"..roleName]
    if not plan or (plan.optional and plan.optional[pos]) then return "skip" end
    local status,list,matched,bonus=evaluate(plan,pos,id,link,twoHand)
    return status,list and catalog[list[1]],matched,bonus
end

local function checkSlot(plan,pos)
    local link=GetInventoryItemLink and GetInventoryItemLink("player",pos)
    return evaluate(plan,pos,G.worn(pos),link,(pos==16 or pos==17) and G.isTwoHanded(G.worn(16)))
end

function G.initEnchants()
    local horde=G.horde
    G.enchantPins={
        commerce=horde and {1413,49.6,29.8,"Beneris","The Barrens"} or {1433,11.2,71.4,"Alynsia","Redridge Mountains"},
        flame={1428,65.0,23.6,"Mathredis Firestar","Burning Steppes"},
        moonglade={1450,48.2,40.1,"Lorelae Wintersong","Moonglade"},
        shieldVendor=horde and {1458,64.1,37.4,"Daniel Bartlett","Undercity"} or {1457,61.0,17.7,"Mythrin'dir","Darnassus"},
        ad=G.vendors[529],timber=G.vendors[576],dm=G.entrance["Dire Maul"],
        brd=G.entrance["Blackrock Depths"],strat=G.entrance["Stratholme Undead"],
    }
    local key=G.class..":"..G.role.role
    local plan=assert(rolePlans[key],"Missing enchant plan for "..key)
    local used,needRod={},false
    local function regEntry(ek)
        if used[ek] then return end
        used[ek]=true
        local e=catalog[ek]
        if not e then return end
        if e.rod then needRod=true end
        if e.item then
            local gather=not e.buyItem and not e.boeFormula
            local label=(e.kind=="kit" or e.kind=="bs" or e.kind=="libram" or e.kind=="mantle") and e.name or ("Formula: Enchant "..e.name)
            regItem(e.item,label,whereOf(e),gather)
        end
        if e.parts then
            for _,pair in ipairs(e.parts) do
                local pid=pair[1]
                local bop=bopReagents[pid]
                regItem(pid,nil,bop or "Auction house or crafting",bop~=nil)
            end
        end
    end
    for _,pos in ipairs(slotOrder) do
        for _,ek in ipairs(plan[pos] or {}) do regEntry(ek) end
    end
    for _,ek in ipairs(plan.w2h or {}) do regEntry(ek) end
    for _,ek in ipairs(plan.shield or {}) do regEntry(ek) end
    if needRod then
        regItem(16243,"Formula: Runed Arcanite Rod","Lorelae Wintersong, Moonglade  •  Enchanting 290 (BoP)",true)
        regItem(16207,"Runed Arcanite Rod",bopReagents[16207],true)
    end
    -- Ensure Argent Dawn shoulder mantles & healing bracer formula exist for the Reputations page.
    regItem(18172,"Nature Mantle of the Dawn","Argent Dawn  •  Revered (10 Valor Tokens)",true)
    regItem(18173,"Shadow Mantle of the Dawn","Argent Dawn  •  Revered (10 Valor Tokens)",true)
    regItem(18182,"Chromatic Mantle of the Dawn","Argent Dawn  •  Exalted (25 Valor Tokens)",true)
    regItem(19447,"Formula: Enchant Bracer - Healing Power","Argent Dawn  •  Revered (Enchanting 300)",true)
    for _,id in ipairs({18172,18173,18182,19447}) do
        local i=G.items[id]
        i.material,i.repOnly,i.factionId,i.standingGoal=nil,true,529,id==18182 and 8 or 7
    end
    local formulas={}
    for ek in pairs(used) do
        if catalog[ek].kind=="commerce" then formulas[#formulas+1]=ek end
    end
    table.sort(formulas,function(a,b)
        local x,y=catalog[a],catalog[b]
        return x.skill<y.skill or x.skill==y.skill and x.name<y.name
    end)
    G.enchants={plan=plan,formulas=formulas}
end

function G.canEnchant(pos)
    if not G.worn(pos) or (pos==17 and G.isTwoHanded(G.worn(16))) then return false end
    return slotChoices(G.enchants.plan,pos)~=nil
end

function G.enchantIndex(index)
    if G.byIndex[index] and G.canEnchant(G.byIndex[index].pos) then return index end
    for k,slot in ipairs(G.byIndex) do
        if G.canEnchant(slot.pos) then return k end
    end
    return 1
end

local favorPrice={[140]=45,[210]=120,[280]=180,[300]=240}
function G.commerceView(v,add,group)
    local balance=G.currencyBalance(3402)
    v.summary=v.summary..(balance and balance.." Merchant's Favor" or "Balance unavailable")
    v.pin=G.enchantPins.commerce
    local last
    for _,ek in ipairs(G.enchants.formulas) do
        local e=catalog[ek]
        local need=e.rep or "No reputation required"
        if last~=need then group(v,need) last=need end
        add(v,e.name,e.bonus.."  •  Enchanting "..e.skill,favorPrice[e.skill].." Favor",e.item,"en"..ek)
    end
    v.foot="Formulas for your role. Only the enchanter needs the reputation and currency."
end

local function commerceRequirements(v,add,e)
    local cost=favorPrice[e.skill]
    local balance=G.currencyBalance(3402)
    local known=balance~=nil
    local status=known and (balance>=cost and G.green.."Enough|r" or (cost-balance).." short") or "Balance unavailable"
    add(v,"Merchant's Favor  •  "..(known and balance.." / " or "")..cost,"Only the enchanter needs to buy the formula.",status)
    local rep=G.repBarInfo({G.commerceFaction,nil,e.rep=="Honored" and 6 or 5})
    local need=e.rep and ("Requires "..e.rep) or "No reputation required"
    add(v,G.reputations[G.repByFaction[G.commerceFaction]][2],need,
        e.rep and rep.reached and G.green..rep.label.."|r" or rep.label)
end

local function details(key,e,pos,first,done,view,add,group,route,prices)
    local v=view(e.name,e.bonus..(done and ("  •  "..G.green.."Applied|r") or ""))
    v.key=key
    local skill=e.skill and G.enchantingSkill()
    if e.kind=="kit" then
        add(v,"Buy on the Auction House","Right-click the item in your bags, then click your gear.")
    elseif e.kind=="bs" then
        add(v,"Ask a blacksmith","Buy the attachment on the Auction House. Place your gear in the trade window's non-traded slot.")
    elseif e.kind=="libram" then
        add(v,"Turn in the libram",e.pin=="dm" and whereOf(e) or "Bring the items below to Flame Crest in the Burning Steppes.")
    elseif e.kind=="mantle" then
        local exalted=e==catalog.chromaticMantle
        local tokens=exalted and 25 or 10
        add(v,exalted and "Argent Dawn  •  Exalted" or "Argent Dawn  •  Revered","Turn in "..tokens.." Argent Dawn Valor Tokens to unlock the mantle, then buy it from the quartermaster.")
    else
        local own=skill and skill>=e.skill
        local how=own and "Use your learned formula or ask another enchanter."
            or "Put your gear in the non-traded slot. The enchanter supplies any soulbound materials."
        add(v,own and "Apply the enchant" or "Ask an enchanter",how,"Enchanting "..e.skill)
        if e.kind=="commerce" then
            commerceRequirements(v,add,e)
        elseif e.kind=="hyjal" then
            add(v,whereOf(e),"Choose one of four formulas. Ask another enchanter for the others.")
        elseif e.pin~="shieldVendor" then
            add(v,e.kind=="trainer" and "Learn from a trainer" or "Formula source",whereOf(e))
        end
        if e.boeFormula then
            local market=G.marketAvailable()
            add(v,"Buy the formula",G.priceLine(e.item) or "Check the Auction House.",market and "Search" or "",e.item).buy=market and e.item or nil
        end
    end
    local pin=pinOf(e)
    if pin then route(v,pin) end
    if e.note then add(v,"Details",e.note) end
    if e.parts then
        group(v,e.kind=="libram" and "Turn-in items" or "Materials")
        prices(v,e.parts,done,e.fee)
    elseif e.buyItem then
        group(v,"Item cost")
        prices(v,{{e.item,1}},done)
    end
    if e.rod then
        local missing=skill and G.count(16207,true)==0
        add(v,"Runed Arcanite Rod",missing and "Buy the formula in Moonglade with Enchanting 290." or "The enchanter needs this tool.",nil,16207,"i16207")
        if missing then route(v,G.enchantPins.moonglade) end
    end
    local notes=raidNotes[G.class..":"..G.role.role]
    if first and notes and notes[pos] then
        local tank=G.role.role=="Protection" or G.role.role=="Bear"
        add(v,tank and "Archon  •  Hyjal, upper half of logs" or "Hypewire  •  Top 100 per boss, two bosses",notes[pos],"Dec 2026")
    end
    return v
end

function G.enchantView(index,key,view,add,group,route,prices)
    if not index then
        for _,ek in ipairs(G.enchants.formulas) do
            if key=="en"..ek then return details(key,catalog[ek],nil,false,false,view,add,group,route,prices) end
        end
        return view("Merchant's Favor","Select a formula for your current role.")
    end
    local pos=G.byIndex[index].pos
    local plan=G.enchants.plan
    local status,list,matched,bonus=checkSlot(plan,pos)
    if status=="skip" or status=="empty" or status=="twohand" then
        return view("Enchants","Equip an item with a recommended enchant for this role.")
    end
    if key then
        for n,ek in ipairs(list) do
            if key=="en"..ek then
                local e=catalog[ek]
                return details(key,e,pos,n==1,matched==e,view,add,group,route,prices)
            end
        end
    end
    local item=G.name(G.worn(pos)) or "Loading..."
    local current=bonus or (status=="none" and "No enchant" or status=="enchanted" and "Unrecognized enchant" or "Enchant unavailable")
    local v=view(slotLabel(pos),matched and item or item.."  •  "..current,"Select an enchant for materials and directions.")
    group(v,plan.optional and plan.optional[pos] and "Optional resistance" or "Recommended")
    for n,ek in ipairs(list) do
        if n==2 then group(v,"Alternatives") end
        local e=catalog[ek]
        local row=add(v,e.name,e.bonus,source(e),e.item,"en"..ek)
        if not e.item then row.spellIcon,row.tip=ENCHANT_ICON,whereOf(e) end
        row.done,row.feature=matched==e,n==1
    end
    return v
end
