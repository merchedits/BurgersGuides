local _,G=...

G.gold,G.blue,G.green,G.amber,G.grey,G.purple,G.endc="|cffffd477","|cff79dfff","|cff88edac","|cffffaf65","|cffacbccb","|cffe1a6ff","|r"
G.checkTexture,G.sorcererSP,G.raidCap="Interface\\RaidFrame\\ReadyCheck-Ready",23,17

-- Pass-scoped cache with dirty flags so short passes (hover/events) only clear touched maps.
local passDepth=0
local passPool={worn={},wornSet={},setCount={},count0={},count1={},loc={},col={},decK={},decM={},done={},active={}}
local function clearMap(t) for k in pairs(t) do t[k]=nil end end

function G.beginPass()
    passDepth=passDepth+1
    if passDepth==1 then
        local w,ws,getInv=passPool.worn,passPool.wornSet,GetInventoryItemID
        for pos=1,18 do
            local id=getInv("player",pos)
            w[pos]=id or false
            if id then ws[id]=true end
        end
        G.pass=passPool
    end
end

function G.endPass()
    if passDepth==0 then return end
    passDepth=passDepth-1
    if passDepth==0 then
        local p=passPool
        G.pass,p.nextStage,p.tierRuns,p.inspectedSelf=nil,nil,nil,nil
        local w,ws=p.worn,p.wornSet
        for pos=1,18 do local id=w[pos] if id then ws[id]=nil end end
        if p.dSet then clearMap(p.setCount) p.dSet=false end
        if p.dC0 then clearMap(p.count0) p.dC0=false end
        if p.dC1 then clearMap(p.count1) p.dC1=false end
        if p.dLoc then clearMap(p.loc) p.dLoc=false end
        if p.dCol then clearMap(p.col) p.dCol=false end
        if p.dDec then clearMap(p.decK) clearMap(p.decM) p.dDec=false end
        if p.dDone then clearMap(p.done) p.dDone=false end
        if p.dActive then clearMap(p.active) p.dActive=false end
    end
end

function G.withPass(fn,...)
    if passDepth>0 then return fn(...) end
    G.beginPass()
    local ok,a,b,c=pcall(fn,...)
    G.endPass()
    if not ok then error(a,0) end
    return a,b,c
end

function G.say(msg) DEFAULT_CHAT_FRAME:AddMessage(G.gold..G.title.."|r  "..msg) end

local function wornRaw(slot)
    local p=G.pass
    if p and slot>=1 and slot<=18 then return p.worn[slot] or nil end
    return GetInventoryItemID("player",slot)
end
G.worn=wornRaw

function G.isWorn(id)
    local p=G.pass
    if p then return p.wornSet[id]==true end
    local getInv=GetInventoryItemID
    for pos=1,19 do if getInv("player",pos)==id then return true end end
    return false
end

local function rawCount(id,bank)
    if C_Item and C_Item.GetItemCount then
        local supplies=bank and G.items[id] and G.items[id].material or false
        return C_Item.GetItemCount(id,bank or false,false,supplies,supplies) or 0
    end
    return GetItemCount(id,bank or false) or 0
end

function G.count(id,bank)
    local p=G.pass
    if not p then return rawCount(id,bank) end
    local cache=bank and p.count1 or p.count0
    local v=cache[id]
    if v~=nil then return v end
    v=rawCount(id,bank)
    cache[id]=v
    if bank then p.dC1=true else p.dC0=true end
    return v
end

function G.location(id)
    local p=G.pass
    if p then
        local v=p.loc[id]
        if v~=nil then return v or nil end
    end
    local item=G.items[id]
    local slot=item and item.slot
    local res
    if slot and (p and p.wornSet[id] or wornRaw(slot.pos)==id or ((slot.pair or slot.pos==16) and wornRaw(slot.pos+1)==id) or (slot.pos==17 and wornRaw(16)==id)) then res="Equipped"
    elseif G.count(id,true)>0 then res=G.count(id)>0 and "In bags" or "Bank"
    elseif item and item.epic and ((slot and (p and p.wornSet[item.epic] or wornRaw(slot.pos)==item.epic)) or G.count(item.epic,true)>0) then res="Upgraded" end
    if p then p.loc[id],p.dLoc=res or false,true end
    return res
end

function G.owned(id) return G.location(id)~=nil end

function G.collected(i)
    local p=G.pass
    if p then
        local v=p.col[i.id]
        if v~=nil then return v or nil end
    end
    local res
    if i==G.seedPod and G.db.pod then res="Used"
    elseif i.token==i.id then res=G.tokenStatus(i)
    elseif i.reward and (G.stageDone(i.stage) or G.owned(i.reward)) then res="Exchanged"
    else res=G.location(i.id) end
    if p then p.col[i.id],p.dCol=res or false,true end
    return res
