local _,G=...
function G.loadJourney()
local exchange=G.profile.exchange
-- Each row is one step. Alternatives share a row, since Bodley assigns one at random.
G.stages={
    {name="1. Bindings",steps={
        {exchange[1],"An Earnest Proposition","Bring Deliana in Ironforge 20g, Magister's Bindings and 15 blood samples from Winterspring bears or frostsabers."},
    }},
    {name="2. Belt and gloves",steps={
        {8922,"A Supernatural Device","Take Deliana's container to Mux Manascrambler in Gadgetzan (52, 27)."},
        {8921,"The Ectoplasmic Distiller","Bring Mux 40g, a Delicate Arcanite Converter, 4 Greater Eternal Essences, 10 Stonescale Oil and 25 Volcanic Ash."},
        {8924,"Hunting for Ectoplasm","Get 12 each in Silithus, Winterspring and Eastern Plaguelands. Kill ghosts within 20 yards of the distiller. Bring spare Goblin Rocket Fuel."},
        {8925,"A Portable Power Source","Kill Magma Lord Bokk in the Burning Steppes (36, 56). Bring his core to Mux."},
        {8928,"A Shifty Merchant","Buy a Fel Elemental Rod from Vi'el in Darkwhisper Gorge, Winterspring (58, 78). Return to Mux."},
        {8977,"Return to Deliana","Take the Ghost Revealer to Ironforge. Keep it for the next two stages."},
        {exchange[2],"Just Compensation","Give Deliana your Magister's Belt and Gloves. Bank duplicate pieces before turning in."},
    }},
    {name="3. Six pieces",steps={
        {8929,"In Search of Anthion","Use the Ghost Revealer at the Stratholme entrance. Speak to Anthion Harmon."},
        {8945,"Dead Man's Plea","Bring a group ready for a timed Stratholme Undead run. Engage Baron Rivendare within 45 minutes, then defeat him to save Ysida."},
        {8946,"Proof of Life","Take Ysida's Locket back to Anthion outside Stratholme."},
        {8947,"Anthion's Strange Request","Bring Anthion 3 Dark Iron Bars, 20 Enchanted Leather, 3 Mooncloth and 4 Cured Rugged Hides."},
        {8948,"Anthion's Old Friend","Bring the unfinished banner to Falrin in the Dire Maul library. Enter through North with someone who has the Crescent Key."},
        {8949,"Falrin's Vendetta","Collect 25 Ogre Warbeads in Dire Maul or Blackrock Spire. Return to Falrin."},
        {8950,"The Instigator's Enchantment","Bring Falrin a Jeering Spectre's Essence from Dire Maul West, 4 Dark Runes and 8 Large Brilliant Shards."},
        {9015,"The Challenge","Plant the banner in the BRD arena during the judgment. Defeat Theldren's team and bring the amulet piece to Anthion."},
        {exchange[3],"Anthion's Parting Words","Bring Deliana your Magister's Boots, Mantle and Leggings. Wear all six upgraded pieces for +23 spell power."},
    }},
    {name="4. Crown and robes",steps={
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
        {exchange[4],"Saving the Best for Last","Hand in Magister's Crown and Robes. Wear the crown to free your belt slot while keeping six pieces."},
    }}
}
if not G.mage then
    for n,stage in ipairs(G.stages) do
        stage.name=({"1. Bracers","2. Belt and gauntlets","3. Six pieces","4. Helm and chest"})[n]
        local turn={}
        for _,id in ipairs(G.tier) do
            if G.items[id].stage==n then table.insert(turn,G.items[id].name) end
        end
        local fee=n==1 and ", 15 Winterspring Blood Samples and 20g" or ""
        if n==1 and G.horde then fee=", 15 Silithus Venom Samples and 20g" end
        local choice=G.warrior and " Choose the tank rewards." or ""
        stage.steps[#stage.steps][3]="Bring "..table.concat(turn,", ")..fee.." to "..G.contact.." in "..G.city.."."..choice
    end
end
G.questCosts={
    [exchange[1]]={gold=20,gather="15 blood samples from Winterspring bears or frostsabers."},
    [8921]={gold=40,gather="25 Volcanic Ash"},
    [8950]={gather="Jeering Spectre's Essence from Dire Maul West."},
    [8994]={gather="40 Blackrock Bracers from Spire orcs."}
}
if G.horde then
    G.questCosts[exchange[1]].gather="15 Silithus Venom Samples."
    local horde={[8922]=8923,[8977]=8978,[8929]=8930,[8997]=8998}
    for _,stage in ipairs(G.stages) do
        for _,row in ipairs(stage.steps) do
            if horde[row[1]] then
                row[1]=horde[row[1]]
                row[2]=row[2]:gsub("Deliana","Mokvar")
                row[3]=row[3]:gsub("Deliana","Mokvar"):gsub("Ironforge throne room","Grommash Hold"):gsub("Ironforge","Orgrimmar")
            end
        end
    end
end
local branches={
    [8962]="Hive'Regal, Silithus: Druidical Remains.", [8963]="Frostwhisper Gorge, Winterspring: Starbreeze Village Relic.",
    [8964]="Tyr's Hand, Eastern Plaguelands: Brilliant Sword of Zealotry.", [8965]="Purgation Isle, Hillsbrad: Soul Ashes of the Banished.",
    [8966]="LBRS: Mor Grayhoof in Voone's room.", [8967]="Dire Maul East: Isalien in Alzzin's room.",
    [8968]="Stratholme Live: Jarien and Sothos in Balnazzar's room.", [8969]="Scholomance: Kormok in Ras Frostwhisper's room."
}
local repeats={[8985]=8963,[8986]=8962,[8987]=8964,[8988]=8965}
for n=8989,8992 do repeats[n]=n-23 end
function G.baseQuest(id) return repeats[id] or id end

function G.done(id)
    if type(id)=="table" then
        for _,q in ipairs(id) do if G.done(q) then return true end end
        return false
    end
    if not id then return false end
    local check=C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
    return check and check(id) or false
end
function G.active(id)
    return id and C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(id)
end
function G.stageDone(n)
    return n<G.nextStage()
end
function G.step(row)
    local ids=row[1]
    if type(ids)~="table" then ids={ids} end
    for _,id in ipairs(ids) do
        if G.done(id) then return "Done",row[3] end
        if G.active(id) then
            local ready=C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(id)
            return ready and "Turn in" or "Active",branches[G.baseQuest(id)] or row[3]
        end
    end
    return "",row[3]
end
function G.nextStep(n)
    if G.stageDone(n) then return end
    local pending
    for index,row in ipairs(G.stages[n].steps) do
        local state=G.step(row)
        if state=="Active" or state=="Turn in" then return index end
        if state=="" and not pending then pending=index end
    end
    return pending
end
function G.nextStage()
    -- Each exchange awards its pieces together. An upgraded piece also
    -- establishes progress if quest history is still loading on login.
    for i=4,1,-1 do
        local steps=G.stages[i].steps
        if G.done(steps[#steps][1]) then return i+1 end
        for _,id in ipairs(G.tier) do
            local base=G.items[id]
            if base.stage==i and base.alternates then
                for id in pairs(base.alternates) do if G.count(id,true)>0 then return i+1 end end
            end
            if base.stage==i and (G.owned(base.reward) or (base.alternate and G.count(base.alternate,true)>0)) then return i+1 end
        end
    end
    return 1
end

-- Only an accepted, unfinished objective is a reason to queue. The two
-- rounds of Bodley's summons share locations, but have separate quest IDs.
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
function G.tierRuns()
    local active={}
    for n=3,4 do
        if not G.stageDone(n) then
            for k,row in ipairs(G.stages[n].steps) do
                local ids=row[1]
                for _,id in ipairs(type(ids)=="table" and ids or {ids}) do
                    local options=routes[G.baseQuest(id)]
                    if options and G.active(id) and not G.done(id)
                        and (id==8948 or not (C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(id))) then
                        for _,route in ipairs(options) do
                            local zone,label,item,total=unpack(route)
                            local count=item and G.count(item) or 0
                            if count<(total or 1) then
                                if total then label=label.."  "..count.."/"..total end
                                active[zone]={label=label,stage=n,step=k,choice=#options>1 and total~=nil}
                            end
                        end
                    end
                end
            end
        end
    end
    return active
end
function G.tokenStatus(t)
    if G.owned(t.reward) or G.done(t.qid) then return "Complete" end
    if G.active(t.qid) then return "On quest" end
    -- Where the raid quest ID is unconfirmed, only use an exact active title.
    if not t.qid and C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        for n=1,C_QuestLog.GetNumQuestLogEntries() do
            local q=C_QuestLog.GetInfo(n)
            if q and not q.isHeader and q.title==t.quest then return "On quest" end
        end
    end
    return G.location(t.id)
end
function G.origin(i)
    if i.honor or i.reals then return G.vendorCost(i) end
    return (i.zone and i.zone.."  /  " or "")..i.source
end
function G.runIndex()
    if not GetInstanceInfo then return end
    local name,kind,_,_,_,_,_,id=GetInstanceInfo()
    if kind~="party" and kind~="raid" then return end
    local zone=G.instance[id] or (name=="The Shaper's Terrace" and "Shaper's Terrace" or name)
    for n,z in ipairs(G.runOrder) do if z==zone then return n end end
end

-- The first field is Blizzard's faction ID. Reaction 6/7/8 means
-- Honored/Revered/Exalted. Show only what the character can actually see.
G.reputations={
    {529,"Argent Dawn",6,"Hallowed Brazier for stage 4. Run Scholomance or Stratholme."},
    {730,"Stormpike Guard",8,"Alterac Valley. Crackling Staff at Revered, caster off-hands at Exalted."},
    {509,"The League of Arathor",8,"Arathi Basin. Ironbark Staff and Sageclaw are long-term goals."},
    {890,"Silverwing Sentinels",8,"Warsong Gulch. Dryad's Wrist Bindings and Sentinel's Silk Leggings."},
    {2799,"Theramore Expeditionary Force",7,"Darkspear Islands. Clever Expeditionary's Spellblade is an alternative."},
    {576,"Timbermaw Hold",7,"Mantle pattern at Tailoring 290. Buy the shoulders to skip this grind."},
    {2765,"Guardians of Hyjal",7,"Rousing Seed Pod unlocks a second crafted tier piece."}
}
if G.warrior then
    G.reputations[2][4]="Alterac Valley. The Immovable Object and Don Julio's Band at Exalted."
    G.reputations[3][3],G.reputations[3][4]=5,"Arathi Basin. Talisman of Arathor at Friendly."
    G.reputations[4][4]="Warsong Gulch. Sentinel's Plate Legguards and Berserker Bracers at Exalted."
end
if G.general then
    local reps=G.reputations
    reps[2]={G.horde and 729 or 730,G.horde and "Frostwolf Clan" or "Stormpike Guard",8,"Alterac Valley"}
    reps[3]={G.horde and 510 or 509,G.horde and "The Defilers" or "The League of Arathor",8,"Arathi Basin"}
    reps[4]={G.horde and 889 or 890,G.horde and "Warsong Outriders" or "Silverwing Sentinels",8,"Warsong Gulch"}
    for _,item in pairs(G.items) do
        if item.rep then
            local vendor=reps[item.rep]
            item.source=vendor[4].."  •  "..vendor[2].."  •  "..item.source
        end
    end
end
local standings={"Hated","Hostile","Unfriendly","Neutral","Friendly","Honored","Revered","Exalted"}
function G.reputation(row)
    local goal=standings[row[3]]
    local f=C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(row[1])
    if not f or not standings[f.reaction] then return "Unknown",goal.." required. Check your Reputation panel." end
    local label=standings[f.reaction]
    if f.reaction>=row[3] then return G.green..label.."|r",goal.." reached." end
    if f.nextReactionThreshold and f.currentStanding and f.nextReactionThreshold>f.currentStanding then
        local left=f.nextReactionThreshold-f.currentStanding
        return label,left.." to "..standings[f.reaction+1].."  •  Goal  "..goal
    end
    return label,"Goal  "..goal
end

end
