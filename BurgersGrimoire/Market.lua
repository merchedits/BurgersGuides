local _,G=...

local artisanTemplates={
    C={"Tailoring 300",{{14048,22},{14341,8},{14342,3},{274030,5}},{{14048,16},{14341,8},{14342,2},{274030,3}}},
    L={"Leatherworking 300",{{14341,8},{15407,4},{248825,24},{274030,5}},{{14341,8},{15407,2},{248825,18},{274030,3}}},
    P={"Blacksmithing 300",{{12360,4},{18567,1},{251291,18},{274030,5}},{{12360,2},{18567,1},{251291,12},{274030,3}}},
}
local coreMats={16006,16203,13423,11371,14342,12810,15407,14344,20520,13512,7076,12360,274030,9061}
local gatherMats={[12662]="Demons • Binds on pickup",[12753]="Scholomance • Binds on pickup"}

local function mat(id)
    local i=G.items[id]
    if i then return i end
    i=G.add(id,G.reagents[id] or "Material","Craft or buy",nil,nil,true)
    i.material=true
    if gatherMats[id] then i.source,i.trade,i.gather=gatherMats[id],false,true end
    return i
end

function G.initMarket()
    for _,id in ipairs(coreMats) do mat(id) end
    G.recipes={}
    for id,data in pairs(G.patterns) do
        local item=G.items[id]
        if item then
            local parts={}
            for k=2,#data,2 do
                parts[#parts+1]={data[k],data[k+1]}
                mat(data[k])
            end
            G.recipes[id]={name=data[1],parts=parts}
            if not item.zone and id~=14152 and id~=249385 then
                item.source=data[1]..(item.trade and " or AH" or " • Binds on pickup")
            end
        end
    end
    local tmpl=artisanTemplates[G.profile.armor]
    if tmpl then
        for _,id in ipairs(G.artisan) do
            local parts=G.items[id].craftOffset==0 and tmpl[2] or tmpl[3]
            G.recipes[id]={name=tmpl[1],parts=parts}
            for _,pair in ipairs(parts) do mat(pair[1]) end
        end
    end
    G.supplies={
        [G.profile.exchange[1]]={{G.tier[1],1}},[G.profile.exchange[2]]={{G.tier[2],1},{G.tier[3],1}},
        [8921]={{16006,1},{16203,4},{13423,10}},[8947]={{11371,3},{14342,3},{12810,20},{15407,4}},
        [8950]={{14344,8},{20520,4}},[8994]={{13512,1}}
    }
end

local function api() return Auctionator and Auctionator.API and Auctionator.API.v1 end
function G.marketAvailable() local a=api() return a and a.GetAuctionPriceByItemID end
function G.watchMarket(cb)
    local a=api()
    if a and a.RegisterForDBUpdate and not pcall(a.RegisterForDBUpdate,"BurgersGrimoire",cb) then
        G.say("Reopen item details after a scan. Auctionator could not enable live updates.")
    end
end
function G.price(id,link)
    local a=api()
    if not (a and a.GetAuctionPriceByItemID) then return end
    local pf,af,key=a.GetAuctionPriceByItemID,a.GetAuctionAgeByItemID,id
    if link and a.GetAuctionPriceByItemLink then pf,af,key=a.GetAuctionPriceByItemLink,a.GetAuctionAgeByItemLink,link end
    local ok,p=pcall(pf,"BurgersGrimoire",key)
    if not ok then return nil,nil,true end
    if type(p)~="number" or p<=0 then return end
    if af then
        local valid,age=pcall(af,"BurgersGrimoire",key)
        if valid and type(age)=="number" and age>=0 then return p,age end
    end
    return p
end

-- Zero-allocation item-link field scan (fields 7=suffix, 13=numBonusIDs).
function G.hasVariant(id,link)
    if not link then return false end
    local pos=link:find("item:",1,true)
    if not pos then return true end
    local stop=link:find("|",pos,true) or (#link+1)
    pos=pos+5
    for field=1,13 do
        local colon=link:find(":",pos,true)
        local fin=(colon and colon<stop) and colon or stop
        if (field==7 or field==13) and fin>pos then
            local v=tonumber(link:sub(pos,fin-1))
            if v and v~=0 then return true end
        end
        if fin>=stop then break end
        pos=fin+1
    end
    if C_Item and C_Item.GetItemNameByID then
        local base,name=C_Item.GetItemNameByID(id),C_Item.GetItemNameByID(link)
        if issecretvalue and (issecretvalue(base) or issecretvalue(name)) then return true end
        if base and name then return base~=name end
        local i=G.items[id]
        return not (i and i.trade and not i.variant)
    end
    return false
end

function G.intactPrice(id,link)
    if not link or (G.items[id] and G.items[id].variant) or G.hasVariant(id,link) then
        return nil,nil,"Check exact AH variant"
    end
    local p,age,err=G.price(id,link)
    if err then return nil,nil,"Item price unavailable" end
    if not p then return nil,nil,"No scan price for this item" end
    local a=api()
    if a.IsAuctionDataExactByItemLink then
        local ok,exact=pcall(a.IsAuctionDataExactByItemLink,"BurgersGrimoire",link)
        if not ok or not exact then return nil,nil,"Check exact AH variant" end
    end
    if not age or age>=2 then return p,age,"Rescan item on AH" end
    return p,age
end

function G.money(c)
    if c>0 and c<100 then return "<1s" end
    local silver=math.floor((c+50)/100)
    local g,s=math.floor(silver/100),silver%100
    return g==0 and (s.."s") or (g.."g"..(s>0 and (" "..s.."s") or ""))
end
function G.age(age)
    if not age then return G.amber.."age unknown|r" end
    return age==0 and "today" or age>=2 and (G.amber..age.."d ago|r") or "1d ago"
end
function G.priceLine(id)
    if not G.marketAvailable() then return end
    local p,age,failed=G.price(id)
    if failed then return "Auctionator  •  Price unavailable. Check your scan." end
    if p then return "AH buy  "..G.money(p)..(age==0 and "" or "  •  "..G.age(age)) end
    return "Auctionator  •  Scan at the auction house"
end
function G.basket(parts,finished)
    local result,items={rows={},missing={},cost=0,unknown=0,old=false},G.items
    for _,part in ipairs(parts) do
        local id,qty=part[1],part[2]
        local item=items[id]
        local have=G.count(id,true)
        local done=finished or (id==14513 and G.db.pattern) or G.collected(item)=="Exchanged"
        local need=done and 0 or math.max(0,qty-have)
        local price,age,failed
        if not item.gather then price,age,failed=G.price(id) end
        if need>0 and item.gather then result.gather=true
        elseif need>0 then
            if failed then result.failed=true end
            result.missing[#result.missing+1]=id
            if price then
                result.cost=result.cost+need*price
                if not age or age>=2 then result.old=true end
            else result.unknown=result.unknown+1 end
        end
        result.rows[#result.rows+1]={id=id,have=have,qty=qty,need=need,price=price,age=age,failed=failed,done=done}
    end
    return result
end
function G.searchAH(ids)
    local a=api()
    if not (a and a.MultiSearchExact) then return "Enable or update Auctionator for Forever." end
    if not ((AuctionFrame and AuctionFrame:IsShown()) or (AuctionHouseFrame and AuctionHouseFrame:IsShown())) then
        return "Open the auction house first, then search again."
    end
    local names,waiting={},false
    for _,id in ipairs(ids) do
        local name=G.itemInfo(id)
        if not name then waiting=true
        elseif name:find('[;^"]') then return "Auctionator cannot search this name. Look it up individually."
        else names[#names+1]=name end
    end
    if waiting then return "Waiting for item names. Try again after they load." end
    if #names==0 then return "Nothing left to buy." end
    if not pcall(a.MultiSearchExact,"BurgersGrimoire",names) then
        return "Search failed. Reopen the auction house and try again."
    end
    G.pauseForAuction()
end
