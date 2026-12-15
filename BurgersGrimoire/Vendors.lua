local _,G=...
function G.loadVendors()
local items=G.items
local REAL,HONOR=3469,1792
local function balance(currency)
    local api=C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo
    local c=api and api(currency)
    local n=c and c.quantity
    if issecretvalue and issecretvalue(n) then return end
    if type(n)=="number" then return n end
end
local function amount(n)
    if n<1000 then return tostring(n) end
    return string.format("%d,%03d",math.floor(n/1000),n%1000)
end
-- Accept only the exact currency offer. Pix may also trade one ring for another.
-- A partial price while the vendor is loading must not replace a complete quote.
function G.readVendor()
    if not (GetMerchantNumItems and GetMerchantItemID and GetMerchantItemCostInfo and GetMerchantItemCostItem) then return end
    for row=1,GetMerchantNumItems() do
        local id=GetMerchantItemID(row)
        local i=items[id] or G.seals[id]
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
local function price(i)
    local entry=G.db.offers and G.db.offers[i.seal or i.id]
    return entry and entry.cost or i.reals or i.honor,entry and entry.marks or i.marks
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

-- Pick one cloak and one Undermine trinket. Count the alternatives only
-- when the player explicitly swaps one into the plan.
local order=G.profile.order or G.warrior and {272437,272415,272408,272403} or {272411,272406,272438,272393}
local other=G.profile.swap or G.warrior and {[272437]=272440,[272415]=272414,[272408]=272409} or {}
local notes={
    [272411]="Hit and spell power for raids.",[272406]="Raid hit without giving up a trinket slot.",
    [272438]="Spell power and a short burst of crit.",[272393]="Skip if you prefer your crafted belt or need a set bonus.",
    [272437]="Threat and an absorb. Pair with the Royal Seal.",[272440]="Defense and a block cooldown. Replaces the Assistant.",
    [272415]="Hit, armor and Stamina for tanking.",[272414]="More attack power, less protection.",
    [272408]="Hit for boss threat.",[272409]="Defense and Stamina for survival.",
    [272403]="Agility for avoidance. Check your Heroism bonus first."
}
if G.general then
    notes[272437]="Melee accuracy with a defensive cooldown."
    notes[272408]="Agility and hit."
    notes[272403]="Agility and Strength."
    notes[272439]="Healing and spell damage."
    notes[272407]="Healing and mana recovery."
    notes[272414]="Attack power."
end
function G.realsPlan()
    local plan={wallet=balance(REAL),cost=0,remaining=0,rows={},options={}}
    for _,primary in ipairs(order) do
        local alt=other[primary]
        local saved=G.db.realChoices and G.db.realChoices[primary]
        local id=primary
        if alt and (saved==alt or (not saved and not G.owned(primary) and G.owned(alt))) then id=alt end
        local i=items[id]
        local cost=price(i)
        local included=not (G.db.realSkip and G.db.realSkip[primary])
        local owned=G.owned(id)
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
    local key=change.primary
    G.db.realSkip=G.db.realSkip or {}
    if change.swap then
        G.db.realChoices=G.db.realChoices or {}
        G.db.realChoices[key]=change.id
        G.db.realSkip[key]=nil
    else
        G.db.realSkip[key]=change.included or nil
    end
end
function G.purchaseNote(id) return notes[id] end
function G.realChoice(id)
    local plan=G.realsPlan()
    for _,list in ipairs({plan.rows,plan.options}) do
        for _,entry in ipairs(list) do if entry.id==id then return entry end end
    end
end
function G.honorPlan()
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
    local rare,epic=G.setCount("Premier"),G.setCount("Field Marshal")
    local effect=G.profile.effect or G.profile.skill.." cooldown reduced by "..G.profile.cooldown.."s"
    if rare>=4 or epic>=3 then
        return effect.."  •  "..(epic>=3 and epic.." epic" or rare.." blue").." pieces equipped"
    end
    return G.profile.skill.." bonus  •  Equip "..(4-rare).." more blue or "..(3-epic).." more epic "..(epic==2 and "piece" or "pieces")
