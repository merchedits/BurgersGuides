local _,G=...
local page,index=1,1
local sideWidth=G.dollWidth
local roleButton
local bodyX=sideWidth+8
local frameWidth=bodyX+707
local resume,instance,wing,filter,allRuns,hideDone
local positions={}
local goBack
local function rightClick(_,mouse)
    if mouse=="RightButton" and goBack then goBack(true) end
end
local measureName,measureSub
local rows,nav,tabs,last,history={},{},{},{},{}
local title,summary,foot,opts,navTitle,action,back
local scroll,child,slider,current,key
local offset,limit=0,0
local width,height=624,416
local function ranking(tab) return tab<=2 or tab==G.raidPage end
local function filtering() return page==3 end
local function gearPage() return ranking(page) or filtering() end
local function slotName()
    if filtering() then return G.nav[1][filter] or "All slots" end
    return G.nav[page][index]
end
local function clamp(x) return math.max(0,math.min(x,limit)) end
local function text(parent,font,x,y,w,h,align)
    local t=parent:CreateFontString(nil,"OVERLAY",font)
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    t:SetJustifyH(align or "LEFT")
    t:SetJustifyV("MIDDLE")
    t:SetWordWrap(false)
    return t
end
local function fill(parent,x,y,w,h,r,g,b,a,level)
    local t=parent:CreateTexture(nil,"BACKGROUND",nil,level or 0)
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
-- Flat chapter links and a single gold underline. The whole label is clickable.
local function button(parent,label,x,y,w,click,tab)
    local b=CreateFrame("Button",nil,parent)
    local h=tab and 36 or 28
    b:SetSize(w,h)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetScript("OnClick",click)
    b:HookScript("OnMouseUp",rightClick)
    b.label=text(b,tab and "GameFontNormalMed2" or "GameFontNormal",0,0,w,h,"CENTER")
    b.label:SetText(label)
    b.label:SetTextColor(.89,.84,.68)
    b.under=fill(b,8,h-2,w-16,2,.87,.73,.43,.95)
    b.under:Hide()
    local glow=b:CreateTexture(nil,"HIGHLIGHT")
    glow:SetAllPoints()
    glow:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    glow:SetVertexColor(.69,.89,.78,.32)
    glow:SetBlendMode("ADD")
    return b
end
local function active(b,on)
    b.under:SetShown(on)
    if on then b.label:SetTextColor(1,.85,.52)
    else b.label:SetTextColor(.77,.84,.78) end
end
local highlightAlpha=.20
local function line(parent,x,y,w,h,sidebar)
    local b=CreateFrame("Button",nil,parent)
    b:SetSize(w,h)
    b:HookScript("OnMouseUp",rightClick)
    b:SetPoint("TOPLEFT",x,-y)
    if sidebar then
        b.selected=b:CreateTexture(nil,"BACKGROUND",nil,0)
        b.selected:SetAllPoints()
        b.selected:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        b.selected:SetVertexColor(1,.7,.22,.29)
        b.selected:SetBlendMode("ADD")
        b.stripe=b:CreateTexture(nil,"ARTWORK")
        b.stripe:SetSize(12,12)
        b.stripe:SetPoint("LEFT",2,0)
        b.stripe:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
        b.stripe:SetVertexColor(1,.81,.44)
    else
        b.selected=fill(b,0,2,w,h-5,.39,.70,.53,.13)
        b.stripe=fill(b,0,12,2,h-25,.57,.82,.66,.8,1)
    end
    b.selected:Hide()
    b.stripe:Hide()
    local high=b:CreateTexture(nil,"HIGHLIGHT")
    b.high=high
    high:SetAllPoints()
    high:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    high:SetVertexColor(.75,.89,.69)
    high:SetAlpha(highlightAlpha)
    high:SetBlendMode("ADD")
    return b
end
local function plain(value)
    return (value:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""))
end
function G.isJournalTip(t)
    if t~=GameTooltip then return false end
    for _,row in ipairs(rows) do if t:IsOwned(row) then return true end end
    return false
