local _,G=...

G.tabs={"PvE","PvP","Dungeons","Tier sets","Reputations","Options","Raid","Vendors","Enchants","Party","Endgame"}
G.tabLabels={[1]="Best items"}
G.raidPage,G.enchantPage,G.partyPage,G.endgamePage=7,9,10,11
G.tabOrder={1,3,4,8,5,G.enchantPage,G.partyPage}

local options={
    {"minimap","Minimap button","Click for the journal. Right-click for options. Restore with /burger minimap."},
    {"bgRep","Hard BG rep gear","Include WSG, AB and Darkspear rep items in PvE and Pre-raid lists. AV and PvP always stay on."},
    {"alerts","Show drop notices","Show a private notice when a wanted item drops or a roll starts."},
    {"sound","Alert sound","Play one chime for a wanted drop."},
    {"log","Chat reminders","Keep a private copy of loot advice in chat."},
    {"situational","Situational drops","Include special terrain and enemy drops in alerts and dungeon totals."},
    {"tips","Gear advice","Show ranks, tier progress and set changes on item tooltips."},
    {"prices","Auctionator prices","Use scans for tooltip prices and DE comparisons. Journal costs stay visible."},
    {"de","Disenchant estimates","Hold Alt before hovering for all materials and odds."},
    {"bossTips","Boss tooltips","Hover a boss for wanted drops. Hold Alt before hovering for the full list."}
}
local dollLeft={{1,"Head"},{2,"Neck"},{3,"Shoulder"},{15,"Back"},{5,"Chest"},{4,"Shirt"},{19,"Tabard"},{9,"Wrist"}}
local dollRight={{10,"Hands"},{6,"Waist"},{7,"Legs"},{8,"Feet"},{11,"Finger0"},{12,"Finger1"},{13,"Trinket0"},{14,"Trinket1"}}
local dollBottom={"MainHand","SecondaryHand","Ranged"}
local repLabels={[0]="Check vendor",[5]="Friendly",[6]="Honored",[7]="Revered",[8]="Exalted"}

