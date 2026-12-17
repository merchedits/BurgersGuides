local _,G=...
G.title,G.dollWidth="Burger's Guides",382
G.markNames={[20558]="Warsong Gulch",[20559]="Arathi Basin",[20560]="Alterac Valley",[274895]="Darkspear Islands"}
G.runOrder={"Scholomance","Upper Blackrock Spire","Stratholme Live","Stratholme Undead","Lower Blackrock Spire","Blackrock Depths","Dire Maul","Blackmaw Hold","Shaper's Terrace"}
G.instance={[289]="Scholomance",[229]="Upper Blackrock Spire",[329]="Stratholme Live",[230]="Blackrock Depths",[429]="Dire Maul",[2974]="Blackmaw Hold",[3001]="Shaper's Terrace"}

local positions={16,17,18,11,13,1,2,3,15,5,9,10,6,7,8}
local slotNames={"Main weapon","Off-hand","Ranged","Ring","Trinket","Head","Neck","Shoulders","Back","Chest","Wrists","Hands","Waist","Legs","Feet"}
local stages,raidSlots,pvpSlots={1,2,2,3,3,3,4,4},{1,3,5,10,7,8},{1,3,5,7,10,8,9,6}
local craftMap={{5,0},{4,1},{2,2},{6,3}}
local runPortraits={
    {"Scholomance",1853},{"Upper Blackrock Spire",10363},{"Stratholme Live",10813},{"Stratholme Undead",10440},
    {"Lower Blackrock Spire",9196},{"Blackrock Depths",9019},{"Dire Maul",11490},{"Blackmaw Hold",247195},{"Shaper's Terrace",262127}
}
local tokens={
    {279031,"Helm","The Eyes of the Spire","UBRS • Rend and Drakkisath","Onyxia","Onyxia's Lair",10184,{58.56,63.06,57.96}},
    {279028,"Pauldrons","The Weight of the World","Both Stratholme wings","Kathris the Haunted","Hyjal Summit",nil,{51.59,55.56,55.95}},
    {279024,"Chestguard","Heart of Flesh, Heart of Stone","Shaper's Terrace","The Wild King","Hyjal Summit"},
    {279034,"Gloves","Blood Pact","Dire Maul West","Ravus","Barrow Deeps",259905},
    {279037,"Leggings","A Kingly Tribute","Dire Maul North"},
    {279040,"Boots","The Path of Frost","Scholomance","Tracker Stillwind","Hyjal Summit",nil,{56.25,45.31,46.88}}
}
local pvpPrices={
    {2,6350,10,20559,275229,2250,12},{5,7500,10,20558,275239,2250,10},{1,9000,15,20560,275241,2650,13},{3,9350,15,20559,275238,2650,13},
    {4,9000,15,20558,275242,2650,12},{6,7500,10,274895,275243,1500,9},{7,4500,10,20558,275240,1200,8},{8,6000,10,20559,275244,1500,8}
}
local hordeSwap={
    [272838]=272591,[272839]=272592,[272840]=272593,[272841]=272594,[272842]=272595,[272843]=272596,
    [272844]=272597,[272846]=272599,[272847]=272600,[272848]=272601,[272850]=272603,[272851]=272604,
    [272856]=272683,[272857]=272681,[272858]=272682,[272859]=272684,[278157]=272686,[278158]=272685,
    [278468]=278469,
    [12543]=12545,[20070]=20214,[20069]=20220,[20071]=20072,[20073]=20068,[272698]=272578,[272699]=272589,[274969]=274968,
    [19086]=19085,[19098]=19096,[19094]=19090,[19097]=19095,[19091]=19087,[22752]=22747,[22672]=22651,[19102]=19101,[271928]=272083,[270276]=270225
}
G.hordeSwap=hordeSwap
local spellWeapons={[16]={272850,272856},[17]={278158}}
local healWeapons={[16]={272857},[17]={278157}}
local healShield={[16]={272857},[17]={278468,278157}}
local armsWeapons={[16]={272840,272848,272851},[18]={272841}}
local tankWeapons={[16]={272847,272839},[17]={272838}}
local rankWeapons={
    MAGE=spellWeapons,WARLOCK=spellWeapons,
    PRIEST={Shadow=spellWeapons,Healing=healWeapons},
    DRUID={Balance=spellWeapons,Restoration=healWeapons},
    PALADIN={Holy=healShield,Protection=tankWeapons,Retribution={[16]=armsWeapons[16]}},
    SHAMAN={Restoration=healShield,Elemental=spellWeapons,Enhancement={[16]={272840,272848,272858}}},
    HUNTER={[18]={272842,272846,272841}},
    ROGUE={Combat={[16]={272847,272844},[17]={272859},[18]={272841}},
        Daggers={[16]={272843},[17]={272859},[18]={272841}}},
    WARRIOR={Arms=armsWeapons,Fury={[16]={272839,272847},[17]={272859},[18]={272841}},
        Protection={[16]=tankWeapons[16],[17]=tankWeapons[17],[18]={272841}}},
}
function G.endgameOptions(class,role,pos,horde)
    local raid=G.hyjalDrops[class]
    local weapons=rankWeapons[class]
    local list=(weapons[role] or weapons)[pos]
    return raid and raid[role][pos],list and G.mapList(list,horde)