end
local function tipFor(row)
    local d=row.data
    if not d or d.section or not (d.id or d.pin) then
        if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
        return
    end
    local x=row.GetCenter and row:GetCenter()
    local left=x and x*row:GetEffectiveScale()>UIParent:GetWidth()*UIParent:GetEffectiveScale()/2
    GameTooltip:SetOwner(row,left and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
    if d.id then
        local _,link=G.itemInfo(d.id)
        if link then
            GameTooltip:SetHyperlink(link)
            if not G.db.tips then GameTooltip:AddLine(plain(d.sub),1,1,1,true) end
        else
            GameTooltip:SetText(plain(d.name))
            GameTooltip:AddLine(plain(d.sub),1,1,1,true)
            GameTooltip:AddLine("Waiting for item details...",.8,.8,.8)
        end
    else
        GameTooltip:SetText(plain(d.name))
        GameTooltip:AddLine(plain(d.sub),1,1,1,true)
    end
    if d.pin then GameTooltip:AddLine("Show "..d.pin[4].." on the map",1,.82,.4) end
    GameTooltip:Show()
end
function G.resize()
    local f=G.frame
    if not f then return end
    local scale=math.min(1,(UIParent:GetWidth()-28)/frameWidth,(UIParent:GetHeight()-20)/628)
    f:SetScale(scale)
    f:ClearAllPoints()
    if G.db.position then f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",G.db.position[1]/scale,G.db.position[2]/scale)
    else f:SetPoint("CENTER") end
end


local function activeRun()
    local run=G.runIndex()
    if instance~=run then instance,wing=run,nil end
    return wing or run
end
local function remember()
    if not current or key then return end
    if ranking(page) then positions[page.."/"..index]=offset end
end
local function rememberWing(k)
    if (instance==2 and (k==2 or k==5)) or (instance==3 and (k==3 or k==4)) then wing=k end
end
local function selectPage(tab,k)
    remember()
    local run=activeRun()
    if tab==3 and k then rememberWing(k) end
    if ranking(tab) and ranking(page) and not k then k=index end
    page=tab
    index=k or (tab==3 and (run or 0)) or (tab==4 and math.min(G.nextStage()+1,6)) or last[tab] or 1
    last[tab]=index
    history,key,filter={},nil,nil
    offset=positions[page.."/"..index] or 0
    G.render(not ranking(page))
end
function G.pauseForAuction()
    resume=true
    G.frame:Hide()
end
local function push(dest)
    remember()
    if key==dest then return end
    -- Returning to an item already on the path unwinds the recipe/reward loop.
    for n,h in ipairs(history) do
        if h.key==dest or (type(dest)=="table" and not h.key and h.page==dest[1] and h.index==dest[2] and h.filter==dest[3]) then
            page,index,key,offset,filter=h.page,h.index,h.key,h.offset,h.filter
            for i=#history,n,-1 do history[i]=nil end
            G.render()
            return
        end
    end
    history[#history+1]={page=page,index=index,key=key,offset=offset,filter=filter}
    if type(dest)=="table" then
        page,index,filter,key=dest[1],dest[2],dest[3],nil
        if page==3 then rememberWing(index) end
    elseif dest=="options" then page,index,key,filter=6,1,nil,nil else key=dest end
    G.render(true)
end
goBack=function(onlyHistory)
    local h=table.remove(history)
    if h then
        page,index,key,offset,filter=h.page,h.index,h.key,h.offset,h.filter
        G.render()
    elseif onlyHistory~=true then selectPage(1) end
end
local function search(ids)
    local err=G.searchAH(ids)
    if err then G.say(G.amber..err.."|r") end
end
local mapReturn,hookedMap
local function showDestination(pin,details)
    local message,placed=G.navigate(pin)
    G.say(message)
    if not placed or (InCombatLockdown and InCombatLockdown()) then
        if details then push(details) end
        return
    end
    if OpenWorldMap then OpenWorldMap(pin[1])
    elseif WorldMapFrame and WorldMapFrame.SetMapID and ShowUIPanel then
        ShowUIPanel(WorldMapFrame)
        WorldMapFrame:SetMapID(pin[1])
    end
    if WorldMapFrame and WorldMapFrame:IsShown() then
        if not hookedMap then
            WorldMapFrame:HookScript("OnHide",function()
                if mapReturn then
                    mapReturn=nil
                    G.frame:Show()
                    G.render()
                end
            end)
            hookedMap=true
        end
        mapReturn=true
        G.frame:Hide()
    elseif details then
        push(details)
    end
end
local function rowClick(b)
    local r=b.data
    if not r then return end
    if r.id and IsModifiedClick("CHATLINK") then
        local _,link=G.itemInfo(r.id)
        if link then HandleModifiedItemClick(link) end
    elseif r.role then
        if G.roles[r.role]~=G.role then
            G.activateRole(r.role)
            positions,last={},{}
            if G.resetNotices then G.resetNotices() end
        end
        selectPage(1,1)
    elseif r.to then push(r.to)
    elseif r.pin then showDestination(r.pin,r.link)
    elseif r.plan then G.editPlan(r.plan) G.render()
    elseif r.link then push(r.link)
    elseif r.buy then search({r.buy})
    elseif r.barAction then G.barAction(r.barAction)
    elseif r.option then
        G.db[r.option]=not G.db[r.option]
        if r.option=="minimap" then G.updateMinimap() end
        G.render()
    elseif r.preview then G.preview()
    elseif r.id then
        local _,link=G.itemInfo(r.id)
        if link then SetItemRef(link:match("|H([^|]+)"),link,"LeftButton") end
    end
end
local function makeRow()
    local b=line(child,0,0,width,61)
    b.rim=fill(b,11,13,34,34,.57,.48,.31,.85,3)
    b.icon=b:CreateTexture(nil,"ARTWORK")
    b.icon:SetPoint("TOPLEFT",12,-14)
    b.icon:SetSize(32,32)
    b.check=b:CreateTexture(nil,"ARTWORK",nil,1)
    b.check:SetAllPoints(b.icon)
    b.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.done=b:CreateTexture(nil,"OVERLAY")
    b.done:SetTexture(G.checkTexture)
    b.more=button(b,"Details",width-87,0,80,function()
        if b.data and b.data.link then push(b.data.link) end
    end)
    b.more:ClearAllPoints()
    b.more:SetPoint("RIGHT",-3,0)
    b.more:Hide()
    b.mark=text(b,"GameFontNormalLarge",3,10,49,38,"CENTER")
    b.name=text(b,"GameFontNormalMed2",56,4,365,21)
    b.state=text(b,"GameFontNormal",428,4,184,21,"RIGHT")
    b.sub=text(b,"GameFontHighlight",56,25,552,31)
    b.name:SetWordWrap(true)
    b.sub:SetWordWrap(true)
    b:SetScript("OnEnter",tipFor)
    b:SetScript("OnLeave",function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
    b.flash=fill(b,0,1,width,46,.96,.70,.27,.19,2)
    b.flash:Hide()
    if b.flash.CreateAnimationGroup then
        b.pulse=b.flash:CreateAnimationGroup()
        local fade=b.pulse:CreateAnimation("Alpha")
        fade:SetFromAlpha(1)
        fade:SetToAlpha(0)
        fade:SetDuration(1.2)
        b.pulse:SetScript("OnFinished",function() b.flash:Hide() end)
    end
    b:SetScript("OnClick",rowClick)
    return b
end
local function paint(b,r)
    if r.recent and b.pulse and G.consumeFlash(r.id) then
        b.pulse:Stop()
        b.flash:SetSize(width,r.h-2)
        b.flash:Show()
        b.pulse:Play()
    elseif not r.recent or not b.data or b.data.id~=r.id then
        if b.pulse then b.pulse:Stop() end
        b.flash:Hide()
    end
    b.data=r
    b.high:SetAlpha((r.to or r.id or r.link or r.option or r.role or r.barAction or r.plan or r.pin or r.buy or r.preview) and highlightAlpha or 0)
    local i=G.items[r.id]
    local check=r.option~=nil
    local icon=check or i~=nil or (r.portrait and SetPortraitTextureFromCreatureDisplayID~=nil) or false
    local done=r.done==true
    b.more:SetShown(not not r.more)
    if r.more then b.more:SetAlpha(r.current and 1 or .72) end
    b:SetSize(width,r.h)
    b.selected:SetSize(width,r.h-4)
    b.stripe:SetSize(2,math.max(1,r.h-20))
    local side=r.required and 30 or r.badge and 43 or 12
    local size=r.feature and 54 or r.required and 24 or 34
    local top=math.floor((r.h-size)/2)
    b.icon:ClearAllPoints()
    b.icon:SetPoint("TOPLEFT",side,-top)
    b.icon:SetSize(size,size)
    b.done:ClearAllPoints()
    if i then
        b.done:SetPoint("CENTER",b.icon,"CENTER",0,0)
        local checkSize=r.feature and 36 or r.required and 18 or 24
        b.done:SetSize(checkSize,checkSize)
    else
        b.done:SetPoint("LEFT",16,0)
        b.done:SetSize(21,21)
    end
    b.done:SetShown(done)
    b.rim:ClearAllPoints()
    b.rim:SetPoint("TOPLEFT",side-1,1-top)
    b.rim:SetSize(size+2,size+2)
    b.mark:SetSize(r.badge and 32 or 49,math.max(18,r.h-20))
    b.name:SetFontObject(r.feature and "GameFontNormalLarge" or "GameFontNormalMed2")
    b.name:ClearAllPoints()
    local topPad=math.max(5,math.floor((r.h-r.titleH-r.bodyH-1)/2))
    b.name:SetPoint("TOPLEFT",r.x,-topPad)
    b.name:SetSize(r.w,r.titleH)
    b.state:ClearAllPoints()
    b.state:SetPoint("TOPLEFT",width-r.stateW-12-r.inset,-topPad)
    b.state:SetSize(r.stateW,r.titleH)
    b.sub:ClearAllPoints()
    b.sub:SetPoint("TOPLEFT",r.x,-(topPad+1+r.titleH))
    b.sub:SetSize(width-r.x-12-r.inset,r.bodyH)
    b.icon:SetShown(icon)
    b.rim:SetShown(i~=nil)
    b.check:SetShown(check and G.db[r.option]==true)
    if r.portrait and SetPortraitTextureFromCreatureDisplayID then
        b.icon:SetTexCoord(0,1,0,1)
        if b.model~=r.portrait then
            b.icon:SetTexture(nil)
            SetPortraitTextureFromCreatureDisplayID(b.icon,r.portrait)
        end
    elseif check then
        b.icon:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
        b.icon:SetTexCoord(0,1,0,1)
    elseif i then
        b.icon:SetTexture(G.icon(i.id))
        b.icon:SetTexCoord(.04,.96,.04,.96)
    end
    local collected=done and i~=nil
    b.icon:SetDesaturated(collected)
    b.icon:SetAlpha(collected and .62 or 1)
    b.model=r.portrait
    b.mark:SetText(r.badge or (icon or done) and "" or (r.number and string.format("%02d",r.number)) or (r.pin and "+" or ""))
    b.mark:SetTextColor(.94,.82,.54)
    if done then
        b.name:SetTextColor(.75,.73,.70)
        b.state:SetTextColor(.64,.84,.64)
        b.sub:SetTextColor(.75,.72,.67)
    else
        if r.feature then b.name:SetTextColor(.99,.85,.55) else b.name:SetTextColor(.97,.96,.89) end
        b.state:SetTextColor(.90,.80,.56)
        b.sub:SetTextColor(.74,.83,.78)
    end
    b.name:SetText(r.caption)
    if r.comparison or r.netPower then
        local change=r.netPower or G.compareHands(i)
        if change and change>0 then b.state:SetTextColor(.63,.91,.77)
        elseif change and change<0 then b.state:SetTextColor(.98,.68,.50) end
    end
    b.state:SetText(r.displayState)
    b.sub:SetText(r.description)
    b.selected:SetShown(r.current or false)
    b.stripe:SetShown(r.current or false)
    if GameTooltip:IsOwned(b) then tipFor(b) end
end
-- Reuse the frames for rows intersecting the viewport.
local headings={}
local function place(b,y)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT",0,-y)
    b:Show()
end
local function draw()
    local n,h=0,0
    for _,r in ipairs(current.rows) do
        if r.y>=offset+height then break end
        if r.y+r.h>offset then
            if r.section then
                h=h+1
                if not headings[h] then
                    local b=CreateFrame("Frame",nil,child)
                    b:SetSize(width,32)
                    b.caption=text(b,"GameFontNormal",12,1,width-20,30)
                    b.caption:SetTextColor(.84,.76,.55)
                    b.head=b:CreateTexture(nil,"ARTWORK")
                    b.head:SetPoint("LEFT",11,0)
                    b.head:SetSize(27,27)
                    headings[h]=b
                end
                local titleRow=headings[h]
                local portrait=r.portrait and SetPortraitTextureFromCreatureDisplayID
                titleRow.head:SetShown(not not portrait)
                if portrait and titleRow.model~=r.portrait then
                    titleRow.head:SetTexture(nil)
                    portrait(titleRow.head,r.portrait)
                    titleRow.model=r.portrait
                end
                titleRow.caption:ClearAllPoints()
                titleRow.caption:SetPoint("TOPLEFT",portrait and 46 or 12,-1)
                titleRow.caption:SetText(r.name)
                place(headings[h],r.y)
            else
                n=n+1
                rows[n]=rows[n] or makeRow()
                place(rows[n],r.y)
                paint(rows[n],r)
            end
        end
    end
    for j=n+1,#rows do
        local b=rows[j]
        if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
        b.data=nil
        b:Hide()
    end
    for j=h+1,#headings do headings[j]:Hide() end
    scroll:SetVerticalScroll(offset)
end
local function move(value)
    if not current then return end
    slider:SetValue(clamp(value))
end

-- This is a navigator, never an equipment button. In particular a modified
-- click must not equip, pick up or move the player's item.
local doll,slots,slotLabel,model,fallback,modelReady
local angle=0
local function stopTurn(self)
    self:SetScript("OnUpdate",nil)
    self.origin=nil
end
local function turn(self)
    if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then stopTurn(self) return end
    local x=GetCursorPosition()
    angle=(self.start+(x-self.origin)/self:GetEffectiveScale()*.019)%(math.pi*2)
    self:SetFacing(angle)
end
local function loadPlayer()
    if not model or not doll:IsVisible() then return end
    -- Inspect uses SetUnit and reports an explicit false if it cannot draw.
    model:Show()
    modelReady=model:SetUnit("player")~=false
    model:SetShown(modelReady)
    fallback:SetShown(not modelReady)
    if modelReady then
        model:SetFacing(angle)
    elseif SetPortraitTexture then SetPortraitTexture(fallback,"player") end
end
function G.refreshPlayer()
    if not model or not doll:IsVisible() then return end
    if modelReady and model.RefreshUnit then
        model:RefreshUnit()
        model:SetFacing(angle)
    else loadPlayer() end
end
local function createModel()
    fallback=doll:CreateTexture(nil,"ARTWORK")
    fallback:SetSize(118,118)
    fallback:SetPoint("TOP",0,-99)
    fallback:Hide()
    model=CreateFrame("PlayerModel",nil,doll)
    model:SetSize(232,318)
    model:SetPoint("TOP",0,0)
    model:EnableMouse(true)
    model:SetScript("OnMouseDown",function(self,mouse)
        if mouse=="LeftButton" then
            self.origin=GetCursorPosition()
            self.start=angle
            self:SetScript("OnUpdate",turn)
        end
    end)
    model:SetScript("OnMouseUp",function(self,mouse)
        stopTurn(self)
        rightClick(self,mouse)
    end)
    model:SetScript("OnModelLoaded",function(self) self:SetFacing(angle) end)
    model:SetScript("OnHide",stopTurn)
    model:SetScript("OnEnter",function() slotLabel:SetText("Drag to rotate") end)
    model:SetScript("OnLeave",function() if gearPage() then slotLabel:SetText(slotName()) end end)
    doll:SetScript("OnHide",function()
        stopTurn(model)
        modelReady=nil
        model:ClearModel()
    end)
end
local dress={}
local function refreshSlots()
    doll:SetShown(gearPage())
    if not gearPage() then
        for _,b in ipairs(slots) do if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end
        return
    end
    if modelReady==nil then loadPlayer() end
    for _,cell in ipairs(dress) do
        local id=G.worn(cell.slot)
        local icon=GetInventoryItemTexture and GetInventoryItemTexture("player",cell.slot)
        cell.icon:SetTexture(icon or (id and G.icon(id)) or cell.empty)
        cell.icon:SetAlpha(id and .82 or .65)
    end
    if roleButton then roleButton.label:SetText(G.role.role.."  •  Change role") end
    slotLabel:SetText(slotName())
    for _,b in ipairs(slots) do
        local s=b.slotInfo
        local id=G.worn(s.slot)
        local icon=GetInventoryItemTexture and GetInventoryItemTexture("player",s.slot)
        b.image:SetTexture(icon or (id and G.icon(id)) or b.empty)
        local dim=filtering() and current.lit and not current.lit[s.index]
        b.image:SetAlpha(dim and .34 or id and 1 or .65)
        b.image:SetDesaturated(not not dim)
        local selected=filtering() and s.index==filter or not filtering() and s.index==index
        b.selection:SetShown(selected)
        b.tick:SetShown(selected)
        if b.IsMouseOver and b:IsMouseOver() and GameTooltip:IsOwned(b) then b:GetScript("OnEnter")(b) end
    end
end
local function createSlots(f)
    doll=CreateFrame("Frame",nil,f)
    doll:SetSize(sideWidth,505)
    doll:SetPoint("TOPLEFT",6,-104)
    local player=text(doll,"GameFontNormalLarge",66,332,sideWidth-132,28,"CENTER")
    player:SetText(UnitName("player"))
    player:SetTextColor(1,.93,.78)
    local race=UnitRace and UnitRace("player") or ""
    local level=UnitLevel and UnitLevel("player") or ""
    local class=UnitClass("player")
    text(doll,"GameFontHighlight",66,361,sideWidth-132,22,"CENTER"):SetText(level.."  "..race.." "..class)
    if #G.roles>1 then
        roleButton=button(doll,"",70,380,sideWidth-140,function() push({6,5}) end)
    end
    slotLabel=text(doll,"GameFontNormalMed2",68,roleButton and 410 or 402,sideWidth-136,30,"CENTER")
    slotLabel:SetTextColor(.96,.83,.57)
    slotLabel:SetWordWrap(true)
    createModel()
    slots={}
    local info=C_PaperDollInfo and C_PaperDollInfo.GetInventorySlotInfo or GetInventorySlotInfo
    -- Cosmetic slots are textures only. They never intercept mouse input.
    for _,s in ipairs(G.dressSlots) do
        fill(doll,s.x,s.y,38,38,.035,.065,.058)
        fill(doll,s.x+1,s.y+1,36,36,.54,.48,.30,1,1)
        fill(doll,s.x+2,s.y+2,34,34,.035,.065,.058,1,2)
        local icon=doll:CreateTexture(nil,"ARTWORK")
        icon:SetPoint("TOPLEFT",s.x+3,-s.y-3)
        icon:SetSize(32,32)
        local empty=info and select(2,info(s.token))
        dress[#dress+1]={slot=s.slot,icon=icon,empty=empty or "Interface\\PaperDoll\\UI-PaperDoll-Slot-"..(s.slot==4 and "Shirt" or "Tabard")}
    end
    for _,s in ipairs(G.paperDoll) do
        local b=CreateFrame("Button",nil,doll)
        slots[#slots+1]=b
        b.slotInfo=s
        if info then b.empty=select(2,info(s.token)) end
        b.empty=b.empty or 134400
        b:SetSize(38,38)
        b:SetPoint("TOPLEFT",s.x,-s.y)
        fill(b,0,0,38,38,.035,.065,.058)
        fill(b,1,1,36,36,.54,.48,.30,1,1)
        b.selection=fill(b,-2,-2,42,42,.96,.79,.46,1,2)
        fill(b,2,2,34,34,.035,.065,.058,1,3)
        b.image=b:CreateTexture(nil,"ARTWORK")
        b.image:SetSize(32,32)
        b.image:SetPoint("CENTER")
        b.image:SetTexCoord(.04,.96,.04,.96)
        b.tick=b:CreateTexture(nil,"OVERLAY")
        b.tick:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
        b.tick:SetVertexColor(1,.83,.49)
        b.tick:SetSize(11,11)
        b.tick:SetPoint("RIGHT",b,"LEFT",0,0)
        b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
        b:SetScript("OnEnter",function(self)
            local slot=self.slotInfo
            slotLabel:SetText(slot.name)
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(slot.name)
            local id=G.worn(slot.slot)
            GameTooltip:AddLine(id and (G.name(id) or "Loading...") or "Empty",.9,.85,.77,true)
            if filtering() then
                local text=filter==slot.index and "Click to clear the filter." or
                    current.lit[slot.index] and "Click to see targets." or "No remaining targets."
                GameTooltip:AddLine(text,1,.82,.4)
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            if gearPage() then slotLabel:SetText(slotName()) end
        end)
        b:HookScript("OnMouseUp",rightClick)
        b:SetScript("OnClick",function(self)
            local k=self.slotInfo.index
            if filtering() then
                if key then push({page,index,k})
                else
                    if filter==k then filter=nil else filter=k end
                    G.render(true)
                end
            else selectPage(page,k) end
        end)
    end
end

local function fade(parent,x,y,w,h,axis,first,last)
    local t=fill(parent,x,y,w,h,.04,.09,.08,(first+last)/2,0)
    if t.SetGradient and CreateColor then
        t:SetColorTexture(1,1,1)
        t:SetGradient(axis,CreateColor(.038,.084,.073,first),CreateColor(.038,.084,.073,last))
    end
end
local function moonwell(f)
    fill(f,0,0,frameWidth,628,.034,.077,.066,1,-8)
    -- Blizzard's night elf dressing-room backdrop is four tiles, 320 x 384.
    local path=DressUpTexturePath and DressUpTexturePath("NightElf") or "Interface\\DressUpFrame\\DressUpBackground-NightElf"
    local w,h=sideWidth+102,568
    local x,y=math.floor(w*.8),math.floor(h*2/3)
    local function tile(n,l,top,tw,th)
        local t=f:CreateTexture(nil,"BACKGROUND",nil,-7)
        t:SetPoint("TOPLEFT",l,-top)
        t:SetSize(tw,th)
        t:SetTexture(path..n)
        t:SetVertexColor(.64,.83,.67)
    end
    tile(1,0,60,x,y)
    tile(2,x,60,w-x,y)
    tile(3,0,60+y,x,h-y)
    tile(4,x,60+y,w-x,h-y)
    fade(f,0,60,w,120,"VERTICAL",0,1)
    fade(f,0,335,w,293,"VERTICAL",1,.05)
    fade(f,0,60,110,h,"HORIZONTAL",.85,0)
    fade(f,sideWidth-114,60,216,h,"HORIZONTAL",0,1)
    fill(f,0,0,frameWidth,60,.024,.064,.057,.98,2)
    fill(f,0,59,frameWidth,1,.64,.61,.43,.24,3)
    local badge=f:CreateTexture(nil,"ARTWORK")
    badge:SetPoint("TOPLEFT",24,-13)
    badge:SetSize(34,34)
    badge:SetTexture("Interface\\Icons\\INV_Misc_Book_04")
    badge:SetTexCoord(.06,.94,.06,.94)
    local name=text(f,"GameFontNormalLarge",70,10,225,39)
    name:SetText("Burger's Grimoire")
    name:SetTextColor(.97,.85,.60)
end
-- Equipment and the character pane refresh separately. A temporary buff
-- should not reset the player model or disturb the current scroll position.
function G.hitChanged()
    if not G.frame or not G.frame:IsShown() or key or not current then return false end
    if page~=1 and page~=G.raidPage then return false end
    local total,rating,modifier=G.spellHit()
    return current.hit~=total or current.rating~=rating or current.modifier~=modifier
end
local function build()
    local f=CreateFrame("Frame","BurgersGrimoireJournal",UIParent)
    G.frame=f
    f:Hide()
    f:SetSize(frameWidth,628)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetClampRectInsets(0,0,0,0)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:HookScript("OnMouseUp",rightClick)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving)
    f:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        local x,y=self:GetCenter()
        G.db.position={x*self:GetScale(),y*self:GetScale()}
    end)
    f:HookScript("OnHide",function()
        if G.closeBarPrompt then G.closeBarPrompt() end
        for _,b in ipairs(slots) do if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end
        for _,row in ipairs(rows) do if GameTooltip:IsOwned(row) then GameTooltip:Hide() end end
    end)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel",function(_,d) move(offset-d*42) end)
    tinsert(UISpecialFrames,f:GetName())
    moonwell(f)
    local x=331
    local sizes={61,63,61,112,94,96,130}
    for n,dest in ipairs(G.tabOrder) do
        local tab=dest
        local name=G.tabs[tab]
        local w=sizes[n]
        tabs[tab]=button(f,name,x,12,w,function() selectPage(tab) end,true)
        x=x+w
    end
    opts=button(f,"Options",frameWidth-144,16,88,function() if page==6 then f:Hide() else push("options") end end)
    button(f,"X",frameWidth-45,16,33,function() f:Hide() end)
    back=button(f,"< Back",246,16,79,goBack)
    allRuns=button(f,"All runs",frameWidth-278,75,98,function() push({3,0,filter}) end)
    hideDone=button(f,"Hide completed",frameWidth-178,75,146,function()
        G.db.hideDone=not G.db.hideDone
        G.render(true)
    end)
    createSlots(f)
    navTitle=text(f,"GameFontNormalLarge",33,88,sideWidth-66,34)
    for n=1,#G.runOrder do
        local k=n
        local b=line(f,25,137+(n-1)*42,sideWidth-50,40,true)
        b.label=text(b,"GameFontNormalMed2",18,0,sideWidth-74,40)
        b.label:SetTextColor(.84,.79,.71)
        b:SetScript("OnClick",function()
            if page==6 then index=k G.render(true) else selectPage(page,k) end
        end)
        nav[n]=b
    end
    title=text(f,"GameFontNormalLarge",bodyX+35,75,627,30)
    title:SetTextColor(.96,.84,.60)
    summary=text(f,"GameFontHighlight",bodyX+35,106,627,35)
    summary:SetTextColor(.79,.86,.81)
    summary:SetWordWrap(true)
    local function measure(font)
        local t=f:CreateFontString(nil,"OVERLAY",font)
        t:SetWordWrap(true)
        t:Hide()
        return t
    end
    measureName=measure("GameFontNormalMed2")
    measureSub=measure("GameFontHighlight")
    scroll=CreateFrame("ScrollFrame",nil,f)
    scroll:SetSize(width,height)
    scroll:SetPoint("TOPLEFT",bodyX+24,-150)
    child=CreateFrame("Frame",nil,scroll)
    child:SetSize(width,height)
    scroll:SetScrollChild(child)
    slider=CreateFrame("Slider",nil,f)
    slider:SetPoint("TOPLEFT",bodyX+654,-151)
    slider:SetSize(19,height-2)
    slider:SetOrientation("VERTICAL")
    slider:SetValueStep(1)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    slider.track=fill(slider,8,0,3,height-2,.11,.055,.02,.45)
    slider:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
    slider:GetThumbTexture():SetSize(17,28)
    slider:SetScript("OnValueChanged",function(_,value)
        if current then offset=clamp(value) draw() end
    end)
    foot=text(f,"GameFontHighlight",bodyX+35,571,455,39)
    foot:SetTextColor(.76,.84,.79)
    foot:SetWordWrap(true)
    action=button(f,"",bodyX+506,579,162,function()
        if current.search then search(current.search)
        elseif current.pin then showDestination(current.pin)
        elseif page==6 then G.db.position=nil G.resize()
        end
    end)
    G.resize()
end
local sections={"PvE gear","PvP gear","Dungeons","Progression","Reputations","Preferences","Raid","Vendors"}
function G.render(reset)
    local f=G.frame
    if not f or not f:IsShown() then return end
    if (page~=6 or index~=4) and G.closeBarPrompt then G.closeBarPrompt() end
    current=G.view(page,index,key,filter)
    if page==3 and key then local _,lit=G.runStats(index) current.lit=lit end
    allRuns:SetShown(page==3 and (index~=0 or key~=nil))
    hideDone:SetShown(not key and page~=6 and (current.completed or G.db.hideDone) or false)
    hideDone.label:SetText(G.db.hideDone and "Show completed" or "Hide completed")
    opts.label:SetText(page==6 and "Close" or "Options")
    back:SetShown(#history>0)
    refreshSlots()
    navTitle:SetShown(not gearPage())
    navTitle:SetText(sections[page])
    for n,b in pairs(tabs) do active(b,n==page) end
    for n,b in ipairs(nav) do
        local label=not gearPage() and G.nav[page][n] or nil
        b:SetShown(label~=nil)
        if label then
            local selected=index==n
            b.selected:SetShown(selected)
            b.stripe:SetShown(selected)
            local cleared=page==4 and n>=2 and n<=5 and G.stageDone(n-1)
            if cleared then label="|T"..G.checkTexture..":15:15|t |cffbdbab4"..label.."|r" end
            b.label:SetText(selected and not cleared and "|cfffff2ba"..label.."|r" or label)
        end
    end
    title:SetWidth(allRuns:IsShown() and 380 or hideDone:IsShown() and 470 or 627)
    title:SetText(current.title)
    summary:SetText(current.summary)
    local cmd=current.search and "Search Auctionator" or current.pin and (not key or key:match("^i") and G.items[tonumber(key:sub(2))].stage) and "Show on map"
        or page==6 and index==1 and "Center journal"
    action:SetShown(not not cmd)
    if cmd then action.label:SetText(cmd) end
    foot:SetWidth(cmd and 455 or 625)
    foot:SetText(current.foot)
    local top=150
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT",bodyX+24,-top)
    slider:ClearAllPoints()
    slider:SetPoint("TOPLEFT",bodyX+654,-(top+1))
    local listHeight=((not cmd and current.foot=="") and 612 or 566)-top
    if listHeight~=height then
        height=listHeight
        scroll:SetSize(width,height)
        slider:SetSize(19,height-2)
        slider.track:SetSize(3,height-2)
    end
    local total=0
    for _,r in ipairs(current.rows) do
        if r.section then r.h=32
        else
            local item=G.items[r.id]
            r.caption=(item and not item.variant and not r.noSchool and G.schoolTag(item) or "")..r.name
            local rank=not r.required and r.state:match("^#(%d+)")
            r.badge=r.grade or rank
            local state=r.state
            if rank then state=state:gsub("^#%d+%s*",""):gsub("^•%s*","") end
            r.description=r.done and plain(r.sub) or r.sub
            if r.comparison then
                state=r.comparison
                if page~=G.raidPage then r.description=G.origin(item) end
            end
            r.displayState=(r.recent and "New  •  " or "")..(r.done and plain(state) or state)
            r.more=r.pin and r.link
            r.inset=r.more and 84 or 0
            r.x=r.feature and 83 or r.required and 68 or (item or r.number or r.option or r.pin or r.done or (r.portrait and SetPortraitTextureFromCreatureDisplayID)) and 56 or 12
            if r.badge then r.x=r.x+31 end
            r.stateW=r.displayState=="" and 1 or math.min(260,math.max(45,#plain(r.displayState)*8+10))
            r.w=width-r.x-r.stateW-21-r.inset
            measureName:SetFontObject(r.feature and "GameFontNormalLarge" or "GameFontNormalMed2")
            measureName:SetWidth(r.w)
            measureName:SetText(r.caption)
            measureSub:SetWidth(width-r.x-12-r.inset)
            measureSub:SetText(r.description)
            r.titleH=math.max(r.feature and 26 or 20,math.ceil(measureName:GetStringHeight())+1)
            r.bodyH=math.max(16,math.ceil(measureSub:GetStringHeight())+1)
            r.h=math.max(r.feature and 80 or r.required and 49 or item and 54 or 47,r.titleH+r.bodyH+12)
        end
        r.y=total
        total=total+r.h
    end
    limit=math.max(0,total-height)
    local start=current.rows[current.start or 1]
    local saved=clamp(reset and (start and start.y or 0) or offset)
    child:SetSize(width,math.max(total,height))
    if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
    slider:SetMinMaxValues(0,math.max(1,limit))
    slider:SetShown(limit>0)
    slider:SetValue(saved)
    offset=saved
    draw()
end
function G.open(tab,k)
    mapReturn=nil
    if not G.frame then build() end
    if not tab and G.frame:IsShown() then G.frame:Hide() return end
    G.frame:Show()
    local restore=resume and not tab
    resume=nil
    if restore then G.render() return end
    if not tab then
        local run=activeRun()
        if run then tab,k=3,run
        elseif current and page~=3 and page~=6 then G.render() return
        else tab=1 end
    end
    selectPage(tab,k)
end
function G.refreshBarsPage()
    if page==6 and index==4 and G.frame and G.frame:IsShown() then G.render() end
end
function G.openOptions()
    if G.frame and G.frame:IsShown() then
        if page~=6 then push("options") end
    else G.open(6,1) end
end
function G.command(msg)
    local arg=msg:match("^%s*(%S*)")
    arg=arg:lower()
    if arg=="test" then G.preview()
    elseif arg=="reset" then G.db.position=nil G.resize() G.say("Journal centered.")
    elseif arg=="options" then G.openOptions()
    elseif arg=="bars" then G.open(6,4)
    elseif arg=="retry" then G.open(6,4) G.barAction("sync")
    elseif arg=="minimap" then
        G.db.minimap=not G.db.minimap
        G.updateMinimap()
        if page==6 then G.render() end
        G.say(G.db.minimap and "Minimap button shown." or "Minimap button hidden. Type /burger minimap to restore it.")
    elseif arg=="ah" then
        if G.general then G.open(8,1) elseif G.warrior then G.open(1,6) push("i12640") else G.open(1,10) push("i14152") end
    elseif arg=="reals" then G.open(8,1)
    elseif arg=="honor" then G.open(8,2)
    elseif arg=="help" then G.say("/burger  •  pve, raid, pvp, runs, tier, rep, reals, honor, bars, options, minimap, test, reset")
    elseif arg=="" then G.open()
    else
        local n=({guide=1,pve=1,raid=G.raidPage,pvp=2,runs=3,tier=4,rep=5})[arg]
        if n then G.open(n) else G.say("Type /burger help for journal commands.") end
    end
end
