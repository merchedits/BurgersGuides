-- Class specialist data: Mage schools, spell power, hit, Sorcerer 6-piece and raid usage;
-- Protection Warrior hit and Hyjal usage.
local _,G=...

local schoolIcons={Arcane="Spell_Nature_StarFall",Fire="Spell_Fire_FlameBolt",Frost="Spell_Frost_FrostBolt02"}
local schoolTags={
    Arcane="|TInterface\\Icons\\Spell_Nature_StarFall:15:15:0:0|t Arcane  •  ",
    Fire="|TInterface\\Icons\\Spell_Fire_FlameBolt:15:15:0:0|t Fire  •  ",
    Frost="|TInterface\\Icons\\Spell_Frost_FrostBolt02:15:15:0:0|t Frost  •  ",
    ["Fire / Frost"]="|TInterface\\Icons\\Spell_Fire_FlameBolt:15:15:0:0|t Fire / |TInterface\\Icons\\Spell_Frost_FrostBolt02:15:15:0:0|t Frost  •  ",
}
local magePower={
    [20214]=88,[20220]=88,[22383]=94,[20070]=88,[13964]=72,[276632]=74,[18396]=72,[271928]=72,[287034]=68,[274647]=54,
    [20069]=88,[13937]=90,[22335]=72,[18534]=72,[280023]=72,[280082]=66,[18353]=70,[19102]=74,[19101]=74,[272083]=72,
    [19315]=29,[18316]=15,[22253]=18,[11904]=21,[22329]=0,[221344]=16,[17067]=21,
    [944]={Fire=100,Frost=100,["Fire / Frost"]=100},[19308]={Arcane=31},[19310]={Frost=31},[19311]={Fire=37}
}
local mageHit={
    [11662]=1,[12103]=1.3,[13213]=1,[13374]=1,[16687]=0.9,[19325]=1,[22231]=1,[22267]=1,[22311]=1,[22329]=0.5,
    [22335]=1,[22339]=1,[22383]=1,[22403]=1,[226930]=1,[226933]=1,[272406]=1,[272411]=1,[273905]=0.9,[273906]=0.9,
    [278304]=1.2,[278210]=1,[278389]=1.6,[278395]=1.3,[278495]=1.1,[278539]=1.1,[278659]=1,[279047]=1,
    [280057]=1.8,[280082]=1.5,[280450]=1.2,[280451]=1.1,[280454]=1,[287018]=1,[287036]=0.5
}
local mageCrit={[20069]=2,[20220]=2,[20070]=1,[20214]=1,[18534]=1,[18353]=1,[287034]=1,[18316]=0.5,[22329]=1}
local mageArmorSP={
    [226935]=21,[22267]=33,[18727]=30,[280072]=21,[270099]=18,[10033]=19,
    [226936]=7,[19050]=17,[19059]=25,[18681]=20,[18720]=7,[22412]=15,[17732]=13,[13185]=8,[13867]=12,
    [226932]=16,[14152]=40,[280057]=21,[18385]=27,[13314]=23,[11924]=18,
    [226929]=7,[19595]=22,[18497]=12,[254123]=11,[11962]=7,
    [226930]=12,[13253]=23,[14146]=9,[287018]=11,[13863]=12,
    [226934]=11,[18405]=20,[272393]=19,[11662]=12,[19094]=18,[19090]=18,[18740]=12,
    [226933]=19,[13170]=30,[22752]=28,[22747]=28,[280025]=22,[270127]=14,[10009]=14,[13865]=14,
    [226931]=21,[22231]=4,[11822]=20,[18102]=18,[254129]=16,
    [3075]=43,[18408]=33,[13369]=29,[11782]=27,[14136]=40,[14340]=30,[18307]=24,
}
G.mageArmorSP=mageArmorSP
local warriorHit={
    [12640]=2,[12651]=0.9,[12936]=1,[13142]=1,[17713]=1,[18323]=1,[19325]=1,[20517]=1,[22150]=1,[22384]=1,
    [22411]=1.5,[22672]=1,[22651]=1,[226871]=0.7,[272408]=1,[272414]=1,[272415]=1,[275736]=1.3,[280010]=0.8,[280020]=0.5,[280908]=1.1
}
local warriorHyjal={
    [13952]=25.8,[280022]=25.4,[15806]=7.7,[19321]=45.3,[12602]=31.4,[280063]=5,
    [18323]=35.5,[12651]=18.8,[280020]=17.8,[272437]=68.3,[18466]=44.8,[272440]=10.9,
    [19325]=55.1,[272408]=51.2,[17713]=15.6,[22411]=33.9,[226869]=30.6,[12640]=10.9,
    [275736]=73.9,[22150]=13.1,[19491]=2,[226867]=55.7,[16733]=20,[20517]=7.8,
    [272414]=37.3,[272415]=37,[18495]=5.6,[226872]=19.7,[12895]=19.2,
    [226865]=62.7,[280010]=9.1,[12936]=8.2,[226870]=69.1,[16737]=9,
    [226866]=33.8,[13142]=31.1,[272403]=17.8,[13498]=33.6,[226868]=33.4,
    [226871]=50,[16734]=17.9
}
local mageExtras={
    PvE={[19308]=1,[944]=1,[19311]=1,[19310]=1,[19108]=1,[3075]=3,[18408]=3,[276632]=3,[18720]=2},
    PvP={[944]=1,[19311]=1,[19310]=1,[19108]=2,[942]=3}
}
local mageNotes={
    [22267]="33 spell power even when you need no hit.",[22403]="Hit and spell power.",
    [279833]="Useful against humanoids.",[18681]="Close to the costly Timbermaw craft.",
    [19050]="Strong standalone shoulders.",[13374]="Boss hit option.",
    [14152]="40 spell power, 1% crit and 375–625 mana on use. Wear six Sorcerer pieces outside chest and waist to fit both Archmage crafts.",
    [14513]="Learn at Tailoring 295.",
    [14146]="2% crit. Keep Sorcerer's Gauntlets if changing would break a set bonus.",
    [18405]="20 spell power and 1% crit. Keep Ban'thok Sash while you need its hit.",
    [22231]="Use for raid hit before the timed run.",
    [22433]="11 spell power and 1% crit. Pair with Songstone for dungeons.",
    [13001]="Get Songstone before spending gold.",[22268]="Especially strong against dragonkin.",
    [19812]="Swap in against undead.",[12930]="Best in marsh and swamp areas.",
    [18468]="21 Arcane damage and 4 mana every 5 sec.",[260205]="Use against naga and satyrs.",
    [22383]="Pair with Therazane's Touch or Obsidian Bauble. A staff can save you the crafting cost.",
    [13964]="Pair with Tome of the Lost. A practical dungeon drop while saving for Sageblade.",
    [277504]="Use on Witchblade for Wit's Edge.",[276632]="Situational AoE option.",
    [274647]="Keep Revelation until you can replace the full setup.",
    [13937]="Farmable in Scholomance. Buffs your group and frees you from needing an off-hand.",
    [22335]="Join a group summoning him in The Beast's room.",
    [20069]="2% crit. A strong staff if already Exalted. Try Gandling before starting the grind.",
    [20220]="2% crit. A strong staff if already Exalted. Try Gandling before starting the grind.",
    [944]="School damage only benefits Frost and Fire.",[19315]="Flexible across specs.",
    [18316]="A quick alternative to grinding Alterac Valley.",
    [22253]="18 spell power. Drakkisath also drops Draconic Infused Emblem.",
    [249385]="For a dungeon wand, try Baron Rivendare in Stratholme.",
    [22408]="Matches Bonecreeper Stylus at 11 spell power. Trades Intellect for Stamina.",
    [287036]="Situational Stamina and 0.5% hit swap.",[942]="Frost damage only.",
    [20036]="Shares a reward choice with Arcane Crystal Pendant.",
    [20037]="16 spell power. Shares a reward choice with Fire Ruby.",
    [10248]="Only consider the Fiery Wrath suffix. Compare its tooltip.",
    [18408]="Fire damage.",[3075]="Fire damage.",[270099]="Not part of Magister's Regalia.",
    [270276]="For forests and grasslands.",[270225]="For forests and grasslands.",[269741]="Against furbolgs.",
    [280082]="Useful while short on hit. Compare both hands before switching.",
    [14136]="40 Frost and Shadow damage.",
    [278389]="Wear these with five Manaflare pieces to keep the set bonus.",
    [278304]="Pair with Draconic Infused Emblem. The Prism's damage effect triples against elves.",
}
local warriorNotes={
    [13952]="Frost damage adds threat. Carry a physical weapon for Frost-immune enemies.",
    [280022]="Stamina and block value for a shield build.",
    [11684]="Rare extra-attack weapon. Take it if it drops, but don't wait for it.",
    [19321]="High block value for Shield Slam.",
    [12602]="10 Defense. A practical shield while you work on Alterac Valley Exalted.",
    [18466]="30 block value. Pairs with either Undermine trinket.",
    [12640]="Strong threat option. No Stamina.",
    [12895]="Requires a Pristine Hide of the Beast.",
    [287033]="Threat option. Keep Sabatons for Stamina.",
}
local specials={[19812]="Anti-undead",[12930]="Swamp trinket",[260205]="Naga and satyrs",[277504]="Witchblade upgrade"}
local otherMageRaid={[279047]=9,[278659]=6,[280453]=7}
local magePhase1={[17]=17067,[18]=278226,[11]=278395,[13]=278304,[2]=278495,[15]=278539,[9]=278210,[7]=278389}
G.magePhase1,G.otherMageRaid=magePhase1,otherMageRaid
local mageBiS={280455,278495,280454,278539,280450,278210,280451,18405,278389,280452,272406,278395,22268,278304,22383,17067,278226}
local mainPvE,mainPvP={22383,13964,20070,18396},{22383,18396,13964}
local staffPvE,staffPvP={20069,13937,18534,22335},{13937,20069,19102}
local magePoolExtras={
    [16]={944,276632,274647,19102,271928,287034},[17]={19310,19311},[18]={19108,11748},
    [11]={942,12926},[13]={20036,219345,274615,269741},[1]={3075,270099},
    [3]={11782,17732,13867},[5]={14340,14136},[9]={10248},[10]={18408},[7]={10009},[8]={18307,13369},
}
local fireSchool={3075,18408,13369,10248,12926,20036,19311,11748,279047}
local frostSchool={11782,14136,14340,942,19108,19310,18307}
local staves={944,13937,22335,18534,20069,20220,280023,280082,18353,19102,19101}