end

function G.setCount(name)
    local p=G.pass
    if p then
        if not p.dSet then
            local w,sc,set=p.worn,p.setCount,G.set
            for pos=1,18 do local s=w[pos] and set[w[pos]] if s then sc[s]=(sc[s] or 0)+1 end end
            p.dSet=true
        end
        return p.setCount[name] or 0
    end
    local n,set,getInv=0,G.set,GetInventoryItemID
    for pos=1,18 do if set[getInv("player",pos)]==name then n=n+1 end end
    return n
end

local equipSlotMap={INVTYPE_HEAD=1,INVTYPE_SHOULDER=3,INVTYPE_ROBE=5,INVTYPE_CHEST=5,INVTYPE_WAIST=6,INVTYPE_LEGS=7,INVTYPE_FEET=8,INVTYPE_WRIST=9,INVTYPE_HAND=10}

local function artisanCount(except)
    local count,all=0,G.artisanAll
    if all then
        for id,pos in pairs(all) do
            if pos~=except and wornRaw(pos)==id then count=count+1 end
        end
        return count
    end
    local items=G.items
    for _,id in ipairs(G.artisan) do
        local pos=items[id].slot.pos
        if pos~=except and wornRaw(pos)==id then count=count+1 end
    end
    return count
end
function G.checkArtisan()
    local confirmed=artisanCount()>=2
    if confirmed then G.db.pod=true end
    return confirmed
end
function G.artisanWarning(i)
    if not i.raidVersion or wornRaw(i.slot.pos)==i.id then return end
    local other=artisanCount(i.slot.pos)
    if other>=2 then return "Two crafted pieces equipped. Remove one first." end
    if other==1 and not G.db.pod then return "A second crafted piece requires the Rousing Seed Pod." end
end

local function setEffect(set,n)
    local b=G.bonuses[set] and G.bonuses[set][n]
    if b then return set.." "..n.."-piece ("..b..")" end
end
function G.lostBonus(i)
    if not i.slot or i.slot.pair then return end
    local old=G.set[wornRaw(i.slot.pos)]
    if old and old~=G.set[i.id] and G.bonuses[old] then
        local count=G.setCount(old)
        if G.bonuses[old][count] then return old,count end
    end
end

function G.preserve(i)
    local old,count=G.lostBonus(i)
    if not old then return end
    local pos=i.slot.pos
    local choice,items=nil,G.items
    for id,set in pairs(G.set) do
        if set==old and G.count(id)>0 then
            local other=items[id]
            local slot=other and other.slot and other.slot.pos
            if not slot and C_Item and C_Item.GetItemInfoInstant then slot=equipSlotMap[select(4,C_Item.GetItemInfoInstant(id))] end
            if slot and slot~=pos and not G.set[wornRaw(slot)] and (not other or not G.artisanWarning(other)) and (not choice or id<choice) then choice=id end
        end
    end
    local name=choice and G.name(choice)
    if name then return "Keep the bonus by equipping "..name.." first." end
    if old=="Sorcerer" and (i.id==14152 or (G.setDelta(i) or 0)>0) then
        return "Use another Sorcerer slot to restore the bonus."
    end
    if old==G.profile.t05 and count==2 then return "Compare the upgrade with the resistance bonus." end
    if (G.setDelta(i) or 0)>0 then return end
    return "Keep your current "..old.." piece equipped for the bonus."
end
function G.change(i)
    if not i.slot or i.slot.pair then return end
    local old,new=G.set[wornRaw(i.slot.pos)],G.set[i.id]
    if old==new then return end
    local lose=old and setEffect(old,G.setCount(old))
    local gain=new and setEffect(new,G.setCount(new)+1)
    if lose or gain then
        return (lose and G.amber.."Lose "..lose.."|r" or "")..(lose and gain and "  /  " or "")..(gain and G.green.."Gain "..gain.."|r" or "")
    end
end

-- O(1) Sorcerer 4/6-piece breakpoint check using equipped Sorcerer count.
function G.sorcererStep(slot)
    if not G.mageSchool or not slot or not slot.base then return end
    local n=G.setCount("Sorcerer")
    if n<3 or n>6 then return end
    if wornRaw(slot.pos)==G.items[slot.base].reward then n=n-1 end
    return (n==3 or n==5) and (n+1) or nil
end

function G.list(slot,mode)
    if mode=="PvP" then return slot.PvP end
    if slot.setOrder then
        local step=G.sorcererStep(slot)
        if step then return slot.setOrder[step][mode] end
    end
    return mode=="Raid" and G.raidPicks[slot.pos] or slot[mode]
end

local function extraOf(i,mode)
    if mode=="PvE" then return i.xPvE
    elseif mode=="PvP" then return i.xPvP
    else return i.xRaid end
end

