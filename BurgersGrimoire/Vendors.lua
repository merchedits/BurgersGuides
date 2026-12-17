local _,G=...
local REAL,HONOR=3469,1792

local notes={
    [272393]="Spell power and Intellect. Skip if you craft Belt of the Archmage or need a set bonus.",
    [272394]="Healing power, Spirit and Stamina for Priests.",[272395]="Agility and 2% melee hit for Rogues.",
    [272396]="Strength, Agility and Stamina for Feral Druids.",[272397]="Agility, Intellect and Stamina for Hunters.",
    [272398]="Healing power, Spirit and Stamina for Restoration Druids.",[272399]="Spell power and Intellect for Elemental Shamans.",
    [272401]="Spell power and Intellect for Balance Druids.",[272402]="Healing power, Spirit and Stamina for Restoration Shamans.",
    [272403]="Agility and Strength for Warriors. Check your Heroism bonus first.",[272404]="Strength and spell power for Retribution Paladins.",
    [272405]="Healing power, crit and Stamina for Holy Paladins.",[272406]="Raid hit and spell power without giving up a trinket slot.",
    [272407]="Healing power, Spirit and Stamina.",[272408]="Agility and 1% melee hit.",
    [272409]="Defense, Strength and Stamina for tanking.",[272410]="Strength and spell power for Enhancement Shamans.",
    [272411]="Hit and spell power for raids.",[272413]="Healing power and mana per 5s.",
    [272414]="Attack power and 1% hit.",[272415]="Hit, armor and Stamina for tanking.",
    [272427]="Reduces Shifting Power cooldown by 0.5s.",[272428]="Enrage generates 10 extra Rage.",
    [272429]="Each active HoT reduces Swiftmend cooldown by 1s.",[272430]="Extends Insect Swarm duration by 2s.",
    [272431]="Reduces Healing Wave mana cost by 5%.",[272432]="Lightning Bolt can trigger Maelstrom Weapon.",
    [272433]="Extends Flame Shock duration by 3s.",[272434]="Reduces Swift Judgement cooldown by 10s.",
    [272435]="Increases Judgement damage by 4%.",[272436]="Reduces Holy Light mana cost by 5%.",
    [272437]="Expertise and a 450 damage absorb cooldown.",[272438]="Spell power and a short burst of crit.",
    [272439]="Healing power with an active Spirit boost.",[272440]="Defense and a block chance cooldown.",
}
local function cmpEpic(a,b)
    if a.epic.rank~=b.epic.rank then return a.epic.rank<b.epic.rank end
    return a.epic.id<b.epic.id
end
local function balance(currency)
    local api=C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo
    local c=api and api(currency)
    local n=c and c.quantity
    if type(n)=="number" and not (issecretvalue and issecretvalue(n)) then return n end
end
G.currencyBalance=balance
local function amount(n)
    return n<1000 and tostring(n) or string.format("%d,%03d",math.floor(n/1000),n%1000)
end
G.amount=amount
local function price(i)
    local e=G.db.offers and G.db.offers[i.seal or i.id]
    return e and e.cost or i.reals or i.honor,e and e.marks or i.marks
end

function G.readVendor()
    if not (GetMerchantNumItems and GetMerchantItemID and GetMerchantItemCostInfo and GetMerchantItemCostItem) then return end
    local items=G.items
    for row=1,GetMerchantNumItems() do
        local id=GetMerchantItemID(row)
        local i=items[id] or G.seals[id]
        if notes[id] and not (i and i.reals) then i={reals=true} end
        if i and (i.reals or i.bg or i.seal==id) then
            local count=GetMerchantItemCostInfo(row)
            if count==(i.bg and 2 or 1) then
                local cost,marks
                for n=1,count do
                    local _,qty,link=GetMerchantItemCostItem(row,n)
                    if type(qty)=="number" and qty>0 and link then
                        if tonumber(link:match("currency:(%d+)"))==(i.reals and REAL or HONOR) then cost=qty
                        elseif i.bg and tonumber(link:match("item:(%d+)"))==i.bg then marks=qty end
                    end
                end
                if cost and (not i.bg or marks) then
                    G.db.offers=G.db.offers or {}
                    G.db.offers[id]={cost=cost,marks=marks}
                end
            end
        end
    end
