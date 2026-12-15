local _,G=...
function G.loadMarket()
local function mat(id,name)
    G.add(id,name,"Craft or buy",nil,nil,true).material=true
end
mat(16006,"Delicate Arcanite Converter")
mat(16203,"Greater Eternal Essence")
mat(13423,"Stonescale Oil")
mat(11371,"Dark Iron Bar")
mat(14342,"Mooncloth")
mat(12810,"Enchanted Leather")
mat(15407,"Cured Rugged Hide")
mat(14344,"Large Brilliant Shard")
mat(20520,"Dark Rune")
mat(13512,"Flask of Supreme Power")
mat(7076,"Essence of Earth")
mat(12360,"Arcanite Bar")
mat(274030,"Malleable Essence of Nature")
if G.general then
    G.recipes={}
    if G.items[14152] then
        G.add(14513,"Pattern: Robe of the Archmage","Lower Blackrock Spire or AH",nil,nil,true).pattern=true
    end
    for id,data in pairs(G.patterns) do
        local item=G.items[id]
        if item then
            G.recipes[id]={name=data[1],parts=data[2]}
            if not item.zone then item.source=data[1]..(item.trade and " or AH" or " • Binds on pickup") end
            for _,part in ipairs(data[2]) do
                local matID=part[1]
                if not G.items[matID] then mat(matID,G.reagents[matID]) end
            end
        end
    end
elseif G.warrior then
    mat(8146,"Wicked Claw")
    mat(12359,"Thorium Bar")
    mat(12361,"Blue Sapphire")
    mat(12800,"Azerothian Diamond")
    mat(12655,"Enchanted Thorium Bar")
    mat(12799,"Large Opal")
    mat(12753,"Skin of Shadow")
    mat(12808,"Essence of Undeath")
    mat(15417,"Devilsaur Leather")
    mat(18567,"Elemental Flux")
    mat(251291,"Heavy Thorium Bar")
    G.recipes={
        [12640]={name="Blacksmithing 300",parts={{8146,40},{12359,80},{12360,12},{12361,10},{12800,4}}},
        [12639]={name="Blacksmithing 300",parts={{7076,10},{12360,15},{12361,4},{12655,20},{12799,4}}},
        [22384]={name="Blacksmithing 300",parts={{11371,10},{12360,15},{12753,2},{12808,20},{15417,10},{20520,20}}}
    }
    for _,id in ipairs(G.artisan) do
        local legs=id==273948
        G.recipes[id]={name="Blacksmithing 300",parts={{12360,legs and 4 or 2},{18567,1},{251291,legs and 18 or 12},{274030,legs and 5 or 3}}}
    end
else
    mat(14048,"Bolt of Runecloth")
    mat(7078,"Essence of Fire")
    mat(7080,"Essence of Water")
    mat(7082,"Essence of Air")
    mat(14341,"Rune Thread")
    mat(249431,"Viridian Dye")
    mat(2604,"Red Dye")
    mat(4339,"Bolt of Mageweave")
    mat(7910,"Star Ruby")
    mat(8170,"Rugged Leather")
    mat(8343,"Heavy Silken Thread")
    mat(9210,"Ghost Dye")
    mat(11291,"Star Wood")
    mat(12364,"Huge Emerald")
    mat(12803,"Living Essence")
    mat(12809,"Guardian Stone")
    mat(13926,"Golden Pearl")
    mat(14227,"Ironweb Spider Silk")
    mat(16204,"Illusion Dust")
    mat(20725,"Nexus Crystal")
    G.recipes={
        [10009]={name="Tailoring 180",parts={{2604,2},{4339,3},{8343,1}}},
        [10033]={name="Tailoring 200",parts={{2604,2},{4339,4},{8343,2}}},
        [13863]={name="Tailoring 230",parts={{8170,4},{14048,4},{14341,1}}},
        [13865]={name="Tailoring 240",parts={{14048,6},{14227,2},{14341,1}}},
        [13867]={name="Tailoring 260",parts={{8170,4},{14048,7},{14227,2},{14341,1}}},
        [14146]={name="Tailoring 295",parts={{9210,8},{12364,4},{12810,6},{13926,4},{14048,10},{14341,2},{14342,8},{249431,10}}},
        [14152]={name="Tailoring 295",parts={{7076,8},{7078,8},{7080,8},{7082,8},{14048,12},{14341,2},{249431,10}}},
        [18405]={name="Tailoring 295",parts={{7078,10},{7080,10},{9210,8},{14048,16},{14341,6},{14342,8},{14344,4},{249431,10}}},
        [18408]={name="Tailoring 280",parts={{7078,10},{7910,2},{14048,12},{14341,2}}},
        [19050]={name="Tailoring 290",parts={{7076,5},{12803,5},{14227,2},{14342,5}}},
        [19059]={name="Tailoring 290",parts={{12809,2},{14227,2},{14342,5}}},
        [254123]={name="Tailoring 250",parts={{14048,5},{14227,1},{14341,1}}},
        [254129]={name="Tailoring 255",parts={{8170,2},{9210,2},{14048,4},{14227,1},{14341,1}}},
        [22383]={name="Blacksmithing 300",parts={{12360,12},{12810,4},{13512,2},{20725,2}}},
        [249385]={name="Enchanting 275",parts={{11291,1},{14344,2},{16203,1},{16204,3}}},
    }
    for _,id in ipairs(G.artisan) do
        local pants=id==273904
        G.recipes[id]={name="Tailoring 300",parts={{14048,pants and 22 or 16},{14341,8},{14342,pants and 3 or 2},{274030,pants and 5 or 3}}}
    end