function G.rank(i,mode)
    if not i or not i.slot then return end
    if mode=="PvP" then return i.rPvP end
    local s=i.slot
    if s.setRankMap then
        local step=G.sorcererStep(s)
        if step then return s.setRankMap[step][mode][i.blue or i.id] or extraOf(i,mode) end
    end
    if mode=="PvE" then return i.rPvE end
    return i.rRaid
end
function G.raidTop(i)
    if not i or not i.slot then return end
    if not i.slot.setRankMap then return i.rRaidTop end
    local n=G.rank(i,"Raid")
    if n and n<=3 then return n end
end
function G.sorcererDelta(i)
    if not i.slot or not G.armorPower[i.id] then return end
    local old=wornRaw(i.slot.pos)
    if not G.armorPower[old] or old==i.id then return end
    local lost,gained=G.set[old]=="Sorcerer",G.set[i.id]=="Sorcerer"
    if lost==gained or G.sorcererStep(i.slot)~=6 then return end
    return G.armorPower[i.id]-G.armorPower[old]+(gained and G.sorcererSP or -G.sorcererSP)
end

-- Only compare like-for-like spell damage. Crit, hit and procs remain separate.
local spellPower={
    [226906]=11,[14153]=46,[226907]=7,[18497]=12,
    [226960]=26,[14136]=40,[226779]=25,[252486]=38,[227005]=19,
}
function G.setDelta(i)
    if G.mageSchool then return G.sorcererDelta(i) end
    if not i.slot or not spellPower[i.id] or not (G.class=="WARLOCK" or G.role.role=="Shadow" or G.role.role=="Balance" or G.role.role=="Elemental") then return end
    local old=wornRaw(i.slot.pos)
    if not spellPower[old] then return end
    local lost,gained=G.set[old]==G.profile.t05,G.set[i.id]==G.profile.t05
    if lost~=gained and G.setCount(G.profile.t05)==(lost and 6 or 5) then
        return spellPower[i.id]-spellPower[old]+(gained and 23 or -23)
    end
end

local function priority(i,mode,rank)
    return mode.." #"..rank..(extraOf(i,mode) and not i.school and " (specialized)" or "")
end
local function fmtDelta(abs) return abs<.05 and "<0.1%" or G.percent(abs) end

function G.spellHit()
    if not G.mageSchool or not GetCombatRatingBonus or not GetSpellHitModifier then return end
    local rating,modifier=GetCombatRatingBonus(CR_HIT_SPELL or 8),GetSpellHitModifier()
    if issecretvalue and (issecretvalue(rating) or issecretvalue(modifier)) then return end
    if type(rating)~="number" or type(modifier)~="number" then return end
    return rating+modifier,rating,modifier
end
function G.dungeonHit(total)
    if not total then return "Lv 60 needs 4%, Lv 61 needs 5%, Lv 62 needs 6%" end
    local d=total-6
    local st=math.abs(d)<.00001 and "Capped" or (fmtDelta(math.abs(d))..(d>0 and " over" or " short"))
    return G.percent(total).." spell hit  •  "..st.." vs level 62 (6%)  •  Lv 60 needs 4%, Lv 61 needs 5%"
end
function G.hitSummary(total)
    if not total then return "Spell hit unavailable. Reopen Pre-raid when your character stats are visible." end
    local d=G.raidCap-total
    local st=math.abs(d)<.00001 and "At cap" or (fmtDelta(math.abs(d))..(d>0 and " to go" or " over cap"))
    return G.percent(total).." / "..G.percent(G.raidCap).." spell hit  •  "..st
end

function G.keepGear(i)
    if not i or i.material then return false end
    if i.alwaysKeep then return true end
    if i.reward then return not (G.owned(i.reward) or G.done(i.qid) or (i.stage and G.stageDone(i.stage))) end
    return false
end