end
function G.budget(cost,wallet,unit)
    if cost==0 then return "All paid" end
    if not wallet then return amount(cost).." "..unit.." in purchases  •  Balance unavailable" end
    local left=math.max(0,cost-wallet)
    return amount(wallet).." "..unit.." saved  •  "..amount(cost).." to spend  •  "..(left>0 and amount(left).." to earn" or "Enough saved")
end
G.amount=amount

local function realsPage(view,gear,add,group)
    local p=G.realsPlan()
    local v=view("Booty Bay",G.budget(p.remaining,p.wallet,"Reals"),
        "Pix Xizzix  •  Each eligible boss pays once a day. Check Pix for the weekly quest.")
    v.pin=G.pix
    group(v,"Buy order  •  "..amount(p.cost).." Reals total")
    if #p.rows==0 then add(v,"No planned purchases","Select a reward below to add it back.") end
    for _,entry in ipairs(p.rows) do
        local i=items[entry.id]
        local state=amount(entry.cost).." Reals"
        if p.next==entry then
            local short=p.wallet and entry.cost-p.wallet
            state=short and (short>0 and amount(short).." short" or "Buy now") or "Next"
        end
        local row=gear(v,i.id,state,amount(entry.cost).." Reals  •  "..G.ranks(i))
        if not entry.owned and p.next~=entry then row.state="" end
        row.current=p.next==entry
    end
    if #p.options>0 then
        group(v,"Other choices  •  Excluded from total")
        for _,entry in ipairs(p.options) do
            local reason=entry.swap and "Instead of "..items[entry.swap].name or "Removed from plan"
            gear(v,entry.id,nil,amount(entry.cost).." Reals  •  "..reason)
        end
    end
    return v
end

function G.vendorView(index,view,gear,add,group)
    if index==1 then return realsPage(view,gear,add,group) end
    local p=G.honorPlan()
    local upgrades=index==3
    local v=view(upgrades and "Epic upgrades" or G.profile.pvp)
    v.pin=G.hall
    v.summary=G.budget(upgrades and p.total or p.base,p.wallet,"Honor").."\n"..G.pvpBonus()
    if upgrades then
        v.foot=amount(p.base).." for missing armor + "..amount(p.seals).." for seals. Each seal upgrades one matching blue piece."
        table.sort(p.rows,function(a,b)
            if a.epic.rank~=b.epic.rank then return a.epic.rank<b.epic.rank end
            return a.epic.id<b.epic.id
        end)
    else
        v.foot="Blue and epic pieces count separately. Keep your bonus when you switch."
    end
    for n,r in ipairs(p.rows) do
        if not upgrades and n==7 then group(v,"Wrist and waist  •  No set bonus") end
        if upgrades then
            local row=gear(v,r.epic.id,nil,G.vendorCost(r.epic))
            if not r.upgraded then
                row.sub=row.sub.."  •  "..(r.owned and "Base owned" or "Need "..r.base.name)
                if r.bought then row.state="Seal owned" end
            end
        else
            local cost,marks=price(r.base)
            local state
            if not r.owned and p.wallet and p.wallet>=cost and G.count(r.base.bg)>=marks then state="Buy now" end
            local text=G.vendorCost(r.base)
            if r.upgraded then text="Upgraded"
            elseif r.owned then text=r.bought and "Upgrade seal owned" or G.vendorCost(r.epic) end
            gear(v,r.upgraded and r.epic.id or r.base.id,state,text)
        end
    end
    if not upgrades then
        local remaining={}
        for _,id in ipairs({20559,20560,20558,274895}) do
            local need=(p.marks[id] or 0)-G.count(id,true)
            if need>0 then remaining[#remaining+1]=need.." "..G.markNames[id] end
        end
        if #remaining>0 then add(v,"Marks still needed",table.concat(remaining,"  •  ")) end
        add(v,"Armor and epic upgrades",G.budget(p.total,p.wallet,"Honor"),"View upgrades").to={8,3}
        group(v,"Separate purchase")
        gear(v,G.insignia)
    end
    return v
end
end
