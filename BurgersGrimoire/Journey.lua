local _,G=...

local branches={
    [8962]="Hive'Regal, Silithus: Druidical Remains.",[8963]="Frostwhisper Gorge, Winterspring: Starbreeze Village Relic.",
    [8964]="Tyr's Hand, Eastern Plaguelands: Brilliant Sword of Zealotry.",[8965]="Purgation Isle, Hillsbrad: Soul Ashes of the Banished.",
    [8966]="LBRS: Mor Grayhoof in Voone's room.",[8967]="Dire Maul East: Isalien in Alzzin's room.",
    [8968]="Stratholme Live: Jarien and Sothos in Balnazzar's room.",[8969]="Scholomance: Kormok in Ras Frostwhisper's room."
}
local repeats={[8985]=8963,[8986]=8962,[8987]=8964,[8988]=8965,[8989]=8966,[8990]=8967,[8991]=8968,[8992]=8969}
local hordeQuest={[8922]=8923,[8977]=8978,[8929]=8930,[8997]=8998}
local routes={
    [8945]={{"Stratholme Undead","Timed Baron run"}},
    [8948]={{"Dire Maul","North • Library visit only"}},
    [8949]={{"Dire Maul","Ogre Warbeads",21982,25},{"Lower Blackrock Spire","Ogre Warbeads",21982,25}},
    [8950]={{"Dire Maul","West • Jeering Spectre's Essence",22224}},
    [9015]={{"Blackrock Depths","Arena • Theldren"}},
    [8961]={{"Blackrock Depths","Lord Incendius",21987},{"Upper Blackrock Spire","Pyroguard Emberseer",21988}},
    [8966]={{"Lower Blackrock Spire","Summon Mor Grayhoof"}},
    [8967]={{"Dire Maul","East • Summon Isalien"}},
    [8968]={{"Stratholme Live","Summon Jarien and Sothos"}},
    [8969]={{"Scholomance","Summon Kormok"}},
    [8994]={{"Upper Blackrock Spire","Blackrock Bracers",22138,40},{"Lower Blackrock Spire","Blackrock Bracers",22138,40}},
    [8995]={{"Upper Blackrock Spire","Summon Lord Valthalak"}},
}
local standings={"Hated","Hostile","Unfriendly","Neutral","Friendly","Honored","Revered","Exalted"}

function G.baseQuest(id) return repeats[id] or id end

function G.done(id)
    if not id then return false end
    if type(id)=="table" then
        for _,q in ipairs(id) do if G.done(q) then return true end end
        return false
    end
    local p=G.pass
    if p then
        local v=p.done[id]
        if v~=nil then return v end
        p.dDone=true
    end
    local check=C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
    local res=check and check(id) or false
    if p then p.done[id]=res end
    return res
end

function G.active(id)
    if not id or not (C_QuestLog and C_QuestLog.IsOnQuest) then return false end
    local p=G.pass
    if p then
        local v=p.active[id]
        if v~=nil then return v end
        p.dActive=true
    end
    local res=C_QuestLog.IsOnQuest(id) or false
    if p then p.active[id]=res end
    return res
end

