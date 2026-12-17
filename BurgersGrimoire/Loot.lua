local _,G=...
local events=CreateFrame("Frame")
local panels,notices={},{}

local function enterPanel(f,elapsed)
    local v=f.notice
    v.elapsed=math.min(.22,v.elapsed+elapsed)
    local remaining=(1-v.elapsed/.22)^3
    f:SetAlpha(1-.8*remaining)
    f:SetPoint("TOP",UIParent,"TOP",0,f.restY+12*remaining)
    if remaining==0 then f:SetScript("OnUpdate",nil) end
end

local lastChime=0
local function chime()
    if not (G.db.sound and PlaySound and SOUNDKIT) then return end
    local sound=SOUNDKIT.UI_EPICLOOT_TOAST or SOUNDKIT.IG_QUEST_LIST_OPEN
    if not sound then return end
    local now=GetTime and GetTime() or 0
    if now-lastChime<0.25 and lastChime>0 then return end
    lastChime=now
    PlaySound(sound)
end

local redraw
local function panel(n)
    if panels[n] then return panels[n] end
    local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
    f:SetFrameStrata("HIGH")
    f:SetSize(460,72)
    f:EnableMouse(true)
    f:SetScript("OnMouseUp",function(self)
        local v=self.notice
        if not v then return end
        for j,entry in ipairs(notices) do
            if v==entry then table.remove(notices,j) redraw() return end
        end
    end)
    f.restY=-82-(n-1)*77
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
    f.label:SetWidth(385)
    f.label:SetJustifyH("LEFT")
    f.label:SetWordWrap(false)
    f.detail=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    f.detail:SetPoint("TOPLEFT",65,-33)
    f.detail:SetWidth(385)
    f.detail:SetJustifyH("LEFT")
    f.detail:SetWordWrap(true)
    f.detail:SetMaxLines(2)
    panels[n]=f
    return f
end

redraw=function()
    local room=math.max(1,math.floor((UIParent:GetHeight()-94)/77))
    local visible=0
    for n,v in ipairs(notices) do
        if n<=room and (v.roll or n<=4) then
            visible=n
            local f=panel(n)
            f.notice=v
            f:SetScript("OnUpdate",enterPanel)
            enterPanel(f,0)
            f.icon:SetTexture(G.icon(v.id))
            if v.tone=="caution" then f.accent:SetColorTexture(1,.67,.36)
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
    for n=visible+1,#panels do
        local f=panels[n]
        f:SetScript("OnUpdate",nil)
        f.notice=nil
        f:Hide()
    end
end

local function show(id,label,detail,roll,tone,elapsed)
    local v={id=id,name=label,detail=detail,roll=roll,tone=tone,elapsed=elapsed or 0,preview=label:find("^Preview")~=nil}
    for n=#notices,1,-1 do if notices[n].preview then table.remove(notices,n) end end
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
    chime()
end

