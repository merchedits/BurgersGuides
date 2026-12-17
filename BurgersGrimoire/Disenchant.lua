local _,G=...

local bands={
    {15,10940,1,2,10938,1,2,nil,0},{20,10940,2,3,10939,1,2,10978,5},
    {25,10940,4,6,10998,1,2,10978,10,10939},{30,11083,1,2,11082,1,2,11084,5,10939},
    {35,11083,2,5,11134,1,2,11138,5},{40,11137,1,2,11135,1,2,11139,5},
    {45,11137,2,5,11174,1,2,11177,5},{50,11176,1,2,11175,1,2,11178,5},
    {55,11176,2,5,16202,1,2,14343,3},{60,16204,1,2,16203,1,2,14344,3},
    {99,16204,2,5,16203,2,3,14344,3}
}
local names={
    [10940]="Strange Dust",[11083]="Soul Dust",[11137]="Vision Dust",[11176]="Dream Dust",[16204]="Illusion Dust",
    [10938]="Lesser Magic Essence",[10939]="Greater Magic Essence",[10998]="Lesser Astral Essence",[11082]="Greater Astral Essence",
    [11134]="Lesser Mystic Essence",[11135]="Greater Mystic Essence",[11174]="Lesser Nether Essence",[11175]="Greater Nether Essence",
    [16202]="Lesser Eternal Essence",[16203]="Greater Eternal Essence",
    [10978]="Small Glimmering Shard",[11084]="Large Glimmering Shard",[11138]="Small Glowing Shard",[11139]="Large Glowing Shard",
    [11177]="Small Radiant Shard",[11178]="Large Radiant Shard",[14343]="Small Brilliant Shard",[14344]="Large Brilliant Shard",
    [20725]="Nexus Crystal"
}
local epicOut={{{11177,100,2,4}},{{11178,100,2,4}},{{14343,100,2,4}},{{20725,100,1,1}}}
local greenCache,rareCache,bandByLevel={[2]={},[4]={}},{[2]={},[4]={}},{}
do
    local bi=1
    for lvl=5,99 do while lvl>bands[bi][1] do bi=bi+1 end bandByLevel[lvl]=bi end
    for idx,b in ipairs(bands) do
        for _,cls in ipairs({2,4}) do
            local w=cls==2
            local m=b[9]==0 and 80 or 75
            local o=100-m-b[9]
            local d,e={b[2],w and o or m,b[3],b[4]},{w and b[10] or b[5],w and m or o,b[6],b[7]}
            local g=w and {e,d} or {d,e}
            if b[8] then g[3]={b[8],b[9],1,1} end
            greenCache[cls][idx]=g
            if b[1]>20 then rareCache[cls][idx]={{b[8],100,1,1}}
            else
                local rd,re={b[2],d[2],b[3]+1,b[4]+1},{e[1],e[2],2,3}
                local r=w and {re,rd} or {rd,re}
                if b[8] then r[3]={b[8],b[9],1,1} end
                rareCache[cls][idx]=r
            end
        end
    end
end

function G.deOutcomes(quality,level,class)
    if (class~=2 and class~=4) or type(level)~="number" or level<5 or level>99 then return end
    if quality==4 then return level>=40 and epicOut[level>=56 and 4 or level<=45 and 1 or level<=50 and 2 or 3] or nil end
    local idx=bandByLevel[level]
    return quality==2 and greenCache[class][idx] or quality==3 and rareCache[class][idx] or nil
end

local function secret(v) return issecretvalue and issecretvalue(v) end
local function context(t,id)
    local info=t.GetProcessingTooltipInfo and t:GetProcessingTooltipInfo()
    if secret(info) then return end
    if not info and t.GetPrimaryTooltipInfo then info=t:GetPrimaryTooltipInfo() end
    if secret(info) or not info or secret(info.getterName) then return end
    local kind,args=info.getterName,info.getterArgs
    if kind=="GetInventoryItem" then
        if secret(args) or not args or secret(args[1]) or args[1]~="player" or secret(args[2])
            or type(args[2])~="number" or args[2]<1 then return "skip" end
        if args[2]<=19 then return kind,true end
        if args[2]>=40 and args[2]<=67 then return "GetBankItem" end
        return "skip"
    end
    if kind~="GetBagItem" then return kind end
    if secret(args) or not args or secret(args[1]) or secret(args[2])
        or type(args[1])~="number" or type(args[2])~="number"
        or not (C_Container and C_Container.GetContainerItemInfo) then return kind end
    local item=C_Container.GetContainerItemInfo(args[1],args[2])
    if secret(item) or not item or secret(item.itemID) or item.itemID~=id
        or secret(item.isLocked) or item.isLocked or secret(item.isBound) or secret(item.hyperlink) then return kind end
    return kind,item.isBound,item.hyperlink
