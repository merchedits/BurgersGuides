-- Party & target BiS inspector across all 9 classes / 22 roles (lazy per-class indexing, zero player-state mutation).
local _,G=...

local inspectSlots={
    {1,"Head"},{2,"Neck"},{3,"Shoulders"},{15,"Back"},{5,"Chest"},{9,"Wrists"},{10,"Hands"},
    {6,"Waist"},{7,"Legs"},{8,"Feet"},{11,"Ring 1",11},{12,"Ring 2",11},{13,"Trinket 1",13},
    {14,"Trinket 2",13},{16,"Main weapon"},{17,"Off-hand"},{18,"Ranged"},
}
local classColors={
    DRUID="|cffff7c0a",HUNTER="|cffaad372",MAGE="|cff3fc7eb",PALADIN="|cfff48cba",
    PRIEST="|cffffffff",ROGUE="|cfffff468",SHAMAN="|cff0070dd",WARLOCK="|cff8788ee",WARRIOR="|cffc69b6d",
}
local classNames={
    DRUID="Druid",HUNTER="Hunter",MAGE="Mage",PALADIN="Paladin",
    PRIEST="Priest",ROGUE="Rogue",SHAMAN="Shaman",WARLOCK="Warlock",WARRIOR="Warrior",
}
local raidSlots={1,3,5,10,7,8}
local pvpSlots={1,3,5,7,10,8,9,6}
local craftMap={{5,0},{4,1},{2,2},{6,3}}

local classCache={}
local records={}     -- [guid] = {guid,name,class,horde,unit,level,scannedAt,items={[pos]=id},links={[pos]=link},icons={[pos]=tex},talents={t1,t2,t3},manualRole}
local queue,busyGuid,timeoutAt={},nil,0
local queueRunning=false
local inspectBar,inspectHooked
local currentGuid,currentSlot,currentMode=nil,nil,"Raid"

local function factInfo(guide,id)
    if not id then return nil,"" end
    local raw=G.facts and G.facts[id] or (guide and guide.names and guide.names[id])
    if type(raw)=="string" then return raw,"" end
    if type(raw)=="table" then
        local nm,k=raw[1],raw[2]
        if type(k)=="number" and G.bossInfo and G.bossInfo[k] then
            local bi=G.bossInfo[k]
            local rate=raw[3]
            local drop=rate and ("  •  "..(rate<5 and string.format("%.2f",rate):gsub("0+$",""):gsub("%.$","").."%" or G.percent(rate)).." drop") or ""
            return nm,bi[2].."  /  "..bi[1]..drop
        elseif type(k)=="table" then
            local rate=raw[5]
            local drop=rate and ("  •  "..(rate<5 and string.format("%.2f",rate):gsub("0+$",""):gsub("%.$","").."%" or G.percent(rate)).." drop") or ""
            return nm,(raw[4] and (raw[4].."  /  ") or "")..(raw[3] or "")..drop
        else
            return nm,(raw[3] and (raw[3].."  /  ") or "")..(k or "")
        end
    end
    local n=G.itemInfo(id)
    return n or ("Item "..id),""
end

local function factName(guide,id) return (factInfo(guide,id)) end

local function isShield(id)
    if not id then return false end
    local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if info then
        local _,_,_,slot,_,cls,sub=info(id)
        return slot=="INVTYPE_SHIELD" or (cls==4 and sub==6)
    end
    return false
end

local function isDagger(id)
    if not id then return false end
    local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if info then
        local _,_,_,_,_,cls,sub=info(id)
        return cls==2 and sub==15
    end
    return false
end

local function loadGuide(class)
    if G.guides and G.guides[class] then return G.guides[class] end
    if G.guideLoaders and G.guideLoaders[class] then
        local g=G.guideLoaders[class]()
        if G.guides then G.guides[class]=g end
        return g
    end
end

