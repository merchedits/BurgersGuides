local _,G=...

local mux={1446,52.4,27.2,"Mux Manascrambler","Tanaris"}
local spire={1428,33,25.2,"Blackrock Mountain entrance","Burning Steppes"}
local strat={1423,27.1,10.7,"Stratholme main gate","Eastern Plaguelands"}
local west={1444,60.3,30.2,"Dire Maul West entrance","Feralas"}
local east={1444,64.8,30.2,"Dire Maul East entrance","Feralas"}
local north={1444,62.5,24.9,"Dire Maul North entrance","Feralas"}
local runs={
    ["Scholomance"]={1422,68.9,72.8,"Scholomance entrance","Western Plaguelands"},
    ["Stratholme Live"]=strat,
    ["Stratholme Undead"]={1423,43.5,19.4,"Stratholme service gate","Eastern Plaguelands"},
    ["Upper Blackrock Spire"]=spire,["Lower Blackrock Spire"]=spire,
    ["Blackrock Depths"]={1427,45.6,89.4,"Blackrock Mountain entrance","Searing Gorge"},
    ["Blackmaw Hold"]={1447,38.6,33.2,"Blackmaw Hold entrance","Azshara"},
    ["Onyxia's Lair"]={1445,52.3,76.1,"Onyxia's Lair entrance","Dustwallow Marsh"},
    ["Shaper's Terrace"]={1449,48.1,6.1,"Shaper's Terrace entrance","Un'Goro Crater"},
    ["The Drowned City"]={1434,21.5,27.7,"The Drowned City entrance","Stranglethorn Vale"},
    ["Dire Maul"]=west
}
local vendors={
    [2765]={2482,70.7,51.3,"Rhylin Stonethorn","Mount Hyjal"},
    [2819]={1452,52.8,40.4,"Nelanna Keeneye","Winterspring"},
    [529]={1423,71.8,50.3,"Quartermaster Miranda Breechlock","Light's Hope Chapel"},
    [576]={1448,65.7,2.8,"Meilosh","Felwood"},
    [730]={1416,39.4,81.6,"Thanthaldis Snowgleam","Alterac Mountains"},
    [509]={1417,46,45.2,"Samuel Hawke","Arathi Highlands"},
    [890]={1440,61.5,83.9,"Illiyana Moonblaze","Ashenvale"},
    [2798]={1413,65,34.6,"Creeg Bothunk","The Barrens"},
    [2799]={1413,63.4,58.7,"Bryanna Embreeze","The Barrens"},
    [729]={1416,62.8,59.6,"Jekyll Flandring","Alterac Mountains"},
    [510]={1417,73.6,29.8,"Rutherford Twing","Arathi Highlands"},
    [889]={1413,46.7,8.4,"Kelm Hargunth","The Barrens"}
}
local pix={1434,28.5,75.8,"Pix Xizzix","Booty Bay"}
local loren={2482,68.6,47.6,"Loren Ravenlock","Mount Hyjal"}
local dmNorth={[22149]=true,[22150]=true}
local destinations={
    [8922]=mux,[8923]=mux,[8921]=mux,[8924]=mux,[8925]={1428,36,56,"Magma Lord Bokk","Burning Steppes"},
    [8928]={1452,58,78,"Vi'el","Winterspring"},[8929]=strat,[8930]=strat,[8945]=runs["Stratholme Undead"],
    [8946]=strat,[8947]=strat,[8948]=north,[8949]=north,[8950]=west,[9015]=runs["Blackrock Depths"],
    [8960]=spire,[8961]=spire,[8962]={1451,48.6,76,"Hive'Regal hunt area","Silithus"},
    [8963]={1452,58.2,67.4,"Frostmaul hunt area","Winterspring"},[8964]={1423,76.5,69.3,"Tyr's Hand hunt area","Eastern Plaguelands"},
    [8965]={1424,13,82.4,"Purgation Isle hunt area","Hillsbrad Foothills"},[8966]=spire,[8967]=east,[8968]=strat,
    [8969]=runs.Scholomance,[8970]={1445,73.2,18.6,"Alcaz Island naga","Dustwallow Marsh"},[8994]=spire,[8995]=spire,[8996]=spire,
}
local readyPins={[8950]=north,[8925]=mux,[8928]=mux,[8970]=spire,[9015]=strat,[8945]=runs["Stratholme Undead"]}
G.entrance,G.vendors,G.loren,G.pix=runs,vendors,loren,pix

