local _,G=...
function G.loadAdvice()
local items=G.items
local profile=G.profile
G.gold="|cffffd477"
G.checkTexture="Interface\\RaidFrame\\ReadyCheck-Ready"
G.blue="|cff79dfff"
G.green="|cff88edac"
G.amber="|cffffaf65"
G.grey="|cffacbccb"
G.purple="|cffe1a6ff"
G.endc="|r"
function G.say(msg) DEFAULT_CHAT_FRAME:AddMessage(G.gold..G.title.."|r  "..msg) end
function G.count(id,bank)
    if C_Item and C_Item.GetItemCount then
        -- Shared supplies can reduce a shopping list. Gear in the account
        -- bank may belong to another character and must not mute loot alerts.
        local supplies=bank and items[id] and items[id].material or false
        return C_Item.GetItemCount(id,bank or false,false,supplies,supplies) or 0
    end
    return GetItemCount(id,bank or false) or 0
end
function G.worn(slot) return GetInventoryItemID("player",slot) end
function G.location(id)
    local item=items[id]
    local slot=item and item.slot
    if slot and (G.worn(slot.pos)==id or (slot.pair and G.worn(slot.pos+1)==id)) then return "Equipped" end
    if G.count(id)>0 then return "In bags" end
    if G.count(id,true)>0 then return "Bank" end
    if item and item.epic and ((slot and G.worn(slot.pos)==item.epic) or G.count(item.epic,true)>0) then return "Upgraded" end
end
function G.owned(id) return G.location(id)~=nil end
function G.collected(i)
    if i==G.seedPod and G.db.pod then return "Used" end
    if i.token==i.id then return G.tokenStatus(i) end
    if i.reward and (G.stageDone(i.stage) or G.owned(i.reward)) then return "Exchanged" end
    return G.location(i.id)
end
function G.setCount(name)
    local n=0
    for pos=1,18 do if G.set[G.worn(pos)]==name then n=n+1 end end
    return n
end
G.sorcererSP=23
local speed=profile.effect or profile.cooldown.."s off "..profile.skill
local bonuses={
    Valor={[2]="resists",[3]="+15 Strength",[4]="disarm removal",[5]="heal and Rage",[6]="15 health per 5s"},
    Heroism={[2]="resists",[3]="15 health per 5s",[4]="heal and Rage",[5]="disarm removal",[6]="+20 Strength"},
    Glory={[2]="+7 Defense",[3]="shorter Challenging Shout cooldown",[4]="1.2% expertise",[5]="shorter Last Stand cooldown"},
    Dreadmist={[2]="resists",[3]="+18 spell power",[4]="fear proc",[5]="heal proc",[6]="mana regen"},
    Premier={[2]=G.warrior and "+40 Attack Power" or "+23 spell power",[4]=speed,[6]="+20 Stamina"},
    ["Field Marshal"]={[2]="+20 Stamina",[3]=speed,[6]=G.warrior and "+40 Attack Power" or "+23 spell power"},
    Sorcerer={[2]="resists",[3]="8 mana per 5s",[4]="mana proc",[5]="freeze proc",[6]="+"..G.sorcererSP.." spell power"},
    Manaflare={[2]="1% hit",[3]="5s off Counterspell",[4]="+14 spell power and +21 vs elementals",[5]="spec bonus"},
    Magister={[2]="resists",[3]="+18 spell power",[4]="freeze proc",[5]="mana proc",[6]="mana regen"}
}
if G.general then
    local physical=G.class=="DRUID" or G.class=="ROGUE" or G.class=="HUNTER"
    local regen=(G.class=="ROGUE" or G.class=="WARRIOR") and "15 health per 5s" or "8 mana per 5s"
    local three=G.class=="WARRIOR" and "+15 Strength" or physical and "+30 attack power" or "+18 spell power"
    bonuses[profile.t0]={[2]="resists",[3]=three,[4]="set bonus",[5]="set bonus",[6]=regen}
    bonuses[profile.t05]={[2]="resists",[3]=regen,[4]="set bonus",[5]="set bonus",[6]=profile.six}
    bonuses[profile.t1]={[2]=G.role.two,[3]="set bonus",[4]="set bonus",[5]="set bonus"}
    bonuses.Premier[2],bonuses["Field Marshal"][6]=G.role.pvpPower,G.role.pvpPower
