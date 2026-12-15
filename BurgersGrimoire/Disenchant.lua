local _,G=...
-- Forever brackets by *item* level. See Read me for sources and exceptions.
-- Highest level, dust, min/max, essence, min/max, shard, shard %, weapon override.
local bands={
    {15,10940,1,2,10938,1,2,nil,0},
    {20,10940,2,3,10939,1,2,10978,5},
    {25,10940,4,6,10998,1,2,10978,10,10939},
    {30,11083,1,2,11082,1,2,11084,5,10939},
    {35,11083,2,5,11134,1,2,11138,5},
    {40,11137,1,2,11135,1,2,11139,5},
    {45,11137,2,5,11174,1,2,11177,5},
    {50,11176,1,2,11175,1,2,11178,5},
    {55,11176,2,5,16202,1,2,14343,3},
    {60,16204,1,2,16203,1,2,14344,3},
    {99,16204,2,5,16203,2,3,14344,3}
}
local names={
    [10940]="Strange Dust",[11083]="Soul Dust",[11137]="Vision Dust",[11176]="Dream Dust",
    [10938]="Lesser Magic Essence",[10939]="Greater Magic Essence",
    [10998]="Lesser Astral Essence",[11082]="Greater Astral Essence",
    [11134]="Lesser Mystic Essence",[11135]="Greater Mystic Essence",
    [11174]="Lesser Nether Essence",[11175]="Greater Nether Essence",[16202]="Lesser Eternal Essence",
    [10978]="Small Glimmering Shard",[11084]="Large Glimmering Shard",
    [11138]="Small Glowing Shard",[11139]="Large Glowing Shard",
    [11177]="Small Radiant Shard",[11178]="Large Radiant Shard",[14343]="Small Brilliant Shard"
}
-- Each entry is one alternative, never a bundle. Most likely result first.
function G.deOutcomes(quality,level,class)
    if (class~=2 and class~=4) or type(level)~="number" or level<5 or level>99 then return end
    if quality==4 then
        if level<40 then return end
        if level>=56 then return {{20725,100,1,1}} end
        return {{level<=45 and 11177 or level<=50 and 11178 or 14343,100,2,4}}
    end
    if quality~=2 and quality~=3 then return end
    for _,b in ipairs(bands) do
        if level<=b[1] then
            if quality==3 and level>20 then return {{b[8],100,1,1}} end
            local weapon=class==2
            local main=b[9]==0 and 80 or 75
            local other=100-main-b[9]
            local dust={b[2],weapon and other or main,b[3],b[4]}
            local essence={weapon and b[10] or b[5],weapon and main or other,b[6],b[7]}
            if quality==3 then
                dust[3],dust[4],essence[3],essence[4]=b[3]+1,b[4]+1,2,3
            end
            local out=weapon and {essence,dust} or {dust,essence}
            if b[8] then out[3]={b[8],b[9],1,1} end
            return out
        end
    end
end

local function secret(v) return issecretvalue and issecretvalue(v) end
local function context(t,id)
    local info=t.GetProcessingTooltipInfo and t:GetProcessingTooltipInfo()
    if secret(info) then return end
    if not info and t.GetPrimaryTooltipInfo then info=t:GetPrimaryTooltipInfo() end
    if secret(info) or not info or secret(info.getterName) then return end
    local kind=info.getterName
    local args=info.getterArgs
    if kind=="GetInventoryItem" then
        if secret(args) or not args or secret(args[1]) or args[1]~="player" or secret(args[2])
            or type(args[2])~="number" or args[2]<1 or args[2]>19 then return "skip" end
        return kind,true
    end
    if kind~="GetBagItem" then return kind end
    if secret(args) or not args or secret(args[1]) or secret(args[2])
        or not C_Container or not C_Container.GetContainerItemInfo then return kind end
    local item=C_Container.GetContainerItemInfo(args[1],args[2])
    if secret(item) or not item or secret(item.itemID) or item.itemID~=id
        or secret(item.isLocked) or item.isLocked or secret(item.isBound) or secret(item.hyperlink) then return kind end
    return kind,item.isBound,item.hyperlink
end
local function net(price) return math.floor(price*.95+.5) end
-- Only none, bind-on-equip and bind-on-use can go to the AH. An
-- indeterminate binding must never produce a confident sale or DE verdict.
local function canAuction(bind,bound,link)
    if bound or bind==1 or bind==7 or bind==8 or bind==9 then return false end
    if bind~=0 and bind~=2 and bind~=3 then return nil end
    if link and C_Item and C_Item.IsItemBindToAccountUntilEquip then
        local account=C_Item.IsItemBindToAccountUntilEquip(link)
        if secret(account) then return nil end
        if account then return false end
    end
    return true
end
local function worn(id)
    for slot=1,19 do
        local equipped=G.worn(slot)
        if not secret(equipped) and equipped==id then return true end
    end
end
local excluded={INVTYPE_BODY=true,INVTYPE_TABARD=true,INVTYPE_BAG=true,INVTYPE_QUIVER=true,[""]=true}