-- Arcane raid usage (generated by tools/refresh_raid_usage.py)
local arcaneUsage={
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

-- Hypewire, December 13 (Fire / Frost).
local schoolUsage={
    Fire={
        [226935]=64,[22267]=27,[3075]=2,[22403]=83,[12103]=6,[20037]=5,
        [226936]=82,[18681]=4,[16689]=3,[14152]=72,[280057]=14,[226932]=5,[226934]=35,
        [272393]=24,[11662]=20,[226933]=83,[13170]=7,[16687]=3,[226931]=83,
        [22231]=4,[16682]=3,[226929]=90,[16683]=2,[18497]=2,[226930]=89,
        [16684]=3,[18408]=2,[272406]=88,[22339]=35,[12543]=16,[13968]=72,
        [272438]=53,[22268]=30,[272411]=94,[15421]=1,[944]=44,[22335]=12,[22383]=11,
        [22253]=7,[18316]=6,[19315]=5,[13938]=70,[22408]=18,[11748]=3
    },
    Frost={
        [226935]=45,[22267]=42,[18727]=5,[22403]=75,[20037]=7,[12103]=6,
        [226936]=71,[18681]=8,[11782]=5,[14152]=64,[280057]=17,[226932]=6,[226934]=47,
        [272393]=24,[11662]=17,[226933]=73,[13170]=12,[16687]=8,[226931]=73,
        [11822]=8,[18102]=6,[226929]=91,[16683]=2,[226930]=90,[13253]=3,
        [272406]=84,[12543]=30,[22339]=22,[272438]=66,[13968]=62,[22268]=37,
        [272411]=95,[944]=30,[13964]=18,[13937]=15,[22253]=13,[19310]=7,
        [18316]=6,[13938]=47,[19108]=38,[22408]=8
    }
}

function G.mageSchoolOverrides(school,horde,boots,insignia)
    if school~="Fire" and school~="Frost" then return end
    local fire=school=="Fire"
    local tome=fire and 19311 or 19310
    local wand=fire and 13938 or 19108
    local ring=fire and 12926 or 942
    local questRing=horde and 12545 or 12543
    local pve={
        [16]={22383,944,13964},[17]={tome,19315,18316},[18]={wand,fire and 11748 or 13938,22408},
        [11]=fire and {12926,22433,questRing} or {22433,questRing,942},[13]={272438,22268,13968},
        [1]=fire and {3075,22267,226935} or {22267,18727,226935},
        [3]=fire and {226936,19050,18681} or {11782,226936,19050},
        [5]=fire and {14152,13314,226932} or {14152,14136,14340},
        [10]=fire and {18408,13253,226930} or {13253,14146,226930},
        [7]={13170,226933,280025},[8]={fire and 13369 or 18307,226931,18102}
    }
    local raid={
        [16]={944,22383,fire and 22335 or 13964,13937},[17]={tome,19315,22253,18316},[18]=pve[18],
        [11]={272406,275982,22339,fire and 12926 or 22433},
        [13]=fire and {13968,272438,22268} or {272438,13968,22268},
        [1]={226935,22267,fire and 3075 or 18727},[3]={226936,fire and 19050 or 11782},
        [5]=fire and {14152,280057} or {14152,14136,280057,14340},
        [6]=fire and {11662,18405,272393},
        [10]={226930,fire and 18408 or 13253},[8]={226931,fire and 13369 or 18307,22231}
    }
    local pvp={
        [16]={22383,944,13964},[17]={tome,19315,18316},[18]={wand,fire and 11748 or 13938,22408},
        [11]={ring,272406,22433},[13]={insignia,272438,13968},
        [8]={boots,226931,fire and 13369 or 18307}
    }
    return pve,raid,pvp,tome
end

G.schoolIcons=schoolIcons
function G.schoolTag(i) return i.school and schoolTags[i.school] or "" end
function G.power(id,school)
    if not G.mageSchool then return end
    local v=magePower[id]
    if type(v)=="table" then return school and v[school] or nil end
    return v
end
function G.raidTarget(i)
    if not i.slot then return false end
    if i.token and i.token~=i.id then return true end
    if G.mageSchool and i.school and G.mageSchool~="Arcane" and not i.focus then return false end
    return i.slot.raid==i.id or i.slot.hyjal==i.id or (G.mageSchool and otherMageRaid[i.id]~=nil) or false
end

function G.endgameLabel(i)
    if i.token then return i.reward and "Endgame  •  Tier 1 token" or "Endgame  •  Tier 1" end
    if i.raidVersion then return "Endgame  •  Crafted Tier 1" end
    if i.phase and G.raidTarget(i) then return i.raidBiS and "Endgame BiS" or "Endgame  •  Raid drop" end
end

local schoolOf={[19308]="Arcane",[18468]="Arcane",[944]="Fire / Frost"}
for _,id in ipairs(fireSchool) do schoolOf[id]="Fire" end
for _,id in ipairs(frostSchool) do schoolOf[id]="Frost" end
function G.mageFits(school,id)
    return school=="Arcane" or not schoolOf[id] or schoolOf[id]==school or id==944
end
function G.mageExtra(id,mode,school)
    if school~="Arcane" and schoolOf[id] then return end
    return mageExtras[mode] and mageExtras[mode][id]
end
function G.extraRank(id,mode)
    if G.mage then return G.mageExtra(id,mode,G.mageSchool) end
end
G.magePoolExtras=magePoolExtras
function G.mageList(school,list,targets,limit)
    local out,seen={},{}
    local function add(id)
        local tag=schoolOf[id]
        if not seen[id] and (not tag or tag==school or id==944) and (not limit or #out<limit) then
            out[#out+1],seen[id]=id,true
        end
    end
    for _,id in ipairs(targets or {}) do add(id) end
    for _,id in ipairs(list) do add(id) end
    return out
end

function G.mageWeapons(school)
    local main,staff=G.filterBgRep(mainPvE,3),G.filterBgRep(staffPvE,3)
    if school=="Arcane" then return main,mainPvP,staff,staffPvP end
    return main,mainPvP,G.mageList(school,staff,{944},3),G.mageList(school,staffPvP,{944},3)
end

function G.applySpecialist()
    local items=G.items
    if G.warrior then
        G.raidHit=warriorHit
        G.runBoss["Blackmaw Hold"],G.runBoss["Dire Maul"],G.runBoss["Stratholme Live"],G.runBoss["Lower Blackrock Spire"]=247195,11490,10808,9568
        G.raidUsage=G.horde and {top={},hyjal={}} or {top={},hyjalCount=4766,hyjalChecked="2026-12-15",hyjal=warriorHyjal}
        for id,note in pairs(warriorNotes) do if items[id] then items[id].note=note end end
        if G.horde and items[12602] then items[12602].note="10 Defense. A practical shield while you work on Frostwolf Exalted." end
        return
    end
    if not G.mageSchool then return end

    G.raidHit,G.weaponCrit,G.armorPower=mageHit,mageCrit,mageArmorSP
    G.runBoss["Dire Maul"],G.runBoss["Blackmaw Hold"]=11486,247231
    local pat=G.registerFact(14513)
    pat.pattern=true
    G.registerFact(277504)

    -- Alliance has separate one-hand and staff lists. Raid drops are shared.
    if G.mage then
        local main=G.slots[1]
        main.name="One-hand"
        local staff={name="Staff",pos=16,pool={944,20069,13937,22335,18534,280023,280082,18353,19102}}
        main.PvE,main.PvP,staff.PvE,staff.PvP=G.mageWeapons(G.mageSchool)
        table.insert(G.slots,2,staff)
        for _,id in ipairs(staff.pool) do G.registerFact(id).slot=staff end
        main.pool={22383,20070,276632,13964,18396,271928,287034,274647}
        for _,id in ipairs(main.pool) do G.registerFact(id).slot=main end
        for _,s in ipairs(G.slots) do
            local extras=magePoolExtras[s.pos]
            if extras and s~=staff then
                local seen={}
                for _,id in ipairs(s.pool) do seen[id]=true end
                for _,id in ipairs(extras) do
                    if not seen[id] then
                        local i=G.registerFact(id)
                        if not i.slot then i.slot=s end
                        s.pool[#s.pool+1]=id
                        seen[id]=true
                    end
                end
            end
        end
        if items[10248] then items[10248].variant=true end
    end
    for _,s in ipairs(G.slots) do
        local p1=magePhase1[s.pos]
        if p1 then
            local i=G.registerFact(p1)
            i.slot,i.phase,s.raid=s,true,p1
        end
    end
    for id in pairs(otherMageRaid) do
        local i=G.registerFact(id)
        i.phase=true
        for _,s in ipairs(G.slots) do
            if s.pos==otherMageRaid[id] then
                i.slot=s
                s.pool[#s.pool+1]=id
                break
            end
        end
    end
    for _,id in ipairs(mageBiS) do if items[id] then items[id].raidBiS=true end end
    for id,note in pairs(mageNotes) do if items[id] then items[id].note=note end end
    for id,tag in pairs(specials) do if items[id] then items[id].special=tag end end
    if G.horde then
        if items[22433] then items[22433].note="11 spell power and 1% crit. Pair with Eye of Orgrimmar for dungeons." end
        if items[13001] then items[13001].note="Get Eye of Orgrimmar before spending gold." end
    end
    for id,tag in pairs(schoolOf) do if items[id] then items[id].school=tag end end
    for _,id in ipairs(staves) do if items[id] then items[id].staff=true end end
    for id in pairs(magePower) do if items[id] then items[id].handPower=true end end

    local school=G.mageSchool
    if school=="Arcane" then
        G.raidUsage={
            topDate=arcaneUsage.topDate,topCount=arcaneUsage.topCount,top=arcaneUsage.top,
            hyjalChecked=arcaneUsage.hyjalChecked,hyjalCount=arcaneUsage.hyjalCount,
            hyjal=G.horde and {} or arcaneUsage.hyjal
        }
        return
    end
    local fire=school=="Fire"
    local pve,raid,pvp,tome=G.mageSchoolOverrides(school,G.horde,G.role[G.horde and "H" or "A"][1][6],G.insignia)
    items[22383].note="Pair with "..items[tome].name..". Elemental Mage Staff replaces both hands."
    items[tome].note=(fire and "37 Fire" or "31 Frost").." damage. Requires a one-handed weapon."
    items[944].note="100 Fire and Frost damage. Staff enchants and imbues are outside the SP comparison."
    items[944].school=school
    if fire and items[12926] then items[12926].note="24 Fire damage. Check the random enchantment before rolling." end
    for _,i in pairs(items) do
        i.focus=i.school==school
        i.raidBiS=nil
    end
    for _,s in ipairs(G.slots) do
        local pos=s.pos
        if not (G.mage and pos==16) then
            s.PvE,s.PvP=G.mageList(school,s.PvE,pve[pos],3),G.mageList(school,s.PvP,pvp[pos],3)
        end
        s.pool=G.mageList(school,s.pool)
    end
    for pos,list in pairs(G.raidPicks) do G.raidPicks[pos]=G.mageList(school,list,raid[pos]) end
    -- Keep opposite-school items out of Dungeons and Reputations for Fire/Frost builds.
    for _,i in pairs(items) do
        if i.school and not i.focus then i.wrongSchool=true end
    end
    for zone,list in pairs(G.runs) do
        local keep={}
        for _,id in ipairs(list) do
            if not (items[id] and items[id].wrongSchool) then keep[#keep+1]=id end
        end
        G.runs[zone]=keep
    end
    G.raidUsage={topDate="2026-12-13",topCount=fire and 190 or 193,hyjal={},top=schoolUsage[school]}
end