local seen=setmetatable({},{__mode="k"})
local tipBuf={}
local function fillTipLines(t,id,link,i,detail,lines,inspected)
    if G.db.tips and not inspected then
        if G.mageSchool and G.set[id]=="Dreadmist" then
            lines[1]=G.gold.."Dreadmist  •  "..G.setCount("Dreadmist").."/8 equipped|r"
            lines[2]="Three give +18 spell power. "..G.contact.." needs Magister's."
        elseif not i then
            if (detail or not G.db.de) and G.unrankedGear(id) then lines[1]=G.grey.."Outside your shortlists|r" end
        elseif not i.material and not i.repOnly then G.tipLines(i,detail,lines) end
    end
    if not inspected and G.db.prices and i and (i.material or (i.trade and not i.variant and not G.hasVariant(id,link))) then
        lines[#lines+1]=G.priceLine(id)
    end
    if not inspected and G.db.de and (t==GameTooltip or t==ItemRefTooltip) then G.addDisenchant(lines,t,id,link,detail) end
end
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
        local parsed=G.parse(link)
        id=id or parsed
        if parsed~=id then link=nil end
    end
    if not id or seen[t]==id then return end
    local start=debugprofilestop and debugprofilestop()
    local i,detail,lines=G.items[id],IsAltKeyDown and IsAltKeyDown(),tipBuf
    for n=#lines,1,-1 do lines[n]=nil end
    local inspected=G.db.tips and t==GameTooltip and G.inspectTooltipLines and t.GetOwner and G.inspectTooltipLines(t:GetOwner(),id,lines)
    local needPass=not inspected and (i~=nil or (G.mageSchool and G.set[id]=="Dreadmist"))
    if needPass then G.withPass(fillTipLines,t,id,link,i,detail,lines,inspected)
    else fillTipLines(t,id,link,i,detail,lines,inspected) end
    if start then G.measure("Item tooltip",start) end
    if #lines==0 then return end
    seen[t]=id
    t:AddLine(" ")
    for n=1,#lines do t:AddLine(lines[n],.86,.89,.95,true) lines[n]=nil end
    if not data then t:Show() end
end

local lastBoss,lastLine,lastHeading
local function unitTooltip(t,data,unit)
    if t~=GameTooltip or not G.db or not G.db.bossTips or (t.IsForbidden and t:IsForbidden()) then return end
    if issecretvalue and issecretvalue(data) then return end
    if data~=nil and type(data)~="table" then return end
    local guid=data and data.guid
    if issecretvalue and issecretvalue(guid) then return end
    if not guid and not unit and TooltipUtil and TooltipUtil.GetDisplayedUnit then
        local _,token,displayed=TooltipUtil.GetDisplayedUnit(t)
        if issecretvalue and (issecretvalue(token) or issecretvalue(displayed)) then return end
        unit,guid=token,displayed
    end
    if not guid and UnitGUID then
        if not unit and t.GetUnit then unit=select(2,t:GetUnit()) end
        if issecretvalue and issecretvalue(unit) then return end
        if unit then guid=UnitGUID(unit) end
        if issecretvalue and issecretvalue(guid) then return end
    end
    if type(guid)~="string" then return end
    if guid==lastBoss and lastHeading then
        local total=t.NumLines and t:NumLines() or 0
        if not lastLine or total>=lastLine then
            local found=false
            for idx=1,total do
                local line=_G["GameTooltipTextLeft"..idx]
                local text=line and line.GetText and line:GetText()
                if text~=nil and ((issecretvalue and issecretvalue(text)) or text==lastHeading) then
                    found=true break
                end
            end
            if found or (lastLine and not _G["GameTooltipTextLeft"..lastLine]) then return end
        end
    end
    local npc=tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
    if not npc or not G.bossInfo[npc] then return end
    local start=debugprofilestop and debugprofilestop()
    local drops=G.bossTargets(npc) or {}
    if start then G.measure("Boss tooltip",start) end
    lastBoss=guid
    local limit=IsAltKeyDown and IsAltKeyDown() and #drops or math.min(3,#drops)
    t:AddLine(" ")
    lastHeading=(limit==0 and "No wanted drops for " or "Wanted drops  •  ")..G.role.role
    if limit==0 then t:AddLine(lastHeading,.72,.78,.76) else t:AddLine(lastHeading,1,.85,.52) end
    lastLine=t.NumLines and t:NumLines()
    for n=1,limit do
        local r=drops[n]
        t:AddLine("|T"..G.icon(r.id)..":18:18|t "..G.gold..G.items[r.id].name.."|r  •  "..r.note,.85,.89,.95,true)
    end
    if limit<#drops then t:AddLine("+"..(#drops-limit).." more  •  Alt + hover",.8,.75,.63) end
    if not data then t:Show() end
end

local function installTips()
    local types=TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType
    local modern=types and types.Item
    if modern then TooltipDataProcessor.AddTooltipPostCall(modern,tooltip) end
    if types and types.Unit then
        TooltipDataProcessor.AddTooltipPostCall(types.Unit,function(t,data) unitTooltip(t,data) end)
    elseif not GameTooltip.HasScript or GameTooltip:HasScript("OnTooltipSetUnit") then
        GameTooltip:HookScript("OnTooltipSetUnit",function(t) unitTooltip(t) end)
    end
    if hooksecurefunc and GameTooltip.SetUnit then
        hooksecurefunc(GameTooltip,"SetUnit",function(t,unit)
            if (t.IsForbidden and t:IsForbidden()) or not t:IsShown() then return end
            if not (issecretvalue and issecretvalue(unit)) and unit then unitTooltip(t,nil,unit) end
        end)
    end
    GameTooltip:HookScript("OnTooltipCleared",function() lastBoss,lastLine,lastHeading=nil,nil,nil end)
    for _,t in pairs({GameTooltip,ItemRefTooltip,ShoppingTooltip1,ShoppingTooltip2,ItemRefShoppingTooltip1,ItemRefShoppingTooltip2}) do
        t:HookScript("OnTooltipCleared",function(self) seen[self]=nil end)
        if not modern then t:HookScript("OnTooltipSetItem",function(self) tooltip(self) end) end
    end
end

local rolls,window,seenLoot={},nil,{}
local function pickupRank(i)
    local endgame=G.endgameLabel(i)
    if endgame then return endgame end
    if not i.boss or not i.slot or i.wrongSchool then return end
    local raid,pve=G.rank(i,"Raid"),G.rank(i,"PvE")
    if raid and raid<=G.pickLimit and (not pve or raid<=pve) then return "Pre-raid #"..raid end
    if pve and pve<=G.pickLimit then return "PvE #"..pve end
end
local function alert(id,link,roll,canNeed,pickup)
    local i=G.items[id]
    if not i or i.material or not (G.db.alerts or G.db.log or G.db.sound) then return end
    local msg,tone
    if pickup then
        local rank=pickupRank(i)
        if not rank then return end
        msg="Looted  •  "..rank
    else
        msg,tone=G.rollLine(i,canNeed)
        if not msg then return end
    end
    local now,prev=GetTime(),seenLoot[id]
    local update=prev and now-prev.time<9 and not prev.roll
    if not roll then
        if prev and now-prev.time<9 then return end
        for _,state in pairs(rolls) do if state.id==id then return end end
    end
    local elapsed
    if update then
        for n,v in ipairs(notices) do
            if v.id==id and not v.roll then elapsed=v.elapsed table.remove(notices,n) break end
        end
    end
    seenLoot[id]={time=now,roll=roll}
    if G.db.alerts then show(id,G.name(id),msg,roll,tone,elapsed)
    elseif update then redraw() end
    if G.db.log and (not update or canNeed==false) then
        local swap=not pickup and G.change(i)
        G.say(link.."   "..msg..(swap and "   "..swap or ""))
    end
    if not update then chime() end
end
-- Auto-loot can close the window before the client resolves its item links.
local function receivedLoot(text,guid)
    if issecretvalue and (issecretvalue(text) or issecretvalue(guid)) then return end
    if type(text)~="string" then return end
    if guid and guid~="" then
        local me=UnitGUID and UnitGUID("player")
        if (issecretvalue and issecretvalue(me)) or guid~=me then return end
    else
        local prefix=LOOT_ITEM_SELF and LOOT_ITEM_SELF:match("^(.-)%%")
        if not prefix or prefix=="" or text:sub(1,#prefix)~=prefix then return end
    end
    local id=G.parse(text)
    if id and G.items[id] then alert(id,text:match("|Hitem:.-|h.-|h") or G.name(id),nil,nil,true) end
end
local function scanWindow()
    if not window then return end
    for n=1,GetNumLootItems() do
        local link=GetLootSlotLink(n)
        if not (issecretvalue and issecretvalue(link)) then
            local id=G.parse(link)
            if id and not window[id] then window[id]=true alert(id,link) end
        end
    end
end
local function resolve(roll)
    local state=rolls[roll]
    if not state or state.done then return end
    local link=GetLootRollItemLink(roll)
    if issecretvalue and issecretvalue(link) then return end
    local id=G.parse(link)
    if id then
        state.done,state.id=true,id
        local canNeed=select(6,GetLootRollItemInfo(roll))
        if issecretvalue and issecretvalue(canNeed) then canNeed=nil end
        alert(id,link,roll,canNeed)
    end
end
local cancel
local function startRoll(roll,duration)
    if rolls[roll] then return end
    local state={}
    rolls[roll]=state
    resolve(roll)
    if not state.done then C_Timer.After(0,function() if rolls[roll]==state then resolve(roll) end end) end
    C_Timer.After((duration or 60000)/1000,function() if rolls[roll]==state then cancel(roll) end end)
end
cancel=function(roll)
    local state=rolls[roll]
    if state and state.id and seenLoot[state.id] then seenLoot[state.id]={time=GetTime(),roll=roll} end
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

-- Zero-allocation ping-pong bag/equip tracker using unified G.trackedBag hash.
local owned,heldNext,recentAcq,pulse={},{},{},{}
local banking,hasRecent=false,false
local function acquisitions(baseline)
    for k in pairs(heldNext) do heldNext[k]=nil end
    local items,tracked,open=G.items,G.trackedBag,G.frame and G.frame:IsShown()
    if C_Container and C_Container.GetContainerNumSlots and (C_Container.GetContainerItemID or C_Container.GetContainerItemInfo) then
        local getSlots,getInfo,getId,getInv=C_Container.GetContainerNumSlots,C_Container.GetContainerItemInfo,C_Container.GetContainerItemID,GetInventoryItemID
        for bag=0,NUM_BAG_SLOTS or 4 do
            for slot=1,getSlots(bag) do
                local id,qty
                if getId then
                    id=getId(bag,slot)
                    if issecretvalue and issecretvalue(id) then id=nil end
                    if id and tracked[id] then
                        local it=items[id]
                        if getInfo and (not it or it.material) then
                            local info=getInfo(bag,slot)
                            if info and not (issecretvalue and issecretvalue(info)) and not (issecretvalue and issecretvalue(info.stackCount)) then
                                qty=info.stackCount
                            end
                        end
                    else
                        id=nil
                    end
                elseif getInfo then
                    local info=getInfo(bag,slot)
                    if info and not (issecretvalue and issecretvalue(info)) then
                        id,qty=info.itemID,info.stackCount
                        if issecretvalue and (issecretvalue(id) or issecretvalue(qty)) then id,qty=nil,nil end
                    end
                end
                if id and tracked[id] then heldNext[id]=(heldNext[id] or 0)+(type(qty)=="number" and qty>0 and qty or 1) end
            end
        end
        for slot=1,18 do
            local id=getInv("player",slot)
            if id and tracked[id] then heldNext[id]=(heldNext[id] or 0)+1 end
        end
    else
        for id in pairs(items) do
            local c=G.count(id)
            if c>0 then heldNext[id]=c end
        end
    end
    local bagChanged,acquired=false,false
    for id,cnt in pairs(heldNext) do
        local prev=owned[id]
        if prev~=cnt then bagChanged=true end
        if not baseline and not banking and not prev and items[id] and not items[id].material then
            recentAcq[id],pulse[id],acquired,hasRecent=GetTime()+180,true,true,true
        end
    end
    if open and not bagChanged then
        for id in pairs(owned) do if not heldNext[id] then bagChanged=true break end end
    end
    if hasRecent then
        local any=false
        for id in pairs(recentAcq) do
            if not heldNext[id] then recentAcq[id],pulse[id]=nil,nil else any=true end
        end
        hasRecent=any
    end
    owned,heldNext=heldNext,owned
    if acquired then
        C_Timer.After(180,function()
            local now,any=GetTime(),false
            for id,expires in pairs(recentAcq) do
                if expires<=now then recentAcq[id],pulse[id]=nil,nil else any=true end
            end
            hasRecent=any
            refresh()
        end)
    end
    return open and bagChanged
end
function G.isRecent(id) return recentAcq[id] and recentAcq[id]>GetTime() end
function G.consumeFlash(id) if pulse[id] and G.isRecent(id) then pulse[id]=nil return true end end

-- Lightweight quest fingerprint so unrelated QUEST_LOG_UPDATE spam never triggers a render.
local questState,questIds,titleWatch,titleState,titleSet,activeTitles={},{},{},{},{},{}
local function questBits(q,doneFn,actFn,rdyFn)
    return (doneFn and doneFn(q) and 4 or 0)+(actFn and actFn(q) and 2 or 0)+(rdyFn and rdyFn(q) and 1 or 0)
end
local function buildQuestWatch()
    for i=#questIds,1,-1 do questIds[i]=nil end
    for i=#titleWatch,1,-1 do titleWatch[i]=nil end
    for k in pairs(titleSet) do titleSet[k]=nil end
    local seenQ={}
    local function watch(q)
        if type(q)=="table" then for _,id in ipairs(q) do watch(id) end
        elseif q and not seenQ[q] then seenQ[q]=true questIds[#questIds+1]=q end
    end
    for _,st in ipairs(G.stages) do for _,row in ipairs(st.steps) do watch(row[1]) end end
    for _,id in ipairs(G.raid) do
        local t=G.items[id]
        if t.qid then watch(t.qid)
        elseif t.quest and not titleSet[t.quest] then titleSet[t.quest]=true titleWatch[#titleWatch+1]=t.quest end
    end
    for _,i in pairs(G.items) do watch(i.rewardQuest) end
    for k in pairs(questState) do questState[k]=nil end
    for k in pairs(titleState) do titleState[k]=nil end
    local doneFn=C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
    local actFn,rdyFn=C_QuestLog and C_QuestLog.IsOnQuest,C_QuestLog and C_QuestLog.ReadyForTurnIn
    for _,q in ipairs(questIds) do questState[q]=questBits(q,doneFn,actFn,rdyFn) end
    if #titleWatch>0 and C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        for n=1,C_QuestLog.GetNumQuestLogEntries() do
            local q=C_QuestLog.GetInfo(n)
            if q and not q.isHeader and not (issecretvalue and issecretvalue(q.title)) and titleSet[q.title] then
                titleState[q.title]=true
            end
        end
    end
end
local function questsChanged()
    local doneFn=C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
    local actFn,rdyFn=C_QuestLog and C_QuestLog.IsOnQuest,C_QuestLog and C_QuestLog.ReadyForTurnIn
    local changed=false
    for _,q in ipairs(questIds) do
        local v=questBits(q,doneFn,actFn,rdyFn)
        if questState[q]~=v then questState[q]=v changed=true end
    end
    if #titleWatch>0 and C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        for k in pairs(activeTitles) do activeTitles[k]=nil end
        for n=1,C_QuestLog.GetNumQuestLogEntries() do
            local q=C_QuestLog.GetInfo(n)
            if q and not q.isHeader and not (issecretvalue and issecretvalue(q.title)) and titleSet[q.title] then
                activeTitles[q.title]=true
            end
        end
        for _,title in ipairs(titleWatch) do
            local v=activeTitles[title]==true
            if (titleState[title]==true)~=v then titleState[title]=v or nil changed=true end
        end
    end
    return changed
end

local scanPending,refreshWarning=false,false
local function refreshTip(t)
    if not seen[t] or (t.IsForbidden and t:IsForbidden()) or not t:IsShown()
        or (t.IsProtected and t:IsProtected()) or G.isJournalTip(t) then return end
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
    buildQuestWatch()
end

local function login()
    local _,class=UnitClass("player")
    local faction=UnitFactionGroup("player")
    if not (G.guideLoaders and G.guideLoaders[class]) or (faction~="Alliance" and faction~="Horde") then return end
    G.class,G.horde=class,faction=="Horde"
    G.guides={[class]=G.guideLoaders[class]()}
    BurgersGrimoireDB=BurgersGrimoireDB or {}
    G.db=BurgersGrimoireDB
    for k,v in pairs({tips=true,prices=true,alerts=true,log=true,sound=false,de=true,minimap=true,bossTips=true,bgRep=false}) do
        if G.db[k]==nil then G.db[k]=v end
    end
    G.db.spec=nil
    local selected=1
    for k,r in ipairs(G.guides[class].roles) do if r.role==G.db.gearRole then selected=k end end
    G.activateRole(selected)
    if G.db.realChoices or G.db.realSkip then G.realPreferences() end
    if G.initBars then G.initBars() end
    G.checkArtisan()
    events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED","player")
    events:RegisterUnitEvent("UNIT_MODEL_CHANGED","player")
    events:RegisterUnitEvent("UNIT_INVENTORY_CHANGED","player")
    if class=="MAGE" then
        events:RegisterUnitEvent("UNIT_AURA","player")
        events:RegisterEvent("COMBAT_RATING_UPDATE")
        events:RegisterEvent("PLAYER_TALENT_UPDATE")
    end
    SLASH_BURGERSGRIMOIRE1,SLASH_BURGERSGRIMOIRE2="/burger","/grimoire"
    SlashCmdList.BURGERSGRIMOIRE=G.command
    acquisitions(true)
    buildQuestWatch()
    installTips()
    G.updateMinimap()
    G.watchMarket(marketChanged)
    for _,ev in ipairs({"CHAT_MSG_LOOT","LOOT_SLOT_CHANGED","LOOT_READY","LOOT_OPENED","LOOT_CLOSED","START_LOOT_ROLL","CANCEL_LOOT_ROLL",
        "GET_ITEM_INFO_RECEIVED","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","QUEST_LOG_UPDATE",
        "MERCHANT_SHOW","MERCHANT_UPDATE","QUEST_TURNED_IN","CURRENCY_DISPLAY_UPDATE","BANKFRAME_OPENED",
        "PLAYERBANKSLOTS_CHANGED","PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED","BANKFRAME_CLOSED",
        "UPDATE_FACTION","SKILL_LINES_CHANGED","INSPECT_READY","GROUP_ROSTER_UPDATE","PLAYER_TARGET_CHANGED","ADDON_LOADED","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do
        if not C_EventUtils or not C_EventUtils.IsEventValid or C_EventUtils.IsEventValid(ev) then
            pcall(events.RegisterEvent,events,ev)
        end
    end
    if G.hookInspectUI then G.hookInspectUI() end
    if not G.db.intro then
        G.say("Click the minimap tome or type /burger. Visit the bank once to check stored gear.")
        if #G.roles>1 then G.say("Gearing for "..G.role.role..". Click Switch above your character to change roles.") end
        G.db.intro=true
    end
end

local function handle(event,a,b,c,...)
    if event=="PLAYER_LOGIN" then login()
    elseif event=="MERCHANT_SHOW" or event=="MERCHANT_UPDATE" then G.readVendor() refresh()
    elseif event=="BAG_UPDATE_DELAYED" then if acquisitions(false) then refresh() end
    elseif event=="BANKFRAME_OPENED" or event=="BANKFRAME_CLOSED" then
        banking=event=="BANKFRAME_OPENED"
        acquisitions(true)
        refresh()
    elseif event=="PLAYER_EQUIPMENT_CHANGED" then
        if not G.db.pod then G.checkArtisan() end
        G.refreshPlayer()
        if G.equipChanged(a) then refresh() end
    elseif event=="UNIT_INVENTORY_CHANGED" then
        if G.equipChanged() then refresh() end
    elseif event=="SKILL_LINES_CHANGED" then
        if G.onEnchantsPage and G.onEnchantsPage() then refresh() end
    elseif event=="INSPECT_READY" then
        if G.onInspectReady and G.onInspectReady(a,true) and G.onPartyPage and G.onPartyPage() then refresh() end
    elseif event=="GROUP_ROSTER_UPDATE" then
        if G.onPartyPage and G.onPartyPage(1) then refresh() end
    elseif event=="PLAYER_TARGET_CHANGED" then
        if G.updateInspectBar and InspectFrame and InspectFrame:IsShown() then G.updateInspectBar() end
        if G.onPartyPage and G.onPartyPage(2) then refresh() end
    elseif event=="ADDON_LOADED" then
        if a=="Blizzard_InspectUI" and G.hookInspectUI then G.hookInspectUI() end
    elseif event=="UNIT_MODEL_CHANGED" then G.refreshPlayer()
    elseif event=="COMBAT_RATING_UPDATE" or event=="PLAYER_TALENT_UPDATE" or event=="UNIT_AURA" then
        if G.hitChanged() then refresh() end
    elseif event=="QUEST_LOG_UPDATE" or event=="QUEST_TURNED_IN" then
        G.questTitles=nil
        if event=="QUEST_TURNED_IN" or (G.frame and G.frame:IsShown() and questsChanged()) then refresh() end
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
        if issecretvalue and issecretvalue(c) then return end
        if c==G.seedPod.spell then G.db.pod=true refresh() end
    elseif event=="LOOT_READY" or event=="LOOT_OPENED" then window=window or {} scanWindow()
    elseif event=="LOOT_SLOT_CHANGED" then scanWindow()
    elseif event=="CHAT_MSG_LOOT" then receivedLoot(a,select(9,...))
    elseif event=="LOOT_CLOSED" then window=nil
    elseif event=="START_LOOT_ROLL" then startRoll(a,b)
    elseif event=="CANCEL_LOOT_ROLL" then cancel(a)
    elseif event=="GET_ITEM_INFO_RECEIVED" then
        if b then
            for roll,state in pairs(rolls) do if not state.done then resolve(roll) end end
            if window and G.items[a] and not window[a] then scanWindow() end
            if not dirty and G.itemVisible(a) then refresh() end
            if G.refreshHoverTip then G.refreshHoverTip(a) end
        end
    elseif event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED" then
        G.resize()
        if #notices>0 then redraw() end
    else refresh() end
end

local peak,slow,source,at=0,0
function G.measure(event,start)
    local ms=debugprofilestop()-start
    if ms>=10 then slow=slow+1 end
    if ms>peak then peak,source,at=ms,event,GetTime() end
end
function G.reportTiming()
    if not debugprofilestop then G.say("Timing unavailable in this client.") return end
    G.say(string.format("Slowest since login or last check  •  %s %.2f ms (%ds ago)  •  %d checks over 10 ms",source or "None",peak,at and GetTime()-at or 0,slow))
    peak,slow,source,at=0,0
end
events:SetScript("OnEvent",function(_,event,...)
    if not debugprofilestop or event=="PLAYER_LOGIN" then return handle(event,...) end
    local start=debugprofilestop()
    handle(event,...)
    G.measure(event,start)
end)
events:RegisterEvent("PLAYER_LOGIN")