end
local function artisanCount(except)
    local count=0
    for _,id in ipairs(G.artisan) do
        local pos=items[id].slot.pos
        if pos~=except and G.worn(pos)==id then count=count+1 end
    end
    return count
end
-- Reputation or owning the consumable alone does not unlock a second slot.
function G.checkArtisan()
    local confirmed=artisanCount()>=2
    if confirmed then G.db.pod=true end
    return confirmed
end
function G.artisanWarning(i)
    if not i.raidVersion or G.worn(i.slot.pos)==i.id then return end
    local other=artisanCount(i.slot.pos)
    if other>=2 then return "Two crafted pieces equipped. Remove one first." end
    if other==1 and not G.db.pod then return "A second crafted piece requires the Rousing Seed Pod." end
end
-- Preserve an active threshold. A set item on a different slot can be
-- put on first, but never recommend trading away another active bonus.
function G.preserve(i)
    if not i.slot or i.slot.pair then return end
    local pos=i.slot.pos
    local old=G.set[G.worn(pos)]
    if not old or old==G.set[i.id] or not bonuses[old][G.setCount(old)] then return end
    local choice
    for id,set in pairs(G.set) do
        if set==old and G.count(id)>0 then
            local other=items[id]
            local slot=other and other.slot and other.slot.pos
            if not slot and C_Item and C_Item.GetItemInfoInstant then
                local equip=select(4,C_Item.GetItemInfoInstant(id))
                slot=({INVTYPE_HEAD=1,INVTYPE_SHOULDER=3,INVTYPE_ROBE=5,INVTYPE_CHEST=5,
                    INVTYPE_WAIST=6,INVTYPE_LEGS=7,INVTYPE_FEET=8,INVTYPE_WRIST=9,INVTYPE_HAND=10})[equip]
            end
            if slot and slot~=pos and not G.set[G.worn(slot)] and (not other or not G.artisanWarning(other))
                and (not choice or id<choice) then choice=id end
        end
    end
    local name=choice and G.name(choice)
    if name then return "Keep the bonus by equipping "..name.." first." end
    return "Keep your current "..old.." piece equipped for the bonus."
end
function G.change(i)
    if not i.slot or i.slot.pair then return end
    local old,new=G.set[G.worn(i.slot.pos)],G.set[i.id]
    if old==new then return end
    local function effect(set,n)
        local b=bonuses[set][n]
        if b=="set bonus" then return set.." "..n.."-piece" end
        if b then return set.." "..n.."-piece ("..b..")" end
    end
    local lose=old and effect(old,G.setCount(old))
    local gain=new and effect(new,G.setCount(new)+1)
    if lose or gain then
        return (lose and G.amber.."Lose "..lose.."|r" or "")..(lose and gain and "  /  " or "")..(gain and G.green.."Gain "..gain.."|r" or "")
    end
end
-- Only the other seven slots decide whether this slot activates a bonus.
-- Count worn pieces, never bags, bank or completed hand-ins.
function G.sorcererStep(slot)
    if not G.mage or not slot or not slot.base then return end
    local n=0
    for _,id in ipairs(G.tier) do
        local base=items[id]
        if base.slot~=slot and G.worn(base.slot.pos)==base.reward then n=n+1 end
    end
    if n==3 or n==5 then return n+1 end
end

