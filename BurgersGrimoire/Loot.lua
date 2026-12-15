local _,G=...
local events=CreateFrame("Frame")
local panels,notices={},{}
local function panel(n)
    if panels[n] then return panels[n] end
    local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetSize(460,72)
    f:SetPoint("TOP",UIParent,"TOP",0,-82-(n-1)*77)
    f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,
        edgeSize=18,insets={left=4,right=4,top=4,bottom=4}})
    f:SetBackdropColor(.46,.27,.13,.98)
    f:SetBackdropBorderColor(.88,.73,.53,1)
    f.accent=f:CreateTexture(nil,"ARTWORK")
    f.accent:SetSize(3,42)
    f.accent:SetPoint("LEFT",8,0)
    f.icon=f:CreateTexture(nil,"ARTWORK")
    f.icon:SetPoint("LEFT",14,0)
    f.icon:SetSize(42,42)
    f.icon:SetTexCoord(.06,.94,.06,.94)
    f.label=f:CreateFontString(nil,"OVERLAY","GameFontNormalMed2")
    f.label:SetPoint("TOPLEFT",65,-12)
    f.detail=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    f.detail:SetPoint("TOPLEFT",65,-33)
    for _,v in ipairs({f.label,f.detail}) do v:SetWidth(385) v:SetJustifyH("LEFT") v:SetWordWrap(false) end
    f.detail:SetWordWrap(true)
    f.detail:SetMaxLines(2)
    panels[n]=f
    return f
end
local function redraw()
    for n,f in ipairs(panels) do f:Hide() end
    -- A large simultaneous drop can have more than four live rolls. Use the
    -- available screen height for those, but limit ordinary loot to four.
    local room=math.max(1,math.floor((UIParent:GetHeight()-94)/77))
    for n,v in ipairs(notices) do
        if n<=room and (v.roll or n<=4) then
            local f=panel(n)
            f.icon:SetTexture(G.icon(v.id))
            if v.tone=="caution" then
                f.accent:SetColorTexture(1,.67,.36)
            elseif G.items[v.id] and G.items[v.id].reward then f.accent:SetColorTexture(1,.82,.38)
            else f.accent:SetColorTexture(.64,.85,.40) end
            f.label:SetText(v.name)
            f.detail:SetText(v.detail)
            f:Show()
            if not v.shown then
                v.shown=true
                C_Timer.After(v.roll and 16 or 9,function()
                    for j,entry in ipairs(notices) do
                        if v==entry then table.remove(notices,j) redraw() return end
                    end
                end)
            end
        end
    end
end
local function show(id,label,detail,roll,tone)
    local v={id=id,name=label,detail=detail,roll=roll,tone=tone}
    for n=#notices,1,-1 do
        if notices[n].preview then table.remove(notices,n) end
    end
    v.preview=label:find("^Preview")~=nil
    -- Older rolls keep their place. Start their timer only once displayed.
    local index=1
    while notices[index] and notices[index].roll do index=index+1 end
    if not roll and index>4 then return end
    table.insert(notices,index,v)
    if #notices>4 and not notices[#notices].roll then table.remove(notices) end
    redraw()
end
function G.preview()
    if #notices>0 then G.say("Wait for the current loot notices to clear.") return end
    local i=G.items[G.tier[6]]
    show(i.id,"Preview  •  "..i.name,"Keep for stage 3  •  "..G.items[i.reward].name)
    if G.db.sound then PlaySound(SOUNDKIT.IG_QUEST_LIST_OPEN) end

end