end
function G.vendorCost(i)
    local n,marks=price(i)
    if i.reals then return "Booty Bay  •  "..amount(n).." Reals" end
    if i.seal then return "Rank "..i.rank.."  •  Seal for "..amount(n).." Honor" end
    return amount(n).." Honor + "..marks.." "..G.markNames[i.bg].." marks"
end
function G.realText(i)
    local cost,n=price(i),balance(REAL)
    return amount(cost).." Reals at Pix Xizzix, Booty Bay"..(n and (n>=cost and "  •  Enough saved" or "  •  "..amount(cost-n).." short") or "")
end
function G.purchaseNote(id) return notes[id] end

function G.realPreferences()
    local db,key=G.db,G.role.role
    db.realPlans=db.realPlans or {}
    local prefs=db.realPlans[key]
    if not prefs then
        prefs={choices=db.realChoices or {},skip=db.realSkip or {}}
        db.realPlans[key]=prefs
    else
        prefs.choices=prefs.choices or {}
        prefs.skip=prefs.skip or {}
    end
    db.realChoices,db.realSkip=nil,nil
    return prefs
end

function G.realsPlan()
    local prefs=G.realPreferences()
    local items,order,other=G.items,G.profile.order,G.profile.swap or {}
    local plan={wallet=balance(REAL),cost=0,remaining=0,rows={},options={}}
    for _,primary in ipairs(order) do
        local alt=other[primary]
        local saved=prefs.choices[primary]
        local id=(alt and (saved==alt or (not saved and not G.owned(primary) and G.owned(alt)))) and alt or primary
        local cost,owned=price(items[id]),G.owned(id)
        local included=not prefs.skip[primary]
        if included then
            plan.cost=plan.cost+cost
            if not owned then plan.remaining=plan.remaining+cost end
        end
        local row={id=id,cost=cost,owned=owned,primary=primary,selected=true,included=included}
        local list=included and plan.rows or plan.options
        list[#list+1]=row
        if included and not owned and not plan.next then plan.next=row end
        if alt then
            local swap=id==alt and primary or alt
            plan.options[#plan.options+1]={id=swap,cost=price(items[swap]),primary=primary,swap=id}
        end
    end
    if plan.wallet then plan.short=math.max(0,plan.remaining-plan.wallet) end
    return plan
end
function G.editPlan(change)
    local key,prefs=change.primary,G.realPreferences()
    if change.swap then
        prefs.choices[key],prefs.skip[key]=change.id,nil
    else prefs.skip[key]=change.included or nil end
end
function G.realChoice(id)
    local plan=G.realsPlan()
    for _,list in ipairs({plan.rows,plan.options}) do
        for _,e in ipairs(list) do if e.id==id then return e end end
    end
end
function G.honorPlan()
    local items=G.items
    local plan={wallet=balance(HONOR),base=0,seals=0,marks={},rows={}}
    for _,id in ipairs(G.honorGear) do
        local i=items[id]
        local j=items[i.epic]
        local upgraded=G.owned(j.id)
        local owned=upgraded or G.owned(id)
        local bought=upgraded or G.count(j.seal,true)>0
        local cost,marks=price(i)
        if not owned then
            plan.base=plan.base+cost
            plan.marks[i.bg]=(plan.marks[i.bg] or 0)+marks
        end
        if not bought then plan.seals=plan.seals+price(j) end
        plan.rows[#plan.rows+1]={base=i,epic=j,owned=owned,upgraded=upgraded,bought=bought}
    end
    plan.total=plan.base+plan.seals
    if plan.wallet then plan.short=math.max(0,plan.total-plan.wallet) end
    return plan
end
function G.pvpBonus()
    local rare,epic,p=G.setCount("Premier"),G.setCount(G.horde and "Warlord" or "Field Marshal"),G.profile
    local effect=p.effect or (p.skill.." cooldown reduced by "..p.cooldown.."s")
    if rare>=4 or epic>=3 then
        return effect.."  •  "..(epic>=3 and (epic.." epic") or (rare.." blue")).." pieces equipped"
    end
    return p.skill.." bonus  •  Equip "..(4-rare).." more blue or "..(3-epic).." more epic "..(epic==2 and "piece" or "pieces")
end
function G.budget(cost,wallet,unit)
    if cost==0 then return "All paid" end
    if not wallet then return amount(cost).." "..unit.." in purchases  •  Balance unavailable" end
    local left=math.max(0,cost-wallet)
    return amount(wallet).." "..unit.." saved  •  "..amount(cost).." to spend  •  "..(left>0 and (amount(left).." to earn") or "Enough saved")
end

function G.vendorView(index,view,gear,add,group)
    local items=G.items
    if index==1 then
        local p=G.realsPlan()
        local v=view("Booty Bay",G.budget(p.remaining,p.wallet,"Reals"),
            "Pix Xizzix  •  Each eligible boss pays once a day. Check Pix for the weekly quest.")
        v.pin=G.pix
        group(v,"Buy order  •  "..amount(p.cost).." Reals total")
        if #p.rows==0 then add(v,"No planned purchases","Select a reward below to add it back.") end
        for _,e in ipairs(p.rows) do
            local i=items[e.id]
            local state=amount(e.cost).." Reals"
            if p.next==e then
                local short=p.wallet and e.cost-p.wallet
                state=short and (short>0 and (amount(short).." short") or "Buy now") or "Next"
            end
            local ranks=G.ranks(i)
            local row=gear(v,i.id,state,amount(e.cost).." Reals"..(ranks~="" and ("  •  "..ranks) or ""))
            if not e.owned and p.next~=e then row.state="" end
            row.current=p.next==e
        end
        if #p.options>0 then
            group(v,"Other choices  •  Excluded from total")
            for _,e in ipairs(p.options) do
                gear(v,e.id,nil,amount(e.cost).." Reals  •  "..(e.swap and ("Instead of "..items[e.swap].name) or "Removed from plan"))
            end
        end
        return v
    end
    local p=G.honorPlan()
    local upgrades=(index==3) or (index==2 and G.pvpVendorMode=="epic")
    local v=view(upgrades and ("Epic upgrades  •  "..G.profile.pvp) or G.profile.pvp,
        G.budget(upgrades and p.total or p.base,p.wallet,"Honor").."\n"..G.pvpBonus(),
        upgrades and (amount(p.base).." for missing blue armor + "..amount(p.seals).." for seals. Each seal upgrades one matching blue piece.")
            or "Blue and epic pieces count separately. Switch to Epic upgrades above to check seals and rank costs.")
    v.pin=G.hall
    v.modes={
        {label="Blue set  •  "..amount(p.base).." Honor",active=not upgrades,run=function() G.pvpVendorMode="blue" G.render(true) end},
        {label="Epic upgrades  •  "..amount(p.total).." Honor",active=upgrades,run=function() G.pvpVendorMode="epic" G.render(true) end},
    }
    if upgrades then table.sort(p.rows,cmpEpic)
    else group(v,"Set pieces  •  "..G.setCount("Premier").." of 6 equipped") end
    local lastRank
    for n,r in ipairs(p.rows) do
        if not upgrades and n==7 then group(v,"Wrist and waist  •  No set bonus") end
        if upgrades then
            if lastRank~=r.epic.rank then
                lastRank=r.epic.rank
                group(v,"Rank "..lastRank)
            end
            local row=gear(v,r.epic.id,nil,"Seal  •  "..amount(price(r.epic)).." Honor")
            if not r.upgraded then
                row.sub=row.sub.."  •  "..(r.owned and "Base owned" or "Need "..r.base.name)
                if r.bought then row.state="Seal owned" end
            end
        else
            local cost,marks=price(r.base)
            local state=not r.owned and p.wallet and p.wallet>=cost and G.count(r.base.bg)>=marks and "Buy now" or nil
            local text=r.upgraded and "Upgraded" or r.owned and (r.bought and "Upgrade seal owned" or G.vendorCost(r.epic)) or G.vendorCost(r.base)
            gear(v,r.upgraded and r.epic.id or r.base.id,state,text)
        end
    end
    if not upgrades then
        local rem={}
        for _,id in ipairs({20559,20560,20558,274895}) do
            local need=(p.marks[id] or 0)-G.count(id,true)
            if need>0 then rem[#rem+1]=need.." "..G.markNames[id] end
        end
        if #rem>0 then add(v,"Marks still needed",table.concat(rem,"  •  ")) end
        group(v,"Separate purchase")
        gear(v,G.insignia)
    end
    return v
end