-- Prebuild the two small alternative orders. The Archmage robe has 24
-- more SP than Sorcerer's Robes, so even +23 SP leaves it just ahead.
local function setOrder(list,reward,step)
    local out={}
    local value=G.armorPower[reward]+G.sorcererSP
    for _,id in ipairs(list) do
        if id~=reward then out[#out+1]=id end
    end
    local pos=1
    if step==6 then
        while G.armorPower[out[pos]] and G.armorPower[out[pos]]>value do pos=pos+1 end
    end
    table.insert(out,pos,reward)
    if #out>#list then table.remove(out) end
    return out
end
for _,id in ipairs(G.tier) do
    local base=items[id]
    local slot=base.slot
    slot.setOrder={}
    for _,step in ipairs(not G.mage and {} or {4,6}) do
        slot.setOrder[step]={
            PvE=setOrder(slot.PvE,base.reward,step),
            Raid=setOrder(G.raidPicks[slot.pos],base.reward,step)
        }
    end
end
function G.list(slot,mode)
    if mode=="PvP" then return slot.PvP end
    if slot.setOrder then
        local step=G.sorcererStep(slot)
        if step then return slot.setOrder[step][mode] end
    end
    if mode=="Raid" then return G.raidPicks[slot.pos] end
    return slot[mode]
end
function G.rank(i,mode)
    if not i or not i.slot then return end
    for n,id in ipairs(G.list(i.slot,mode)) do if id==(i.blue or i.id) then return n end end
    return G.extraRank(i.id,mode)
end
function G.raidTop(i)
    local n=G.rank(i,"Raid")
    if n and n<=3 then return n end
end
-- Show the net raw spell power of one swap, including the six-piece
-- bonus. Never guess a missing value or ignore another set's loss.
function G.sorcererDelta(i)
    if not i.slot or not G.armorPower[i.id] then return end
    local old=G.worn(i.slot.pos)
    if not G.armorPower[old] or old==i.id then return end
    local lost,gained=G.set[old]=="Sorcerer",G.set[i.id]=="Sorcerer"
    if lost==gained or G.sorcererStep(i.slot)~=6 then return end
    return G.armorPower[i.id]-G.armorPower[old]+(gained and G.sorcererSP or -G.sorcererSP)
end
local function priority(i,mode,rank)
    if G.extraRank(i.id,mode) and not i.school then return mode.." #"..rank.." (specialized)" end
    return mode.." #"..rank
end
G.raidCap=17
function G.spellHit()
    if not G.mage then return end
    -- Match Camelot's spell line, rather than the highest of the four hit stats.
    if not GetCombatRatingBonus or not GetSpellHitModifier then return end
    local rating,modifier=GetCombatRatingBonus(CR_HIT_SPELL or 8),GetSpellHitModifier()
    if issecretvalue and (issecretvalue(rating) or issecretvalue(modifier)) then return end
    if type(rating)~="number" or type(modifier)~="number" then return end
    return rating+modifier,rating,modifier
end
function G.percent(n)
    return (string.format("%.1f",n):gsub("%.0$","")).."%"
end
function G.dungeonHit(total)
    local limits="Lv 60 needs 4%, Lv 61 needs 5%, Lv 62 needs 6%"
    if not total then return limits end
    local delta=total-6
    local status
    if math.abs(delta)<.00001 then status="Capped"
    else
        local amount=math.abs(delta)<.05 and "<0.1%" or G.percent(math.abs(delta))
        status=amount..(delta>0 and " over" or " short")
    end
    return G.percent(total).." spell hit  •  "..status.." vs level 62 (6%)  •  Lv 60 needs 4%, Lv 61 needs 5%"
end
function G.hitSummary(total)
    if not total then return "Spell hit unavailable. Reopen Raid when your character stats are visible." end
    local delta=G.raidCap-total
    local status
    if math.abs(delta)<.00001 then status="At cap"
    elseif delta>0 then status=(delta<.05 and "<0.1%" or G.percent(delta)).." to go"
    else status=(-delta<.05 and "<0.1%" or G.percent(-delta)).." over cap" end
    return G.percent(total).." / "..G.percent(G.raidCap).." spell hit  •  "..status
end
function G.keepGear(i)
    if not i or i.material then return false end
    if G.raidHit[i.id] or G.raidTop(i) or G.rank(i,"PvE") or G.rank(i,"PvP") or G.raidTarget(i) or i.raidVersion then return true end
    if i.reward then return not (G.owned(i.reward) or G.done(i.qid) or (i.stage and G.stageDone(i.stage))) end
    return G.set[i.id]~=nil or i.rewardQuest~=nil or i.token~=nil
end
function G.ranks(i)
    local a,b=G.rank(i,"PvE"),G.rank(i,"PvP")
    local parts={}
    if a then parts[#parts+1]=priority(i,"PvE",a) end
    if b then parts[#parts+1]=priority(i,"PvP",b) end
    local raid=G.raidTop(i)
    if raid then parts[#parts+1]="Raid #"..raid
    elseif i.raidBiS then parts[#parts+1]="Raid BiS"
    elseif i.phase then parts[#parts+1]=G.raidTarget(i) and "Raid target" or "Raid alternative" end
    if i.stage then parts[#parts+1]=(i.reward and "T0" or "T0.5").." stage "..i.stage end
    if i.raidVersion then
        parts[#parts+1]="Crafted Tier 1  •  Artisan's Tier  •  "..(G.db.pod and "Limit 2" or "Limit 1, or 2 with Seed Pod")
    end
    if i.token then parts[#parts+1]=i.reward and "T1 token" or "Tier 1" end
    if i.pattern then parts[#parts+1]="Robe pattern" end
    if i.special then parts[#parts+1]=i.special end
    return table.concat(parts,"  /  ")
end
local function covered(i,mode,rank)
    local s=i.slot
    if not rank or i.school or G.extraRank(i.id,mode) then return false end
    local better=0
    for n,id in ipairs(G.list(s,mode)) do
        if n>=rank then break end
        if not items[id].school and G.owned(id) then better=better+1 end
    end
    return better>=(s.pair and 2 or 1)
end
-- Only report a delta when the entire replacement is known. A staff
-- leaves the mage with no off-hand to carry over to a new one-hander.
function G.handPower(school)
    local main,off=G.worn(16),G.worn(17)
    local a,b=G.power(main,school),G.power(off,school)
    if not main or not a or (off and not b) then return end
    return a+(b or 0)
end
-- Totals use the hand that actually stays equipped, never a hypothetical
-- best-in-slot partner. The second result may be known even without a baseline.
function G.compareHands(i)
    local school=i.school
    local value=G.power(i.id,school)
    if not value then return end
    local main,off=items[G.worn(16)],G.worn(17)
    local total=value
    if i.slot~=G.slots[2] then
        if not main or main.slot~=G.slots[1] then return end
        local other=off
        if i.slot==G.slots[3] then other=main.id end
        local partner=G.power(other,school)
        if other and not partner then return end
        total=value+(partner or 0)
    end
    local old=G.handPower(school)
    return old and total-old,total
end
function G.powerText(i,compact)
    local power=G.power(i.id,i.school)
    if not power then return end
    local delta,total=G.compareHands(i)
    local units=i.school and " "..i.school.." SP" or " SP"
    if compact then
        if not total then return power..units.." alone" end
        return total..units..(delta and delta~=0 and string.format(" (%+d)",delta) or "")
    end
    if not total then return power..units.."  •  Compare both hands" end
    local label=total..units..(i.slot~=G.slots[2] and " total" or "")
    if G.worn(i.slot.pos)==i.id then return label end
    if not delta then return label.."  •  Comparison unavailable" end
    return label.."  ("..(delta==0 and "No change" or string.format("%+d",delta))..")"
end
local function weapon(i)
    return G.powerText(i)
end
-- A Sorcerer piece can be outside the standalone top three. It still
-- covers this armor slot for the collection goal, even while in the bank.
local function tierCovered(i)
    local base=i.slot and items[i.slot.base]
    if not base or i.stage then return end
    local reward=items[base.reward]
    if G.owned(reward.id) then return reward.name end
    if G.owned(base.id) and not G.stageDone(base.stage) then return base.name end
end
-- A priority is personal, not a promise of higher damage. Keep the rank
-- visible even when the player already has a better pick for one mode.
function G.decision(i)
    local status=G.collected(i)
    if status then
        if i.token==i.id and status~="Complete" then return "owned",status.."  •  "..i.quest end
        return "owned",status
    end
    if i.rewardQuest and G.done(i.rewardQuest) then return "finished","Quest already completed" end
    if i==G.seedPod then return "other","Crafted tier unlock" end
    if i.token==i.id then return "token","Tier 1  •  "..items[i.reward].name end
    if i.reward then return "quest","Keep for stage "..i.stage.."  •  "..items[i.reward].name end
    if i.pattern then
        if G.owned(14152) or G.db.pattern then return "owned","Robe covered" end
        return "pattern","Robe pattern  •  Tailoring 295"
    end
    if i.phase and not G.raidTarget(i) then return "other","Raid alternative" end
    if i.token or i.phase then return "raid",(i.raidBiS and "Raid BiS" or "Raid target").."  •  "..i.slot.name end
    local a,b=G.rank(i,"PvE"),G.rank(i,"PvP")
    local raid=G.raidTop(i)
    -- A more accessible blade is not a reason to replace an exalted weapon.
    -- With a staff equipped, never assume a strong off-hand is available.
    local dagger=G.horde and 20214 or 20070
    if i.id==13964 and items[dagger] and G.owned(dagger) then return "covered","Covered by "..items[dagger].name end
    if G.mage and raid and i.slot==G.slots[1] and a~=1 then
        local main=items[G.worn(16)]
        local staff=main and main.slot==G.slots[2] and G.rank(main,"Raid")
        if staff and staff<raid then
            return "covered","Covered by "..main.name
        end
    end
    if i.zone and not i.stage and not i.raidBiS and a~=1 then
        local have=tierCovered(i)
        if have then return "covered","Covered by "..have end
        if i.slot and i.slot.raid and not i.slot.pair and G.owned(i.slot.raid) then
            return "covered","Covered by "..items[i.slot.raid].name
        end
        if a and a>2 and not raid and not i.school and not (b and b<=2) then
            return "backup","Backup"
        end
    end
    local pve=a and not covered(i,"PvE",a)
    local pvp=b and not covered(i,"PvP",b)
    if pve then
        return "gear",priority(i,"PvE",a).."  •  "..i.slot.name..(pvp and "  /  "..priority(i,"PvP",b) or "")
    end
    if raid and not covered(i,"Raid",raid) then
        return "raid","Raid #"..raid.."  •  "..i.slot.name
    end
    if pvp then return "pvp",priority(i,"PvP",b).."  •  "..i.slot.name end
    if a or b or raid then return "covered","Higher picks owned" end
    if i.special then return "situational",i.special end
    return "other",i.base and "Tier 0.5" or "Alternative"
end
local wanted={gear=true,quest=true,token=true,pattern=true,raid=true,pvp=true}
function G.advice(i)
    local kind,msg=G.decision(i)
    return msg,wanted[kind] or (kind=="situational" and G.db.situational) or false,kind
end

-- A useful incidental drop (PvP, budget gear, another build) need not
-- justify a run. Use the same shortlist for the map, bosses and run detail.
function G.farmTarget(i)
    local msg,want,kind=G.advice(i)
    if not want then return msg,false,kind end
    if kind=="quest" or kind=="pattern" then return msg,true,kind end
    if kind=="situational" then return msg,true,kind end
    if i.rewardQuest then return "Quest reward",false,kind end
    local rank=G.rank(i,"PvE")
    if kind~="gear" or not rank or rank>2 or i.school or G.extraRank(i.id,"PvE") then
        return kind=="raid" and msg or kind=="pvp" and "PvP" or "Backup",false,kind
    end
    if G.mage and (i.slot.pos==16 or i.slot.pos==17) then
        local delta=G.compareHands(i)
        if not delta or delta<=0 then return "Compare hands",false,kind end
    end
    local change=G.change(i)
    if change and (change:find("Lose "..profile.t05,1,true) or change:find("Lose Dreadmist 3",1,true)
        or change:find("Lose "..profile.t0.." 3",1,true)) then return "Breaks set bonus",false,kind end
    return msg,true,kind
end
function G.rollLine(i,canNeed)
    local msg,want,kind=G.advice(i)
    if not want then return end
    if i.school then msg=G.schoolTag(i)..msg end
    if canNeed==false then return "Need unavailable  •  "..msg,"caution" end
    if i.trade or kind=="pvp" then
        return "Ask first  •  "..(i.trade and "BoE  •  " or "")..msg,"caution"
    end
    if kind=="gear" or kind=="raid" then
        local warn=G.change(i)
        if warn and warn:find("Lose ",1,true) then return "Check set  •  "..msg,"caution" end
        if G.mage and (i.slot.pos==16 or i.slot.pos==17) then
            local diff=G.compareHands(i)
            if not diff then return "Compare both hands  •  "..msg,"caution" end
            local label=diff==0 and "No SP change" or string.format("%+d base spell power",diff)
            if diff<=0 then return label.."  •  Check other stats  •  "..msg,"caution" end
            return label.."  •  "..msg
        end
        if i.school or G.extraRank(i.id,"PvE") then return "Check your build  •  "..msg,"caution" end
        if canNeed and kind=="gear" then return "Worth a roll  •  "..msg end
    end
    return msg
end
function G.tipLines(i,detail)
    local lines={}
    local function add(s) if s and s~="" then lines[#lines+1]=s end end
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
    add((prefix and G.green..prefix.."|r  " or "")..G.gold..(i.variant and "" or G.schoolTag(i))..label.."|r")
    if G.raidHit[i.id] and detail and rank~="" then
        add(G.grey.."Raid  •  "..G.percent(G.raidHit[i.id]).." hit on item|r")
    end
    if i.base and not G.collected(i) and not G.stageDone(i.stage) then
        local base=items[i.base]
        add(G.grey..(G.location(base.id) or "Requires").."  •  "..base.name.."|r")
    end
    if not want then
        if label~=verdict and (detail or verdict~="In bags") then add(G.grey..verdict.."|r") end
    elseif i.reward then
        add(G.green..verdict.."|r")
    elseif i.rewardQuest then
        add(G.blue..(detail and "Quest reward  •  Check the reward choices." or "Quest reward").."|r")
    elseif not detail then
        if i.trade and (i.zone or i.source:find("World drop",1,true)) then add(G.amber.."Ask first  •  BoE|r")
        elseif kind=="pvp" and i.zone then add(G.amber.."Ask first  •  PvP only|r") end
    elseif i.trade then
        if i.zone or i.source:find("World drop",1,true) then
            add(G.amber.."Tradable  •  Check the group's BoE rules.|r")
        else add(G.blue.."Tradable  •  Craft or buy.|r") end
    elseif kind=="pvp" then
        add(i.zone and G.amber.."PvP pick  •  Ask the group before rolling.|r" or G.blue.."PvP target  •  "..i.slot.name.."|r")
    elseif i.slot and not i.stage and not risk and not weapon(i) then
        add(G.green..(i.zone and "On your list" or "Target").."  •  "..i.slot.name.."|r")
    end
    if i.token then
        local t=items[i.token]
        if t~=i then add(t.name) end
        add(G.grey..G.withDrop(t,G.origin(t)).."|r")
        add("Loren Ravenlock, Mount Hyjal  •  "..t.run)
    elseif i.stage and i.reward then
        if want and i.trade then add(G.amber.."Ask first  •  BoE|r") end
        if detail then add(G.exchangeAt) end
    elseif i.reals then add(G.realText(i)) end
    if i.slot and G.location(i.id)~="Equipped" then
        local warning=G.artisanWarning(i)
        if warning then add(G.amber..warning.."|r") end
        local delta=G.compareHands(i)
        if delta and delta<=0 then add(G.amber..weapon(i).."|r")
        elseif warning and change then add("If equipped  •  "..change)
        else
            local net=change and G.sorcererDelta(i)
            if net then change=change..string.format("  •  %+d SP net",net) end
            add(weapon(i) or change)
        end
    end
    if risk and detail then add(G.grey..G.preserve(i).."|r") end
    if i.note and (detail or i.id==18761) then add(i.note) end
    if detail and not i.token and not i.reals then add(G.grey..G.withDrop(i,G.origin(i)).."|r") end
    return lines
end
function G.unrankedGear(id)
    local info=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if not info then return false end
    local _,_,_,slot,_,class,sub=info(id)
    if G.general then
        if class~=2 and class~=4 then return false end
        if C_Item and C_Item.IsEquippableItem and not C_Item.IsEquippableItem(id) then return false end
        return slot and slot~="" and slot~="INVTYPE_BODY" and slot~="INVTYPE_TABARD"
    end
    if G.warrior then
        if class==2 then return sub==0 or sub==2 or sub==3 or sub==4 or sub==7 or sub==15 or sub==18 end
        return class==4 and (sub==4 or sub==6 or slot=="INVTYPE_FINGER" or slot=="INVTYPE_NECK" or slot=="INVTYPE_TRINKET" or slot=="INVTYPE_CLOAK")
    end
    if class==2 then return sub==7 or sub==10 or sub==15 or sub==19 end
    if class~=4 then return false end
    return (sub==1 and slot~="INVTYPE_BODY") or slot=="INVTYPE_FINGER" or slot=="INVTYPE_NECK"
        or slot=="INVTYPE_TRINKET" or slot=="INVTYPE_HOLDABLE" or slot=="INVTYPE_CLOAK"
end
function G.itemInfo(id)
    local f=C_Item and C_Item.GetItemInfo or GetItemInfo
    if f then return f(id) end
end
function G.name(id)
    return G.itemInfo(id) or (items[id] and items[id].name)
end
-- Avoid loading the entire catalog just to render one list.
function G.catalogName(id)
    if C_Item and C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(id) then return G.name(id) end
    return items[id].name
end
function G.icon(id)
    local f=C_Item and C_Item.GetItemIconByID or GetItemIcon
    return f(id) or 134400
end
function G.parse(link)
    return type(link)=="string" and tonumber(link:match("item:(%d+)")) or nil
end

function G.bossTargets(npc)
    local boss=G.bosses[npc]
    if not boss then return end
    local lines={}
    for _,id in ipairs(boss.loot) do
        local i=items[id]
        local _,want,kind=G.farmTarget(i)
        if want then
            local note
            if i.stage then note=(i.trade and "Ask first  •  " or "").."Stage "..i.stage
            elseif kind=="pvp" then note="Ask first  •  PvP"
            elseif i.trade then note="Ask first  •  BoE"
            elseif G.rank(i,"PvE") then note="PvE #"..G.rank(i,"PvE")
            else note=i.special or "Target" end
            local priority=kind=="gear" and G.rank(i,"PvE") or kind=="pattern" and 1 or 4
            lines[#lines+1]={id=id,note=G.withDrop(i,note),tier=i.stage~=nil,priority=priority}
        end
    end
    table.sort(lines,function(a,b)
        if a.tier~=b.tier then return a.tier end
        if a.priority~=b.priority then return a.priority<b.priority end
        return a.id<b.id
    end)
    return lines
end
end
