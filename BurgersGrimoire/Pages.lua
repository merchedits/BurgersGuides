local _,G=...
function G.loadPages()
local items=G.items
local profile=G.profile
G.tabs={"PvE","PvP","Dungeons","Tier sets","Reputations","Options","Raid","Vendors"}
-- Chapter 6 is the existing Options page. Visible tabs have a separate order.
G.raidPage=7
G.tabOrder={1,G.raidPage,2,3,4,8,5}
local gearNav={"Main weapon"}
local byIndex={}
for _,slot in ipairs(G.slots) do
    if slot.pos~=16 then gearNav[#gearNav+1]=slot.name end
    slot.index=#gearNav
    byIndex[slot.index]=byIndex[slot.index] or slot
end
-- Columns follow Forever's character frame. Shirt and tabard have no rankings.
-- Derive the destination from the equipment position, including paired slots.
G.paperDoll={}
G.dressSlots={}
local margin=24
local function slotButton(slot,token,x,y)
    if slot==4 or slot==19 then
        G.dressSlots[#G.dressSlots+1]={slot=slot,token=token.."Slot",x=x,y=y}
        return
    end
    for n,group in ipairs(G.slots) do
        if group.pos==slot or (group.pair and group.pos+1==slot) then
            local dest=group.index
            table.insert(G.paperDoll,{slot=slot,token=token.."Slot",x=x,y=y,index=dest,name=gearNav[dest]})
            return
        end
    end
end
for row,s in ipairs({{1,"Head"},{2,"Neck"},{3,"Shoulder"},{15,"Back"},{5,"Chest"},{4,"Shirt"},{19,"Tabard"},{9,"Wrist"}}) do
    slotButton(s[1],s[2],margin,(row-1)*50)
end
for row,s in ipairs({{10,"Hands"},{6,"Waist"},{7,"Legs"},{8,"Feet"},{11,"Finger0"},{12,"Finger1"},{13,"Trinket0"},{14,"Trinket1"}}) do
    slotButton(s[1],s[2],G.dollWidth-margin-38,(row-1)*50)
end
for n,token in ipairs({"MainHand","SecondaryHand","Ranged"}) do slotButton(n+15,token,math.floor(G.dollWidth/2)-19+61*(n-2),455) end
local tiers={[8]="Raid boss loot"}
tiers[1],tiers[6],tiers[7]=profile.t0.." • Tier 0",profile.t1.." • Tier 1",profile.pvp.." • PvP"
for n,stage in ipairs(G.stages) do tiers[n+1]=stage.name end
local reps={"Argent Dawn","Alterac Valley","Arathi Basin","Warsong Gulch","Darkspear Islands","Timbermaw Hold","Guardians of Hyjal"}
if not G.mage then
    reps={"Argent Dawn","Alterac Valley","Arathi Basin","Warsong Gulch","Guardians of Hyjal"}
end
local options={
    {"minimap","Minimap button","Click for the journal. Right-click for options. Restore with /burger minimap."},
    {"alerts","Show drop notices","Show a private notice when a wanted item drops or a roll starts."},
    {"sound","Alert sound","Play one chime for a wanted drop."},
    {"log","Chat reminders","Keep a private copy of loot advice in chat."},
    {"situational","Situational drops","Include special terrain and enemy drops in alerts and dungeon totals."},
    {"tips","Gear advice","Show ranks, tier progress and set changes on item tooltips."},
    {"prices","Auctionator prices","Use scans for tooltip prices and DE comparisons. Journal costs stay visible."},
    {"de","Disenchant estimates","Hold Alt before hovering for all materials and odds."},
    {"bossTips","Boss tooltips","Show missing drops when you hover a dungeon boss."}
}
local function view(title,summary,foot)
    return {title=title,summary=summary or "",rows={},foot=foot or ""}
end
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
        local alt=items[i.base].alternate
        if alt and G.owned(alt) then return "Other reward",false end
        if alt then return "Quest complete",false end
        return "Reward earned",true
    end
    if i.rewardQuest and G.done(i.rewardQuest) then return "Quest claimed",false end
    if i.pattern and G.db.pattern then return "Learned",true end
end
local function gear(v,id,state,sub)
    local i=items[id]
    local status,done=itemStatus(i)
    local comparison
    if not sub then
        local sp=G.powerText(i)
        sub=(sp and sp.."  •  " or "")..G.origin(i)
        if sp and not status and not i.school and G.compareHands(i) then
            comparison=sp:gsub(" total","")
        end
    end
    if i.id==18761 then sub=sub.."  •  Quest summon" end
    if i.variant then sub=sub.."  •  Check for Fiery Wrath" end
    if i.raidVersion then sub="Crafted  •  "..sub end
    if status then state=(state and state:find("^#") and state.."  •  " or "")..status end
    local row=add(v,G.catalogName(id),sub,state,id,"i"..id)
    row.done=done
    row.comparison=comparison
    return row
end
local function route(v,p)
    if p then
        v.pin=p
        local r=add(v,p[4],G.coord(p),"Set waypoint")
        r.pin=p
    end
end
local function equipped(pos)
    local id=G.worn(pos)
    return id and (G.name(id) or "Loading...") or "Empty"
end
local function prerequisite(v,i,mode)
    local base=items[i.base]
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
    if top then
        lines[#lines+1]=G.percent(top).." of "..data.topCount.." top Arcane mages  •  Hypewire, "..data.topDate
    end
    if alliance then
        lines[#lines+1]=G.percent(alliance).." of "..data.hyjalCount..(G.warrior and " Alliance Protection Warrior records" or " Alliance Arcane records").." in Hyjal  •  Archon, checked "..data.hyjalChecked
    end
    add(v,"Raid usage",table.concat(lines,"\n"))
end
local function slotView(tab,k)
    local mode=G.tabs[tab]
    local s=byIndex[k]
    local worn=equipped(s.pos)
    if s.pair then worn=worn.."\nEquipped   "..equipped(s.pos+1) end
    if k<=2 then
        worn=equipped(16)..(G.worn(17) and " + "..equipped(17) or "")
        local power=G.handPower()
        if power then worn=worn.."  •  "..power.." base spell power" end
    end
    if G.general and k==2 and #s.PvE==0 then
        local v=view("Off-hand",G.role.role.." uses a two-handed weapon.")
        add(v,"Main weapon","A two-handed weapon occupies both slots.","View weapons").to={tab,1}
        return v
    end
    local step=tab~=2 and G.sorcererStep(s)
    local keep=step and G.set[G.worn(s.pos)]=="Sorcerer"
    if step then
        worn=worn.."  •  Sorcerer "..step.."-piece "..(keep and "active" or "available")
            ..(step==6 and " (+"..G.sorcererSP.." SP)" or " (mana proc)")
    end
    local v=view(gearNav[k],"Equipped   "..worn)
    v.preserveSet=keep
    local function net(row)
        if step==6 then
            row.netPower=G.sorcererDelta(items[row.id])
            if row.netPower then row.state=row.state..string.format("  •  %+d SP net",row.netPower) end
        end
    end
    local slots=k==1 and G.mage and {s,G.slots[2]} or {s}
    local seen,extra,backup={},{},{}
    local function pick(id,state,sub)
        if seen[id] then return end
        local i=items[id]
        seen[id]=true
        if i.base then
            local base=items[i.base]
            local where=G.collected(base)
            sub="Stage "..i.stage.."  •  "..(where=="Exchanged" and G.exchangeAt or "Turn in "..base.name)
            net(gear(v,id,state,sub))
            prerequisite(v,i,mode)
            seen[i.base]=true
        else
            if i.stage then sub="Stage "..i.stage.."  •  "..G.origin(i) end
            net(gear(v,id,state,sub))
        end
    end
    if tab==G.raidPage then
        v.hit,v.rating,v.modifier=G.spellHit()
        v.foot=G.general and G.role.focus or G.warrior and "Protection  •  Shield tanking. Balance boss threat with survival." or G.hitSummary(v.hit)
        for rank,id in ipairs(G.list(s,mode)) do
            local i=items[id]
            local sub=G.origin(i)
            if i.special then sub=i.special.."  •  "..sub end
            if k==1 then sub=i.slot.name.."  •  "..sub end
            if i.base then
                sub="Tier 0.5  •  Stage "..i.stage
                if G.mage and rank==1 and not step then sub=sub.."  •  Six-piece target" end
            end
            if G.weaponCrit[id] then sub=G.percent(G.weaponCrit[id]).." crit  •  "..sub end
            if G.raidHit[id] then sub=G.percent(G.raidHit[id]).." hit  •  "..sub end
            local usage=G.raidUsage.top[id]
            if G.warrior and G.raidUsage.hyjal[id] then
                sub=sub.."  •  "..G.percent(G.raidUsage.hyjal[id]).." of Prot Warriors"
            end
            if usage then sub=sub.."  •  "..G.percent(usage).." of top Arcane mages" end
            local row=gear(v,id,"#"..rank,sub)
            net(row)
            if k<=2 and not row.done then row.comparison=G.powerText(i,true) end
            if i.base then prerequisite(v,i,mode) end
        end
        return v
    end
    local pair="One-hand  •  Compare with an off-hand"
    if k==1 and items[G.worn(16)] and items[G.worn(16)].slot==s then
        pair=G.worn(17) and "One-hand with "..equipped(17) or "One-hand  •  No off-hand equipped"
    end
    if G.general then pair=G.role.role.."  •  "..s.name end
    if G.warrior then pair="Protection  •  One-hand and shield" end
    if tab==1 and s.base then
        local base=items[s.base]
        local reward=items[base.reward]
        if not step and not G.stageDone(base.stage) and not G.owned(reward.id) then
            group(v,profile.title.."  •  Stage "..base.stage)
            local rank=G.rank(reward,mode)
            pick(reward.id,rank and "#"..rank or "Tier 0.5")
        end
    end
    for _,slot in ipairs(slots) do
        group(v,k==1 and (slot==s and pair or "Staves replace both hands") or (tab==1 and "Dungeon picks  •  Levels 60–62" or "Battleground picks"))
        for rank,id in ipairs(G.list(slot,mode)) do pick(id,"#"..rank) end
    end
    if s.base and not seen[items[s.base].reward] then
        group(v,"Tier 0.5 exchange")
        pick(items[s.base].reward,"Tier 0.5")
    end
    local function collect(id)
        if not id or seen[id] then return end
        seen[id]=true
        local i=items[id]
        if i.phase or i.token or i.raidVersion then return end
        local list=G.extraRank(id,mode) and extra or backup
        if tab==1 and list==backup and (G.raidHit[id] or G.raidTop(i) or G.rank(i,"PvP")) then return end
        list[#list+1]=id
    end
    for _,slot in ipairs(slots) do
        for _,id in ipairs(slot.pool) do collect(id) end
        for _,id in ipairs(slot.PvP) do collect(id) end
        for _,id in ipairs(slot.PvE) do collect(id) end
        collect(slot.base)
    end
    if #extra>0 then
        group(v,"Specialized picks")
        for _,id in ipairs(extra) do gear(v,id,"#"..G.extraRank(id,mode)) end
    end
    if #backup>0 then
        group(v,"Alternatives")
        for _,id in ipairs(backup) do
            local i=items[id]
            gear(v,id,i.special or (i.base and "Tier 0.5") or (i.reward and "Tier 0")
                or (i.trade and "Tradable") or "")
        end
    end
    if tab==1 then
        v.hit,v.rating,v.modifier=G.spellHit()
        v.foot=G.general and G.role.focus or G.warrior and "Protection  •  Dungeon picks favor survivability and steady threat." or G.dungeonHit(v.hit)
    elseif G.general then v.foot=k==5 and "Keep your insignia available for crowd control." or G.pvpBonus()
    elseif G.warrior and k<=2 then v.foot="Protection  •  Keep a shield equipped for Shield Slam."
    elseif k==1 then v.foot="Guide order includes more than base spell power. Totals exclude enchants."
    elseif k==2 then v.foot="Totals include your equipped one-hand weapon. A staff occupies both slots."
    elseif tab==2 and k==5 then v.foot="Keep the Alliance insignia available for crowd control."
    elseif s.pair then v.foot="Choose two different pieces. Check set bonuses before swapping."
    elseif tab==2 then v.foot=G.pvpBonus() end
    return v
end
-- A staff and a blade both contribute to the same main weapon slot.
local function slotIndex(i)
    if i.pattern then return 10 end
    if not i.slot then return end
    return i.slot.index
end
local function questLink(n,k) return "q"..n.."-"..k end
local function runTarget(i,filter)
    -- Keep shared BoEs findable by slot without crediting every run.
    if i.zones and not filter and not G.collected(i) then return "Trash or AH",false,"shared" end
    return G.farmTarget(i)
end
local function sorcererProgress()
    local count=0
    local n=G.nextStage()
    for _,id in ipairs(G.tier) do
        if G.items[id].stage<n then count=count+1 end
    end
    local k=n<=4 and G.nextStep(n)
    local nextStep=k and G.stages[n].steps[k]
    local text=profile.title.."  •  "..count.."/8 earned"
    if nextStep and count<8 then
        text=text.."  •  "..(G.step(nextStep)=="Turn in" and "Turn in " or "Next  •  ")..nextStep[2]
    end
    return text
end

-- Sort by purpose before number of drops. Shared BoEs can be bought
-- or collected en route, so they never make a dungeon a priority alone.
local function runs(k,filter)
    local list,lit={},{}
    local stage=G.nextStage()
    local quests=not filter and G.tierRuns() or {}
    for n=k==0 and 1 or k,k==0 and #G.runOrder or k do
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
                        table.insert(run.pieces,(i.name:gsub("^Magister's ",""):gsub(" of Valor$","")))
                    elseif kind=="pattern" then weight=3
                    else weight=4-G.rank(i,"PvE") end
                    run.count=run.count+1
                    table.insert(run.names,i.name)
                    best[slot]=math.max(best[slot] or 0,weight)
                end
            end
        end
        for _,points in pairs(best) do run.score=run.score+points run.slots=run.slots+1 end
        run.priority=run.quest and 4 or run.current and 3 or #run.pieces>0 and 2 or run.score>0 and 1 or 0
        list[n]=run
    end
    local priority,pieces=0,0
    for _,run in pairs(list) do
        if run.priority>priority or (run.priority==priority and #run.pieces>pieces) then
            priority,pieces=run.priority,#run.pieces
        end
    end
    for _,run in pairs(list) do
        local top=run.priority==priority and #run.pieces==pieces and (priority>=2 or run.score>=10)
        run.grade=top and "S" or (run.priority>=2 or run.score>=8) and "A"
            or run.score>=3 and "B" or run.score>0 and "C" or "-"
    end
    return list,lit
end
G.runStats=runs
local function overview(filter)
    local list,lit=runs(0,filter)
    local v=view(filter and (gearNav[filter].."  •  All dungeons") or "Where to queue",
        filter and "Click the slot again to see all runs." or sorcererProgress(),
        G.nextStage()<=2 and ("Check the AH for "..profile.t0.." wrists and belt before farming them.")
            or "Tier 0.5 quests and missing set pieces come first. Backups don't count.")
    v.lit=lit
    table.sort(list,function(a,b)
        if a.priority~=b.priority then return a.priority>b.priority end
        if #a.pieces~=#b.pieces then return #a.pieces>#b.pieces end
        if a.score~=b.score then return a.score>b.score end
        return a.index<b.index
    end)
    for _,run in ipairs(list) do
        if run.priority>0 or not filter then
            local reason=table.concat(run.names,", ")
            if run.quest then reason="Tier 0.5  •  "..run.quest.label
            elseif #run.pieces>0 then reason=profile.t0.."  •  "..table.concat(run.pieces,", ")
            elseif run.count==0 then reason="Browse other drops"
            elseif run.count>2 then reason=run.names[1]..", "..run.names[2].."  +"..(run.count-2) end
            local state=run.quest and (run.quest.choice and "Quest option" or "Quest") or
                run.slots==0 and "Skip" or run.slots..(run.slots==1 and " slot" or " slots")
            local r=add(v,run.name,reason,state)
            if not filter then r.grade=run.grade end
            r.to={3,run.index,filter}
            r.done=run.priority==0
            r.portrait=G.bosses[G.runBoss[run.name]].display
        end
    end
    if #v.rows==0 then v.summary="No remaining targets for this slot." end
    return v
end
local function dungeon(k,filter)
    if k==0 then return overview(filter) end
    local zone=G.runOrder[k]
    local v=view(zone)
    v.lit={}
    local groups,other={},{}
    local count=0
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
                local g=groups[source] or {name=source,score=5,rows={},portrait=boss and boss.display}
                groups[source]=g
                g.score=math.min(g.score,entry.score)
                g.rows[#g.rows+1]=entry
                local _,tone=G.rollLine(i,true)
                local diff=G.compareHands(i)
                local change=G.change(i)
                local reason=i.stage and ("Save for stage "..i.stage) or G.ranks(i)
                if i.stage then reason=reason.."  •  "..items[i.reward].name end
                if reason=="" then reason=msg end
                if i.rewardQuest then entry.label="Quest reward"
                elseif i.trade or kind=="pvp" then
                    entry.label="Ask first"
                    reason=(i.trade and "BoE" or "PvP only").."  •  "..reason
                elseif i.stage then entry.label="Keep one"
                elseif diff then entry.label=diff==0 and "Same SP" or string.format("%+d SP",diff)
                elseif tone=="caution" then entry.label=i.slot and i.slot.pos==16 and "Compare hands" or "Check build"
                else entry.label=i.slot and i.slot.name or "Target" end
                if change and change:find("Lose ",1,true) then
                    reason=reason.."  •  "..change
                    if not i.stage and not i.trade and kind~="pvp" then entry.label="Check set" end
                end
                entry.sub=G.withDrop(i,reason)
            else
                other[#other+1]=entry
            end
        end
    end
    v.summary=count==0 and "No remaining targets in the current list." or count..(count==1 and " target left" or " targets left").."  •  By source"
    local quest=not filter and G.tierRuns()[zone]
    if quest then
        local step=G.stages[quest.stage].steps[quest.step]
        v.summary="Tier 0.5  •  "..(quest.choice and "Choose one route" or "Active quest")
        add(v,step[2],quest.label,"Open step",nil,questLink(quest.stage,quest.step))
        v.pin=G.questPin(step)
    elseif filter then
        v.summary=gearNav[filter].."  •  "..v.summary
    end
    v.pin=v.pin or G.entrance[zone]
    if k==7 and not quest then v.pin=nil v.foot="Choose a drop to mark its wing entrance."
    elseif v.pin then v.foot=v.pin[4].."  •  "..G.coord(v.pin) end
    local function byPriority(a,b)
        if a.score==b.score then return (a.name or a.i.name)<(b.name or b.i.name) end
        return a.score<b.score
    end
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
    for _,x in ipairs(other) do gear(v,x.i.id,x.label,G.withDrop(x.i,x.i.source)).alternative=true end
    return v
end
local function progress(n,k)
    local status,desc=G.step(G.stages[n].steps[k])
    if G.stageDone(n) then status="Done" end
    return status,desc,status=="Done"
end
local function stepRow(v,n,k,row)
    local status,details,done=progress(n,k)
    local current=n==G.nextStage() and k==G.nextStep(n)
    local r=add(v,row[2],details,status=="" and (current and "Next" or "") or status,nil,questLink(n,k))
    r.number=k
    if not done then r.pin=G.questPin(row) end
    r.done=done
    r.current=current
    if current then v.start=math.max(1,#v.rows-1) end
end
local function tierProgress(stage)
    local have,total=0,0
    for _,id in ipairs(G.tier) do
        local i=items[id]
        if not stage or i.stage==stage then
            total=total+1
            if G.collected(i) then have=have+1 end
        end
    end
    return have.."/"..total.." collected or exchanged"
end
local function tier(k)
    if k==1 then
        local v=view(profile.baseTitle,tierProgress().."  •  "..G.setCount(profile.t0).." equipped  •  "..G.exchangeAt)
        for _,id in ipairs(G.tier) do gear(v,id,"Stage "..items[id].stage) end
        v.pin=G.deliana
        return v
    elseif k<=5 then
        local n=k-1
        local stage=G.stages[n]
        local v=view("Tier 0.5   /   "..stage.name)
        local nextStage=G.nextStage()
        local step=G.nextStep(n)
        v.summary=tierProgress(n).."  •  "..(G.stageDone(n) and "Stage complete" or
            nextStage<n and "Finish stage "..nextStage.." first" or step and ("Next  •  "..stage.steps[step][2]) or "Check your quest log")
        v.foot=G.setCount(profile.t05).."/8 "..profile.t05.." equipped  •  Six give "..profile.six..". Click a step to open the map."
        for j,row in ipairs(stage.steps) do stepRow(v,n,j,row) end
        group(v,"Pieces to turn in")
        for _,id in ipairs(G.tier) do
            if items[id].stage==n then gear(v,id,"Tier 0","For "..items[items[id].reward].name.."  •  "..G.origin(items[id])) end
        end
        return v
    elseif k==6 then
        local v=view(profile.raidTitle,G.setCount(profile.t1).."/6 equipped  •  Take "..profile.token.." tokens to Loren Ravenlock in Mount Hyjal.",
            G.general and ("Two pieces give "..G.role.two..". Choose the "..G.role.role.." rewards.") or G.warrior and "Choose Battleplate of Glory for Protection. Two pieces grant 7 Defense." or "Two pieces grant 1% hit.")
        v.pin=G.loren
        for _,id in ipairs(G.raid) do
            local i=items[id]
            gear(v,id,"Token",items[i.reward].name.."  •  "..G.withDrop(i,G.origin(i)).."  •  "..i.run)
        end
        if #G.artisan>0 then group(v,"Crafted alternatives") end
        gear(v,G.seedPod.id,"Unlock",G.seedPod.note)
        for _,id in ipairs(G.artisan) do gear(v,id,"Crafted") end
        return v
    else
        return G.vendorView(2,view,gear,add,group)
    end
end
local function reputation(k)
    local faction=G.reputations[not G.mage and k==5 and 7 or k]
    local status,progress=G.reputation(faction)
    local v=view(reps[k],(reps[k]~=faction[2] and faction[2].."  •  " or "")..status.."  •  "..progress)
    v.pin=G.vendors[faction[1]]
    if k==1 then stepRow(v,4,2,G.stages[4].steps[2])
    elseif k==6 then gear(v,19050,"Revered",faction[4])
    else
        local ids={}
        for id,i in pairs(items) do if G.itemPin(i)==v.pin then ids[#ids+1]=id end end
        local function threshold(id)
            local source=items[id].source
            return source:find("Exalted") and 8 or source:find("Revered") and 7 or source:find("Honored") and 6 or source:find("Friendly") and 5 or 0
        end
        table.sort(ids,function(a,b)
            if threshold(a)~=threshold(b) then return threshold(a)<threshold(b) end
            return items[a].name<items[b].name
        end)
        local previous
        local f=C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(faction[1])
        local standing=f and f.reaction
        local labels={[0]="Check vendor",[5]="Friendly",[6]="Honored",[7]="Revered",[8]="Exalted"}
        for _,id in ipairs(ids) do
            local goal=threshold(id)
            if #ids>1 and goal~=previous then
                group(v,labels[goal]..(goal>0 and standing and standing>=goal and "  •  Standing reached" or ""))
                previous=goal
            end
            local i=items[id]
            local note=G.ranks(i)
            if #ids>1 then gear(v,id,nil,note~="" and note or i.note or i.source) else gear(v,id) end
        end
    end
    return v
end
local function prices(v,parts,done,fee)
    local b=G.basket(parts,done)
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
        if r.id==14513 and G.db.pattern then row.state="Learned" row.sub="No pattern purchase needed." end
        if v.key==row.link then row.link=nil end
    end
    if #b.missing==0 then
        if b.gather then v.foot="Collect the remaining soulbound materials."
        elseif done then v.foot="No purchases needed."
        elseif fee then v.foot="Shopping complete. Bring "..fee.."g and check the quest objectives."
        else v.foot="Shopping complete. Check stored items before leaving." end
    elseif not G.marketAvailable() then v.foot="Enable Auctionator for prices and searches."
    else
        v.search=b.missing
        if b.failed then v.foot="Price lookup failed. Refresh your Auctionator scan."
        elseif b.unknown==#b.missing then v.foot="Run an Auctionator scan for prices."
        else
            local partial=b.unknown>0 or b.gather
            local total=b.cost+(fee or 0)*10000
            v.foot=(partial and "Subtotal  " or "Estimate  ")..G.gold..G.money(total).."|r"
                ..(fee and "  •  Includes "..fee.."g hand-in" or "")
                ..(b.unknown>0 and "  •  "..b.unknown.." unpriced" or "")
                ..(b.old and "\nOlder prices. Rescan at the AH." or "")
        end
    end
end
local function detail(key,tab)
    local id=tonumber(key:match("^i(%d+)$"))
    if not id then
        local n,k=key:match("^q(%d+)%-(%d+)$")
        n,k=tonumber(n),tonumber(k)
        local row=G.stages[n].steps[k]
        local status,desc,done=progress(n,k)
        local v=view(row[2],"Tier 0.5  •  Stage "..n.."  /  Step "..k..(done and "  •  Done" or status~="" and "  •  "..status or ""),"")
        local objective=add(v,"Objective",desc)
        objective.number,objective.done=k,done
        local q=row[1]
        route(v,G.questPin(row))
        if q==8961 then
            local rep,progress=G.reputation(G.reputations[1])
            add(v,"Hallowed Brazier","Argent Dawn • Honored required. "..progress,rep)
            route(v,G.vendors[529])
        end
        local requirements=G.questCosts[q]
        if requirements and not done then
            if requirements.gather then add(v,"Gather separately",requirements.gather) end
            if requirements.gold then add(v,"Pay at hand-in","Bring this in addition to the items.",requirements.gold.."g") end
        end
        if G.supplies[q] then
            group(v,"Shopping list")
            prices(v,G.supplies[q],done,requirements and requirements.gold)
        elseif q==8924 then
            gear(v,9061,"Fuel","Bring spare fuel for each activation.")
        end
        local final=k==#G.stages[n].steps
        if not final then
            local later=G.stages[n].steps[k+1]
            add(v,later[2],"Stage "..n.."  •  Step "..(k+1),done and "Next step" or "After this",nil,questLink(n,k+1)).number=k+1
        end
        if final then
            group(v,"Turn-ins and rewards")
            for _,piece in ipairs(G.tier) do
                local i=items[piece]
                if i.stage==n then
                    if not G.supplies[q] then gear(v,piece,"Turn in") end
                    gear(v,i.reward,"Reward","Exchange "..i.name.." with "..G.contact.." in "..G.city..".")
                end
            end
        end
        return v
    end
    local i=items[id]
    local v=view(G.catalogName(id),G.ranks(i),"")
    v.key=key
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
        source.link=nil
        source.noSchool=true
        for run,zone in ipairs(G.runOrder) do
            if zone==i.zone then source.to={3,run} source.state="Open dungeon" break end
        end
        if i.zones and not location then source.to={3,0,slotIndex(i)} source.state="See runs" end
        if i.token then source.to={4,6} source.state="Tier 1" end
        if not source.to then
            local dest=G.itemPin(i)
            for n,faction in ipairs(G.reputations) do
                if dest and G.vendors[faction[1]]==dest then
                    source.to={5,not G.mage and n==7 and 5 or n} source.state="Reputation" break
                end
            end
        end
    end
    local sp=G.powerText(i)
    if G.raidHit[id] then
        v.summary=v.summary.."  •  "..G.percent(G.raidHit[id]).." hit"
    end
    local change=G.change(i)
    local warning=G.artisanWarning(i)
    if warning then add(v,"Equip limit",G.amber..warning.."|r") end
    if sp or change or (i.note and not i.raidVersion) then
        local notes={}
        if sp then notes[#notes+1]=sp.." before enchants." end
        if change then
            local delta=G.sorcererDelta(i)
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
        local label=choice.swap and "Replace "..items[choice.swap].name or choice.included and "Remove from plan" or "Add to plan"
        add(v,"Booty Bay plan",G.purchaseNote(id),label).plan=choice
        add(v,"Your Reals purchases",G.realText(i),"Open plan").to={8,1}
    end
    local t=items[i.token]
    if t then
        local status=G.tokenStatus(t)
        add(v,t.quest,t.run.."  •  Find Loren Ravenlock by the tower mailbox in Mount Hyjal.",status).done=status=="Complete"
        route(v,G.loren)
        if i.id==t.id then gear(v,t.reward,"Reward")
        else gear(v,t.id,"Token",G.withDrop(t,G.origin(t))) end
        local crafted=items[t.reward].crafted
        if crafted then gear(v,crafted,"Crafted",G.ranks(items[crafted])) end
    elseif i.raidVersion then
        if not G.general then add(v,G.warrior and "Blacksmithing plans" or "Tailoring pattern",i.note) end
        gear(v,G.seedPod.id,"Unlock",G.seedPod.note)
        gear(v,i.raidVersion,"Raid version","The "..profile.token.." quest awards a stronger version for this slot.")
    elseif i==G.seedPod then
        local status,progress=G.reputation(G.reputations[7])
        add(v,"Guardians of Hyjal",progress,status)
        if G.checkArtisan() then
            add(v,"Second slot unlocked","You're wearing two crafted "..profile.t1.." pieces.")
        else
            add(v,"Rousing Seed Pod used","Mark this if you used the pod before installing the addon.",G.db.pod and "Yes" or "No").option="pod"
        end
    end
    if i.stage and not i.zones then
        v.pin=G.itemPin(i.base and items[i.base] or i) or G.deliana
    elseif i.zones then
        local shown={}
        for _,zone in ipairs(i.zones) do
            local pin=G.entrance[zone]
            if pin and not shown[pin] then route(v,pin) shown[pin]=true end
        end
    else route(v,G.itemPin(t or i)) end
    if i.stage then
        local n=i.stage
        local done=G.stageDone(n)
        local stage=G.stages[n]
        local target=items[i.reward or i.base]
        local label=i.reward and "Upgrade to "..target.name or "Exchange in "..G.city
        local text=done and "Exchange completed" or "Stage "..n.."  •  "..stage.steps[#stage.steps][2]
        local exchange=add(v,label,text,i.reward and "View reward" or "View stage")
        if i.reward then exchange.link="i"..target.id else exchange.to={4,n+1} end
        exchange.done=done
        if not done then
            local first=math.min(n,G.nextStage())
            local k=G.nextStep(first)
            if k then
                local step=G.stages[first].steps[k]
                local status,desc=progress(first,k)
                local r=add(v,step[2],desc,status=="" and "Next" or status,nil,questLink(first,k))
                r.pin,r.current=G.questPin(step),true
            end
        end
        if i.reward then add(v,stage.name,"Quest steps and turn-ins","Open stage").to={4,n+1} end
    elseif i.epic or i.blue then
        gear(v,i.epic or i.blue,i.epic and "Upgrade" or "Base piece")
        add(v,"Honor remaining","Armor, marks and upgrade costs","View plan").to={8,i.epic and 2 or 3}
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
        local r=add(v,"Robe pattern learned","Click to update your Tailoring progress.",G.db.pattern and "Yes" or "No")
        r.option="pattern"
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
    elseif id==14513 then gear(v,14152,"Recipe")
    end
    return v
end
local preferences={"Journal","Loot","Item tooltips","Action bars"}
if #G.roles>1 then preferences[5]="Gear role" end
local function settings(k)
    local v=view(preferences[k],"Saved for this character. You always roll and buy manually.")
    if k==5 then
        v.summary="Choose what to gear for. This stays selected when you switch talents."
        for n,r in ipairs(G.roles) do
            local row=add(v,r.role,r.focus,r==G.role and "Selected" or "Choose")
            row.role=n
            row.feature=r==G.role
        end
        return v
    end
    if k==4 then
        if G.barOptions then G.barOptions(v,add)
        else v.summary="Restart WoW to load the new action bar controls." end
        return v
    end
    for n,o in ipairs(options) do
        local section=n==1 and 1 or n<=5 and 2 or 3
        if section==k then
            local r=add(v,o[2],o[3],G.db[o[1]] and "On" or "Off")
            r.option=o[1]
        end
    end
    if k==2 then
        add(v,"Preview loot alert","Show a sample for "..items[G.tier[6]].name..".","Preview").preview=true
    elseif k==1 then
        add(v,"Move the journal","Drag the title bar. Press Escape to close the book.")
        add(v,"Stored gear","Visit your bank once to refresh stored items and crafting supplies.")
    else
        add(v,"Reading prices","Green marks the best return on spare gear. Keep takes priority. Hold Alt before hovering for details.")
    end
    return v
end
G.nav={gearNav,gearNav,G.runOrder,tiers,reps,preferences,gearNav,{"Booty Bay  •  Reals","PvP armor  •  Honor","Epic upgrades"}}

-- Group only confirmed encounters. For tier pieces the boss drops the
-- token, while the linked item opens the exchange and its requirements.
local function bossLoot()
    local v=view("Raid boss loot","Phase 1")
    local drops={}
    for _,i in pairs(items) do
        if G.raidTarget(i) then
            local drop=items[i.token] or i
            if drop.zone then
                drops[#drops+1]={item=i,source=G.origin(drop)}
            end
        end
    end
    table.sort(drops,function(a,b)
        if a.source~=b.source then return a.source<b.source end
        return a.item.id<b.item.id
    end)
    local last
    for _,entry in ipairs(drops) do
        local i=entry.item
        if last~=entry.source then group(v,entry.source) last=entry.source end
        local source=G.withDrop(items[i.token] or i,i.token and items[i.token].name or "Direct drop")
        gear(v,i.id,i.raidBiS and "Raid BiS" or i.token and "Tier 1" or "Alternative",i.slot.name.."  •  "..source)
    end
    v.foot="Confirmed boss drops only. Select a tier piece to see the token exchange."
    return v
end
local function buildView(tab,index,key,filter)
    if key then return detail(key,tab) end
    if tab<=2 or tab==G.raidPage then return slotView(tab,index)
    elseif tab==3 then return dungeon(index,filter)
    elseif tab==4 and index==8 then return bossLoot()
    elseif tab==4 then return tier(index)
    elseif tab==5 then return reputation(index)
    elseif tab==8 then return G.vendorView(index,view,gear,add,group)
    else return settings(index) end
end

function G.view(tab,index,key,filter)
    local v=buildView(tab,index,key,filter)
    if key or tab==6 then return v end
    local out,heading={},nil
    for _,r in ipairs(v.rows) do
        if r.section then heading=r
        else
            local recent=r.id and G.isRecent and G.isRecent(r.id)
            r.recent=recent and r.done or nil
            if r.done then v.completed=true end
            if not (G.db.hideDone and r.done) then
                if heading then out[#out+1]=heading heading=nil end
                out[#out+1]=r
                if r.current then v.start=math.max(1,#out-1) end
            end
        end
    end
    v.rows=out
    if not v.preserveSet and (tab<=3 or tab==G.raidPage) then
        for _,r in ipairs(out) do
            if (r.id or r.portrait) and not r.required and not r.done and not r.alternative then r.feature=true break end
        end
    end
    if #out==0 then
        if v.completed then add(v,"All done","Select Show completed to review these entries.")
        elseif filter then add(v,"No matching drops","Click here to see all slots.","Clear filter").to={3,index} end
    end
    return v
end
end