end

local vendorMeta={
    [19308]={2,8},[19309]={2,8},[19310]={2,8},[19311]={2,8},[19312]={2,8},[19315]={2,8},[19321]={2,8},[19323]={2,8},[19324]={2,8},[19325]={2,8},
    [19101]={2,7},[19102]={2,7},[19085]={2,6},[19086]={2,6},[19087]={2,6},[19090]={2,6},[19091]={2,6},[19094]={2,6},[19095]={2,6},[19096]={2,6},[19097]={2,6},[19098]={2,6},
    [20068]={3,8},[20069]={3,8},[20070]={3,8},[20073]={3,8},[20214]={3,8},[20220]={3,8},[20071]={3,5},[20072]={3,5},
    [19578]={4,8},[19582]={4,8},[19587]={4,8},[19595]={4,8},[22651]={4,8},[22672]={4,8},[22747]={4,8},[22752]={4,8},
    [19510]={4,6},[19514]={4,6},[19518]={4,6},[19522]={4,6},[271928]={5,7},[272083]={5,7}
}
local vendorFactions={
    [2]={"Alterac Valley  •  Stormpike Guard","Alterac Valley  •  Frostwolf Clan"},
    [3]={"Arathi Basin  •  League of Arathor","Arathi Basin  •  The Defilers"},
    [4]={"Warsong Gulch  •  Silverwing Sentinels","Warsong Gulch  •  Warsong Outriders"},
    [5]={"Darkspear Islands • Theramore Expeditionary Force","Darkspear Islands • Darkspear Raiders"}
}
local rankWords={[5]="Friendly",[6]="Honored",[7]="Revered",[8]="Exalted"}
local cloakNote="+8 to all five stats."
local capeNote="+16 Stamina and 67 bonus armor against physical damage."
local pvpRankNotes={
    [272698]=cloakNote,[272578]=cloakNote,
    [272699]=capeNote,[272589]=capeNote,
    [274969]="Necklace with 16 Stamina. Keep your control trinket equipped.",[274968]="Necklace with 16 Stamina. Keep your control trinket equipped.",
}
function G.gearVendor(id,horde)
    local vm=vendorMeta[id]
    if vm then return vendorFactions[vm[1]][horde and 2 or 1].."  •  "..rankWords[vm[2]] end
    if type(G.facts[id])=="table" and G.facts[id][2]=="Rank 14" then return (horde and "Orgrimmar" or "Stormwind").."  •  Rank 14" end
    if pvpRankNotes[id] then
        return (horde and "Orgrimmar" or "Stormwind")..(id>=274968 and " • Rank 4" or " • Rank 3"),pvpRankNotes[id]
    end