end
local function net(p) return math.floor(p*.95+.5) end
local function canAuction(bind,bound,link)
    if bound or bind==1 or bind==7 or bind==8 or bind==9 then return false end
    if bind~=0 and bind~=2 and bind~=3 then return nil end
    if link and C_Item and C_Item.IsItemBindToAccountUntilEquip then
        local acc=C_Item.IsItemBindToAccountUntilEquip(link)
        if secret(acc) then return nil end
        if acc then return false end
    end
    return true
end
local function fmtVal(lbl,text,winner) return (lbl==winner and G.green or G.grey)..lbl.." "..(text or "?").."|r" end
local excluded={INVTYPE_BODY=true,INVTYPE_TABARD=true,INVTYPE_BAG=true,INVTYPE_QUIVER=true,[""]=true}
local raidZones={["Hyjal Summit"]=true,["Onyxia's Lair"]=true,["Barrow Deeps"]=true}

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
    local equipped=kind=="GetInventoryItem" or (not kind and G.isWorn(id))
    local priority=G.keepGear(i)
    local protected=priority or equipped or (not i and G.set[id]) or (enchant and enchant>0) or quality==4
    local market=G.db.prices and G.marketAvailable()
    local total,oldest,unknownAge,missing,failed=0,0,false,false,false
    local d1,d2,d3
    for n=1,#out do
        local res=out[n]
        local mat,chance,low,high=res[1],res[2],res[3],res[4]
        local p
        if market then
            local age,err
            p,age,err=G.price(mat)
            if err then failed=true end
            if not p then missing=true
            elseif not age then unknownAge=true
            elseif age>oldest then oldest=age end
            if p then total=total+p*chance*(low+high)/200 end
        end
        if n==1 or detail then
            local qty=low~=high and (low.."-"..high.." ") or (low>1 and (low.." ") or "")
            local odds=chance<100 and (chance.."%  ") or ""
            local label=names[mat] or (G.items[mat] and G.items[mat].name) or ("Item "..mat)
            local s=G.grey..odds..qty..label..(detail and p and ("   "..G.money(p)) or "").."|r"
            if n==1 then d1=s elseif n==2 then d2=s else d3=s end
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
    local winner,warning
    if not market then if G.db.prices then warning="Enable Auctionator" end
    elseif failed or not avg or unknownAge or oldest>=2 then warning="Rescan at the AH"
    elseif kind=="GetBagItem" and bound==nil then warning="Check item in bags"
    elseif itemWarning then warning=itemWarning
    elseif auctionable==nil or (auctionable and bound==nil) then warning="Check binding in bags"
    elseif intact and intact>=avg and intact>vendor then winner="AH net"
    elseif vendor>=avg then winner="Vendor"
    else winner="DE avg" end

    local sAvg,sVen,sInt=avg and G.money(avg),G.money(vendor),intact and G.money(intact)
    local reason
    if protected then
        winner=nil
        if priority then if not G.db.tips or #lines==0 then reason="Keep" end
        elseif equipped then reason="Equipped"
        elseif enchant and enchant>0 then reason="Enchanted"
        elseif quality==4 then reason="Epic"
        else reason="Set piece" end
    elseif winner then
        local hi=winner=="AH net" and sInt or winner=="Vendor" and sVen or sAvg
        if (sAvg==hi and 1 or 0)+(sVen==hi and 1 or 0)+(sInt==hi and 1 or 0)>1 then winner,reason=nil,"Similar value" end
    end
    if reason then lines[#lines+1]=(protected and G.green or G.grey)..reason.."|r" end
    if market then
        local row=fmtVal("DE avg",sAvg,winner).."   "..fmtVal("Vendor",sVen,winner)
        if intact then row=row.."   "..fmtVal(bound==nil and "AH if unbound" or "AH net",sInt,winner) end
        lines[#lines+1]=row
    end
    if d1 then lines[#lines+1]=(not market and G.gold.."DE  |r" or "")..d1 end
    if d2 then lines[#lines+1]=d2 end
    if d3 then lines[#lines+1]=d3 end
    if warning then lines[#lines+1]=G.amber..warning.."|r" end
    if detail and market and avg and not unknownAge then
        lines[#lines+1]=G.grey.."Oldest price  "..G.age(math.max(oldest,itemAge or 0)).."|r"
    end
    if (i and raidZones[i.zone]) or (not i and quality==4 and level>=56) then
        lines[#lines+1]=G.amber.."Raid drops may yield Malleable Essence of Nature.|r"
    end
end
