local _,G=...
G.title="Burger's Guides"
G.dollWidth=382

-- The class and faction are reliable at login. Keep the selected gearing goal
-- stable when the player switches talents, just like the per-character options.
function G.activateRole(n)
    local guide=G.guides[G.class]
    local role=guide.roles[n] or guide.roles[1]
    G.roles,G.role=guide.roles,role
    G.db.gearRole=role.role
    G.mage=G.class=="MAGE" and not G.horde
    G.warrior=G.class=="WARRIOR" and role.role=="Protection" and not G.horde
    G.general=not (G.mage or G.warrior)
    G.insignia=G.horde and 274444 or 274445
    G.city=G.horde and "Orgrimmar" or "Ironforge"
    G.contact=G.horde and "Mokvar" or "Deliana"
    G.exchangeAt=G.contact..", "..G.city
    G.pvpHall=G.horde and "Hall of Legends" or "Champions' Hall"
    G.loadGear()
    G.loadWarrior()
    G.loadJourney()
    G.loadAdvice()
    G.loadDropRates()
    G.loadMarket()
    G.loadTravel()
    G.loadVendors()
    G.loadPages()
end

local positions={16,17,18,11,13,1,2,3,15,5,9,10,6,7,8}
local names={"Main weapon","Off-hand","Ranged","Ring","Trinket","Head","Neck","Shoulders","Back","Chest","Wrists","Hands","Waist","Legs","Feet"}
local stages={1,2,2,3,3,3,4,4}
local tokens={
    {279031,"The Eyes of the Spire","UBRS • Rend and Drakkisath"},
    {279028,"The Weight of the World","Both Stratholme wings"},
    {279024,"Heart of Flesh, Heart of Stone","Shaper's Terrace"},
    {279034,"Blood Pact","Dire Maul West"},
    {279037,"A Kingly Tribute","Dire Maul North"},
    {279040,"The Path of Frost","Scholomance"}
}
-- Positions in the PvP set, then Honor, marks, battleground, seal, seal cost and rank.
local prices={
    {2,6350,10,20559,275229,2250,12},{5,7500,10,20558,275239,2250,10},
    {1,9000,15,20560,275241,2650,13},{3,9350,15,20559,275238,2650,13},
    {4,9000,15,20558,275242,2650,12},{6,7500,10,274895,275243,1500,9},
    {7,4500,10,20558,275240,1200,8},{8,6000,10,20559,275244,1500,8}
}
local pvpSlots={1,3,5,7,10,8,9,6}
local raidSlots={1,3,5,10,7,8}
local portraits={
    {1853,11070,"Darkmaster Gandling"},{10363,10115,"General Drakkisath"},{10813,10691,"Balnazzar"},
    {10440,10729,"Baron Rivendare"},{9196,11565,"Highlord Omokk"},{9019,8807,"Emperor Dagran Thaurissan"},
    {11490,11335,"Zevrim Thornhoof"},{247195,140708,"Withermaw"},{262127,144515,"Direhorn Matriarch"}
}
local function realCost(id)
    if id==228175 or id==228176 then return 15 end
    if id>=272437 then return 125 end
    if id>=272427 then return 50 end
    if id<=272405 or id==272410 then return 100 end
    return 75