local function view(title,summary,foot) return {title=title,summary=summary or "",rows={},foot=foot or ""} end
local function add(v,name,sub,state,id,link)
    local r={name=name,sub=sub or "",state=state or "",id=id,link=link}
    v.rows[#v.rows+1]=r
    return r
end
local function group(v,label)
    local r=add(v,label)
    r.section=true
    return r
end

local function itemStatus(i)
    local have=G.collected(i)
    if have then return G.green..have.."|r",have~="On quest" and not i.material end
    if i.base and G.stageDone(i.stage) then
        local alts=G.items[i.base].alternates
        if alts then
            for alt in pairs(alts) do if G.owned(alt) then return "Other reward",false end end
            return "Quest complete",false
        end
        return "Reward earned",true
    end
    if i.rewardQuest and G.done(i.rewardQuest) then return "Quest claimed",false end
    if i.pattern and G.db.pattern then return "Learned",true end
end

local function gear(v,id,state,sub)
    local i=G.items[id]
    local status,done=itemStatus(i)
    local comparison,handDelta
    if not sub then
        local sp,delta
        if i.handPower then sp,delta=G.powerText(i) end
        sub=(sp and sp.."  •  " or "")..G.origin(i)
        if sp and not status and not i.school and delta then comparison,handDelta=sp:gsub(" total",""),delta end
    end
    if i.id==18761 then sub=sub.."  •  Quest summon" end
    if i.variant then sub=sub.."  •  Check for Fiery Wrath" end
    if i.raidVersion then sub="Crafted  •  "..sub end
    if status then state=(state and state:byte(1)==35 and state.."  •  " or "")..status end
    local row=add(v,G.catalogName(id),sub,state,id,i.linkKey)
    row.done,row.comparison,row.handDelta=done,comparison,handDelta
    return row
end

local function route(v,p)
    if p then v.pin=p add(v,p[4],G.coord(p),"Set waypoint").pin=p end
end
local function equipped(pos)
    local id=G.worn(pos)
    return id and (G.name(id) or "Loading...") or "Empty"
end
local function prerequisite(v,i,mode)
    local base=G.items[i.base]
    local rank=mode and G.rank(base,mode)
    local state=rank and "#"..rank or ""
    if not G.collected(base) then state=(rank and state.."  •  " or "").."Get first" end
    local row=gear(v,base.id,state,G.withDrop(base,G.origin(base)))
    row.required=true
    return row
end
local function raidSample(v,id)
    local data=G.raidUsage
    local top,alliance=data.top[id],data.hyjal[id]
    if not top and not alliance then return end
    local lines={}
    if top then lines[#lines+1]=G.percent(top).." of "..data.topCount.." top "..G.role.role.." mages  •  Hypewire, "..data.topDate end
    if alliance then
        lines[#lines+1]=G.percent(alliance).." of "..data.hyjalCount..(G.warrior and " Alliance Protection Warrior records" or " Alliance Arcane records").." in Hyjal  •  Archon, checked "..data.hyjalChecked
    end
    add(v,"Raid usage",table.concat(lines,"\n"))
end
local function applyNet(row,step,items)
    if step==6 or not G.mageSchool then
        row.netPower=G.setDelta(items[row.id])
        if row.netPower then row.state=row.state..string.format("  •  %+d SP net",row.netPower) end
    end
end

G.modeLabel={PvE="PvE",Raid="Pre-raid",PvP="PvP",Endgame="Endgame"}
G.pickLimit=3
function G.gearModes(active,choose)
    local modes={}
    for _,tab in ipairs({1,7,2,11}) do
        local mode=G.tabs[tab]
        modes[#modes+1]={label=G.modeLabel[mode],active=mode==active,run=function() choose(tab,mode) end}
    end
    return modes
end
local bestModeSets={}
local function bestModes(tab)
    if not bestModeSets[tab] then bestModeSets[tab]=G.gearModes(G.tabs[tab],G.selectBestMode) end
    return bestModeSets[tab]
end

local function endgame(k,s)
    local v=view(G.gearNav[k],"","Confirmed raid targets and crafted tier pieces. Coverage varies by slot.")
    v.modes=bestModes(G.endgamePage)
    local function target(id,label)
        local i=G.items[id]
        if i and i.slot==s and (i.token or G.raidTarget(i)) then
            local source=G.items[i.token] or i
            gear(v,id,label,G.withDrop(source,G.origin(source)))
            if i.crafted then gear(v,i.crafted,"Crafted") end
        end
    end
    for _,id in ipairs(G.raid) do target(G.items[id].reward,"Tier 1") end
    if s.hyjal then target(s.hyjal,"Raid drop") end
    if G.mageSchool then
        target(G.magePhase1[s.pos],"Raid drop")
        for id,pos in pairs(G.otherMageRaid) do if pos==s.pos and not G.items[id].token then target(id,"Raid drop") end end
    end
    if #v.rows==0 then add(v,"No confirmed raid target","See Pre-raid for gear to bring into raids.","Pre-raid").to={7,k} end
    return v
end

local slotSeen,slotExtra,slotBackup={},{},{}
local function pickSlotItem(v,items,mode,step,id,state,sub)
    if slotSeen[id] then return end
    local i=items[id]
    slotSeen[id]=true
    if i.base then
        local base=items[i.base]
        sub="Stage "..i.stage.."  •  "..(G.collected(base)=="Exchanged" and G.exchangeAt or "Turn in "..base.name)
        applyNet(gear(v,id,state,sub),step,items)
        prerequisite(v,i,mode)
        slotSeen[i.base]=true
    else
        if i.stage then sub="Stage "..i.stage.."  •  "..G.origin(i) end
        applyNet(gear(v,id,state,sub),step,items)
    end
end
local function scanSlotPool(items,tab,mode,slot)
    local hideBg=tab~=2 and not (G.db and G.db.bgRep)
    for _,id in ipairs(slot.pool) do
        if not slotSeen[id] then
            slotSeen[id]=true
            local i=items[id]
            if not (i.phase or i.token or i.raidVersion)
                and not (i.school and not i.focus and G.mageSchool~="Arcane")
                and not (hideBg and G.isHardBgRep(id)) then
                local ex=mode=="PvE" and i.xPvE or (mode=="PvP" and i.xPvP or nil)
                if ex then slotExtra[#slotExtra+1]=id
                elseif not (tab==1 and (G.raidHit[id] or G.raidTop(i) or i.rPvP)) then slotBackup[#slotBackup+1]=id end
            end
        end
    end
end

local function slotView(tab,k)
    local items,profile,mode,s=G.items,G.profile,G.tabs[tab],G.byIndex[k]
    if tab==G.endgamePage then return endgame(k,s) end
    if k==2 and #s.PvE==0 then
        local v=view("Off-hand",G.role.role.." uses a two-handed weapon.")
        v.modes=bestModes(tab)
        add(v,"Main weapon","A two-handed weapon occupies both slots.","View weapons").to={tab,1}
        return v
    end
    local picks=G.list(s,mode)
    local step=tab~=2 and G.sorcererStep(s)
    local v=view(G.gearNav[k])
    local top=items[picks[1]]
    v.skipHighlight=top and not s.pair and (G.owned(top.id) or (top.base and G.stageDone(top.stage)))
    v.modes=bestModes(tab)
    if tab==G.raidPage then
        v.hit,v.rating,v.modifier=G.spellHit()
        v.foot=G.mageSchool and G.hitSummary(v.hit) or G.warrior and "Protection  •  Shield tanking. Balance boss threat with survival." or G.role.focus
        group(v,"Pre-raid picks")
        for rank,id in ipairs(picks) do
            if rank==G.pickLimit+1 then group(v,"Alternatives") end
            local i=items[id]
            local sub=G.origin(i)
            if i.special then sub=i.special.."  •  "..sub end
            if k==1 then sub=(G.mageSchool and (i.staff and "Staff" or "One-hand") or i.slot.name).."  •  "..sub end
            if i.base then sub="Tier 0.5  •  Stage "..i.stage..(G.mageSchool and rank==1 and not step and "  •  Six-piece target" or "") end
            if G.weaponCrit[id] then sub=G.percent(G.weaponCrit[id]).." crit  •  "..sub end
            if G.raidHit[id] then sub=G.percent(G.raidHit[id]).." hit  •  "..sub end
            if G.warrior and G.raidUsage.hyjal[id] then sub=sub.."  •  "..G.percent(G.raidUsage.hyjal[id]).." of Prot Warriors" end
            local usage=G.raidUsage.top[id]
            if usage then sub=sub.."  •  "..G.percent(usage).." of top "..G.role.role.." mages" end
            local row=gear(v,id,rank<=G.pickLimit and "#"..rank or "",sub)
            applyNet(row,step,items)
            if k<=2 and not row.done and not row.state:find("Quest claimed",1,true) then row.comparison,row.handDelta=G.powerText(i,true) end
            if i.base then prerequisite(v,i,mode) end
        end
        return v
    end
    local slot2=(k==1 and G.mage) and G.slots[2] or nil
    for id in pairs(slotSeen) do slotSeen[id]=nil end
    for idx=#slotExtra,1,-1 do slotExtra[idx]=nil end
    for idx=#slotBackup,1,-1 do slotBackup[idx]=nil end
    local pair=G.warrior and "Protection  •  One-hand and shield" or not G.mage and (G.role.role.."  •  "..s.name)
        or (k==1 and items[G.worn(16)] and items[G.worn(16)].slot==s and (G.worn(17) and "One-hand with "..equipped(17) or "One-hand  •  No off-hand equipped"))
        or "One-hand  •  Compare with an off-hand"
    group(v,k==1 and pair or (tab==1 and "Dungeon picks  •  Levels 60–62" or "Battleground picks"))
    for rank,id in ipairs(picks) do
        if rank==G.pickLimit+1 then group(v,"Alternatives") end
        local epic=tab==2 and items[id].epic
        if epic then pickSlotItem(v,items,mode,step,epic,"#"..rank.."  •  Epic") end
        pickSlotItem(v,items,mode,step,id,rank<=G.pickLimit and "#"..rank or "")
    end
    if slot2 then
        group(v,"Staves replace both hands")
        for rank,id in ipairs(G.list(slot2,mode)) do pickSlotItem(v,items,mode,step,id,"#"..rank) end
    end
    if tab==2 and s.weapons then
        group(v,"Rank 14 rewards")
        for _,id in ipairs(s.weapons) do gear(v,id,"Rank 14") end
    end
    if s.base and not slotSeen[items[s.base].reward] then
        group(v,"Tier 0.5 exchange")
        pickSlotItem(v,items,mode,step,items[s.base].reward,"Tier 0.5")
    end
    scanSlotPool(items,tab,mode,s)
    if slot2 then scanSlotPool(items,tab,mode,slot2) end
    if #slotExtra>0 then
        group(v,"Specialized picks")
        for _,id in ipairs(slotExtra) do
            local i=items[id]
            gear(v,id,"#"..(mode=="PvE" and i.xPvE or i.xPvP))
        end
    end
    if #slotBackup>0 then
        if #picks<=G.pickLimit or slot2 or s.base or #slotExtra>0 then group(v,"Alternatives") end
        for _,id in ipairs(slotBackup) do
            local i=items[id]
            gear(v,id,i.special or (i.base and "Tier 0.5") or (i.reward and "Tier 0") or (i.trade and "Tradable") or "")
        end
    end
    if tab==1 then
        v.hit,v.rating,v.modifier=G.spellHit()
        v.foot=G.mageSchool and G.dungeonHit(v.hit) or G.warrior and "Protection  •  Dungeon picks favor survivability and steady threat." or G.role.focus
    elseif k==5 then v.foot="Keep your insignia available for crowd control."
    elseif G.warrior and k<=2 then v.foot="Protection  •  Keep a shield equipped for Shield Slam."
    elseif G.mageSchool and k==1 then v.foot="Guide order includes more than base spell power. Totals exclude enchants."
    elseif G.mageSchool and k==2 then v.foot="Totals include your equipped one-hand weapon. A staff occupies both slots."
    elseif s.pair then v.foot="Choose two different pieces. Check set bonuses before swapping."
    else v.foot=G.pvpBonus() end
    return v
end

local function slotIndex(i) return i.pattern and 10 or (i.slot and i.slot.index) end
local function questLink(n,k) return "q"..n.."-"..k end
local function runTarget(i,filter)
    if i.zones and not filter and not G.collected(i) then return "Trash or AH",false,"shared" end
    return G.farmTarget(i)
end
local function cmpOverview(a,b)
    if a.priority~=b.priority then return a.priority>b.priority end
    if #a.pieces~=#b.pieces then return #a.pieces>#b.pieces end
    if a.score~=b.score then return a.score>b.score end
    return a.index<b.index
end
local function byPriority(a,b)
    if a.score~=b.score then return a.score<b.score end
    return (a.name or a.i.name)<(b.name or b.i.name)
end
local function cmpRaidDrops(a,b)
    if a.source~=b.source then return a.source<b.source end
    return a.item.id<b.item.id
end

local EMPTY={}
local function buildRunStats(k,filter)
    local items,list,lit=G.items,{},{}
    local stage=G.nextStage()
    local quests=not filter and G.tierRuns() or EMPTY
    local from,to=k==0 and 1 or k,k==0 and #G.runOrder or k
    for n=from,to do
        local zone=G.runOrder[n]
        local run={index=n,name=zone,count=0,score=0,slots=0,quest=quests[zone],names={},pieces={}}
        local best={}
        for _,id in ipairs(G.runs[zone]) do
            local i=items[id]
            local _,want,kind=runTarget(i,filter)
            local slot=slotIndex(i)
            if slot and kind=="shared" then lit[slot]=true end
            if slot and want then
                lit[slot]=true
                if not filter or slot==filter then
                    local weight
                    if i.zones or kind=="situational" then weight=1
                    elseif i.stage then
                        weight=i.stage==stage and 5 or 4
                        run.current=run.current or i.stage==stage
                        run.pieces[#run.pieces+1]=i.stripPiece or i.name
                    elseif kind=="pattern" then weight=3
                    else weight=4-G.rank(i,"PvE") end
                    run.count=run.count+1
                    run.names[#run.names+1]=i.name
                    if not best[slot] or weight>best[slot] then best[slot]=weight end
                end
            end
        end
        for _,points in pairs(best) do run.score=run.score+points run.slots=run.slots+1 end
        run.priority=run.quest and 4 or run.current and 3 or #run.pieces>0 and 2 or run.score>0 and 1 or 0
        list[n]=run
    end
    local priority,pieces=0,0
    for _,run in pairs(list) do
        if run.priority>priority or (run.priority==priority and #run.pieces>pieces) then priority,pieces=run.priority,#run.pieces end
    end
    for _,run in pairs(list) do
        local top=run.priority==priority and #run.pieces==pieces and (priority>=2 or run.score>=10)
        run.grade=top and "S" or (run.priority>=2 or run.score>=8) and "A" or run.score>=3 and "B" or run.score>0 and "C" or "-"
    end
    return list,lit
end
function G.runStats(k,filter) return G.withPass(buildRunStats,k,filter) end

local function overview(filter)
    local profile=G.profile
    local list,lit=G.runStats(0,filter)
    local n,earned=G.nextStage(),0
    for _,id in ipairs(G.tier) do if G.items[id].stage<n then earned=earned+1 end end
    local sk=n<=4 and G.nextStep(n)
    local ns=sk and G.stages[n].steps[sk]
    local prog=profile.title.."  •  "..earned.."/8 earned"
    if ns and earned<8 then prog=prog.."  •  "..(G.step(ns)=="Turn in" and "Turn in " or "Next  •  ")..ns[2] end
    local v=view(filter and (G.gearNav[filter].."  •  All dungeons") or "Where to queue",
        filter and "Click the slot again to see all runs." or prog,
        n<=2 and ("Check the AH for "..profile.t0.." wrists and belt before farming them.")
            or "Tier 0.5 quests and missing set pieces come first. Backups don't count.")
    v.lit=lit
    table.sort(list,cmpOverview)
    for _,run in ipairs(list) do
        if run.priority>0 or not filter then
            local reason=run.quest and ("Tier 0.5  •  "..run.quest.label)
                or #run.pieces>0 and (profile.t0.."  •  "..table.concat(run.pieces,", "))
                or run.count==0 and "Browse other drops"
                or run.count>2 and (run.names[1]..", "..run.names[2].."  +"..(run.count-2))
                or table.concat(run.names,", ")
            local state=run.quest and (run.quest.choice and "Quest option" or "Quest")
                or run.slots==0 and "Skip" or run.slots..(run.slots==1 and " slot" or " slots")
            local r=add(v,run.name,reason,state)
            if not filter then r.grade=run.grade end
            r.to,r.done,r.portrait={3,run.index,filter},run.priority==0,G.bosses[G.runBoss[run.name]].display
        end
    end
    if #v.rows==0 then v.summary="No remaining targets for this slot." end
    return v
end

local function dungeon(k,filter)
    if k==0 then return overview(filter) end
    local items,zone=G.items,G.runOrder[k]
    local v=view(zone)
    v.lit={}
    local groups,other,count={},{},0
    for _,id in ipairs(G.runs[zone] or {}) do
        local i=items[id]
        local msg,want,kind=runTarget(i,filter)
        local slot=slotIndex(i)
        if (want or kind=="shared") and slot then v.lit[slot]=true end
        if not filter or slot==filter then
            local source=i.zones and "Shared trash drops" or i.source
            local entry={i=i,label=msg,score=i.stage and 0 or G.rank(i,"PvE") or 4}
            if want then
                count=count+1
                local boss=not i.sharedBoss and G.bosses[i.boss]
                local g=groups[source]
                if not g then g={name=source,score=5,rows={},portrait=boss and boss.display} groups[source]=g end
                if entry.score<g.score then g.score=entry.score end
                g.rows[#g.rows+1]=entry
                if i.stage then
                    entry.label="Tier 0"
                    entry.sub=i.dropLabel or ""
                else
                    local _,tone=G.rollLine(i,true)
                    local diff=G.compareHands(i)
                    local reason=G.ranks(i)
                    if reason=="" then reason=msg end
                    if i.rewardQuest then entry.label="Quest reward"
                    elseif i.trade or kind=="pvp" then entry.label="Ask first" reason=(i.trade and "BoE" or "PvP only").."  •  "..reason
                    elseif diff then entry.label=diff==0 and "Same SP" or string.format("%+d SP",diff)
                    elseif tone=="caution" then entry.label=i.slot and i.slot.pos==16 and "Compare hands" or "Check build"
                    else entry.label=i.slot and i.slot.name or "Target" end
                    entry.sub=G.withDrop(i,reason)
                end
            else other[#other+1]=entry end
        end
    end
    v.summary=count==0 and "No remaining targets in the current list." or count..(count==1 and " target left" or " targets left").."  •  By source"
    local quest=not filter and G.tierRuns()[zone]
    if quest then
        local step=G.stages[quest.stage].steps[quest.step]
        v.summary="Tier 0.5  •  "..(quest.choice and "Choose one route" or "Active quest")
        add(v,step[2],quest.label,"Open step",nil,questLink(quest.stage,quest.step))
        v.pin=G.questPin(step)
    elseif filter then v.summary=G.gearNav[filter].."  •  "..v.summary end
    v.pin=v.pin or G.entrance[zone]
    if k==7 and not quest then v.pin=nil v.foot="Choose a drop to mark its wing entrance."
    elseif v.pin then v.foot=v.pin[4].."  •  "..G.coord(v.pin) end
    local sorted={}
    for _,g in pairs(groups) do sorted[#sorted+1]=g end
    table.sort(sorted,byPriority)
    for _,g in ipairs(sorted) do
        group(v,g.name).portrait=g.portrait
        table.sort(g.rows,byPriority)
        for _,x in ipairs(g.rows) do gear(v,x.i.id,x.label,x.sub) end
    end
    if #other>0 then group(v,"Alternatives and collected items") end
    table.sort(other,byPriority)
    for _,x in ipairs(other) do
        local i=x.i
        local sub=i.reward and i.stage and G.withDrop(i,"Tier 0") or G.withDrop(i,i.source)
        gear(v,i.id,x.label,sub).alternative=true
    end
    return v
end

local function progress(n,k)
    local status,desc=G.step(G.stages[n].steps[k])
    if G.stageDone(n) then status="Done" end
    return status,desc,status=="Done"
end
local function stepRow(v,n,k,row,nextStage,nextStep)
    local status,details,done=progress(n,k)
    local ns=nextStage or G.nextStage()
    local current=n==ns and k==(nextStep~=nil and nextStep or G.nextStep(n))
    local r=add(v,row[2],details,status=="Active" and "" or status,nil,questLink(n,k))
    r.number,r.done,r.current=k,done,current
    if current then v.start=math.max(1,#v.rows-1) end
end
local function tierProgress(stage)
    local list,have=stage and G.tierByStage[stage] or G.tier,0
    for _,id in ipairs(list) do if G.collected(G.items[id]) then have=have+1 end end
    return have.."/"..#list.." collected or exchanged"
end

local function tier(k)
    local items,profile=G.items,G.profile
    if k==1 then
        local v=view(profile.baseTitle,tierProgress().."  •  "..G.setCount(profile.t0).." equipped  •  "..G.exchangeAt)
        for _,id in ipairs(G.tier) do gear(v,id,"Stage "..items[id].stage) end
        v.pin=G.deliana
        return v
    elseif k==9 then
        local v=view(profile.title,G.setCount(profile.t05).."/8 equipped  •  Six pieces give "..profile.six..".")
        for _,id in ipairs(G.tier) do
            local base=items[id]
            gear(v,base.reward,"Stage "..base.stage,"Turn in "..base.name)
        end
        return v
    elseif k<=5 then
        local n=k-1
        local stage,nextStage,step=G.stages[n],G.nextStage(),G.nextStep(n)
        local v=view("Tier 0.5   /   "..stage.name,
            tierProgress(n).."  •  "..(G.stageDone(n) and "Stage complete" or nextStage<n and "Finish stage "..nextStage.." first" or step and ("Next  •  "..stage.steps[step][2]) or "Check your quest log"),
            G.setCount(profile.t05).."/8 "..profile.t05.." equipped  •  Six give "..profile.six..". Select a step for details and directions.")
        for j,row in ipairs(stage.steps) do stepRow(v,n,j,row,nextStage,step or false) end
        group(v,"Pieces to turn in")
        for _,id in ipairs(G.tierByStage[n]) do
            local it=items[id]
            gear(v,id,"Tier 0","For "..items[it.reward].name.."  •  "..G.origin(it))
        end
        return v
    elseif k==6 then
        local distinctT1=#G.roles>1 and G.roles[1].raid[1]~=G.roles[2].raid[1]
        local v=view(profile.raidTitle,G.setCount(profile.t1).."/6 equipped  •  Take "..profile.token.." tokens to Loren Ravenlock in Mount Hyjal.",
            "Two pieces give "..G.role.two.."."..(distinctT1 and (" Choose the "..G.role.role.." rewards.") or ""))
        v.pin=G.loren
        for _,id in ipairs(G.raid) do
            local i=items[id]
            gear(v,id,"Token",items[i.reward].name.."  •  "..G.withDrop(i,G.origin(i)).."  •  "..i.run)
        end
        group(v,#G.artisan>0 and "Crafted alternatives" or "Artisan's Tier unlock")
        gear(v,G.seedPod.id,"Unlock",G.seedPod.note)
        for _,id in ipairs(G.artisan) do gear(v,id,"Crafted") end
        return v
    elseif k==7 then return G.vendorView(2,view,gear,add,group)
    else
        local v=view("Raid boss loot","Phase 1","Confirmed boss drops only. Select a tier piece to see the token exchange.")
        local last
        for _,entry in ipairs(G.raidDrops) do
            local i=entry.item
            if last~=entry.source then group(v,entry.source) last=entry.source end
            local src=G.withDrop(items[i.token] or i,i.token and items[i.token].name or "Direct drop")
            gear(v,i.id,i.token and "Tier 1" or i.raidBiS and "Endgame BiS" or "Raid drop",i.slot.name.."  •  "..src)
        end
        return v
    end
end

local function reputation(k)
    local faction=G.reputations[k]
    local lead=faction[5]~=faction[2] and (faction[2].."  •  ") or ""
    local v=view(faction[5],lead..faction[4])
    v.repBar=G.repBarInfo and G.repBarInfo(faction) or nil
    v.pin=G.vendors[faction[1]]
    if faction[1]==G.commerceFaction then
        G.commerceView(v,add,group)
    elseif faction[1]==529 then
        local isHealer=G.role.role=="Healing" or G.role.role=="Holy" or G.role.role=="Restoration"
        group(v,"Honored  •  Tier 0.5 unlock")
        stepRow(v,4,2,G.stages[4].steps[2])
        if G.items[18172] then
            group(v,"Revered  •  10 Valor Tokens unlock shoulder enchants")
            gear(v,18172,"Buy after unlock","+5 Nature Resistance shoulder enchant")
            gear(v,18173,"Buy after unlock","+5 Shadow Resistance shoulder enchant")
            if isHealer and G.items[19447] then gear(v,19447,"Enchanting 300","+24 Healing, +8 Spell Power bracer formula") end
            group(v,"Exalted  •  25 more Valor Tokens unlock the Chromatic Mantle")
            gear(v,18182,"Buy after unlock","+5 to all resistances on shoulders")
        end
    elseif faction[1]==576 then
        for _,id in ipairs(G.repItems[576] or {}) do
            local r=G.ranks(G.items[id])
            gear(v,id,id==19050 and "Revered" or nil,id==19050 and faction[4] or (r~="" and r or nil))
        end
    else
        local ids=G.repItems[faction[1]] or {}
        local f=C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(faction[1])
        local standing,previous=f and f.reaction,nil
        for _,id in ipairs(ids) do
            local i=G.items[id]
            local goal=i.standingGoal or 0
            if #ids>1 and goal~=previous then
                group(v,repLabels[goal]..(goal>0 and standing and standing>=goal and "  •  Standing reached" or ""))
                previous=goal
            end
            local note=faction[1]==2819 and i.note or G.ranks(i)
            if #ids>1 then gear(v,id,nil,note~="" and note or i.note or i.source) else gear(v,id) end
        end
    end
    return v
end

local function prices(v,parts,done,fee)
    local items,b=G.items,G.basket(parts,done)
    for _,r in ipairs(b.rows) do
        local detail="Have "..r.have.." / "..r.qty
        if r.done then detail=r.id==14513 and G.db.pattern and "Pattern learned" or "Already covered"
        elseif r.need==0 and G.count(r.id)<r.qty then detail=detail.."  •  Retrieve from storage"
        elseif r.need>0 and items[r.id].gather then detail=detail.."  •  "..items[r.id].source
        elseif r.price and r.need>0 then detail=detail.."  •  "..G.money(r.price).." per item  •  "..G.age(r.age)
        elseif r.need>0 then detail=detail.."  •  "..(r.failed and "Scan unavailable" or "No scan price") end
        local row=gear(v,r.id,nil,detail)
        row.done=r.need==0 and (not r.done or r.have>=r.qty or (r.id==14513 and G.db.pattern))
        row.state=r.need==0 and G.green.."Covered|r" or "Need "..r.need..(r.price and "  •  "..G.money(r.price*r.need) or "")
        if r.done and not row.done then row.state="Not needed" end
        if r.id==14513 and G.db.pattern then row.state,row.sub="Learned","No pattern purchase needed." end
        if v.key==row.link then row.link=nil end
    end
    if #b.missing==0 then
        v.foot=b.gather and "Collect the remaining soulbound materials." or done and "No purchases needed."
            or fee and ("Shopping complete. Bring "..fee.."g and check the quest objectives.")
            or "Shopping complete. Check stored items before leaving."
    elseif not G.marketAvailable() then v.foot="Enable Auctionator for prices and searches."
    else
        v.search=b.missing
        if b.failed then v.foot="Price lookup failed. Refresh your Auctionator scan."
        elseif b.unknown==#b.missing then v.foot="Run an Auctionator scan for prices."
        else
            local partial=b.unknown>0 or b.gather
            v.foot=(partial and "Subtotal  " or "Estimate  ")..G.gold..G.money(b.cost+(fee or 0)*10000).."|r"
                ..(fee and "  •  Includes "..fee.."g hand-in" or "")
                ..(b.unknown>0 and "  •  "..b.unknown.." unpriced" or "")
                ..(b.old and "\nOlder prices. Rescan at the AH." or "")
        end
    end
end

local function detail(key,tab)
    if key:byte(1)==112 and G.partyDetail then return G.partyDetail(key,view,add,group) end
    local items,profile=G.items,G.profile
    local id=key:byte(1)==105 and tonumber(key:sub(2))
    if not id then
        local n,k=key:match("^q(%d+)%-(%d+)$")
        n,k=tonumber(n),tonumber(k)
        local row=G.stages[n].steps[k]
        local status,desc,done=progress(n,k)
        local v=view(row[2],"Tier 0.5  •  Stage "..n.."  /  Step "..k..(done and "  •  Done" or status~="" and "  •  "..status or ""))
        local obj=add(v,"Objective",desc)
        obj.number,obj.done=k,done
        local q=row[1]
        route(v,G.questPin(row))
        if q==8961 then
            local rep,prog=G.reputation(G.reputations[1])
            add(v,"Hallowed Brazier","Argent Dawn • Honored required. "..prog,rep)
            route(v,G.vendors[529])
        end
        local req=G.questCosts[q]
        if req and not done then
            if req.gather then add(v,"Gather separately",req.gather) end
            if req.gold then add(v,"Pay at hand-in","Bring this in addition to the items.",req.gold.."g") end
        end
        if G.supplies[q] then
            group(v,"Shopping list")
            prices(v,G.supplies[q],done,req and req.gold)
        elseif q==8924 then gear(v,9061,"Fuel","Bring spare fuel for each activation.") end
        if k==#G.stages[n].steps then
            group(v,"Turn-ins and rewards")
            for _,piece in ipairs(G.tierByStage[n]) do
                local it=items[piece]
                if not G.supplies[q] then gear(v,piece,"Turn in") end
                gear(v,it.reward,"Reward","Exchange "..it.name.." with "..G.contact.." in "..G.city..".")
            end
        end
        return v
    end
    local i=items[id]
    local v=view(G.catalogName(id),G.ranks(i))
    v.key=key
    if i.factionId==529 then v.summary=(id==19447 and "Bracer formula" or "Shoulder enchant").."  •  "..repLabels[i.standingGoal] end
    if v.summary=="" then v.summary=i.slot and i.slot.name or i.material and "Crafting material" or i==G.seedPod and "Crafted tier unlock" or "Item details" end
    if i.school and not i.variant then v.summary=i.school.."  •  "..v.summary end
    local location=itemStatus(i)
    if location then v.summary=location.."  •  "..v.summary end
    if i.base then
        prerequisite(v,i)
        v.summary=(location and location.."  •  " or "").."Stage "..i.stage.." reward from "..G.contact.." in "..G.city
    else
        local source=gear(v,id,i.raidVersion and "Crafted" or i.token==id and "Token" or "",G.origin(i))
        source.name=i.zone or (i.rewardQuest and "Quest reward" or i.token and i.token~=id and "Exchange" or i.reals and "Pix Xizzix" or i.honor and G.pvpHall or "Where to get it")
        if i.zone then source.sub=G.withDrop(i,i.source) end
        source.link,source.noSchool=nil,true
        for run,zone in ipairs(G.runOrder) do
            if zone==i.zone then source.to={3,run} source.state="Open dungeon" break end
        end
        if i.zones and not location then source.to={3,0,slotIndex(i)} source.state="See runs" end
        if i.token then source.to={4,6} source.state="Tier 1" end
        if not source.to and i.pin then
            for _,faction in ipairs(G.reputations) do
                if G.vendors[faction[1]]==i.pin then source.to={5,G.repByFaction[faction[1]]} source.state="Reputation" break end
            end
        end
    end
    local sp=G.powerText(i)
    if G.raidHit[id] then v.summary=v.summary.."  •  "..G.percent(G.raidHit[id]).." hit" end
    local change,warning=G.change(i),G.artisanWarning(i)
    if warning then add(v,"Equip limit",G.amber..warning.."|r") end
    if sp or change or (i.note and not i.raidVersion) then
        local notes={}
        if sp then notes[#notes+1]=sp.." before enchants." end
        if change then
            local delta=G.setDelta(i)
            notes[#notes+1]=change..(delta and string.format("  •  %+d SP net",delta) or "")
            local preserve=G.preserve(i)
            if preserve then notes[#notes+1]=preserve end
        end
        if i.note and not i.raidVersion then notes[#notes+1]=i.note end
        add(v,warning and "If equipped" or i==G.seedPod and "Artisan's Tier" or "Equipment notes",table.concat(notes,"  "))
    end
    if tab==G.raidPage then raidSample(v,id) end
    if i.reals then
        local choice=G.realChoice(id)
        if choice then
            local label=choice.swap and ("Replace "..items[choice.swap].name) or choice.included and "Remove from plan" or "Add to plan"
            add(v,"Booty Bay plan",G.purchaseNote(id),label).plan=choice
        end
        add(v,"Your Reals purchases",G.realText(i),"Open plan").to={8,1}
    end
    local t=items[i.token]
    if t then
        local status=G.tokenStatus(t)
        add(v,t.quest,t.run.."  •  Find Loren Ravenlock by the tower mailbox in Mount Hyjal.",status).done=status=="Complete"
        route(v,G.loren)
        if i.id==t.id then gear(v,t.reward,"Reward") else gear(v,t.id,"Token",G.withDrop(t,G.origin(t))) end
        local crafted=items[t.reward].crafted
        if crafted then gear(v,crafted,"Crafted",G.ranks(items[crafted])) end
    elseif i.raidVersion then
        if i.note then add(v,profile.armor=="P" and "Blacksmithing plans" or profile.armor=="C" and "Tailoring pattern" or "Leatherworking pattern",i.note) end
        gear(v,G.seedPod.id,"Unlock",G.seedPod.note)
        gear(v,i.raidVersion,"Raid version","The "..profile.token.." quest awards a stronger version for this slot.")
    elseif i==G.seedPod then
        local status,prog=G.reputation(G.hyjalRep)
        add(v,"Guardians of Hyjal",prog,status)
        if G.checkArtisan() then add(v,"Second slot unlocked","You're wearing two crafted "..profile.t1.." pieces.")
        else add(v,"Rousing Seed Pod used","Mark this if you used the pod before installing the addon.",G.db.pod and "Yes" or "No").option="pod" end
    end
    if i.stage and not i.zones then
        local pin=(i.base and G.owned(i.base)) and G.deliana or G.itemPin(i.base and items[i.base] or i) or G.deliana
        route(v,pin)
    elseif i.zones then
        local shown={}
        for _,zone in ipairs(i.zones) do
            local pin=G.entrance[zone]
            if pin and not shown[pin] then route(v,pin) shown[pin]=true end
        end
        v.pin=nil
    else route(v,G.itemPin(t or i)) end
    if i.stage then
        local n=i.stage
        local done,stage,target=G.stageDone(n),G.stages[n],items[i.reward or i.base]
        local ex=add(v,i.reward and ("Upgrade to "..target.name) or ("Exchange in "..G.city),
            done and "Exchange completed" or ("Stage "..n.."  •  "..stage.steps[#stage.steps][2]),
            i.reward and "View reward" or "View stage")
        if i.reward then ex.link=target.linkKey else ex.to={4,n+1} end
        ex.done=done
        if not done then
            local first=math.min(n,G.nextStage())
            local sk=G.nextStep(first)
            if sk then
                local step=G.stages[first].steps[sk]
                local status,desc=progress(first,sk)
                local r=add(v,step[2],desc,status=="" and "Next" or status,nil,questLink(first,sk))
                r.pin,r.current=G.questPin(step),true
            end
        end
        if i.reward then add(v,stage.name,"Quest steps and turn-ins","Open stage").to={4,n+1} end
    elseif i.epic or i.blue then
        gear(v,i.epic or i.blue,i.epic and "Upgrade" or "Base piece")
        local planRow=add(v,"Honor remaining","Armor, marks and upgrade costs","View plan")
        planRow.to={8,2}
        planRow.pvpMode=i.blue and "epic" or "blue"
    elseif (id==13964 or id==277504) and items[276632] then
        gear(v,276632,"Upgrade","Combine Witchblade and Scroll of Wit.")
    elseif id==276632 and items[13964] and items[277504] then
        gear(v,13964,"Base weapon")
        gear(v,277504,"Upgrade")
    end
    local recipe=G.recipes[id]
    if i.trade and not i.variant then
        local cost=G.priceLine(id)
        add(v,recipe and "Buy the finished item" or "Auction house",cost or "Enable Auctionator to see prices.",G.marketAvailable() and "Search" or "").buy=G.marketAvailable() and id or nil
    end
    if id==14152 or id==14513 then
        add(v,"Robe pattern learned","Click to update your Tailoring progress.",G.db.pattern and "Yes" or "No").option="pattern"
    end
    if recipe then
        group(v,recipe.name.."  •  Materials")
        local parts=recipe.parts
        if id==14152 then
            parts={{14513,1}}
            for _,p in ipairs(recipe.parts) do parts[#parts+1]=p end
        end
        prices(v,parts,G.owned(id))
        if G.owned(id) then v.foot="Already owned. Recipe shown for reference." end
    elseif id==14513 then gear(v,14152,"Recipe") end
    return v
end

G.barsOption=3
local function settings(k)
    local v=view(G.nav[6][k],"Saved for this character. You always roll and buy manually.")
    if k==4 then
        v.summary="Choose what to gear for. This stays selected when you switch talents."
        for n,r in ipairs(G.roles) do
            local row=add(v,r.role,r.focus,r==G.role and "Selected" or "Choose")
            row.role,row.feature=n,r==G.role
            if G.roleIcon then row.spellIcon=G.roleIcon(G.class,r.role) end
        end
        return v
    end
    if k==G.barsOption then
        if G.barOptions then G.barOptions(v,add) else v.summary="Restart WoW to load the new action bar controls." end
        return v
    end
    for n,o in ipairs(options) do
        if (n<=6 and 1 or 2)==k then
            add(v,o[2],o[3],G.db[o[1]] and "On" or "Off").option=o[1]
        end
    end
    if k==1 then add(v,"Preview loot alert","Show a sample for "..G.items[G.tier[6]].name..".","Preview").preview=true
    else add(v,"Reading prices","Green marks the best return on spare gear. Keep takes priority. Hold Alt before hovering for details.") end
    return v
end

local function buildView(tab,index,key,filter)
    local v
    if tab==5 and key and key:sub(1,2)=="en" then
        v=G.enchantView(nil,key,view,add,group,route,prices)
    elseif tab==G.enchantPage and (not key or key:sub(1,2)=="en") then
        v=G.enchantView(index,key,view,add,group,route,prices)
    elseif key then v=detail(key,tab)
    elseif tab<=2 or tab==G.raidPage or tab==G.endgamePage then v=slotView(tab,index)
    elseif tab==3 then v=dungeon(index,filter)
    elseif tab==4 then v=tier(index)
    elseif tab==5 then v=reputation(index)
    elseif tab==8 then v=G.vendorView(index,view,gear,add,group)
    elseif tab==G.partyPage and G.partyView then v=G.partyView(index,view,add,group)
    else v=settings(index) end
    if (key and key:byte(1)~=112) or tab==6 or tab==G.enchantPage then return v end
    local out=v.rows
    if G.db.hideDone and tab==8 and index==2 then
        local filtered,heading={},nil
        for _,r in ipairs(out) do
            if r.section then heading=r
            else
                local recent=r.id and G.isRecent and G.isRecent(r.id)
                r.recent=recent and r.done or nil
                if r.done then v.completed=true end
                if not r.done then
                    if heading then filtered[#filtered+1]=heading heading=nil end
                    filtered[#filtered+1]=r
                    if r.current then v.start=math.max(1,#filtered-1) end
                end
            end
        end
        out=filtered
        v.rows=out
    else
        for idx,r in ipairs(out) do
            if not r.section then
                local recent=r.id and G.isRecent and G.isRecent(r.id)
                r.recent=recent and r.done or nil
                if r.done then v.completed=true end
                if r.current then v.start=math.max(1,idx-1) end
            end
        end
    end
    if not v.skipHighlight and (tab<=3 or tab==G.raidPage) then
        for _,r in ipairs(out) do
            if (r.id or r.portrait) and not r.required and not r.done and not r.alternative then
                local i=G.items[r.id]
                if tab==3 or not i or not G.lostBonus(i) then r.feature=true
                else
                    if (r.netPower or 0)>0 then r.feature=true end
                    if not r.netPower then r.state=r.state.."  •  Check set" end
                end
                break
            end
        end
    end
    if #out==0 then
        if v.completed then add(v,"All done","Select Show completed to review these entries.")
        elseif filter then add(v,"No matching drops","Click here to see all slots.","Clear filter").to={3,index} end
    end
    return v
end
function G.view(tab,index,key,filter) return G.withPass(buildView,tab,index,key,filter) end

function G.initPages()
    local gearNav,byIndex={"Main weapon"},{}
    for _,slot in ipairs(G.slots) do
        if slot.pos~=16 then gearNav[#gearNav+1]=slot.name end
        slot.index=#gearNav
        byIndex[slot.index]=byIndex[slot.index] or slot
    end
    G.gearNav,G.byIndex=gearNav,byIndex
    G.paperDoll,G.dressSlots={},{}
    local margin=24
    local function addDoll(pos,token,x,y)
        if pos==4 or pos==19 then G.dressSlots[#G.dressSlots+1]={slot=pos,token=token.."Slot",x=x,y=y} return end
        for _,s in ipairs(G.slots) do
            if s.pos==pos or (s.pair and s.pos+1==pos) then
                G.paperDoll[#G.paperDoll+1]={slot=pos,token=token.."Slot",x=x,y=y,index=s.index,name=gearNav[s.index]}
                return
            end
        end
    end
    for r,s in ipairs(dollLeft) do addDoll(s[1],s[2],margin,(r-1)*50) end
    for r,s in ipairs(dollRight) do addDoll(s[1],s[2],G.dollWidth-margin-38,(r-1)*50) end
    for n,token in ipairs(dollBottom) do addDoll(n+15,token,math.floor(G.dollWidth/2)-19+61*(n-2),455) end

    local p=G.profile
    local tiers={[1]=p.t0.." • Tier 0",[6]=p.t1.." • Tier 1",[7]=p.pvp.." • PvP",[8]="Raid boss loot",[9]=p.t05.." • Tier 0.5"}
    for n,stage in ipairs(G.stages) do tiers[n+1]=stage.name end
    local prefs={"Journal & Loot","Item tooltips","Action bars"}
    if #G.roles>1 then prefs[4]="Gear role" end
    G.nav={gearNav,gearNav,G.runOrder,tiers,G.repTitles,prefs,gearNav,{"Booty Bay  •  Reals","PvP armor  •  Honor"},gearNav,{"Group overview","Current target","Yourself"},gearNav}

    local raidDrops={}
    for _,i in pairs(G.items) do
        if G.raidTarget(i) then
            local drop=G.items[i.token] or i
            if drop.zone then raidDrops[#raidDrops+1]={item=i,source=G.origin(drop)} end
        end
    end
    table.sort(raidDrops,cmpRaidDrops)
    G.raidDrops=raidDrops
end