function G.addDisenchant(lines,t,id,link,detail)
    local i=G.items[id]
    if i and (i.material or i.token==id or i.vendor) then return end
    local kind,bound,bagLink=context(t,id)
    if kind=="skip" or kind=="GetMerchantItem" or kind=="GetBuybackItem" then return end
    if bagLink and G.parse(bagLink)==id then link=bagLink end
    local _,_,quality,level,_,_,_,stack,slot,_,vendor,class,sub,bind=G.itemInfo(link or id)
    if secret(bind) or not slot or excluded[slot] or not vendor or vendor<=0 or bind==4 or (stack and stack>1)
        or (class==2 and (sub==16 or sub==20)) or (class==4 and sub==5) then return end
    local detailed=C_Item and C_Item.GetDetailedItemLevelInfo or GetDetailedItemLevelInfo
    if detailed and link then
        local actual=detailed(link)
        if not secret(actual) and actual and actual>0 then level=actual end
    end
    local out=G.deOutcomes(quality,level,class)
    if not out then return end
    local enchant=link and tonumber(link:match("item:%d+:(%d+)"))
    local equipped=kind=="GetInventoryItem" or (not kind and worn(id))
    local priority=G.keepGear(i)
    local protected=priority or equipped or (not i and G.set[id]) or (enchant and enchant>0) or quality==4
    local raid=i and (i.zone=="Hyjal Summit" or i.zone=="Onyxia's Lair" or i.zone=="Barrow Deeps")
    local market=G.db.prices and G.marketAvailable()
    local total,oldest,unknownAge,missing,failed=0,0,false,false,false
    local function quote(key)
        if not market then return end
        local p,age,err=G.price(key)
        if err then failed=true end
        if not p then missing=true
        elseif not age then unknownAge=true
        else oldest=math.max(oldest,age) end
        return p
    end
    local drops={}
    for n,result in ipairs(out) do
        local mat,chance,low,high=unpack(result)
        local p=quote(mat)
        if p then total=total+p*chance*(low+high)/200 end
        if n==1 or detail then
            local qty=low~=high and low.."-"..high.." " or low>1 and low.." " or ""
            local odds=chance<100 and chance.."%  " or ""
            local label=names[mat] or G.items[mat].name
            local cost=detail and p and "   "..G.money(p) or ""
            drops[#drops+1]=G.grey..odds..qty..label..cost.."|r"
        end
    end
    local avg=market and not missing and net(total)
    local intact,itemAge,itemWarning
    local auctionable=canAuction(bind,bound,link)
    if market and auctionable then
        local p
        p,itemAge,itemWarning=G.intactPrice(id,link)
        if p then intact=net(p) end
    end

    -- A payout is only actionable on an unprotected item with reliable quotes.
    local winner,warning
    if not market then
        if G.db.prices then warning="Enable Auctionator" end
    elseif failed or not avg or unknownAge or oldest>=2 then warning="Rescan at the AH"
    elseif kind=="GetBagItem" and bound==nil then warning="Check item in bags"
    elseif itemWarning then warning=itemWarning
    elseif auctionable==nil or (auctionable and bound==nil) then warning="Check binding in bags"
    else
        if intact and intact>=avg and intact>vendor then winner="AH net"
        elseif vendor>=avg then winner="Vendor"
        else winner="DE avg" end
    end
    local reason
    if protected then
        winner=nil
        if priority then
            if not G.db.tips or #lines==0 then reason="Keep" end
        elseif equipped then reason="Equipped"
        elseif enchant and enchant>0 then reason="Enchanted"
        elseif quality==4 then reason="Epic"
        else reason="Set piece" end
    elseif winner then
        local highest=math.max(avg,vendor,intact or 0)
        local ties=0
        for _,p in ipairs({avg,vendor,intact}) do
            if G.money(p)==G.money(highest) then ties=ties+1 end
        end
        if ties>1 then winner=nil reason="Similar value" end
    end
    local function value(label,price)
        local text=label.." "..(price and G.money(price) or "?")
        if label==winner then return G.green..text.."|r" end
        return G.grey..text.."|r"
    end
    if reason then lines[#lines+1]=(protected and G.green or G.grey)..reason.."|r" end
    if market then
        local values={value("DE avg",avg),value("Vendor",vendor)}
        if intact then values[3]=value(bound==nil and "AH if unbound" or "AH net",intact) end
        lines[#lines+1]=table.concat(values,"   ")
    end
    for n,line in ipairs(drops) do
        lines[#lines+1]=(not market and n==1 and G.gold.."DE  |r" or "")..line
    end
    if warning then lines[#lines+1]=G.amber..warning.."|r" end
    if detail and market and avg and not unknownAge then
        lines[#lines+1]=G.grey.."Oldest price  "..G.age(math.max(oldest,itemAge or 0)).."|r"
    end
    if raid or (not i and quality==4 and level>=56) then
        lines[#lines+1]=G.amber.."Raid drops may yield Malleable Essence of Nature.|r"
    end
end