end
local itemNotes={
    [254067]="13 Shadow damage only. You must craft these yourself.",
    [260212]="Quest choice with 37 healing, 17 Intellect and 17 Spirit.",
    [20517]="Choose these shoulders or Fury Visor. Voodoo Feathers awards only one.",
    [20521]="Choose this helm or Razorsteel Shoulders. Voodoo Feathers awards only one.",
    [272437]="Equip only one Undermine trinket at a time.",
    [272440]="Equip only one Undermine trinket at a time.",
    [15805]="Choose the rose for healing. Mirah's Song is the other quest reward.",
    [260216]="100 armor and 13 Stamina. Choose the ring for Bear Form.",
    [279910]="Two-handed. Gives 26 Agility and 1.6% hit. The extra attack power only applies to beasts.",
    [18467]="18 spell power, plus 18 more against demons.",[18471]="18 spell power, plus 18 more against demons.",
    [9449]="Situational haste proc; keep as an optional swap.",[18761]="Requires a class quest summon.",
    [272393]="19 spell power and 24 Intellect. A guaranteed alternative to crafting Belt of the Archmage.",
    [275736]="Defense and hit in one slot.",
    [1168]="Useful against packs. Melee hits can steal 270 life (3%). Hits can deal nearby Fire damage (2%). No Stamina or Defense.",
    [18168]="Engineering 300 AoE block shield. Great for dungeon packs.",
    [275968]="1% hit, 20 AP and 10 Stamina. At Friendly, bring 8 Enchanted Thorium Bars to Nelanna Keeneye in Winterspring.",
    [275969]="8 spell power, 1% crit and 6 Stamina. At Friendly, bring 8 Enchanted Thorium Bars to Nelanna Keeneye in Winterspring.",
    [275970]="22 healing, 10 Spirit and 10 Stamina. At Friendly, bring 8 Enchanted Thorium Bars to Nelanna Keeneye in Winterspring.",
    [275971]="6 Defense, 1% expertise and 10 Stamina. At Friendly, bring 8 Enchanted Thorium Bars to Nelanna Keeneye in Winterspring.",
    [275972]="1% hit, 24 AP and 11 Stamina. Upgrades from Friendly at The Watchers Honored.",
    [275973]="10 spell power, 1% crit and 8 Stamina. Upgrades from Friendly at The Watchers Honored.",
    [275974]="26 healing, 11 Spirit and 10 Stamina. Upgrades from Friendly at The Watchers Honored.",
    [275975]="7 Defense, 1% expertise and 14 Stamina. Upgrades from Friendly at The Watchers Honored.",
    [275976]="1% hit, 30 AP and 13 Stamina. Upgrades at The Watchers Revered (Barrow Deeps).",
    [275977]="15 spell power, 1% crit and 10 Stamina. Upgrades at The Watchers Revered (Barrow Deeps).",
    [275979]="33 healing, 13 Spirit and 10 Stamina. Upgrades at The Watchers Revered (Barrow Deeps).",
    [275980]="8 Defense, 1% expertise and 16 Stamina. Upgrades at The Watchers Revered (Barrow Deeps).",
    [275981]="1% hit, 35 AP and 15 Stamina. Exalted. Equip only one Watchers ring.",
    [275982]="18 spell power, 1.1% crit and 12 Stamina. Exalted. Equip only one Watchers ring.",
    [275983]="39 healing, 15 Spirit and 10 Stamina. Exalted. Equip only one Watchers ring.",
    [275984]="8 Defense, 1% expertise and 19 Stamina. Exalted. Equip only one Watchers ring.",
}
G.itemNotes=itemNotes
local watcherRings={
    brilliance={275969,275973,275977,275982},
    ferocity={275968,275972,275976,275981},
    resolve={275970,275974,275979,275983},
    vigilance={275971,275975,275980,275984},
}
local roleWatcher={
    ["MAGE:Arcane"]="brilliance",["MAGE:Fire"]="brilliance",["MAGE:Frost"]="brilliance",
    ["WARLOCK:Caster"]="brilliance",["PRIEST:Shadow"]="brilliance",["DRUID:Balance"]="brilliance",["SHAMAN:Elemental"]="brilliance",
    ["WARRIOR:Fury"]="ferocity",["WARRIOR:Arms"]="ferocity",["ROGUE:Combat"]="ferocity",["ROGUE:Daggers"]="ferocity",
    ["DRUID:Cat"]="ferocity",["HUNTER:Ranged"]="ferocity",["PALADIN:Retribution"]="ferocity",["SHAMAN:Enhancement"]="ferocity",
    ["PRIEST:Healing"]="resolve",["PALADIN:Holy"]="resolve",["DRUID:Restoration"]="resolve",["SHAMAN:Restoration"]="resolve",
    ["WARRIOR:Protection"]="vigilance",["PALADIN:Protection"]="vigilance",["DRUID:Bear"]="vigilance",
}
function G.watcherLineFor(class,roleName) return watcherRings[roleWatcher[class..":"..roleName]] end
local artisanNames={
    [0]="Friendly with Guardians of Hyjal and the quest Friendly Advice",[1]="Guardians of Hyjal reputation and the Gloves specialization",
    [2]="Guardians of Hyjal reputation and the Shoulders specialization",[3]="Guardians of Hyjal reputation and the Boots specialization",
}
local roleFields={
    "role","profile","mageSchool","mage","warrior","general","items","slots","runs","set","bosses",
    "tier","raid","silk","honorGear","seals","artisan","artisanAll","raidPicks","armorPower","weaponCrit","raidHit",
    "raidUsage","runBoss","tierByStage","seedPod","stages","questCosts","reputations","repByFaction",
    "repTitles","hyjalRep","repItems","recipes","supplies","nav","paperDoll","dressSlots","gearNav",
    "byIndex","raidDrops","bonuses","trackedBag","deliana","hall","enchants","enchantPins"
}
local roleCache={}