local seen=setmetatable({},{__mode="k"})
local function tooltip(t,data)
    if not G.db or not (G.db.tips or G.db.prices or G.db.de) or (t.IsForbidden and t:IsForbidden()) then return end
    if t~=GameTooltip and t~=ItemRefTooltip and t~=ShoppingTooltip1 and t~=ShoppingTooltip2
        and t~=ItemRefShoppingTooltip1 and t~=ItemRefShoppingTooltip2 then return end
    if issecretvalue and issecretvalue(data) then return end
    local id=type(data)=="table" and data.id
    if issecretvalue and issecretvalue(id) then return end
    local link
    if (not id or G.db.de or G.db.prices) and t.GetItem then
        link=select(2,t:GetItem())
        if issecretvalue and issecretvalue(link) then return end
        id=id or G.parse(link)
        if G.parse(link)~=id then link=nil end
    end
    if not id or seen[t]==id then return end
    local i=G.items[id]
    local detail=IsAltKeyDown and IsAltKeyDown()
    local lines={}
    if G.db.tips then
        if G.mage and G.set[id]=="Dreadmist" then
            lines[1]=G.gold.."Dreadmist  •  "..G.setCount("Dreadmist").."/8 equipped|r"
            lines[2]="Three give +18 spell power. Deliana needs Magister's."
        elseif not i then
            if (detail or not G.db.de) and G.unrankedGear(id) then lines[1]=G.grey.."Outside your shortlists|r" end
        elseif not i.material then lines=G.tipLines(i,detail) end
    end
    if G.db.prices and i and (i.material or (i.trade and not i.variant and not G.hasVariant(id,link))) then
        lines[#lines+1]=G.priceLine(id)
    end
    if G.db.de and (t==GameTooltip or t==ItemRefTooltip) then G.addDisenchant(lines,t,id,link,detail) end
    if #lines==0 then return end
    seen[t]=id
    t:AddLine(" ")
    for _,line in ipairs(lines) do t:AddLine(line,.86,.89,.95,true) end
    if not data then t:Show() end
end
local lastBoss
local function unitTooltip(t,data)
    if t~=GameTooltip or not G.db.bossTips or (t.IsForbidden and t:IsForbidden()) then return end
    if issecretvalue and issecretvalue(data) then return end
    local guid=data and data.guid
    if issecretvalue and issecretvalue(guid) then return end
    if not guid and t.GetUnit and UnitGUID then
        local _,unit=t:GetUnit()
        if issecretvalue and issecretvalue(unit) then return end
        if unit then guid=UnitGUID(unit) end
        if issecretvalue and issecretvalue(guid) then return end
    end
    if type(guid)~="string" or guid==lastBoss then return end
    local npc=guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    local drops=npc and G.bossTargets(tonumber(npc))
    if not drops or #drops==0 then return end
    lastBoss=guid
    local limit=IsAltKeyDown and IsAltKeyDown() and #drops or math.min(3,#drops)
    t:AddLine(" ")
    for n=1,limit do
        local r=drops[n]
        t:AddLine("|T"..G.icon(r.id)..":15:15|t "..G.gold..G.items[r.id].name.."|r  •  "..r.note,.85,.89,.95,true)
    end
    if limit<#drops then t:AddLine("+"..(#drops-limit).." more  •  Alt + hover",.8,.75,.63) end
    if not data then t:Show() end
end
local function installTips()
    local modern=TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item
    if modern then TooltipDataProcessor.AddTooltipPostCall(modern,tooltip) end
    if modern and Enum.TooltipDataType.Unit then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit,unitTooltip)
    elseif not modern then
        GameTooltip:HookScript("OnTooltipSetUnit",function(t) unitTooltip(t) end)
    end
    GameTooltip:HookScript("OnTooltipCleared",function() lastBoss=nil end)
    for _,t in pairs({GameTooltip,ItemRefTooltip,ShoppingTooltip1,ShoppingTooltip2,ItemRefShoppingTooltip1,ItemRefShoppingTooltip2}) do
        t:HookScript("OnTooltipCleared",function(self) seen[self]=nil end)
        if not modern then t:HookScript("OnTooltipSetItem",function(self) tooltip(self) end) end
    end
end

-- Pair a loot-window sighting with one group roll. A second distinct roll still alerts.
local rolls,window,recent={},nil,{}
local function alert(id,link,roll,canNeed)
    local i=G.items[id]
    if not i or i.material or not (G.db.alerts or G.db.log or G.db.sound) then return end
    local msg,tone=G.rollLine(i,canNeed)
    if not msg then return end
    local now,prev=GetTime(),recent[id]
    local update=prev and now-prev.time<9 and not prev.roll
    if not roll then
        if prev and now-prev.time<9 then return end
        -- A group roll can outlive both the banner and a late corpse search.
        for _,state in pairs(rolls) do
            if state.id==id then return end
        end
    end
    if update then
        -- Replace the sighting, giving the roll a fresh timer and its own
        -- identity. The original callback can only expire its original row.
        for n,v in ipairs(notices) do
            if v.id==id and not v.roll then table.remove(notices,n) break end
        end
    end
    recent[id]={time=now,roll=roll}
    if G.db.alerts then show(id,G.name(id),msg,roll,tone)
    elseif update then redraw() end
    if G.db.log and (not update or canNeed==false) then
        local swap=G.change(i)
        G.say(link.."   "..msg..(swap and "   "..swap or ""))
    end
    if G.db.sound and not update then PlaySound(SOUNDKIT.IG_QUEST_LIST_OPEN) end