end
mat(9061,"Goblin Rocket Fuel")
for id,source in pairs({[12662]="Demons • Binds on pickup",[12753]="Scholomance • Binds on pickup"}) do
    local i=G.items[id]
    if i then i.source,i.trade,i.gather=source,false,true end
end
-- Quest hand-ins stay separate. Never quote an entire stage as one purchase.
G.supplies={
    [G.profile.exchange[1]]={{G.tier[1],1}},[G.profile.exchange[2]]={{G.tier[2],1},{G.tier[3],1}},
    [8921]={{16006,1},{16203,4},{13423,10}},
    [8947]={{11371,3},{14342,3},{12810,20},{15407,4}},
    [8950]={{14344,8},{20520,4}},[8994]={{13512,1}}
}
local function api()
    return Auctionator and Auctionator.API and Auctionator.API.v1
end
function G.marketAvailable()
    local a=api()
    return a and a.GetAuctionPriceByItemID
end
function G.watchMarket(callback)
    local a=api()
    if a and a.RegisterForDBUpdate and not pcall(a.RegisterForDBUpdate,"BurgersGrimoire",callback) then
        G.say("Reopen item details after a scan. Auctionator could not enable live updates.")
    end
end
function G.price(id,link)
    local a=api()
    if not G.marketAvailable() then return end
    local priceFn,ageFn,key=a.GetAuctionPriceByItemID,a.GetAuctionAgeByItemID,id
    if link and a.GetAuctionPriceByItemLink then
        priceFn,ageFn,key=a.GetAuctionPriceByItemLink,a.GetAuctionAgeByItemLink,link
    end
    local ok,p=pcall(priceFn,"BurgersGrimoire",key)
    if not ok then return nil,nil,true end
    if type(p)~="number" or p<=0 then return end
    if ageFn then
        local valid,age=pcall(ageFn,"BurgersGrimoire",key)
        if valid and type(age)=="number" and age>=0 then return p,age end
    end
    return p
end
-- Forever uses bonus IDs instead of the old suffix field. Even an "exact"
-- Auctionator result can describe the base item while the name is loading.
function G.hasVariant(id,link)
    if not link then return false end
    local fields=link:match("item:([^|]+)")
    if not fields then return true end
    local n=0
    for value in (fields..":"):gmatch("([^:]*):") do
        n=n+1
        if (n==7 or n==13) and value~="" and tonumber(value)~=0 then return true end
        if n==13 then break end
    end
    if C_Item and C_Item.GetItemNameByID then
        local base,name=C_Item.GetItemNameByID(id),C_Item.GetItemNameByID(link)
        if issecretvalue and (issecretvalue(base) or issecretvalue(name)) then return true end
        if base and name then return base~=name end
        -- Only trust a known fixed-stat trade item when names haven't loaded.
        -- Bonus and suffix fields above always take precedence.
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
-- Compare full copper values. Round only for display, carrying 100s into 1g.
function G.money(c)
    if c>0 and c<100 then return "<1s" end
    local silver=math.floor((c+50)/100)
    local g,s=math.floor(silver/100),silver%100
    if g==0 then return s.."s" end
    return g.."g"..(s>0 and " "..s.."s" or "")
end
function G.age(age)
    if not age then return G.amber.."age unknown|r" end
    if age==0 then return "today" end
    return age>=2 and G.amber..age.."d ago|r" or "1d ago"
end
function G.priceLine(id)
    if not G.marketAvailable() then return end
    local p,age,failed=G.price(id)
    if failed then return "Auctionator  •  Price unavailable. Check your scan." end
    if p then return "AH buy  "..G.money(p)..(age==0 and "" or "  •  "..G.age(age)) end
    return "Auctionator  •  Scan at the auction house"
end
function G.basket(parts,finished)
    local result={rows={},missing={},cost=0,unknown=0,old=false}
    local function include(part)
        local id,qty=unpack(part)
        local have=G.count(id,true)
        local done=finished or (id==14513 and G.db.pattern) or G.collected(G.items[id])=="Exchanged"
        local need=done and 0 or math.max(0,qty-have)
        local gather=G.items[id].gather
        local price,age,failed
        if not gather then price,age,failed=G.price(id) end
        if need>0 and gather then
            result.gather=true
        elseif need>0 then
            if failed then result.failed=true end
            table.insert(result.missing,id)
            if price then
                result.cost=result.cost+need*price
                if not age or age>=2 then result.old=true end
            else result.unknown=result.unknown+1 end
        end
        table.insert(result.rows,{id=id,have=have,qty=qty,need=need,price=price,age=age,failed=failed,done=done})
    end
    for _,part in ipairs(parts) do include(part) end
    return result
end
function G.searchAH(ids)
    local a=api()
    if not a or not a.MultiSearchExact then return "Enable or update Auctionator for Forever." end
    if not ((AuctionFrame and AuctionFrame:IsShown()) or (AuctionHouseFrame and AuctionHouseFrame:IsShown())) then
        return "Open the auction house first, then search again."
    end
    local names,waiting={},false
    for _,id in ipairs(ids) do
        local name=G.itemInfo(id)
        if not name then waiting=true
        elseif name:find('[;^"]') then return "Auctionator cannot search this name. Look it up individually."
        else table.insert(names,name) end
    end
    if waiting then return "Waiting for item names. Try again after they load." end
    if #names==0 then return "Nothing left to buy." end
    local ok=pcall(a.MultiSearchExact,"BurgersGrimoire",names)
    if not ok then
        return "Search failed. Reopen the auction house and try again."
    end
    G.pauseForAuction()
end
end