function G.percent(n) return (string.format("%.1f",n):gsub("%.0$","")).."%" end
function G.withDrop(i,text) return i.dropLabel and (text.."  •  "..i.dropLabel) or text end
local function dropLabel(rate)
    if not rate then return end
    return (rate<5 and string.format("%.2f",rate):gsub("0+$",""):gsub("%.$","").."%" or G.percent(rate)).." drop"
end
local function realCost(id) return id>=272437 and 125 or id>=272427 and 50 or (id<=272405 or id==272410) and 100 or 75 end

local function addToRun(zone,id)
    local list=G.runs[zone]
    if not list then list={} G.runs[zone]=list end
    list[#list+1]=id
end
function G.add(id,name,source,zone,note,trade)
    local i={id=id,name=name,source=source,zone=zone,note=note,trade=trade,linkKey="i"..id}
    G.items[id]=i
    if zone then addToRun(zone,id) end
    return i
end
function G.ensureBoss(npc)
    local b=G.bosses[npc]
    if b then return b end
    local info=G.bossInfo[npc]
    if not info then return end
    b={id=npc,name=info[1],display=info[3],loot={}}
    G.bosses[npc]=b
    return b
end

function G.registerFact(id,where)
    local i=G.items[id]
    if i then return i end
    local guide=G.guides[G.class]
    local raw=G.facts[id] or (guide and guide.names[id])
    local name,source,zone,trade,rate,npcs
    if type(raw)=="string" then name=raw
    elseif type(raw)=="table" then
        name=raw[1]
        local k=raw[2]
        if type(k)=="number" then
            local info=G.bossInfo[k]
            npcs,zone,rate,trade=k,info[2],raw[3],raw[5]
            source=raw[4] or (info[4] and (info[4].." • "..info[1]) or info[1])
        elseif type(k)=="table" then npcs,source,zone,rate,trade=k,raw[3],raw[4],raw[5],raw[6]
        else source,zone,trade,rate=k,raw[3],raw[4],raw[5] end
    end
    i=G.add(id,name,where or source,zone,itemNotes[id],trade)
    if rate then i.dropRate,i.dropLabel=rate,dropLabel(rate) end
    local zones=G.sharedSources[id]
    if zones then i.zones=zones for _,z in ipairs(zones) do addToRun(z,id) end end
    if npcs then
        if type(npcs)=="number" then
            local b=G.ensureBoss(npcs)
            i.boss,b.loot[#b.loot+1]=npcs,id
        else
            i.sharedBoss=true
            for _,npc in ipairs(npcs) do
                local b=G.ensureBoss(npc)
                i.boss,b.loot[#b.loot+1]=i.boss or npc,id
            end
        end
    end
    if id==279833 and G.horde then
        i.rewardQuest,i.source=95483,"Thrall Needs to Know"
    elseif id==279910 then
        i.rewardQuest=G.horde and 95926 or 95925
        i.source=G.horde and "The Dark Crystal  •  Quest" or "Mapping the Way Forward  •  Quest"
    elseif id==13965 or id==13968 then
        i.rewardQuest=G.horde and 4974 or 5102
        i.source=G.horde and "For The Horde! (Rend)" or "General Drakkisath's Demise"
        if id==13968 then
            i.note=(G.horde and "" or "Start with the orders from Wyrmthalak in LBRS. ").."Use for 7% spell hit during a 20-second burst."
        end
    elseif id==19106 or id==19107 or id==19108 then
        i.rewardQuest=G.horde and 8272 or {8271,7202}
        i.source="Alterac Valley  •  "..(G.horde and "Hero of the Frostwolf" or "Hero of the Stormpike")
        i.note=id==19108 and not G.horde and "One-time Alliance reward. Check your quest log for Korrak the Bloodrager."
            or "Choose one reward. Check the other weapons before turning in."
    elseif G.questRewards[id] then i.rewardQuest=G.questRewards[id] end
    local vm=vendorMeta[id]
    if vm then
        i.vendor,i.rep,i.standingGoal=true,vm[1],vm[2]
        i.source=G.gearVendor(id,G.horde)
    elseif pvpRankNotes[id] or i.source=="Rank 14" then
        i.rank14=i.source=="Rank 14"
        i.vendor=true
        i.source,i.note=G.gearVendor(id,G.horde)
    end
    return i
end

local function addVendor(id,name,source,note)
    local i=G.add(id,name,source,nil,note)
    i.vendor=true
    return i
end
function G.isHardBgRep(id)
    local vm=vendorMeta[id]
    return vm~=nil and vm[1]>=3
end
function G.filterBgRep(list,limit)
    local keep=G.db and G.db.bgRep
    local out={}
    for _,id in ipairs(list) do
        if keep or not G.isHardBgRep(id) then
            out[#out+1]=id
            if limit and #out>=limit then break end
        end
    end
    return out
end
function G.mapList(src,horde)
    if not horde then return {unpack(src)} end
    local out={}
    for _,id in ipairs(src) do
        if id==15855 then out[#out+1]=12544 end
        local mapped=hordeSwap[id]
        if mapped==nil then out[#out+1]=id elseif mapped then out[#out+1]=mapped end
    end
    return out
end

-- Both Sergeant items are available to every class. Preserve the role's
-- preferred order, then include any missing variants as PvP alternatives.
function G.pvpPicks(entry,pos,horde,first)
    local picks=G.mapList(entry[3] or entry[1],horde)
    if first then table.insert(picks,1,first) end
    if pos==2 then
        local neck=horde and hordeSwap[274969] or 274969
        for _,id in ipairs(picks) do if id==neck then return picks end end
        picks[#picks+1]=neck
    elseif pos==15 then
        local cloak,cape=horde and hordeSwap[272698] or 272698,horde and hordeSwap[272699] or 272699
        local hasCloak,hasCape=false,false
        for _,id in ipairs(picks) do
            if id==cloak then hasCloak=true elseif id==cape then hasCape=true end
        end
        if not hasCloak then picks[#picks+1]=cloak end
        if not hasCape then picks[#picks+1]=cape end
    end
    return picks
end

function G.rebuildRankMaps()
    for _,s in ipairs(G.slots) do
        local rm={PvE={},PvP={},Raid={}}
        for n,id in ipairs(s.PvE) do rm.PvE[id]=n end
        for n,id in ipairs(s.PvP) do rm.PvP[id]=n end
        local rp=G.raidPicks[s.pos]
        if rp then for n,id in ipairs(rp) do rm.Raid[id]=n end end
        s.rankMap=rm
    end
end

local commonSets={
    Devilsaur={15062,15063},Ironfeather={15066,15067},["Dal'Rend"]={12939,12940},
    Deathbone={14620,14621,14622,14623,14624},Bloodmail={14611,14612,14614,14615,14616},
    Stormshroud={15056,15057,15058,21278},
}
function G.addSharedSets(sets)
    for name,ids in pairs(commonSets) do
        for _,id in ipairs(ids) do sets[id]=name end
    end
end

function G.activateRole(n)
    local guide=G.guides[G.class]
    local idx=guide.roles[n] and n or 1
    local role=guide.roles[idx]
    G.roles,G.db.gearRole=guide.roles,role.role
    G.insignia=G.horde and 274444 or 274445
    G.city,G.contact=G.horde and "Orgrimmar" or "Ironforge",G.horde and "Mokvar" or "Deliana"
    G.exchangeAt,G.pvpHall=G.contact..", "..G.city,G.horde and "Hall of Legends" or "Champions' Hall"

    local cacheKey=G.class..(G.horde and "H" or "A")..idx..(G.db and G.db.bgRep and "B" or "")
    local cached=roleCache[cacheKey]
    if cached then for _,k in ipairs(roleFields) do G[k]=cached[k] end return end

    G.role=role
    G.mageSchool=G.class=="MAGE" and role.role or nil
    G.mage=G.mageSchool~=nil and not G.horde
    G.warrior=G.class=="WARRIOR" and role.role=="Protection"
    G.general=not (G.mage or G.warrior)

    local f,p=G.horde and "H" or "A",{}
    for k,v in pairs(guide) do p[k]=v end
    p.six,p.order,p.swap,p.t1b,p.exchange=role.six,role.order,role.swap,role.t1b,{}
    for stage=1,4 do p.exchange[stage]=guide[f]+(stage-1)*(guide[f]>97000 and 1 or 16) end
    if G.warrior then p.baseTitle,p.title,p.raidTitle="Battlegear of Valor","Battlegear of Heroism","Battleplate of Glory"
    elseif G.mageSchool then p.baseTitle,p.title,p.raidTitle="Magister's Regalia","Sorcerer's Regalia","Manaflare Regalia" end
    G.profile=p

    G.items,G.slots,G.runs,G.set,G.bosses={},{},{},{},{}
    G.tier,G.raid,G.silk,G.honorGear,G.seals,G.artisan={},{},{},{},{},{}
    G.raidPicks,G.armorPower,G.weaponCrit,G.raidHit,G.runBoss={},{},{},{},{}
    G.raidUsage={top={},hyjal={}}
    for _,pair in ipairs(runPortraits) do
        G.runs[pair[1]]={}
        G.ensureBoss(pair[2])
        G.runBoss[pair[1]]=pair[2]
    end
    G.seedPod=addVendor(274379,"Rousing Seed Pod","Rhylin Stonethorn  •  Guardians of Hyjal  •  Revered",
        "Use the pod to raise your crafted tier limit from one piece to two.")
    G.seedPod.spell=1293805
    if G.mageSchool then for id=16698,16705 do G.set[id]="Dreadmist" end end

    G.addSharedSets(G.set)
    G.tierByStage={{},{},{},{}}
    for k,id in ipairs(guide.base) do
        local st=stages[k]
        local base=G.registerFact(id)
        local reward=G.registerFact(role.rewards[k],G.exchangeAt.."  •  Stage "..st)
        base.stage,base.reward,reward.stage,reward.base=st,reward.id,st,id
        base.stripPiece=base.name:gsub("^"..p.t0.."'s ",""):gsub("^"..p.t0.." ",""):gsub(" of "..p.t0.."$",""):gsub(" of the "..p.t0.."$","")
        G.set[id],G.set[reward.id]=p.t0,p.t05
        if #guide.roles>1 then
            for _,other in ipairs(guide.roles) do
                local alt=other.rewards[k]
                if alt~=reward.id then
                    base.alternates=base.alternates or {}
                    G.set[alt],base.alternates[alt]=p.t05,true
                end
            end
        end
        G.tier[k]=id
        G.tierByStage[st][#G.tierByStage[st]+1]=id
    end

    local raidBySlot,blueBySlot={},{}
    for k,row in ipairs(tokens) do
        local tid=row[1]+guide.offset
        local t=G.add(tid,"Corrupted "..row[2].." of the "..p.token,row[5] or "Drop unconfirmed",row[6])
        local rate=row[8] and row[8][guide.offset+1]
        if rate then t.dropRate,t.dropLabel=rate,dropLabel(rate) end
        if row[7] then local b=G.ensureBoss(row[7]) t.boss,b.loot[#b.loot+1]=row[7],tid end
        local reward=G.registerFact(role.raid[k],"Loren Ravenlock  •  Mount Hyjal")
        t.quest,t.run,t.reward,t.token,t.qid=row[3],row[4],reward.id,tid,guide.qids and guide.qids[k]
        reward.token,reward.phase=tid,true
        G.set[reward.id],G.raid[k],raidBySlot[raidSlots[k]]=p.t1,tid,reward.id
    end

    local blue,epic=role[f][1],role[f][2]
    p.pvp=guide.names[blue[1]]:match("^Premier %S+")
    addVendor(G.insignia,G.horde and "Greater Insignia of the Horde" or "Greater Insignia of the Alliance",
        G.horde and G.pvpHall or "Master Sergeant Biggins  •  Champions' Hall","Break crowd control. Keep this equipped in PvP.")
    for _,row in ipairs(pvpPrices) do
        local k,cost,count,bg,seal,upgrade,rank=row[1],row[2],row[3],row[4],row[5],row[6],row[7]
        local i=addVendor(blue[k],guide.names[blue[k]],G.horde and G.pvpHall or "Captain Dirgehammer, Stormwind")
        local j=addVendor(epic[k],guide.names[epic[k]],"Rank "..rank.."  •  Emboldened Seal")
        i.epic,j.blue,i.honor,i.marks,i.bg,j.honor,j.seal,j.rank=j.id,i.id,cost,count,bg,upgrade,seal,rank
        G.seals[seal],blueBySlot[pvpSlots[k]],G.honorGear[#G.honorGear+1]=j,i.id,i.id
        if k<=6 then G.set[i.id],G.set[j.id],G.silk[#G.silk+1]="Premier",G.horde and "Warlord" or "Field Marshal",i.id end
    end

    local function addReal(id)
        local c=realCost(id)
        local i=G.registerFact(id,"Pix Xizzix, Booty Bay  •  "..c.." Reals")
        i.vendor,i.reals=true,c
    end
    for _,id in ipairs(role.order) do addReal(id) end
    if role.swap then for _,id in pairs(role.swap) do addReal(id) end end

    local slotByPos={}
    for n,pos in ipairs(positions) do
        local entry=role.lists[pos]
        local rawPve,rawRaid=G.mapList(entry[1],G.horde),G.mapList(entry[2] or entry[1],G.horde)
        local pve,raid=G.filterBgRep(rawPve),G.filterBgRep(rawRaid)
        local battle=G.pvpPicks(entry,pos,G.horde,blueBySlot[pos] or pos==13 and G.insignia)
        local pool,seen={},{}
        for _,list in ipairs({rawPve,rawRaid,battle,role.options and role.options[pos]}) do
            for _,id in ipairs(list) do
                if not seen[id] then G.registerFact(id) pool[#pool+1]=id seen[id]=true end
            end
        end
        local label=pos==18 and ((G.class=="MAGE" or G.class=="PRIEST" or G.class=="WARLOCK") and "Wand"
            or (G.class=="SHAMAN" or G.class=="DRUID" or G.class=="PALADIN") and "Relic")
            or (pos==17 and role.role=="Protection" and "Shield") or (pos==16 and G.warrior and "One-hand") or slotNames[n]
        local s={name=label,pos=pos,PvE=pve,PvP=battle,raid=raidBySlot[pos],pool=pool,pair=pos==11 or pos==13}
        G.slots[#G.slots+1],G.raidPicks[pos],slotByPos[pos]=s,raid,s
        if s.raid then G.items[s.raid].slot=s end
        s.hyjal,s.weapons=G.endgameOptions(G.class,role.role,pos,G.horde)
        if s.hyjal then
            local i=G.registerFact(s.hyjal)
            i.phase,i.slot=true,s
        end
        for _,id in ipairs(s.weapons or {}) do G.registerFact(id).slot=s end
        for _,id in ipairs(pool) do
            local i=G.items[id]
            if i.slot and i.slot.pos==16 and pos==17 then i.offhand=s else i.slot=s end
            if i.epic then G.items[i.epic].slot=s end
            if i.base then s.base,G.items[i.base].slot=i.base,s end
        end
    end

    for _,rep in ipairs(role.rep) do
        local pos,index,a,h=rep[1],rep[2],rep[4],rep[5]
        local id=G.horde and h or a
        local i=G.registerFact(id)
        i.vendor,i.rep=true,index
        local s=slotByPos[pos]
        if s and not i.slot then
            i.slot,s.pool[#s.pool+1]=s,id
        end
    end

    -- Barrow Deeps (10-man) reputation signet rings from The Watchers (Friendly -> Exalted).
    local wLine=G.watcherLineFor(G.class,role.role)
    if wLine and slotByPos[11] then
        local rs=slotByPos[11]
        for tier,wid in ipairs(wLine) do
            local i=G.registerFact(wid)
            i.vendor,i.factionId,i.standingGoal=true,2819,4+tier
            if not i.slot then i.slot,rs.pool[#rs.pool+1]=rs,wid end
        end
        -- Insert Exalted Watchers ring into Raid picks (slot 3 for Bear to keep armor rings #1-#2, slot 2 elsewhere).
        local rp=G.raidPicks[11]
        local exId=wLine[4]
        local exists=false
        for _,x in ipairs(rp) do if x==exId then exists=true break end end
        if not exists then
            table.insert(rp,role.role=="Bear" and math.min(3,#rp+1) or math.min(2,#rp+1),exId)
        end
    end

    G.artisanAll={}
    for _,other in ipairs(guide.roles) do
        if other.craft then
            for _,m in ipairs(craftMap) do G.artisanAll[other.craft+m[2]]=raidSlots[m[1]] end
        end
    end
    if role.craft then
        local prof=guide.armor=="C" and "Tailoring 300 or AH" or guide.armor=="P" and "Blacksmithing 300 or AH" or "Leatherworking 300 or AH"
        for _,m in ipairs(craftMap) do
            local reward=G.items[role.raid[m[1]]]
            local cid=role.craft+m[2]
            local note=guide.armor=="P" and "Check the Blacksmithing plans for the required specialization."
                or ("Pattern requires "..artisanNames[m[2]]..".")
            local i=G.add(cid,reward.name,prof,nil,note,true)
            i.raidVersion,i.slot,i.craftOffset=reward.id,reward.slot,m[2]
            reward.crafted,G.set[cid]=cid,p.t1
            reward.slot.pool[#reward.slot.pool+1],G.artisan[#G.artisan+1]=cid,cid
        end
        table.sort(G.artisan)
    end

    for _,id in ipairs(G.tier) do
        local b=G.items[id]
        local s=G.items[b.reward].slot
        if s then
            b.slot,s.base=s,id
            local has=false
            for _,pid in ipairs(s.pool) do if pid==id then has=true break end end
            if not has then s.pool[#s.pool+1]=id end
        end
    end

    G.applySpecialist()
    G.rebuildRankMaps()
    G.initJourney()
    G.initAdvice()
    G.initMarket()
    if G.initEnchants then G.initEnchants() end
    G.initTravel()
    G.initPages()

    local tracked={[20558]=true,[20559]=true,[20560]=true,[274895]=true,[21982]=true,[22224]=true,[21987]=true,[21988]=true,[22138]=true}
    for id in pairs(G.seals) do tracked[id]=true end
    for id,i in pairs(G.items) do
        tracked[id]=true
        if not i.honor and not i.reals then i.originText=(i.zone and (i.zone.."  /  ") or "")..(i.source or "") end
    end
    G.trackedBag=tracked

    local snap={}
    for _,k in ipairs(roleFields) do snap[k]=G[k] end
    roleCache[cacheKey]=snap
end