end
local function scanWindow()
    if not window then return end
    for n=1,GetNumLootItems() do
        local link=GetLootSlotLink(n)
        local id=G.parse(link)
        if id and not window[id] then
            window[id]=true
            alert(id,link)
        end
    end
end
local function resolve(roll)
    local state=rolls[roll]
    if not state or state.done then return end
    local link=GetLootRollItemLink(roll)
    local id=G.parse(link)
    if id then
        state.done=true
        state.id=id
        local canNeed=select(6,GetLootRollItemInfo(roll))
        alert(id,link,roll,canNeed)
    end
end
local cancel
local function startRoll(roll,duration)
    if rolls[roll] then return end
    local state={}
    rolls[roll]=state
    resolve(roll)
    C_Timer.After((duration or 60000)/1000,function()
        if rolls[roll]==state then cancel(roll) end
    end)
end
cancel=function(roll)
    local state=rolls[roll]
    if state and state.id then
        -- Remember the resolved drop without suppressing a separate group roll.
        recent[state.id]={time=GetTime(),roll=roll}
    end
    rolls[roll]=nil
    for n=#notices,1,-1 do if notices[n].roll==roll then table.remove(notices,n) end end
    redraw()
end
local dirty=false
local function refresh()
    if dirty or not G.frame or not G.frame:IsShown() then return end
    dirty=true
    C_Timer.After(0,function() dirty=false G.render() end)
end
-- Only mark a first copy. Equipping, banking and moving an item aren't acquisitions.
local owned,recent,pulse={},{},{}
local banking=false
local function acquisitions(baseline)
    local held={}
    if C_Container and C_Container.GetContainerItemID and C_Container.GetContainerNumSlots then
        for bag=0,NUM_BAG_SLOTS or 4 do
            for slot=1,C_Container.GetContainerNumSlots(bag) do
                local id=C_Container.GetContainerItemID(bag,slot)
                if id and G.items[id] and not G.items[id].material then held[id]=true end
            end
        end
        for slot=1,18 do
            local id=G.worn(slot)
            if id then held[id]=true end
        end
    else
        for id,item in pairs(G.items) do
            if not item.material and G.count(id)>0 then held[id]=true end
        end
    end
    local changed=false
    for id in pairs(held) do
        if not baseline and not banking and not owned[id] and G.items[id] then
            recent[id]=GetTime()+180
            pulse[id]=true
            changed=true
        end
    end
    for id in pairs(recent) do
        if not held[id] then recent[id],pulse[id]=nil,nil end
    end
    owned=held
    if changed then
        C_Timer.After(180,function()
            for id,expires in pairs(recent) do
                if expires<=GetTime() then recent[id],pulse[id]=nil,nil end
            end
            refresh()
        end)
    end
end
function G.isRecent(id) return recent[id] and recent[id]>GetTime() end
function G.consumeFlash(id)
    if pulse[id] and G.isRecent(id) then pulse[id]=nil return true end
end
local scanPending,refreshWarning=false,false
local function refreshTip(t)
    if not seen[t] or (t.IsForbidden and t:IsForbidden()) or not t:IsShown()
        or (t.IsProtected and t:IsProtected()) or G.isJournalTip(t) then return end
    -- Let the client refresh its own data and any owner-specific content.
    if t.RefreshDataNextUpdate then t:RefreshDataNextUpdate() end
end
local function marketChanged()
    refresh()
    if scanPending or not G.db.prices then return end
    scanPending=true
    C_Timer.After(0,function()
        scanPending=false
        if not G.db.prices then return end
        for _,t in pairs({GameTooltip,ItemRefTooltip}) do
            if not pcall(refreshTip,t) and not refreshWarning then
                refreshWarning=true
                G.say("One tooltip couldn't refresh. Hover the item again for current prices.")
            end
        end
    end)