local function buildRankText(i,a,b,raid,pod)
    local parts={}
    if a then parts[#parts+1]=priority(i,"PvE",a) end
    local ohRank=i.offhand and i.offhand.rankMap and i.offhand.rankMap.PvE[i.id]
    if ohRank then parts[#parts+1]="Off-hand #"..ohRank end
    if b then parts[#parts+1]=priority(i,"PvP",b) end
    if i.rank14 then parts[#parts+1]="PvP  •  Rank 14" end
    if raid then parts[#parts+1]="Pre-raid #"..raid end
    local endgame=G.endgameLabel(i)
    if endgame then parts[#parts+1]=endgame
    elseif i.phase then parts[#parts+1]="Raid alternative" end
    if i.stage then parts[#parts+1]=(i.reward and "T0" or "T0.5").." stage "..i.stage end
    if i.raidVersion then parts[#parts+1]="Artisan's Tier  •  "..(pod and "Limit 2" or "Limit 1, or 2 with Seed Pod") end
    if i.pattern then parts[#parts+1]="Robe pattern" end
    if i.special then parts[#parts+1]=i.special end
    return table.concat(parts,"  /  ")
end

function G.ranks(i)
    if i.raidVersion then
        if G.db.pod then
            if not i.ranksPod1 then i.ranksPod1=buildRankText(i,i.rPvE,i.rPvP,i.rRaidTop,true) end
            return i.ranksPod1
        end
        if not i.ranksPod0 then i.ranksPod0=buildRankText(i,i.rPvE,i.rPvP,i.rRaidTop,false) end
        return i.ranksPod0
    end
    local s=i.slot
    if s and s.setRankMap then
        local step=G.sorcererStep(s) or 0
        local cache=i.ranksByStep
        if not cache then cache={} i.ranksByStep=cache end
        local txt=cache[step]
        if not txt then
            if step==0 then txt=buildRankText(i,i.rPvE,i.rPvP,i.rRaidTop,false)
            else
                local key=i.blue or i.id
                local r=s.setRankMap[step].Raid[key] or i.xRaid
                txt=buildRankText(i,s.setRankMap[step].PvE[key] or i.xPvE,i.rPvP,(r and r<=3) and r or nil,false)
            end
            cache[step]=txt
        end
        return txt
    end
    if not i.ranksStatic then i.ranksStatic=buildRankText(i,i.rPvE,i.rPvP,i.rRaidTop,false) end
    return i.ranksStatic
end

local function coveredSlot(s,i,mode,rank)
    local items=G.items
    if not s or not rank or (i.school and not i.focus) or extraOf(i,mode) then return false end
    local better,need=0,s.pair and 2 or 1
    for n,id in ipairs(G.list(s,mode)) do
        if n>=rank then break end
        local it=items[id]
        if (not it.school or it.focus) and G.owned(id) then
            better=better+1
            if better>=need then return true end
        end
    end
    return false
end
local function covered(i,mode,rank) return coveredSlot(i.slot,i,mode,rank) end

function G.handPower(school)
    if not G.mageSchool then return end
    school=school or G.mageSchool
    local main,off=wornRaw(16),wornRaw(17)
    local a,b=G.power(main,school),G.power(off,school)
    if not main or not a or (off and not b) then return end
    return a+(b or 0)
end
function G.compareHands(i)
    if not i.handPower then return end
    local school=i.school or G.mageSchool
    local value=G.power(i.id,school)
    if not value then return end
    local main,off=G.items[wornRaw(16)],wornRaw(17)
    local total=value
    if not i.staff then
        if not main or not main.slot or main.slot.pos~=16 or main.staff then return end
        local other=i.slot.pos==17 and main.id or off
        local partner=G.power(other,school)
        if other and not partner then return end
        total=value+(partner or 0)
    end
    local old=G.handPower(school)
    return old and total-old,total
end
function G.powerText(i,compact)
    if not i.handPower then return end
    local power=G.power(i.id,i.school)
    if not power then return end
    local delta,total=G.compareHands(i)
    local partner=G.items[wornRaw(i.slot.pos==17 and 16 or 17)]
    local focus=i.school or (not i.staff and partner and partner.school)
    local units=focus and (" "..focus.." SP") or " SP"
    if compact then
        if not total then return power..units.." alone",delta end
        return total..units..(delta and delta~=0 and string.format(" (%+d)",delta) or ""),delta
    end
    if not total then return power..units.."  •  Compare both hands",delta end
    local label=total..units..(not i.staff and " total" or "")
    if wornRaw(i.slot.pos)==i.id then return label,delta end
    if not delta then return label.."  •  Comparison unavailable",delta end
    return label.."  ("..(delta==0 and "No change" or string.format("%+d",delta))..")",delta
end

local function computeDecision(i)
    local items=G.items
    local status=G.collected(i)
    if status then return "owned",(i.token==i.id and status~="Complete") and (status.."  •  "..i.quest) or status end
    if i.rewardQuest and G.done(i.rewardQuest) then return "finished","Quest already completed" end
    if i==G.seedPod then return "other","Crafted tier unlock" end
    if i.token==i.id then return "token",G.endgameLabel(i).."  •  "..items[i.reward].name end
    if i.reward then return "quest","Keep for stage "..i.stage.."  •  "..items[i.reward].name end
    if i.pattern then
        local cov=G.owned(14152) or G.db.pattern
        return cov and "owned" or "pattern",cov and "Robe covered" or "Robe pattern  •  Tailoring 295"
    end
    if i.rank14 then return "other","PvP  •  Rank 14" end
    if i.phase and not G.raidTarget(i) then return "other","Raid alternative" end
    if i.token or i.phase or i.raidVersion then return "raid",G.endgameLabel(i).."  •  "..i.slot.name end
    local a,b,raid=G.rank(i,"PvE"),i.rPvP,G.raidTop(i)
    local ohS=i.offhand
    local ohA=ohS and ohS.rankMap and ohS.rankMap.PvE[i.id]
    local ohB=ohS and ohS.rankMap and ohS.rankMap.PvP[i.id]
    local ohR=ohS and ohS.rankMap and ohS.rankMap.Raid[i.id]
    if ohR and ohR>3 then ohR=nil end
    local dagger=G.horde and 20214 or 20070
    if (i.id==13964 or i.id==18372) and items[dagger] and G.owned(dagger) then return "covered","Covered by "..items[dagger].name end
    if G.mage and i.rRaid and i.slot==G.slots[1] and a~=1 then
        local main=items[wornRaw(16)]
        local staff=main and main.slot==G.slots[2] and main.rRaid
        if staff and staff<i.rRaid then return "covered","Covered by "..main.name end
    end
    if i.zone and not i.stage and not i.raidBiS and a~=1 then
        local base=i.slot and items[i.slot.base]
        if base and raid and raid>1 and b~=1 then
            local reward=items[base.reward]
            local pveRank=G.rank(reward,"PvE")
            if (G.rank(reward,"Raid") or math.huge)<raid and (not a or not pveRank or pveRank<a) then
                if G.owned(reward.id) then return "covered","Covered by "..reward.name end
                if G.owned(base.id) and not G.stageDone(base.stage) then return "covered","Covered by "..base.name end
            end
        end
        if not raid and i.slot and i.slot.raid and not i.slot.pair and G.owned(i.slot.raid) then return "covered","Covered by "..items[i.slot.raid].name end
        if a and a>2 and not raid and not i.school and not (b and b<=2)
            and not (ohA and ohA<=2) and not ohR and not (ohB and ohB<=2) then return "backup","Backup" end
    end
    local pve=a and not covered(i,"PvE",a)
    local pvp=b and not covered(i,"PvP",b)
    local preRaid=raid and not covered(i,"Raid",raid)
    if preRaid and (not pve or raid<a) then return "raid","Pre-raid #"..raid.."  •  "..i.slot.name end
    if pve then return "gear",priority(i,"PvE",a).."  •  "..i.slot.name..(pvp and "  /  "..priority(i,"PvP",b) or "") end
    if ohA and not coveredSlot(ohS,i,"PvE",ohA) then return "gear","Off-hand #"..ohA.."  •  "..ohS.name end
    if ohR and not coveredSlot(ohS,i,"Raid",ohR) then return "raid","Pre-raid #"..ohR.."  •  "..ohS.name end
    if pvp then return "pvp",priority(i,"PvP",b).."  •  "..i.slot.name end
    if ohB and not coveredSlot(ohS,i,"PvP",ohB) then return "pvp","PvP #"..ohB.."  •  "..ohS.name end
    if a or b or raid or ohA or ohB or ohR then return "covered","Higher picks owned" end
    if i.special then return "situational",i.special end
    if i.factionId==2819 then return "other","Watchers ring  •  Keep to upgrade" end
    return "other",i.base and "Tier 0.5" or "Alternative"
end

function G.decision(i)
    local p=G.pass
    if p then
        local k=p.decK[i.id]
        if k then return k,p.decM[i.id] end
        local m
        k,m=computeDecision(i)
        p.decK[i.id],p.decM[i.id],p.dDec=k,m,true
        return k,m
    end
    return computeDecision(i)
end

local wanted={gear=true,quest=true,token=true,pattern=true,raid=true,pvp=true}
function G.advice(i)
    local kind,msg=G.decision(i)
    return msg,wanted[kind] or (kind=="situational" and G.db.situational) or false,kind
end

function G.farmTarget(i)
    local msg,want,kind=G.advice(i)
    if not want then return msg,false,kind end
    if kind=="quest" or kind=="pattern" or kind=="situational" then return msg,true,kind end
    if i.rewardQuest then return "Quest reward",false,kind end
    local rank=G.rank(i,"PvE")
    local ohRank=i.offhand and i.offhand.rankMap and i.offhand.rankMap.PvE[i.id]
    local topRank=(rank and rank<=2) or (ohRank and ohRank<=2)
    if kind~="gear" or not topRank or (i.school and not i.focus) or i.xPvE then
        return kind=="raid" and msg or kind=="pvp" and "PvP" or "Backup",false,kind
    end
    if i.slot.pos==17 and G.isTwoHanded(wornRaw(16)) then return "Compare both hands",false,kind end
    if i.handPower then
        local delta=G.compareHands(i)
        if not delta or delta<=0 then return "Compare hands",false,kind end
    end
    local lost,count=G.lostBonus(i)
    if lost and ((lost==G.profile.t05 and count>2) or (count==3 and (lost=="Dreadmist" or lost==G.profile.t0)))
        and (G.setDelta(i) or 0)<=0 then return "Breaks set bonus",false,kind end
    return msg,true,kind
end

function G.rollLine(i,canNeed)
    local msg,want,kind=G.advice(i)
    if not want then return end
    if i.school then msg=G.schoolTag(i)..msg end
    if canNeed==false then return "Need unavailable  •  "..msg,"caution" end
    if i.slot and i.slot.pos==17 and G.isTwoHanded(wornRaw(16)) and kind~="pvp" and not i.trade then
        return "Compare both hands  •  "..msg,"caution"
    end
    if i.trade or kind=="pvp" then return "Ask first  •  "..(i.trade and "BoE  •  " or "")..msg,"caution" end
    if kind=="gear" or kind=="raid" then
        local warn=G.change(i)
        if warn and warn:find("Lose ",1,true) then return "Check set  •  "..msg,"caution" end
        if i.handPower then
            local diff=G.compareHands(i)
            if not diff then return "Compare both hands  •  "..msg,"caution" end
            local label=diff==0 and "No SP change" or string.format("%+d base spell power",diff)
            if diff<=0 then return label.."  •  Check other stats  •  "..msg,"caution" end
            return label.."  •  "..msg
        end
        if (i.school and not i.focus) or i.xPvE then return "Check your build  •  "..msg,"caution" end
        if canNeed and kind=="gear" then return "Worth a roll  •  "..msg end
    end
    return msg
end

local function buildTipLines(i,detail,lines)
    lines=lines or {}
    local items,n=G.items,#lines
    local rank=G.ranks(i)
    local verdict,want,kind=G.advice(i)
    local change=G.change(i)
    local risk=change and change:find("Lose ",1,true)
    local label=rank~="" and rank or (i.variant and "Random suffix" or verdict)
    if rank=="" and G.raidHit[i.id] then label=G.percent(G.raidHit[i.id]).." hit" end
    local keep=G.keepGear(i) and kind~="quest" and kind~="finished" and kind~="covered" and kind~="backup"
    local copies=keep and G.count(i.id,true) or 0
    local prefix=keep and (copies>1 and "Keep  •  "..copies.." owned" or i.rewardQuest and "Keep  •  One-time reward" or "Keep")
    if i.variant then label="Check for Fiery Wrath" end
    n=n+1 lines[n]=(prefix and G.green..prefix.."|r  " or "")..G.gold..(i.variant and "" or G.schoolTag(i))..label.."|r"
    if G.raidHit[i.id] and detail and rank~="" then n=n+1 lines[n]=G.grey.."Raid  •  "..G.percent(G.raidHit[i.id]).." hit on item|r" end
    if i.base and not G.collected(i) and not G.stageDone(i.stage) then
        local base=items[i.base]
        n=n+1 lines[n]=G.grey..(G.location(base.id) or "Requires").."  •  "..base.name.."|r"
    end
    local sp,delta=G.powerText(i)
    if not want then
        if label~=verdict and (detail or verdict~="In bags") then n=n+1 lines[n]=G.grey..verdict.."|r" end
    elseif i.reward then n=n+1 lines[n]=G.green..verdict.."|r"
    elseif i.rewardQuest then n=n+1 lines[n]=G.blue..(detail and "Quest reward  •  Check the reward choices." or "Quest reward").."|r"
    elseif not detail then
        if i.trade and (i.zone or i.source:find("World drop",1,true)) then n=n+1 lines[n]=G.amber.."Ask first  •  BoE|r"
        elseif kind=="pvp" and i.zone then n=n+1 lines[n]=G.amber.."Ask first  •  PvP only|r" end
    elseif i.trade then
        n=n+1 lines[n]=(i.zone or i.source:find("World drop",1,true)) and G.amber.."Tradable  •  Check the group's BoE rules.|r" or G.blue.."Tradable  •  Craft or buy.|r"
    elseif kind=="pvp" then
        n=n+1 lines[n]=i.zone and G.amber.."PvP pick  •  Ask the group before rolling.|r" or G.blue.."PvP target  •  "..i.slot.name.."|r"
    elseif i.slot and not i.stage and not risk and not sp then
        n=n+1 lines[n]=G.green..(i.zone and "On your list" or "Target").."  •  "..i.slot.name.."|r"
    end
    if i.token then
        local t=items[i.token]
        if t~=i then n=n+1 lines[n]=t.name end
        n=n+1 lines[n]=G.grey..G.withDrop(t,G.origin(t)).."|r"
        n=n+1 lines[n]="Loren Ravenlock, Mount Hyjal  •  "..t.run
    elseif i.stage and i.reward then
        if want and i.trade then n=n+1 lines[n]=G.amber.."Ask first  •  BoE|r" end
        if detail then n=n+1 lines[n]=G.exchangeAt end
    elseif i.reals then n=n+1 lines[n]=G.realText(i) end
    if i.slot and G.location(i.id)~="Equipped" then
        local warning=G.artisanWarning(i)
        if warning then n=n+1 lines[n]=G.amber..warning.."|r" end
        if delta and delta<=0 then n=n+1 lines[n]=G.amber..sp.."|r"
        elseif warning and change then n=n+1 lines[n]="If equipped  •  "..change
        else
            local net=change and G.setDelta(i)
            if net then change=change..string.format("  •  %+d SP net",net) end
            local extra=sp or change
            if extra and extra~="" then n=n+1 lines[n]=extra end
        end
    end
    if risk and detail then
        local preserve=G.preserve(i)
        if preserve then n=n+1 lines[n]=G.grey..preserve.."|r" end
    end
    if i.note and (detail or i.id==18761) then n=n+1 lines[n]=i.note end
    if detail and not i.token and not i.reals then n=n+1 lines[n]=G.grey..G.withDrop(i,G.origin(i)).."|r" end
    return lines
end
function G.tipLines(i,detail,lines) return G.withPass(buildTipLines,i,detail,lines) end

-- Real 9-class weapon & armor proficiency table (IsEquippableItem ignores class rules).
local prof={
    MAGE={armor=1,hold=true,w={[7]=true,[10]=true,[15]=true,[19]=true}},
    PRIEST={armor=1,hold=true,w={[4]=true,[10]=true,[15]=true,[19]=true}},
    WARLOCK={armor=1,hold=true,w={[7]=true,[10]=true,[15]=true,[19]=true}},
    ROGUE={armor=2,w={[0]=true,[2]=true,[3]=true,[4]=true,[7]=true,[13]=true,[15]=true,[16]=true,[18]=true}},
    DRUID={armor=2,hold=true,relic=8,w={[4]=true,[5]=true,[6]=true,[10]=true,[13]=true,[15]=true}},
    HUNTER={armor=3,w={[0]=true,[1]=true,[2]=true,[3]=true,[6]=true,[7]=true,[8]=true,[10]=true,[13]=true,[15]=true,[18]=true}},
    SHAMAN={armor=3,shield=true,hold=true,relic=9,w={[0]=true,[1]=true,[4]=true,[5]=true,[10]=true,[13]=true,[15]=true}},
    PALADIN={armor=4,shield=true,hold=true,relic=7,w={[0]=true,[1]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true}},
    WARRIOR={armor=4,shield=true,w={[0]=true,[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[10]=true,[13]=true,[15]=true,[16]=true,[18]=true}},
}
local accessory={INVTYPE_FINGER=true,INVTYPE_NECK=true,INVTYPE_TRINKET=true,INVTYPE_CLOAK=true}

function G.unrankedGear(id)
    local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if not info then return false end
    local _,_,_,slot,_,class,sub=info(id)
    local p=prof[G.class]
    if not p or not slot or slot=="" or slot=="INVTYPE_BODY" or slot=="INVTYPE_TABARD" then return false end
    if class==2 then return p.w[sub]==true end
    if class~=4 then return false end
    if accessory[slot] or (slot=="INVTYPE_HOLDABLE" and p.hold) then return true end
    if sub==6 then return p.shield==true end
    if p.relic and sub==p.relic then return true end
    return sub>=1 and sub<=p.armor
end

local iconCache={}
function G.itemInfo(id) local f=C_Item and C_Item.GetItemInfo or GetItemInfo if f then return f(id) end end
function G.name(id) return G.itemInfo(id) or (G.items[id] and G.items[id].name) end
function G.catalogName(id)
    local i=G.items[id]
    if i.locName then return i.locName end
    if C_Item and C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(id) then
        local n=G.itemInfo(id)
        if n then i.locName=n return n end
    end
    return i.name
end
function G.icon(id)
    local c=iconCache[id]
    if c then return c end
    local f=C_Item and C_Item.GetItemIconByID or GetItemIcon
    local v=f and f(id)
    if v and v~=134400 then iconCache[id]=v return v end
    return v or 134400
end
function G.parse(link) return type(link)=="string" and tonumber(link:match("item:(%d+)")) or nil end

local function cmpBoss(a,b)
    if a.tier~=b.tier then return a.tier end
    if a.priority~=b.priority then return a.priority<b.priority end
    return a.id<b.id
end
local function buildBossTargets(boss)
    local lines,items={},G.items
    for _,id in ipairs(boss.loot) do
        local i=items[id]
        local msg,want,kind=G.advice(i)
        if want and not i.material then
            local rank=kind=="gear" and G.rank(i,"PvE") or kind=="raid" and G.raidTop(i)
            local note=kind=="quest" and "Tier 0" or msg:match("^(.-)  •  ") or msg
            local change=G.change(i)
            if change and change:find("Lose ",1,true) then note=note.."  •  Check set" end
            if i.slot and i.slot.pos==17 and G.isTwoHanded(wornRaw(16)) then note=note.."  •  Compare both hands" end
            if i.trade or kind=="pvp" then note=note.."  •  Ask first" end
            lines[#lines+1]={id=id,note=G.withDrop(i,note),tier=kind=="quest" or kind=="token",priority=rank or kind=="pattern" and 1 or 4}
        end
    end
    return lines
end
function G.bossTargets(npc)
    local boss=G.bosses[npc]
    if not boss then return end
    local lines=G.withPass(buildBossTargets,boss)
    if #lines>1 then table.sort(lines,cmpBoss) end
    return lines
end

function G.mageSetOrder(list,reward,step)
    local out,value={},G.mageArmorSP[reward]+G.sorcererSP
    for _,id in ipairs(list) do if id~=reward then out[#out+1]=id end end
    local pos=1
    if step==6 then
        while G.mageArmorSP[out[pos]] and G.mageArmorSP[out[pos]]>value do pos=pos+1 end
    elseif out[1]==14152 then
        -- The four-piece mana proc is an alternative to the robe's damage, crit and mana use.
        pos=2
    end
    table.insert(out,pos,reward)
    if #out>#list then out[#out]=nil end
    local ranks={}
    for n,id in ipairs(out) do ranks[id]=n end
    return out,ranks
end

function G.initAdvice()
    local p,r=G.profile,G.role
    local speed=p.effect or (p.cooldown.."s off "..p.skill)
    local t0b,t05b,t1b=p.t0b,p.t05b,p.t1b
    G.bonuses={
        Dreadmist={[2]="resists",[3]="+18 spell power",[4]="fear proc",[5]="heal proc",[6]="mana regen"},
        Premier={[2]=r.pvpPower,[4]=speed,[6]="+20 Stamina"},
        Devilsaur={[2]="+2% hit"},Ironfeather={[2]="+20 spell power"},["Dal'Rend"]={[2]="+50 Attack Power"},
        Deathbone={[2]="+3 Defense",[3]="spell power proc",[4]="+5 all resistances",[5]="2% less dodge and parry"},
        Bloodmail={[2]="+10 Attack Power",[3]="bleed proc",[4]="+5 all resistances",[5]="+1.5% crit"},
        Stormshroud={[2]="Nature damage proc",[3]="energy proc",[4]="+14 Attack Power"},
        [G.horde and "Warlord" or "Field Marshal"]={[2]="+20 Stamina",[3]=speed,[6]=r.pvpPower},
        [p.t0]={[2]="resists",[3]=t0b[1],[4]=t0b[2],[5]=t0b[3],[6]=t0b[4]},
        [p.t05]={[2]="resists",[3]=t05b[1],[4]=t05b[2],[5]=t05b[3],[6]=p.six},
        [p.t1]={[2]=r.two,[3]=t1b[1],[4]=t1b[2],[5]=t1b[3]},
    }
    if G.mageSchool then
        for _,id in ipairs(G.tier) do
            local base=G.items[id]
            local s=base.slot
            s.setOrder,s.setRankMap={},{}
            for _,step in ipairs({4,6}) do
                local pveO,pm=G.mageSetOrder(s.PvE,base.reward,step)
                local raidO,rm=G.mageSetOrder(G.raidPicks[s.pos],base.reward,step)
                s.setOrder[step]={PvE=pveO,Raid=raidO}
                s.setRankMap[step]={PvE=pm,Raid=rm}
            end
        end
    end
    -- Precompute lightweight per-item rank & keep fields once per role (rank strings are memoized lazily).
    for id,i in pairs(G.items) do
        local s=i.slot
        if s then
            local key=i.blue or id
            i.xPvE,i.xPvP,i.xRaid=G.extraRank(id,"PvE"),G.extraRank(id,"PvP"),G.extraRank(id,"Raid")
            i.rPvE=(s.rankMap and s.rankMap.PvE[key]) or i.xPvE
            i.rPvP=(s.rankMap and s.rankMap.PvP[key]) or i.xPvP
            i.rRaid=(s.rankMap and s.rankMap.Raid[key]) or i.xRaid
            i.rRaidTop=(i.rRaid and i.rRaid<=3) and i.rRaid or nil
        end
        i.alwaysKeep=not i.material and (i.rank14 or G.raidHit[id] or i.rRaidTop or i.rPvE or i.rPvP or G.raidTarget(i) or i.raidVersion
            or i.factionId==2819 or (not i.reward and (G.set[id]~=nil or i.rewardQuest~=nil or i.token~=nil))) and true or false
    end
end