-- Build a pure read-only per-role BiS index for any class + faction, lazily cached.
local function classIndex(class,horde)
    local ck=class..(horde and "H" or "A")..(G.db and G.db.bgRep and "B" or "")
    if classCache[ck] then return classCache[ck] end
    local guide=loadGuide(class)
    if not guide then return nil end
    local f=horde and "H" or "A"
    local insignia=horde and 274444 or 274445
    local idx={class=class,guide=guide,t0Name=guide.t0,t05Name=guide.t05,t1Name=guide.t1,roles={},tierSlots={}}
    for rn,role in ipairs(guide.roles) do
        local r={
            index=rn,role=role.role,focus=role.focus,
            pve={},raid={},pvp={},pool={},pveList={},raidList={},pvpList={},poolList={},
            t0={},t05={},t1={},t1BySlot={},crafted={},raidLoot={},raidExtra={},pvpEpic={},upgrades={},weapons={},sets={},watchers={},
        }
        G.addSharedSets(r.sets)
        for _,other in ipairs(guide.roles) do
            for _,id in ipairs(other.rewards) do r.sets[id]=guide.t05 end
        end
        for _,id in ipairs(guide.base) do r.t0[id]=true r.sets[id]=guide.t0 end
        for _,id in ipairs(role.rewards) do r.t05[id]=true r.sets[id]=guide.t05 end
        for k,id in ipairs(role.raid) do
            local pos=raidSlots[k]
            idx.tierSlots[id],r.t1[id]=pos,pos
            r.t1BySlot[pos]=id
            r.sets[id]=guide.t1
        end
        if role.craft then
            for _,m in ipairs(craftMap) do
                local cid=role.craft+m[2]
                local pos=raidSlots[m[1]]
                idx.tierSlots[cid],r.t1[cid],r.crafted[pos]=pos,pos,cid
                r.sets[cid]=guide.t1
            end
        end
        if class=="MAGE" then
            for id=16698,16705 do r.sets[id]="Dreadmist" end
            for pos,id in pairs(G.magePhase1) do
                if G.mageFits(role.role,id) then r.raidLoot[pos]=id end
            end
            for id,pos in pairs(G.otherMageRaid) do
                if not r.t1[id] and G.mageFits(role.role,id) then r.raidExtra[pos]=id end
            end
        end
        local blue,epic=role[f][1],role[f][2]
        local blueBySlot={}
        for k=1,8 do
            local pos=pvpSlots[k]
            r.pvpEpic[epic[k]],r.upgrades[blue[k]]=true,epic[k]
            blueBySlot[pos]=blue[k]
            if k<=6 then r.sets[blue[k]]="Premier" r.sets[epic[k]]=horde and "Warlord" or "Field Marshal" end
        end
        local mPve,mRaid,mPvp
        if class=="MAGE" then mPve,mRaid,mPvp=G.mageSchoolOverrides(role.role,horde,blue[6],insignia) end
        for pos,entry in pairs(role.lists) do
            local drop,weapons=G.endgameOptions(class,role.role,pos,horde)
            r.raidLoot[pos],r.weapons[pos]=drop or r.raidLoot[pos],weapons
            local rawPve=G.mapList(entry[1],horde)
            local rawRaid=G.mapList(entry[2] or entry[1],horde)
            local pveL=G.filterBgRep(rawPve)
            local raidL=G.filterBgRep(rawRaid)
            local pvpL=G.pvpPicks(entry,pos,horde,blueBySlot[pos] or pos==13 and insignia)
            local staves,battleStaves
            if class=="MAGE" and pos==16 and not horde then
                pveL,pvpL,staves,battleStaves=G.mageWeapons(role.role)
            end
            if mPve then
                if not staves then
                    pveL=G.mageList(role.role,pveL,mPve[pos],3)
                    pvpL=G.mageList(role.role,pvpL,mPvp[pos],3)
                end
                raidL=G.mageList(role.role,raidL,mRaid[pos])
            end

            local pm,rm,vm,pool,pList={},{},{},{},{}
            local function addPool(id) if id and not pool[id] then pool[id]=true pList[#pList+1]=id end end
            for k,id in ipairs(pveL) do if not pm[id] then pm[id]=k end addPool(id) end
            for k,id in ipairs(raidL) do if not rm[id] then rm[id]=k end addPool(id) end
            for k,id in ipairs(pvpL) do if not vm[id] then vm[id]=k end addPool(id) end
            for _,id in ipairs(rawPve) do addPool(id) end
            for _,id in ipairs(rawRaid) do addPool(id) end
            if staves then
                local function append(main,staff,ranks)
                    local out={unpack(main)}
                    for k,id in ipairs(staff) do ranks[id]=k out[#out+1]=id addPool(id) end
                    return out
                end
                pveL,pvpL=append(pveL,staves,pm),append(pvpL,battleStaves,vm)
            end
            if blueBySlot[pos] then
                for k=1,8 do if pvpSlots[k]==pos then vm[epic[k]]=vm[blue[k]] or 1 addPool(epic[k]) end end
            end
            for _,id in ipairs(role.options and role.options[pos] or {}) do addPool(id) end
            if class=="MAGE" and not horde then
                for _,id in ipairs(G.magePoolExtras[pos] or {}) do addPool(id) end
                for _,id in ipairs(pList) do
                    pm[id]=pm[id] or G.mageExtra(id,"PvE",role.role)
                    vm[id]=vm[id] or G.mageExtra(id,"PvP",role.role)
                end
            end
            r.pve[pos],r.raid[pos],r.pvp[pos],r.pool[pos]=pm,rm,vm,pool
            r.pveList[pos],r.raidList[pos],r.pvpList[pos],r.poolList[pos]=pveL,raidL,pvpL,pList
        end
        for _,rep in ipairs(role.rep or {}) do
            local pos,id=rep[1],horde and rep[5] or rep[4]
            if r.pool[pos] and not r.pool[pos][id] then r.pool[pos][id]=true r.poolList[pos][#r.poolList[pos]+1]=id end
        end
        -- Include all 4 Barrow Deeps (The Watchers) signet ring tiers for this role!
        local wLine=G.watcherLineFor and G.watcherLineFor(class,role.role)
        if wLine and r.raid[11] then
            for tier,wid in ipairs(wLine) do
                r.watchers[wid]=tier
                if not r.pool[11][wid] then r.pool[11][wid]=true r.poolList[11][#r.poolList[11]+1]=wid end
            end
            local exId=wLine[4]
            if not r.raid[11][exId] then
                local rl={}
                for _,x in ipairs(r.raidList[11]) do rl[#rl+1]=x end
                table.insert(rl,role.role=="Bear" and math.min(3,#rl+1) or math.min(2,#rl+1),exId)
                r.raidList[11]=rl
                r.raid[11]={}
                for k,id in ipairs(rl) do if not r.raid[11][id] then r.raid[11][id]=k end end
            end
        end
        idx.roles[rn]=r
    end
    classCache[ck]=idx
    return idx
end

local function safe(v) return not (issecretvalue and issecretvalue(v)) and v or nil end
local function safeGuid(u) return (UnitGUID and u) and safe(UnitGUID(u)) or nil end

local function readInspectTalents(isSelf)
    if not GetTalentTabInfo then return end
    local active=(C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup) or GetActiveTalentGroup or GetActiveSpecGroup
    local group
    if active then
        local got,g=pcall(active,not isSelf)
        if got and type(safe(g))=="number" and g>0 then group=g end
    end
    local pts={}
    local sum=0
    for i=1,3 do
        local okTab,a,b,c,d,e=pcall(GetTalentTabInfo,i,not isSelf,false,group)
        if not okTab or not safe(a) then okTab,a,b,c,d,e=pcall(GetTalentTabInfo,i,not isSelf) end
        if not okTab or not safe(a) then return end
        local p
        if type(a)=="number" then p=safe(e) else p=safe(c) end
        if type(p)~="number" or p<0 then return end
        pts[i]=p
        sum=sum+p
    end
    if sum>0 then return pts end
end

local function detectRoleIndex(idx,rec)
    if rec.manualRole and idx.roles[rec.manualRole] then return rec.manualRole end
    if #idx.roles==1 then return 1 end
    local cls=rec.class
    local pts=rec.talents
    local function pickByName(nm)
        for k,r in ipairs(idx.roles) do if r.role==nm then return k end end
        return 1
    end
    local function bestByGear(allowed)
        local bestK,bestScore=allowed and allowed[1] or 1,-1
        for k,r in ipairs(idx.roles) do
            local ok=not allowed
            if allowed then for _,a in ipairs(allowed) do if a==k then ok=true break end end end
            if ok then
                local sc=0
                for _,s in ipairs(inspectSlots) do
                    local id=rec.items[s[1]]
                    if id then
                        local pos=s[3] or s[1]
                        if r.t1[id] or r.raidLoot[pos]==id then sc=sc+6
                        elseif r.raid[pos] and r.raid[pos][id] then sc=sc+(r.raid[pos][id]<=3 and 5 or 3)
                        elseif r.pve[pos] and r.pve[pos][id] then sc=sc+(r.pve[pos][id]<=3 and 4 or 2)
                        elseif r.t05[id] then sc=sc+4
                        elseif r.pool[pos] and r.pool[pos][id] then sc=sc+1 end
                    end
                end
                if cls=="WARRIOR" or cls=="PALADIN" then
                    if r.role=="Protection" and isShield(rec.items[17]) then sc=sc+8 end
                    if cls=="WARRIOR" and r.role=="Arms" and G.isTwoHanded(rec.items[16]) then sc=sc+5 end
                    if cls=="WARRIOR" and r.role=="Fury" and rec.items[17] and not isShield(rec.items[17]) then sc=sc+5 end
                elseif cls=="ROGUE" then
                    if r.role=="Daggers" and isDagger(rec.items[16]) then sc=sc+6 end
                    if r.role=="Combat" and rec.items[16] and not isDagger(rec.items[16]) then sc=sc+4 end
                end
                if sc>bestScore then bestScore,bestK=sc,k end
            end
        end
        return bestK
    end
    if pts then
        local top=1
        if pts[2]>pts[top] then top=2 end
        if pts[3]>pts[top] then top=3 end
        if cls=="MAGE" then return pickByName(top==1 and "Arcane" or top==2 and "Fire" or "Frost")
        elseif cls=="WARRIOR" then return pickByName(top==1 and "Arms" or top==2 and "Fury" or "Protection")
        elseif cls=="PALADIN" then return pickByName(top==1 and "Holy" or top==2 and "Protection" or "Retribution")
        elseif cls=="PRIEST" then return pickByName(top==3 and "Shadow" or "Healing")
        elseif cls=="SHAMAN" then return pickByName(top==1 and "Elemental" or top==2 and "Enhancement" or "Restoration")
        elseif cls=="DRUID" then
            if top==1 then return pickByName("Balance")
            elseif top==3 then return pickByName("Restoration")
            else return bestByGear({pickByName("Bear"),pickByName("Cat")}) end
        elseif cls=="ROGUE" then
            if isDagger(rec.items[16]) then return pickByName("Daggers") end
            if top==3 then return rec.items[16] and pickByName("Combat") or bestByGear() end
            return pickByName(top==2 and "Combat" or "Daggers")
        end
    end
    return bestByGear()
end

local function rankings(r)
    if currentMode=="PvE" then return r.pve,r.pveList end
    if currentMode=="PvP" then return r.pvp,r.pvpList end
    return r.raid,r.raidList
end

local function evalSlot(idx,r,pos,id)
    local ranks,lists=rankings(r)
    local want=lists[pos] and lists[pos][1]
    local raid=id and (r.crafted[pos]==id and "Crafted Tier 1" or r.t1[id]==pos and "Tier 1"
        or (r.raidLoot[pos]==id or r.raidExtra[pos]==id) and "Raid drop")
    if raid then
        local counts=currentMode~="PvP"
        return counts and "high" or "alt",(counts and G.green or G.gold).."Endgame  •  "..raid.."|r",
            counts and "Endgame target" or "Outside PvP picks",counts
    end
    if currentMode=="Endgame" then
        want=r.t1BySlot[pos] or r.raidLoot[pos] or r.raidExtra[pos]
        if not want then return "unlisted","—","No confirmed raid target" end
    end
    if id and idx.tierSlots[id]==pos then return "alt","Tier 1","Another role" end
    if not id then
        return "empty",G.amber.."Empty|r",want and ("Target: "..factName(idx.guide,want)) or "No item equipped"
    end
    if r.weapons[pos] then
        for _,weapon in ipairs(r.weapons[pos]) do
            if weapon==id then
                local counts=currentMode=="PvP"
                return counts and "high" or "alt",(counts and G.green or G.gold).."PvP  •  Rank 14|r","Rank 14 weapon",counts
            end
        end
    end
    local rank=currentMode~="Endgame" and ranks[pos] and ranks[pos][id]
    local tag=r.t05[id] and "Tier 0.5" or r.t0[id] and "Tier 0" or r.watchers[id] and "Watchers" or nil
    if rank and rank<=G.pickLimit then
        local badge=G.modeLabel[currentMode].." #"..rank
        return rank==1 and "bis" or "high",G.green..badge.."|r",tag or badge,true
    end
    if tag or rank or (r.pool[pos] and r.pool[pos][id]) then
        return "alt",G.gold..(tag or "Alt").."|r","Outside the "..G.modeLabel[currentMode].." top picks"
    end
    return "notbis",G.amber.."Unranked|r",want and ("Top pick: "..factName(idx.guide,want)) or "Outside role shortlists"
end

-- Copy only the rankings affected by this Mage's equipped set.
local sorcererSlots={9,6,10,8,7,3,1,5}
local function mageRanks(r,rec,rewards)
    local count=0
    for _,pos in ipairs(sorcererSlots) do if r.t05[rec.items[pos]] then count=count+1 end end
    if count<3 or count>6 then return r end
    local function overlay(t) return setmetatable({},{__index=t}) end
    local result=overlay(r)
    result.pve,result.raid=overlay(r.pve),overlay(r.raid)
    result.pveList,result.raidList=overlay(r.pveList),overlay(r.raidList)
    for k,pos in ipairs(sorcererSlots) do
        local step=count+(r.t05[rec.items[pos]] and 0 or 1)
        if step==4 or step==6 then
            local list,ranks=G.mageSetOrder(r.pveList[pos],rewards[k],step)
            if not rec.horde then
                for id in pairs(r.pve[pos]) do ranks[id]=ranks[id] or G.mageExtra(id,"PvE",r.role) end
            end
            result.pveList[pos],result.pve[pos]=list,ranks
            result.raidList[pos],result.raid[pos]=G.mageSetOrder(r.raidList[pos],rewards[k],step)
        end
    end
    return result
end

local function evaluateRecord(rec)
    if rec.evaluation then return rec.evaluation end
    local idx=classIndex(rec.class,rec.horde)
    if not idx then return nil end
    local rIdx=detectRoleIndex(idx,rec)
    local r=idx.roles[rIdx]
    if rec.class=="MAGE" then r=mageRanks(r,rec,idx.guide.roles[rIdx].rewards) end
    local twoH=G.isTwoHanded(rec.items[16])
    local total,bis,top1,notBis,enchOk,enchTotal=0,0,0,0,0,0
    local setCounts,slotRows={},{}
    for _,s in ipairs(inspectSlots) do
        local slot,label,listPos=s[1],s[2],s[3] or s[1]
        if slot==17 and (r.role=="Protection") then label="Shield" end
        if slot==18 then
            label=(rec.class=="MAGE" or rec.class=="PRIEST" or rec.class=="WARLOCK") and "Wand"
                or ((rec.class=="SHAMAN" or rec.class=="DRUID" or rec.class=="PALADIN") and "Relic" or label)
        end
        local id=rec.items[slot]
        local link=rec.links[slot]
        if slot==17 and twoH and not id then
            slotRows[#slotRows+1]={
                slot=slot,label=label,twohand=true,tier="twohand",
                state="2H equipped",detail="Two-hand weapon occupies both slots",done=true,
            }
        else
            local tier,state,detail,isBiS=evalSlot(idx,r,listPos,id)
            if tier~="unlisted" then total=total+1 end
            if isBiS then bis=bis+1 end
            if tier=="bis" then top1=top1+1 end
            if tier=="notbis" or tier=="empty" then notBis=notBis+1 end
            if id and r.sets[id] then
                local sn=r.sets[id]
                setCounts[sn]=(setCounts[sn] or 0)+1
            end
            local eState,target
            local status,recommended,matched,bonus=G.evalUnitEnchant(rec.class,r.role,slot,id,link,twoH)
            if id and recommended then
                if currentMode~="PvP" and status~="bis" then target=recommended end
                if status=="bis" then
                    if currentMode~="PvP" then enchOk=enchOk+1 end
                    eState="Applied  •  "..matched.name
                elseif status=="alt" then
                    eState="Alternative  •  "..matched.name
                elseif status=="other" then
                    eState="Current enchant  •  "..bonus
                elseif status=="none" then
                    eState="No enchant"
                elseif status=="unknown" then
                    eState="Enchant unavailable"
                else
                    eState="Enchant unverified"
                end
                if currentMode~="PvP" and status~="unknown" and status~="enchanted" then enchTotal=enchTotal+1 end
            end
            slotRows[#slotRows+1]={
                slot=slot,label=label,id=id,link=link,icon=rec.icons[slot] or (id and G.icon(id)) or nil,
                name=id and ((link and link:match("%[(.-)%]")) or factName(idx.guide,id)) or ("Empty  •  "..label),
                tier=tier,state=state,detail=detail,done=isBiS,enchant=eState,target=target,
            }
        end
    end
    local sets={}
    for sn,cnt in pairs(setCounts) do if cnt>=2 then sets[#sets+1]=sn.." "..cnt end end
    table.sort(sets)
    local result={
        idx=idx,role=r,roleLabel=r.role..(rec.manualRole and " (manual)" or not rec.talents and #idx.roles>1 and " (estimated)" or ""),total=total,bis=bis,top1=top1,notBis=notBis,
        enchOk=enchOk,enchTotal=enchTotal,sets=sets,slots=slotRows,
    }
    local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    local main,off,ranged=rec.items[16],rec.items[17],rec.items[18]
    if not info or ((not main or info(main)) and (not off or info(off)) and (not ranged or info(ranged))) then
        rec.evaluation=result
    end
    return result
end

local function playerGuid() return safeGuid("player") or "player" end

local recordCount=0
local function pruneRecords(keepGuid)
    if recordCount<=60 then return end
    local oldest,oldAt=nil,math.huge
    for g,r in pairs(records) do
        if g~=keepGuid and g~=playerGuid() and (r.scannedAt or 0)<oldAt then
            oldest,oldAt=g,r.scannedAt or 0
        end
    end
    if oldest then records[oldest]=nil recordCount=recordCount-1 end
end

local function captureUnit(unit)
    local isSelf=unit=="player"
    if isSelf and G.pass and G.pass.inspectedSelf then return G.pass.inspectedSelf end
    if not isSelf and not (UnitExists and UnitExists(unit) and UnitIsPlayer and UnitIsPlayer(unit)) then return nil end
    local guid=isSelf and playerGuid() or safeGuid(unit)
    if not guid then return nil end
    local _,cls=UnitClass(unit)
    if not cls or not classNames[cls] then return nil end
    local name=(UnitName and safe(UnitName(unit))) or (isSelf and "You" or "Player")
    local fac=UnitFactionGroup and safe(UnitFactionGroup(unit))
    local horde=fac=="Horde" or (fac==nil and G.horde)
    local lvl=UnitLevel and safe(UnitLevel(unit))
    local prev=records[guid]
    local rec={
        guid=guid,name=name,class=cls,horde=horde,unit=unit,
        level=(type(lvl)=="number" and lvl>0) and lvl or 60,
        scannedAt=GetTime and GetTime() or 0,
        items={},links={},icons={},
        talents=readInspectTalents(isSelf),
        manualRole=prev and prev.manualRole or nil,
    }
    if rec.manualRole and rec.talents and not isSelf then
        local old=prev.talents
        for k,v in ipairs(rec.talents) do
            if not old or old[k]~=v then rec.manualRole=nil break end
        end
    end
    local foundAny=false
    for _,s in ipairs(inspectSlots) do
        local pos=s[1]
        local link=GetInventoryItemLink and safe(GetInventoryItemLink(unit,pos))
        local rawId=GetInventoryItemID and safe(GetInventoryItemID(unit,pos))
        local id=(type(link)=="string" and G.parse(link)) or rawId
        if id then
            foundAny=true
            rec.items[pos]=id
            rec.links[pos]=link
            rec.icons[pos]=(GetInventoryItemTexture and safe(GetInventoryItemTexture(unit,pos))) or G.icon(id)
        end
    end
    if isSelf then
        if G.pass then G.pass.inspectedSelf=rec end
    elseif not foundAny then
        if prev then prev.partial=true end
        return prev
    elseif prev then
        -- A single incomplete response should not erase known gear. Confirm empty slots on rescan.
        for pos,id in pairs(prev.items) do
            if not rec.items[pos] and not (pos==17 and G.isTwoHanded(rec.items[16]))
                and (not (prev.pending and prev.pending[pos]) or (GetInventoryItemTexture and safe(GetInventoryItemTexture(unit,pos)))) then
                rec.pending=rec.pending or {}
                rec.pending[pos],rec.partial=true,true
                rec.items[pos],rec.links[pos],rec.icons[pos]=id,prev.links[pos],prev.icons[pos]
            end
        end
    end
    if not prev then recordCount=recordCount+1 end
    records[guid]=rec
    pruneRecords(guid)
    return rec
end

local function groupUnits()
    local out={}
    if IsInRaid and IsInRaid() and GetNumGroupMembers then
        for i=1,GetNumGroupMembers() do out[#out+1]="raid"..i end
    elseif IsInGroup and IsInGroup() and GetNumSubgroupMembers then
        out[1]="player"
        for i=1,GetNumSubgroupMembers() do out[#out+1]="party"..i end
    else
        out[1]="player"
    end
    return out
end

local function unitForGuid(guid)
    if not safe(guid) then return nil end
    if playerGuid()==guid then return "player" end
    if UnitExists and UnitExists("target") and safeGuid("target")==guid then return "target" end
    if InspectFrame and InspectFrame.unit and safeGuid(InspectFrame.unit)==guid then return InspectFrame.unit end
    for _,u in ipairs(groupUnits()) do
        if u~="player" and safeGuid(u)==guid then return u end
    end
end

local function scanReason(unit)
    if not unit or unit=="player" then return nil end
    if InCombatLockdown and InCombatLockdown() then return "In combat","Leave combat to inspect gear" end
    if InspectFrame and InspectFrame:IsShown() then return "Inspect open","Close the Inspect window to scan" end
    if UnitIsConnected and not UnitIsConnected(unit) then return "Offline","Player is offline" end
    if not (NotifyInspect and UnitExists and UnitExists(unit) and UnitIsPlayer and UnitIsPlayer(unit)) then return "Unavailable","Player unavailable" end
    if CanInspect and not CanInspect(unit) then return "Out of range","Move within inspect range (28 yds)" end
    return nil
end

local function canScan(unit)
    if not unit or unit=="player" then return false end
    return scanReason(unit)==nil
end

local stepQueue,pauseCount=nil,0
stepQueue=function()
    local now=GetTime and GetTime() or 0
    if busyGuid and now<timeoutAt then
        if C_Timer and C_Timer.After then C_Timer.After(0.6,stepQueue) end
        return
    end
    busyGuid=nil
    if #queue>0 and ((InCombatLockdown and InCombatLockdown()) or (InspectFrame and InspectFrame:IsShown())) then
        pauseCount=pauseCount+1
        if pauseCount<=40 and C_Timer and C_Timer.After then C_Timer.After(1.5,stepQueue) return end
        for i=#queue,1,-1 do queue[i]=nil end
        pauseCount,queueRunning=0,false
        return
    end
    pauseCount=0
    while #queue>0 do
        local guid=table.remove(queue,1)
        local u=unitForGuid(guid)
        if canScan(u) then
            busyGuid,timeoutAt=guid,now+2.5
            if pcall(NotifyInspect,u) then
                if C_Timer and C_Timer.After then C_Timer.After(1.3,stepQueue) end
                return
            end
            busyGuid=nil
        end
    end
    queueRunning=false
end

function G.scanUnit(unit,force)
    if unit=="player" then captureUnit("player") return true end
    if not canScan(unit) then return false end
    local guid=safeGuid(unit)
    local now=GetTime and GetTime() or 0
    if not guid or guid==playerGuid() then return false end
    if busyGuid==guid and now<timeoutAt then return true end
    if not force and records[guid] and (now-(records[guid].scannedAt or 0))<30 then return false end
    for _,queued in ipairs(queue) do if queued==guid then return true end end
    queue[#queue+1]=guid
    if not queueRunning then
        queueRunning=true
        stepQueue()
    end
    return true
end

function G.scanGroup(force)
    captureUnit("player")
    local me=playerGuid()
    for _,u in ipairs(groupUnits()) do
        if u~="player" and safeGuid(u)~=me then G.scanUnit(u,force) end
    end
end

-- Native WoW InspectFrame integration: subtle 1-line summary below the window + Details button + tooltip BiS ranks.
local function updateInspectBar()
    if not (InspectFrame and InspectFrame:IsShown()) then return end
    local unit=InspectFrame.unit or "target"
    local guid=safeGuid(unit)
    local rec=guid and records[guid]
    if not inspectBar then
        inspectBar=CreateFrame("Frame",nil,InspectFrame)
        inspectBar:SetSize(332,24)
        inspectBar:SetPoint("TOPLEFT",InspectFrame,"BOTTOMLEFT",4,-2)
        local bg=inspectBar:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints() bg:SetColorTexture(.034,.077,.066,.95)
        local edge=inspectBar:CreateTexture(nil,"BORDER")
        edge:SetPoint("TOPLEFT") edge:SetPoint("TOPRIGHT") edge:SetHeight(1) edge:SetColorTexture(.64,.61,.43,.45)
        inspectBar.text=inspectBar:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        inspectBar.text:SetPoint("LEFT",8,0) inspectBar.text:SetPoint("RIGHT",-64,0) inspectBar.text:SetJustifyH("LEFT")
        local btn=CreateFrame("Button",nil,inspectBar)
        btn:SetSize(58,20) btn:SetPoint("RIGHT",-4,0)
        btn.lbl=btn:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        btn.lbl:SetAllPoints() btn.lbl:SetText("Details") btn.lbl:SetTextColor(1,.85,.52)
        btn:SetScript("OnClick",function()
            if inspectBar.guid then G.open(G.partyPage,1,"p"..inspectBar.guid) end
        end)
    end
    if not rec then
        inspectBar.guid=nil
        inspectBar.text:SetText(G.gold.."Burger's Guides|r  •  Reading gear...")
        inspectBar:Show()
        return
    end
    local ev=evaluateRecord(rec)
    if not ev then inspectBar:Hide() return end
    inspectBar.guid=rec.guid
    inspectBar.text:SetText(G.gold..ev.roleLabel.."|r  •  "..G.modeLabel[currentMode].."  "..G.green..ev.bis.."/"..ev.total.." picks|r")
    inspectBar:Show()
end
G.updateInspectBar=updateInspectBar
function G.resetInspectEval()
    for _,rec in pairs(records) do rec.evaluation=nil end
    if InspectFrame and InspectFrame:IsShown() then updateInspectBar() end
end

function G.hookInspectUI()
    if inspectHooked or not InspectFrame then return end
    inspectHooked=true
    InspectFrame:HookScript("OnShow",updateInspectBar)
    InspectFrame:HookScript("OnHide",function() if inspectBar then inspectBar:Hide() end end)
    if hooksecurefunc and InspectFrame_UnitChanged then hooksecurefunc("InspectFrame_UnitChanged",updateInspectBar) end
end

function G.onInspectReady(guid,fromEvent)
    if not safe(guid) then return false end
    local wasOurs=busyGuid==guid
    local inspectShown=InspectFrame and InspectFrame:IsShown()
    if fromEvent and not wasOurs and not inspectShown and not G.onPartyPage() then return false end
    local unit=unitForGuid(guid)
    local rec=unit and captureUnit(unit) or nil
    if wasOurs then
        busyGuid=nil
        if ClearInspectPlayer and not inspectShown then pcall(ClearInspectPlayer) end
    end
    G.hookInspectUI()
    if inspectShown then updateInspectBar() end
    return rec~=nil
end

-- Tooltip BiS verdict when hovering an item slot inside WoW's native InspectFrame.
local inspectSlotNames={
    InspectHeadSlot=1,InspectNeckSlot=2,InspectShoulderSlot=3,InspectBackSlot=15,InspectChestSlot=5,
    InspectWristSlot=9,InspectHandsSlot=10,InspectWaistSlot=6,InspectLegsSlot=7,InspectFeetSlot=8,
    InspectFinger0Slot=11,InspectFinger1Slot=11,InspectTrinket0Slot=13,InspectTrinket1Slot=13,
    InspectMainHandSlot=16,InspectSecondaryHandSlot=17,InspectRangedSlot=18,
}
function G.inspectTooltipLines(owner,id,lines)
    if not owner or (owner.IsForbidden and owner:IsForbidden()) then return false end
    local data=owner.data
    if type(data)=="table" and data.inspectTip then
        local t=data.inspectTip
        lines[#lines+1]=t[1]
        if t[2] and t[2]~="" then lines[#lines+1]=G.grey..t[2].."|r" end
        return true
    end
    if not owner.GetName then return false end
    local pos=inspectSlotNames[owner:GetName()]
    if not pos or not InspectFrame then return false end
    local unit=InspectFrame.unit or "target"
    local guid=safeGuid(unit)
    local rec=guid and records[guid]
    if not rec then return false end
    local ev=evaluateRecord(rec)
    if not ev then return false end
    local idx,r=ev.idx,ev.role
    local _,state,detail=evalSlot(idx,r,pos,id)
    lines[#lines+1]=(classColors[rec.class] or G.gold)..r.role.." "..(classNames[rec.class] or rec.class).."|r  •  "..state
    if detail and detail~="" then lines[#lines+1]=G.grey..detail.."|r" end
    return true
end

function G.cycleInspectRole(guid)
    local rec=records[guid]
    if not rec then return end
    local idx=classIndex(rec.class,rec.horde)
    if not idx or #idx.roles<=1 then return end
    local cur=detectRoleIndex(idx,rec)
    local nextRole=cur%#idx.roles+1
    rec.manualRole,rec.evaluation=nil,nil
    if nextRole~=detectRoleIndex(idx,rec) then rec.manualRole=nextRole end
end

function G.selectInspectSlot(pos)
    currentSlot=pos
    if G.render then G.render(true) end
end
function G.clearInspectSlot() currentSlot=nil end
function G.hasInspectSlot() return currentSlot~=nil end

function G.activeInspect(page,index,key)
    if page~=G.partyPage then return nil end
    local guid
    if key and key:byte(1)==112 then
        guid=key:sub(2)
        if guid==playerGuid() then captureUnit("player") end
    elseif index==2 then
        if UnitExists and UnitExists("target") and UnitIsPlayer and UnitIsPlayer("target") then
            guid=safeGuid("target")
            if guid==playerGuid() then captureUnit("player") end
        end
    elseif index==3 then
        captureUnit("player")
        guid=playerGuid()
    end
    local rec=guid and records[guid]
    if not rec then return nil end
    local ev=evaluateRecord(rec)
    if not ev then return nil end
    local slotMap={}
    for _,sr in ipairs(ev.slots) do slotMap[sr.slot]=sr end
    return {rec=rec,ev=ev,slot=currentSlot,slotMap=slotMap,unit=unitForGuid(rec.guid)}
end

local function chooseMode(_,mode)
    if mode==currentMode then return end
    currentMode=mode
    G.resetInspectEval()
    G.render(true)
end

local function inspectSlotDetail(rec,ev,slotPos,view,add,group)
    local cTag=classColors[rec.class] or G.gold
    local cName=classNames[rec.class] or rec.class
    local r=ev.role
    local listPos=(slotPos==12 and 11) or (slotPos==14 and 13) or slotPos
    local sr
    for _,x in ipairs(ev.slots) do if x.slot==slotPos then sr=x break end end
    local label=sr and sr.label or ("Slot "..slotPos)
    local mode=currentMode
    local v=view(cTag..rec.name.."|r  •  "..label,"",ev.roleLabel.."  •  Hover an item for details.")
    v.modes=G.gearModes(mode,chooseMode)
    group(v,"Currently equipped")
    if sr then
        local sub=sr.enchant or sr.detail
        local curRow=add(v,sr.name or label,sub,sr.state)
        curRow.spellIcon=sr.icon
        curRow.inspectLink=sr.link
        curRow.inspectTip={cTag..r.role.." "..cName.."|r  •  "..sr.state,sub}
        curRow.tip=sub
        if sr.id and G.itemNotes[sr.id] then add(v,"About this item",G.itemNotes[sr.id]) end
    end

    local wornId=rec.items[slotPos]
    local wornPair=(listPos==11 and rec.items[slotPos==11 and 12 or 11]) or (listPos==13 and rec.items[slotPos==13 and 14 or 13]) or nil
    local seen={}
    local function addPick(id,badge)
        if not id or seen[id] then return end
        seen[id]=true
        local nm,src=factInfo(ev.idx.guide,id)
        local vendor,note=G.gearVendor(id,rec.horde)
        if vendor then src=note and vendor.."  •  "..note or vendor
        elseif src=="" and G.purchaseNote(id) then src="Pix Xizzix, Booty Bay  •  "..G.purchaseNote(id) end
        if id==279833 and rec.horde then src="Thrall Needs to Know" end
        if id~=wornId and G.itemNotes[id] then src=src~="" and (src.."  •  "..G.itemNotes[id]) or G.itemNotes[id] end
        local eq=(id==wornId or id==wornPair)
        local state=eq and ((badge~="" and badge.."  •  " or "")..G.green.."Equipped|r") or badge
        local row=add(v,nm,src~="" and src or "Recommended pick",state)
        row.done=eq
        row.spellIcon=G.icon(id)
        row.inspectItemId=id
        row.inspectTip={cTag..r.role.." "..cName.."|r  •  "..(badge~="" and badge or "Alternative"),src}
        row.tip=src
    end

    if mode=="Endgame" then
        if r.t1BySlot[listPos] then
            group(v,ev.idx.t1Name.."  •  Tier 1")
            addPick(r.t1BySlot[listPos],"Tier 1")
            addPick(r.crafted[listPos],"Crafted")
        end
        if r.raidLoot[listPos] or r.raidExtra[listPos] then
            group(v,"Raid drops")
            addPick(r.raidLoot[listPos],"Raid drop")
            addPick(r.raidExtra[listPos],"Raid drop")
        end
        if not next(seen) then add(v,"No confirmed raid target","See Pre-raid for gear to bring into raids.") end
    else
        local ranks,lists=rankings(r)
        local alternatives=false
        local function backup(id)
            if seen[id] then return end
            if not alternatives then group(v,"Alternatives") alternatives=true end
            addPick(id,"")
        end
        for rank,id in ipairs(lists[listPos] or {}) do
            local n=ranks[listPos][id] or rank
            if rank==1 then group(v,G.modeLabel[mode].." picks")
            elseif n==1 and not seen[id] then group(v,"Staves") alternatives=false end
            if mode=="PvP" and r.upgrades[id] then addPick(r.upgrades[id],"#"..n.."  •  Epic") end
            if n<=G.pickLimit then addPick(id,"#"..n) else backup(id) end
        end
        if mode=="PvP" and r.weapons[listPos] then
            group(v,"Rank 14 rewards")
            for _,id in ipairs(r.weapons[listPos]) do addPick(id,"Rank 14") end
        end
        local hideBg=mode~="PvP" and not (G.db and G.db.bgRep)
        local pool=mode~="Raid" and r.poolList[listPos]
        if pool then
            local extra=false
            for _,id in ipairs(pool) do
                local n=ranks[listPos][id]
                if n and n<=G.pickLimit and not seen[id] and not r.pvpEpic[id] and not (hideBg and G.isHardBgRep(id)) then
                    if not extra then group(v,"Specialized picks") extra,alternatives=true,false end
                    addPick(id,"#"..n)
                end
            end
        end
        for _,id in ipairs(pool or {}) do
            if not seen[id] and not r.t1[id] and not G.otherMageRaid[id] and r.raidLoot[listPos]~=id
                and not (hideBg and G.isHardBgRep(id)) and (rec.class~="MAGE" or G.mageFits(r.role,id))
                and not (mode=="PvE" and (r.raid[listPos][id] or r.pvp[listPos][id])) then backup(id) end
        end
        if not next(seen) and listPos==17 then add(v,"Uses a two-handed weapon","Both hands are occupied.") end
    end
    if sr and sr.target then
        group(v,"Suggested PvE enchant")
        local e=sr.target
        local row=add(v,e.name,e.bonus,"Suggested")
        row.spellIcon=e.item and G.icon(e.item) or "Interface\\Icons\\INV_Enchant_FormulaGood_01"
        row.inspectItemId=e.item
        row.tip=e.note or e.bonus
        row.inspectTip={r.role.." "..cName.."  •  PvE enchant",e.bonus}
    end
    return v
end

local function playerBreakdown(rec,view,add,group)
    if currentGuid~=rec.guid then currentGuid,currentSlot=rec.guid,nil end
    local ev=evaluateRecord(rec)
    if not ev then return view(rec.name,"Class guide unavailable.") end
    local function rescan(v)
        local u=unitForGuid(rec.guid)
        if u and u~="player" then
            v.actionLabel="Rescan"
            v.actionFn=function() G.scanUnit(unitForGuid(rec.guid),true) G.render() end
        end
        if rec.partial then v.foot="Incomplete scan. Showing previous gear for missing slots. Rescan within range." end
        return v
    end
    if currentSlot then return rescan(inspectSlotDetail(rec,ev,currentSlot,view,add,group)) end
    local cTag=classColors[rec.class] or G.gold
    local cName=classNames[rec.class] or rec.class
    local enchSum=ev.enchTotal>0 and ("  •  "..ev.enchOk.."/"..ev.enchTotal.." first-choice enchants") or ""
    local setLine=#ev.sets>0 and ("\nSets  •  "..table.concat(ev.sets,"  •  ")) or ""
    local v=view(cTag..rec.name.."|r  •  "..ev.roleLabel.." "..cName,
        ev.bis.." / "..ev.total.." gear picks  •  "..ev.notBis.." unranked or empty"..enchSum..setLine,
        "Green marks picks. Endgame targets also count in PvE and Pre-raid. Red marks unranked gear.")
    v.modes=G.gearModes(currentMode,chooseMode)
    rescan(v)
    group(v,"Equipped gear  •  Click any slot for BiS list")
    for _,sr in ipairs(ev.slots) do
        local sub=sr.label..(sr.tier=="notbis" and "  •  "..sr.detail or "")..(sr.enchant and ("  •  "..sr.enchant) or "")
        local row=add(v,sr.name or sr.label,sub,sr.state)
        row.done=sr.done
        row.spellIcon=sr.icon
        row.inspectLink=sr.link
        row.inspectSlot=sr.slot
        row.inspectTip={cTag..ev.roleLabel.." "..cName.."|r  •  "..sr.state,sr.detail..(sr.enchant and ("  •  "..sr.enchant) or "")}
        row.tip=sr.detail
    end
    return v
end

local function groupOverview(view,add,group)
    G.scanGroup(false)
    local units=groupUnits()
    local scanned,members=0,{}
    for _,u in ipairs(units) do
        local guid=u=="player" and playerGuid() or safeGuid(u)
        local name=(UnitName and safe(UnitName(u))) or (u=="player" and "You" or u)
        local cls
        if UnitClass then _,cls=UnitClass(u) end
        local rec=guid and records[guid]
        if rec then scanned=scanned+1 end
        members[#members+1]={unit=u,guid=guid,name=name,class=cls,rec=rec}
    end
    local count=#members
    local v=view("Party & Raid BiS check",
        count>1 and (scanned.." / "..count.." group members scanned  •  Click any member for slot-by-slot BiS.")
            or "Not in a group  •  Showing your own gear. Target any player and open Current target to inspect them.",
        "Stand within inspect range (28 yds) and out of combat, then click Scan party to refresh.")
    v.modes=G.gearModes(currentMode,chooseMode)
    v.actionLabel="Scan party"
    v.actionFn=function() G.scanGroup(true) G.render() end

    group(v,count>1 and ("Group members ("..count..")") or "Your character")
    for _,m in ipairs(members) do
        local cTag=classColors[m.class] or G.gold
        local cName=classNames[m.class] or (m.class or "")
        if m.rec then
            local ev=evaluateRecord(m.rec)
            if ev then
                local ench=ev.enchTotal>0 and ("  •  "..ev.enchOk.."/"..ev.enchTotal.." first-choice enchants") or ""
                local sub=ev.roleLabel.." "..cName.."  •  "..ev.notBis.." unranked or empty"..ench
                local state=ev.bis.."/"..ev.total.." picks"
                add(v,cTag..m.name.."|r",sub,state,nil,"p"..m.guid)
            end
        else
            local why,hint=scanReason(m.unit)
            local ok=why==nil
            local sub=cName.."  •  "..(ok and "Click to inspect gear" or hint)
            local row=add(v,cTag..m.name.."|r",sub,ok and "Inspect" or why)
            if ok then row.inspectUnit=m.unit end
        end
    end

    -- Also show recently inspected players outside the current group (convenient in cities / LFG!)
    local groupSet={}
    for _,m in ipairs(members) do if m.guid then groupSet[m.guid]=true end end
    local recent={}
    for guid,rec in pairs(records) do
        if not groupSet[guid] then recent[#recent+1]=rec end
    end
    table.sort(recent,function(a,b) return (a.scannedAt or 0)>(b.scannedAt or 0) end)
    if #recent>0 then
        group(v,"Recently inspected")
        for i=1,math.min(8,#recent) do
            local rec=recent[i]
            local ev=evaluateRecord(rec)
            if ev then
                local cTag=classColors[rec.class] or G.gold
                local cName=classNames[rec.class] or rec.class
                add(v,cTag..rec.name.."|r",ev.roleLabel.." "..cName.."  •  "..ev.top1.." top picks  •  "..ev.notBis.." unranked or empty",
                    ev.bis.."/"..ev.total.." picks",nil,"p"..rec.guid)
            end
        end
    end
    return v
end

local function targetView(view,add,group)
    if not (UnitExists and UnitExists("target") and UnitIsPlayer and UnitIsPlayer("target")) then
        local v=view("Current target","Target any friendly player to inspect their BiS gear.",
            "You can also right-click a player and choose Inspect — Burger's Guides reads it automatically.")
        add(v,"No player targeted","Select a player in-game, then click Inspect target or reopen this page.")
        return v
    end
    local guid=safeGuid("target")
    if guid and playerGuid()==guid then
        local rec=captureUnit("player")
        return playerBreakdown(rec,view,add,group)
    end
    local rec=guid and records[guid]
    if rec then G.scanUnit("target",false) return playerBreakdown(rec,view,add,group) end
    local name=(UnitName and safe(UnitName("target"))) or "Target"
    local _,cls=UnitClass("target")
    local why,hint=scanReason("target")
    local ok=guid~=nil and why==nil
    if ok then G.scanUnit("target",true) end
    local v=view((classColors[cls] or G.gold)..name.."|r",
        ok and "Inspecting target... gear will appear automatically in a moment."
            or (hint or "Move within inspect range (28 yds) and leave combat to inspect this player."))
    v.actionLabel="Inspect target"
    v.actionFn=function() G.scanUnit("target",true) G.render() end
    add(v,ok and "Scanning gear..." or "Cannot inspect yet",
        ok and "Waiting for WoW to send their equipped items." or "Check range, faction and combat status.",
        ok and "Scanning" or (why or "Unavailable"))
    return v
end

function G.partyView(index,view,add,group)
    if index==1 then return groupOverview(view,add,group)
    elseif index==2 then return targetView(view,add,group)
    else
        local rec=captureUnit("player")
        if rec then return playerBreakdown(rec,view,add,group) end
        return view("Yourself","Character gear unavailable.")
    end
end

function G.partyDetail(key,view,add,group)
    local guid=key:sub(2)
    if guid==playerGuid() then captureUnit("player") end
    local rec=records[guid]
    if not rec then return view("Player inspect","Player data no longer cached. Rescan from Party overview.") end
    return playerBreakdown(rec,view,add,group)
end