end
function G.resetNotices()
    notices={}
    redraw()
    acquisitions(true)
end
local function login()
    local _,class=UnitClass("player")
    local faction=UnitFactionGroup("player")
    if not G.guides[class] or (faction~="Alliance" and faction~="Horde") then return end
    G.class,G.horde=class,faction=="Horde"
    BurgersGrimoireDB=BurgersGrimoireDB or {}
    G.db=BurgersGrimoireDB
    for k,v in pairs({tips=true,prices=true,alerts=true,log=true,sound=false,de=true,minimap=true,bossTips=true}) do
        if G.db[k]==nil then G.db[k]=v end
    end
    G.db.spec=nil -- retire the old per-character school filter
    local selected=1
    for k,r in ipairs(G.guides[class].roles) do
        if r.role==G.db.gearRole then selected=k end
    end
    G.activateRole(selected)
    if G.initBars then G.initBars() end
    G.checkArtisan()
    events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED","player")
    events:RegisterUnitEvent("UNIT_MODEL_CHANGED","player")
    events:RegisterUnitEvent("UNIT_AURA","player")
    events:RegisterEvent("COMBAT_RATING_UPDATE")
    events:RegisterEvent("PLAYER_TALENT_UPDATE")
    SLASH_BURGERSGRIMOIRE1="/burger"
    SLASH_BURGERSGRIMOIRE2="/grimoire"
    SlashCmdList.BURGERSGRIMOIRE=G.command
    acquisitions(true)
    installTips()
    G.updateMinimap()
    G.watchMarket(marketChanged)
    for _,event in ipairs({"LOOT_READY","LOOT_OPENED","LOOT_CLOSED","START_LOOT_ROLL","CANCEL_LOOT_ROLL",
        "GET_ITEM_INFO_RECEIVED","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","QUEST_LOG_UPDATE",
        "MERCHANT_SHOW","MERCHANT_UPDATE","QUEST_TURNED_IN","CURRENCY_DISPLAY_UPDATE","BANKFRAME_OPENED","PLAYERBANKSLOTS_CHANGED","PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED",
        "BANKFRAME_CLOSED","UPDATE_FACTION","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do
        events:RegisterEvent(event)
    end
    if not G.db.intro then
        G.say("Click the minimap tome or type /burger. Visit the bank once to check stored gear.")
        if #G.roles>1 then G.say("Gearing for "..G.role.role..". Click Change role below your character to switch.") end
        G.db.intro=true
    end
end
events:SetScript("OnEvent",function(_,event,a,b,c)
    if event=="PLAYER_LOGIN" then login()
    elseif event=="MERCHANT_SHOW" or event=="MERCHANT_UPDATE" then G.readVendor() refresh()
    elseif event=="BAG_UPDATE_DELAYED" then acquisitions(false) refresh()
    elseif event=="BANKFRAME_OPENED" or event=="BANKFRAME_CLOSED" then
        banking=event=="BANKFRAME_OPENED"
        acquisitions(true)
        refresh()
    elseif event=="PLAYER_EQUIPMENT_CHANGED" then G.checkArtisan() G.refreshPlayer() refresh()
    elseif event=="UNIT_MODEL_CHANGED" then G.refreshPlayer()
    elseif event=="COMBAT_RATING_UPDATE" or event=="PLAYER_TALENT_UPDATE" or event=="UNIT_AURA" then
        if G.hitChanged() then refresh() end
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
        if issecretvalue and issecretvalue(c) then return end
        if c==G.seedPod.spell then G.db.pod=true refresh() end
    elseif event=="LOOT_READY" or event=="LOOT_OPENED" then window=window or {} scanWindow()
    elseif event=="LOOT_CLOSED" then window=nil
    elseif event=="START_LOOT_ROLL" then startRoll(a,b)
    elseif event=="CANCEL_LOOT_ROLL" then cancel(a)
    elseif event=="GET_ITEM_INFO_RECEIVED" then
        if b then
            for roll in pairs(rolls) do resolve(roll) end
            if window and G.items[a] then scanWindow() end
            if G.items[a] then refresh() end
        end
    elseif event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED" then G.resize()
    else refresh() end
end)
events:RegisterEvent("PLAYER_LOGIN")