local function computePin(i)
    local s=i.source or ""
    if i.wrongSchool then return nil end
    if i.factionId then return vendors[i.factionId] end
    if i.rep then return vendors[G.reputations[i.rep][1]] end
    if i==G.seedPod then return vendors[2765] end
    if i.id==19050 or i.id==19047 or i.id==19049 or i.id==252484 then return vendors[576] end
    if i.reals then return pix end
    if i.base then return G.deliana end
    if i.blue or i.epic or i.id==G.insignia or s:find("Stormwind",1,true) or s:find("Orgrimmar",1,true) then return G.hall end
    if i.zone=="Dire Maul" then
        if s:find("East",1,true) then return east end
        if s:find("North",1,true) or dmNorth[i.id] or (i.id>=18466 and i.id<=18472) then return north end
    end
    return runs[i.zone]
end

function G.initTravel()
    local home=G.horde and {1454,34.9,38.5,"Mokvar","Orgrimmar"} or {1455,42.5,52.1,"Deliana","Ironforge"}
    local hall=G.horde and {1454,39.9,69.1,"Hall of Legends entrance","Orgrimmar"} or {1453,75.8,67,"Champions' Hall entrance","Stormwind"}
    G.deliana,G.hall=home,hall
    destinations[8977],destinations[8978],destinations[8997],destinations[8998]=home,home,home,home
    for _,q in ipairs(G.profile.exchange) do destinations[q]=home end
    local byPin={}
    for _,i in pairs(G.items) do
        local p=computePin(i)
        i.pin=p
        if p then
            local bucket=byPin[p]
            if not bucket then bucket={} byPin[p]=bucket end
            bucket[#bucket+1]=i.id
        end
    end
    G.repItems={}
    for _,rep in ipairs(G.reputations) do
        local ids=byPin[vendors[rep[1]]] or {}
        table.sort(ids,function(a,b)
            local ia,ib=G.items[a],G.items[b]
            local sa,sb=ia.standingGoal or 0,ib.standingGoal or 0
            if sa~=sb then return sa<sb end
            return ia.name<ib.name
        end)
        G.repItems[rep[1]]=ids
    end
end

function G.itemPin(i) return i and i.pin end
function G.questPin(row)
    local ids,ready=row[1],G.step(row)=="Turn in"
    if type(ids)~="table" then return (ready and readyPins[ids]) or destinations[ids] end
    for _,q in ipairs(ids) do
        if G.active(q) and not ready then return destinations[G.baseQuest(q)] or spire end
    end
    return spire
end
function G.coord(p) return p[5].."  •  "..p[2]..", "..p[3] end

local function native(p,x,y)
    if not (C_Map and C_Map.CanSetUserWaypointOnMap and C_Map.SetUserWaypoint and UiMapPoint
        and UiMapPoint.CreateFromCoordinates and C_Map.CanSetUserWaypointOnMap(p[1])) then return false end
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(p[1],x,y))
    if C_Map.GetUserWaypoint then
        local wp=C_Map.GetUserWaypoint()
        if not wp or wp.uiMapID~=p[1] then return false end
        if wp.position then
            local a,b=wp.position:GetXY()
            if math.abs(a-x)>.001 or math.abs(b-y)>.001 then return false end
        end
    end
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
    return true
end
local function tomtomPin(tt,p,x,y)
    local opts={title=p[4],from=G.title,persistent=false,crazy=true,minimap=true,world=true}
    local exists=tt.WaypointExists and tt:WaypointExists(p[1],x,y,p[4])
    local uid=tt:AddWaypoint(p[1],x,y,opts)
    if not uid then return end
    if exists and tt.SetCrazyArrow then
        local arrow=tt.profile and tt.profile.arrow
        local dist=opts.arrivaldistance or (arrow and arrow.arrival)
        if type(dist)=="number" then tt:SetCrazyArrow(uid,dist,p[4]) end
    end
    return uid
end
function G.navigate(p)
    local x,y=p[2]/100,p[3]/100
    if TomTom and TomTom.AddWaypoint then
        local ok,uid=pcall(tomtomPin,TomTom,p,x,y)
        if ok and uid then return "TomTom  •  "..p[4],true end
    end
    local ok,added=pcall(native,p,x,y)
    if ok and added then return "Map pin  •  "..p[4],true end
    return "No pin placed. "..G.coord(p)
end