end
function G.loadClass(slot,encounter,reals,vendor)
    local g,r=G.guides[G.class],G.role
    local f=G.horde and "H" or "A"
    local p,items={},G.items
    G.profile=p
    for k,v in pairs(g) do p[k]=v end
    p.six,p.order,p.swap=r.six,r.order,r.swap
    p.exchange={}
    for stage=1,4 do p.exchange[stage]=g[f]+(stage-1)*(g[f]>97000 and 1 or 16) end
    G.tier,G.raid,G.silk,G.honorGear,G.seals={},{},{},{},{}
    G.raidPicks,G.armorPower,G.weaponCrit,G.raidHit={},{},{},{}
    G.raidUsage={top={},hyjal={}}
    G.markNames={[20558]="Warsong Gulch",[20559]="Arathi Basin",[20560]="Alterac Valley",[274895]="Darkspear Islands"}
    G.runOrder[9]="Shaper's Terrace"
    G.runBoss={}
    for k,b in ipairs(portraits) do
        encounter(unpack(b))
        G.runBoss[G.runOrder[k]]=b[1]
        G.runs[G.runOrder[k]]={}
    end
    local av=G.horde and "Frostwolf Clan" or "Stormpike Guard"
    local function register(id,where)
        if items[id] then return items[id] end
        local data=G.facts[id]
        local name,source,zone,npc,display,rate,trade=unpack(data,1,7)
        local i=G.add(id,name,where or source,zone,nil,trade)
        local zones=G.sharedSources[id]
        if zones then
            i.zones=zones
            for _,z in ipairs(zones) do table.insert(G.runs[z],id) end
        end
        if id==19106 or id==19107 or id==19108 then
            i.rewardQuest=G.horde and 8272 or 8271
            i.source="Alterac Valley  •  "..(G.horde and "Hero of the Frostwolf" or "Hero of the Stormpike")
            i.note="Choose one reward. Check the other weapons before turning in."
        end
        if rate then i.dropRate=rate end
        if npc then
            if not G.bosses[npc] then encounter(npc,display,source) end
            i.boss=npc
            table.insert(G.bosses[npc].loot,id)
        end
        if id==19325 or id==19321 then
            i.source="Alterac Valley  •  "..av.."  •  Exalted"
            i.vendor=true
        end
        return i
    end
    for k,id in ipairs(g.base) do
        local base=register(id)
        local reward=register(r.rewards[k],G.exchangeAt.."  •  Stage "..stages[k])
        base.stage,base.reward,reward.stage,reward.base=stages[k],reward.id,stages[k],id
        G.set[id],G.set[reward.id]=p.t0,p.t05
        base.alternates={}
        for _,other in ipairs(g.roles) do
            local alt=other.rewards[k]
            if alt~=reward.id then G.set[alt]=p.t05 base.alternates[alt]=true end
        end
        G.tier[k]=id
    end
    local raidBySlot,blueBySlot={},{}
    for k,row in ipairs(tokens) do
        local id=row[1]+g.offset
        local t=register(id,G.facts[id][2] or "Drop unconfirmed")
        local reward=register(r.raid[k],"Loren Ravenlock  •  Mount Hyjal")
        t.quest,t.run,t.reward,t.token=row[2],row[3],reward.id,id
        reward.token=id
        G.set[reward.id],G.raid[k],raidBySlot[raidSlots[k]]=p.t1,id,reward.id
    end
    local blue,epic=unpack(r[f])
    p.pvp=G.facts[blue[1]][1]:match("^Premier %S+")
    vendor(G.insignia,G.horde and "Greater Insignia of the Horde" or "Greater Insignia of the Alliance",G.pvpHall)
    for _,row in ipairs(prices) do
        local k,cost,count,bg,seal,upgrade,rank=unpack(row)
        local i=vendor(blue[k],G.facts[blue[k]][1],G.pvpHall)
        local j=vendor(epic[k],G.facts[epic[k]][1],"Rank "..rank.."  •  Emboldened Seal")
        i.epic,j.blue=j.id,i.id
        i.honor,i.marks,i.bg=cost,count,bg
        j.honor,j.seal,j.rank=upgrade,seal,rank
        G.seals[seal],blueBySlot[pvpSlots[k]]=j,i.id
        table.insert(G.honorGear,i.id)
        if k<=6 then
            G.set[i.id],G.set[j.id]="Premier","Field Marshal"
            table.insert(G.silk,i.id)
        end
    end
    for _,id in ipairs(r.order) do reals(id,G.facts[id][1],realCost(id)) end
    for _,id in pairs(r.swap or {}) do reals(id,G.facts[id][1],realCost(id)) end
    for n,pos in ipairs(positions) do
        local lists=r.lists[pos]
        local pve,raid,pvp={unpack(lists[1])},{unpack(lists[2])},lists[3]
        local battle={}
        if blueBySlot[pos] then battle[1]=blueBySlot[pos] end
        if pos==13 then battle[1]=G.insignia end
        for _,id in ipairs(pvp) do battle[#battle+1]=id end
        local pool,seen={},{}
        for _,list in ipairs({pve,raid,battle}) do
            for _,id in ipairs(list) do
                if not seen[id] then register(id) pool[#pool+1]=id seen[id]=true end
            end
        end
        local label=names[n]
        if pos==18 and (G.class=="SHAMAN" or G.class=="DRUID" or G.class=="PALADIN") then label="Relic" end
        if pos==17 and r.role=="Protection" then label="Shield" end
        slot(label,pos,pve,battle,raidBySlot[pos])
        local s=G.slots[n]
        s.pool,s.pair,G.raidPicks[pos]=pool,pos==11 or pos==13,raid
        for _,id in ipairs(pool) do
            local i=items[id]
            i.slot=s
            if i.epic then items[i.epic].slot=s end
            if i.base then s.base=i.base items[i.base].slot=s end
        end
    end
    -- A faction reward may be an excellent alternative but not worth
    -- grinding on a fresh character. List it after the primary targets.
    for _,rep in ipairs(r.rep) do
        local pos,index,standing,a,h=unpack(rep)
        local id=G.horde and h or a
        local rank=({[5]="Friendly",[6]="Honored",[8]="Exalted"})[standing]
        local i=vendor(id,G.facts[id][1],rank)
        i.rep=index
        for _,s in ipairs(G.slots) do
            if s.pos==pos then
                i.slot=s
                table.insert(s.pool,id)
                if id==19323 then
                    table.insert(s.PvP,1,id)
                    if r.role~="Bear" then
                        table.insert(s.PvE,math.min(3,#s.PvE+1),id)
                        table.insert(G.raidPicks[pos],1,id)
                    end
                elseif index==2 and pos==17 and G.class~="MAGE" then
                    for _,list in ipairs({s.PvE,G.raidPicks[pos]}) do
                        local target=G.role.role=="Shadow" and 1 or 2
                        table.insert(list,math.min(target,#list+1),id)
                    end
                end
                break
            end
        end
    end
    for id,craft in pairs(r.crafted) do
        local reward=items[id]
        local i=register(craft,"Crafted tier  •  Check the Auction House")
        i.raidVersion,i.slot=reward.id,reward.slot
        reward.crafted=craft
        G.set[craft]=p.t1
        table.insert(G.artisan,craft)
    end
    table.sort(G.artisan)
    function G.raidTarget(i) return i.slot and i.slot.raid==i.id end
    function G.extraRank() end
    function G.power() end
    function G.schoolTag() return "" end
end