function G.nextStage()
    local p=G.pass
    if p and p.nextStage then return p.nextStage end
    local res=1
    for i=4,1,-1 do
        local steps=G.stages[i].steps
        if G.done(steps[#steps][1]) then res=i+1 break end
        for _,id in ipairs(G.tierByStage[i]) do
            local base=G.items[id]
            if G.owned(base.reward) then res=i+1 break end
            if base.alternates then
                for alt in pairs(base.alternates) do if G.count(alt,true)>0 then res=i+1 break end end
                if res>1 then break end
            end
        end
        if res>1 then break end
    end
    if p then p.nextStage=res end
    return res
end

function G.stageDone(n) return n<G.nextStage() end

function G.step(row)
    local ids=row[1]
    local n=type(ids)=="table" and #ids or 1
    for k=1,n do
        local id=n==1 and type(ids)=="number" and ids or ids[k]
        if G.done(id) then return "Done",row[3] end
        if G.active(id) then
            local ready=C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(id)
            return ready and "Turn in" or "Active",branches[repeats[id] or id] or row[3]
        end
    end
    return "",row[3]
end

function G.nextStep(n)
    if G.stageDone(n) then return end
    local pending
    for k,row in ipairs(G.stages[n].steps) do
        local state=G.step(row)
        if state=="Active" or state=="Turn in" then return k end
        if state=="" and not pending then pending=k end
    end
    return pending
end

function G.tierRuns()
    local p=G.pass
    if p and p.tierRuns then return p.tierRuns end
    local out,ns={},G.nextStage()
    for n=math.max(3,ns),4 do
        for k,row in ipairs(G.stages[n].steps) do
            local ids=row[1]
            local list=type(ids)=="table" and ids or nil
            for idx=1,(list and #list or 1) do
                local id=list and list[idx] or ids
                local options=routes[repeats[id] or id]
                if options and G.active(id) and not G.done(id)
                    and (id==8948 or not (C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(id))) then
                    for _,r in ipairs(options) do
                        local zone,label,item,total=r[1],r[2],r[3],r[4]
                        local have=item and G.count(item) or 0
                        if have<(total or 1) then
                            if total then label=label.."  "..have.."/"..total end
                            out[zone]={label=label,stage=n,step=k,choice=#options>1 and total~=nil}
                        end
                    end
                end
            end
        end
    end
    if p then p.tierRuns=out end
    return out
end

function G.tokenStatus(t)
    if G.owned(t.reward) or G.done(t.qid) then return "Complete" end
    if G.active(t.qid) then return "On quest" end
    if not t.qid and C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        if not G.questTitles then
            G.questTitles={}
            for n=1,C_QuestLog.GetNumQuestLogEntries() do
                local q=C_QuestLog.GetInfo(n)
                if q and not q.isHeader and not (issecretvalue and issecretvalue(q.title)) and q.title then
                    G.questTitles[q.title]=true
                end
            end
        end
        if G.questTitles[t.quest] then return "On quest" end
    end
    return G.location(t.id)
end

function G.origin(i)
    if i.honor or i.reals then return G.vendorCost(i) end
    return i.originText or ((i.zone and i.zone.."  /  " or "")..i.source)
end

function G.runIndex()
    if not GetInstanceInfo then return end
    local name,kind,_,_,_,_,_,id=GetInstanceInfo()
    if kind~="party" and kind~="raid" then return end
    local zone=G.instance[id] or (name=="The Shaper's Terrace" and "Shaper's Terrace" or name)
    for n,z in ipairs(G.runOrder) do if z==zone then return n end end
end

local repBase={[4]=0,[5]=3000,[6]=9000,[7]=21000,[8]=42000}
local repTop={[4]=3000,[5]=9000,[6]=21000,[7]=42000,[8]=43000}
function G.reputation(row)
    local goal=standings[row[3]]..(row[1]==529 and " (Tier 0.5)" or "")
    local f=C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(row[1])
    if not f or not standings[f.reaction] then return "Unknown",goal.." required. Check your Reputation panel." end
    local label=standings[f.reaction]
    if f.reaction>=row[3] then return G.green..label.."|r",goal.." reached." end
    if f.nextReactionThreshold and f.currentStanding and f.nextReactionThreshold>f.currentStanding then
        return label,(f.nextReactionThreshold-f.currentStanding).." to "..standings[f.reaction+1].."  •  Goal  "..goal
    end
    return label,"Goal  "..goal
end
function G.repBarInfo(row)
    local f=C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(row[1])
    local goal=row[3] or 8
    local goalPct=math.max(0,math.min(1,(goal-4)/4))
    if not f or not standings[f.reaction] then
        return {known=false,pct=0,goalPct=goalPct,goal=goal,tierGoal=row[1]==529,goalLabel=standings[goal]..(row[1]==529 and " (Tier 0.5)" or ""),label="Unknown",detail="Check your Reputation panel in-game."}
    end
    local r=f.reaction
    local lo=f.currentReactionThreshold or repBase[r] or 0
    local hi=f.nextReactionThreshold or repTop[r] or (lo+1)
    local cur=f.currentStanding or lo
    local span=math.max(1,hi-lo)
    local frac=math.max(0,math.min(1,(cur-lo)/span))
    local pct=r<=3 and 0 or r>=8 and 1 or ((r-4+frac)/4)
    local detail=r>=8 and "Exalted" or (G.amount(math.max(0,cur-lo)).." / "..G.amount(span).."  ("..G.amount(math.max(0,hi-cur)).." to "..standings[r+1]..")")
    return {known=true,reaction=r,pct=pct,goalPct=goalPct,goal=goal,tierGoal=row[1]==529,goalLabel=standings[goal]..(row[1]==529 and " (Tier 0.5)" or ""),label=standings[r],detail=detail,reached=r>=goal}
end

function G.initJourney()
    local ex=G.profile.exchange
    G.stages={
        {name=G.mageSchool and "1. Bindings" or "1. Bracers",steps={
            {ex[1],"An Earnest Proposition","Bring Deliana in Ironforge 20g, Magister's Bindings and 15 blood samples from Winterspring bears or frostsabers."},
        }},
        {name=G.mageSchool and "2. Belt and gloves" or "2. Belt and gauntlets",steps={
            {8922,"A Supernatural Device","Take Deliana's container to Mux Manascrambler in Gadgetzan (52, 27)."},
            {8921,"The Ectoplasmic Distiller","Bring Mux 40g, a Delicate Arcanite Converter, 4 Greater Eternal Essences, 10 Stonescale Oil and 25 Volcanic Ash."},
            {8924,"Hunting for Ectoplasm","Get 12 each in Silithus, Winterspring and Eastern Plaguelands. Kill ghosts within 20 yards of the distiller. Bring spare Goblin Rocket Fuel."},
            {8925,"A Portable Power Source","Kill Magma Lord Bokk in the Burning Steppes (36, 56). Bring his core to Mux."},
            {8928,"A Shifty Merchant","Buy a Fel Elemental Rod from Vi'el in Darkwhisper Gorge, Winterspring (58, 78). Return to Mux."},
            {8977,"Return to Deliana","Take the Ghost Revealer to Ironforge. Keep it for the next two stages."},
            {ex[2],"Just Compensation","Give Deliana your Magister's Belt and Gloves. Bank duplicate pieces before turning in."},
        }},
        {name="3. Boots, leggings and shoulders",steps={
            {8929,"In Search of Anthion","Use the Ghost Revealer at the Stratholme entrance. Speak to Anthion Harmon."},
            {8945,"Dead Man's Plea","Bring a group ready for a timed Stratholme Undead run. Engage Baron Rivendare within 45 minutes, then defeat him to save Ysida."},
            {8946,"Proof of Life","Take Ysida's Locket back to Anthion outside Stratholme."},
            {8947,"Anthion's Strange Request","Bring Anthion 3 Dark Iron Bars, 20 Enchanted Leather, 3 Mooncloth and 4 Cured Rugged Hides."},
            {8948,"Anthion's Old Friend","Bring the unfinished banner to Falrin in the Dire Maul library. Enter through North with someone who has the Crescent Key."},
            {8949,"Falrin's Vendetta","Collect 25 Ogre Warbeads in Dire Maul or Blackrock Spire. Return to Falrin."},
            {8950,"The Instigator's Enchantment","Bring Falrin a Jeering Spectre's Essence from Dire Maul West, 4 Dark Runes and 8 Large Brilliant Shards."},
            {9015,"The Challenge","Plant the banner in the BRD arena during the judgment. Defeat Theldren's team and bring the amulet piece to Anthion."},
            {ex[3],"Anthion's Parting Words","Bring Deliana your Magister's Boots, Mantle and Leggings. Wear all six upgraded pieces for +23 spell power."},
        }},
        {name=G.mageSchool and "4. Crown and robes" or "4. Helm and chest",steps={
            {8960,"Bodley's Unfortunate Fate","Use the Ghost Revealer outside Blackrock Spire to find Bodley."},
            {8961,"Three Kings of Flame","Bring the Hallowed Brazier and drops from Incendius (BRD), Emberseer (UBRS) and Asharell (Forgotten Brazier, Burning Steppes)."},
            {{8962,8963,8964,8965},"Components of Importance","Follow Bodley's assigned hunt. Your quest log identifies the one item you need."},
            {{8966,8967,8968,8969},"Left amulet piece","Take the brazier to the dungeon in your quest log. Summon the assigned boss, loot the piece and return to Bodley."},
            {8970,"I See Alcaz Island In Your Future...","Collect 20 Bloodkelp from naga on Alcaz Island in Dustwallow Marsh. Return to Bodley."},
            {{8985,8986,8987,8988},"More Components of Importance","Check Bodley's second assignment in your quest log. Only collect the item he asks for."},
            {{8989,8990,8991,8992},"Right amulet piece","Use the brazier for the new dungeon assignment. Return the completed amulet to Bodley."},
            {8994,"Final Preparations","Bring Bodley 40 Blackrock Bracers from Spire orcs and a Flask of Supreme Power."},
            {8995,"Mea Culpa, Lord Valthalak","Summon him in The Beast's room in UBRS. Use the amulet on his corpse and talk to his spirit."},
            {8996,"Return to Bodley","Bring the brazier back to Bodley outside Blackrock Spire."},
            {8997,"Back to the Beginning","Return to Deliana in the Ironforge throne room."},
            {ex[4],"Saving the Best for Last","Hand in Magister's Crown and Robes. Keep six Sorcerer pieces equipped if wearing both Archmage pieces."}
        }}
    }
    if not G.mage then
        local multiTier=#G.roles>1 and G.roles[1].rewards[1]~=G.roles[2].rewards[1]
        local roleHint=G.warrior and " Choose the tank rewards." or multiTier and (" Choose the "..G.role.role.." rewards.") or ""
        local function joinNames(list)
            if #list<=1 then return list[1] or "" end
            if #list==2 then return list[1].." and "..list[2] end
            return table.concat(list,", ",1,#list-1).." and "..list[#list]
        end
        for n,stage in ipairs(G.stages) do
            local turn={}
            for _,id in ipairs(G.tierByStage[n]) do turn[#turn+1]=G.items[id].name end
            local fee=n==1 and (G.horde and ", 15 Silithus Venom Samples and 20g" or ", 15 Winterspring Blood Samples and 20g") or ""
            stage.steps[#stage.steps][3]="Bring "..joinNames(turn)..fee.." to "..G.contact.." in "..G.city.."."..roleHint
        end
    end
    G.questCosts={
        [ex[1]]={gold=20,gather=G.horde and "15 Silithus Venom Samples." or "15 blood samples from Winterspring bears or frostsabers."},
        [8921]={gold=40,gather="25 Volcanic Ash"},
        [8950]={gather="Jeering Spectre's Essence from Dire Maul West."},
        [8994]={gather="40 Blackrock Bracers from Spire orcs."}
    }
    if G.horde then
        for _,stage in ipairs(G.stages) do
            for _,row in ipairs(stage.steps) do
                local hq=hordeQuest[row[1]]
                if hq then
                    row[1]=hq
                    row[2]=row[2]:gsub("Deliana","Mokvar")
                    row[3]=row[3]:gsub("Deliana","Mokvar"):gsub("in the Ironforge throne room","in Grommash Hold"):gsub("Ironforge throne room","Grommash Hold"):gsub("Ironforge","Orgrimmar")
                end
            end
        end
    end
    local friendlyAB=G.warrior or G.class=="PALADIN" and G.role.role=="Holy"
    local reps={
        {529,"Argent Dawn",6,"Tier 0.5 brazier at Honored, resistance shoulder mantles at Revered/Exalted.","Argent Dawn"},
        {G.horde and 729 or 730,G.horde and "Frostwolf Clan" or "Stormpike Guard",8,
            G.warrior and "Alterac Valley. The Immovable Object and Don Julio's Band at Exalted." or "Alterac Valley","Alterac Valley"},
        {G.horde and 510 or 509,G.horde and "The Defilers" or "The League of Arathor",friendlyAB and 5 or 8,
            friendlyAB and (G.horde and "Arathi Basin. Defiler's Talisman at Friendly." or "Arathi Basin. Talisman of Arathor at Friendly.") or "Arathi Basin","Arathi Basin"},
        {G.horde and 889 or 890,G.horde and "Warsong Outriders" or "Silverwing Sentinels",8,"Warsong Gulch","Warsong Gulch"},
    }
    if G.mageSchool then
        reps[#reps+1]={G.horde and 2798 or 2799,G.horde and "Darkspear Raiders" or "Theramore Expeditionary Force",7,
            "Darkspear Islands. Spellblade available at Revered.","Darkspear Islands"}
    end
    local hasTimber=G.items[19050] or G.items[19047] or G.items[19049] or G.items[252484]
    if hasTimber then
        local desc=G.items[19050] and "Mantle pattern at Tailoring 290. Buy the shoulders to skip this grind."
            or "Timbermaw Hold crafting recipes and reputation rewards."
        reps[#reps+1]={576,"Timbermaw Hold",7,desc,"Timbermaw Hold"}
    end
    reps[#reps+1]={2765,"Guardians of Hyjal",7,"Rousing Seed Pod unlocks a second crafted tier piece.","Guardians of Hyjal"}
    G.hyjalRep=reps[#reps]
    reps[#reps+1]={2819,"The Watchers",8,"Barrow Deeps (10 players)  •  At Friendly, bring 8 Enchanted Thorium Bars to Nelanna Keeneye for A Ring of Gems. Equip one Watchers ring at a time.","The Watchers"}
    G.commerceFaction=G.horde and 2587 or 2586
    reps[#reps+1]={G.commerceFaction,G.horde and "Durotar Supply and Logistics" or "Azeroth Commerce Authority",6,"","Merchant's Favor"}
    G.reputations,G.repByFaction,G.repTitles=reps,{},{}
    for k,r in ipairs(reps) do G.repByFaction[r[1]],G.repTitles[k]=k,r[5] end
end
