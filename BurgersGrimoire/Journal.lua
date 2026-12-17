local _,G=...
local page,index,sideWidth=1,1,G.dollWidth
local bodyX,frameWidth=sideWidth+8,sideWidth+715
local width,height,offset,limit,highlightAlpha,updating=624,416,0,0,.20,false
local lastBestMode,activeInsp,scrollTop=1,nil,150
local roleButton,presetEditor,dollName,levelLine,resume,instance,wing,filter,hideDone,goBack
local title,summary,foot,opts,navTitle,action,back,scroll,child,slider,current,key
local modeBar,modeButtons,repBar,lastModelUnit,lastDollName,lastRoleKey=nil,{},nil,nil,nil,nil
local measureName,measureSub,measureFont,measureNameW,measureSubW
local positions,rows,headings,nav,tabs,last,history,renderedEquip={},{},{},{},{},{},{},{}
local activeRows,activeHeadings,freeRows,freeHeadings,visibleSet={},{},{},{},{}

local classNames={
    DRUID="Druid",HUNTER="Hunter",MAGE="Mage",PALADIN="Paladin",
    PRIEST="Priest",ROGUE="Rogue",SHAMAN="Shaman",WARLOCK="Warlock",WARRIOR="Warrior",
}
local roleIcons={
    ["MAGE:Arcane"]="Interface\\Icons\\Spell_Nature_StarFall",
    ["MAGE:Fire"]="Interface\\Icons\\Spell_Fire_FlameBolt",
    ["MAGE:Frost"]="Interface\\Icons\\Spell_Frost_FrostBolt02",
    ["WARRIOR:Protection"]="Interface\\Icons\\Ability_Warrior_DefensiveStance",
    ["WARRIOR:Fury"]="Interface\\Icons\\Ability_Warrior_InnerRage",
    ["WARRIOR:Arms"]="Interface\\Icons\\Ability_Warrior_SavageBlow",
    ["PALADIN:Holy"]="Interface\\Icons\\Spell_Holy_HolyBolt",
    ["PALADIN:Protection"]="Interface\\Icons\\Spell_Holy_DevotionAura",
    ["PALADIN:Retribution"]="Interface\\Icons\\Spell_Holy_AuraOfLight",
    ["PRIEST:Healing"]="Interface\\Icons\\Spell_Holy_FlashHeal",
    ["PRIEST:Shadow"]="Interface\\Icons\\Spell_Shadow_ShadowWordPain",
    ["SHAMAN:Elemental"]="Interface\\Icons\\Spell_Nature_Lightning",
    ["SHAMAN:Enhancement"]="Interface\\Icons\\Spell_Nature_LightningShield",
    ["SHAMAN:Restoration"]="Interface\\Icons\\Spell_Nature_MagicImmunity",
    ["DRUID:Balance"]="Interface\\Icons\\Spell_Nature_StarFall",
    ["DRUID:Bear"]="Interface\\Icons\\Ability_Racial_BearForm",
    ["DRUID:Cat"]="Interface\\Icons\\Ability_Druid_CatForm",
    ["DRUID:Restoration"]="Interface\\Icons\\Spell_Nature_HealingTouch",
    ["ROGUE:Combat"]="Interface\\Icons\\Ability_MeleeDamage",
    ["ROGUE:Daggers"]="Interface\\Icons\\Ability_BackStab",
    ["HUNTER:Ranged"]="Interface\\Icons\\Ability_Marksmanship",
    ["WARLOCK:Caster"]="Interface\\Icons\\Spell_Shadow_ShadowBolt",
}
local repColors={
    [4]={.85,.72,.24},[5]={.34,.78,.36},[6]={.18,.86,.48},[7]={.16,.88,.66},[8]={.26,.92,.82},
}

local function rightClick(_,mouse) if mouse=="RightButton" and goBack then goBack(true) end end
local function ranking(tab) return tab<=2 or tab==G.raidPage or tab==G.endgamePage end
local function filtering() return page==3 end
local function gearPage() return ranking(page) or page==G.enchantPage or filtering() or (page==G.partyPage and activeInsp~=nil) end
local function slotName()
    if activeInsp then
        local sr=activeInsp.slot and activeInsp.slotMap[activeInsp.slot]
        return sr and sr.label or "Click any slot"
    end
    return filtering() and (G.nav[1][filter] or "All slots") or G.nav[page][index]
end
local function clamp(x) return math.max(0,math.min(x,limit)) end
local function plain(v) return v:find("|",1,true) and (v:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")) or v end
local function box(f,x,y,w,h) f:ClearAllPoints() f:SetPoint("TOPLEFT",x,-y) f:SetSize(w,h) end

local function frm(kind,parent,x,y,w,h,tmpl,name)
    local f=CreateFrame(kind,name,parent,tmpl)
    if w then f:SetSize(w,h) end
    if x then f:SetPoint("TOPLEFT",x,-y) end
    return f
end
local function text(parent,font,x,y,w,h,align,r,g,b,wrap)
    local t=parent:CreateFontString(nil,"OVERLAY",font)
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    t:SetJustifyH(align or "LEFT")
    t:SetJustifyV("MIDDLE")
    t:SetWordWrap(wrap or false)
    if r then t:SetTextColor(r,g,b) end
    return t
end
local function fill(parent,x,y,w,h,r,g,b,a,level)
    local t=parent:CreateTexture(nil,"BACKGROUND",nil,level or 0)
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
local function tex(parent,layer,x,y,w,h,asset,sub)
    local t=parent:CreateTexture(nil,layer,nil,sub)
    if x then t:SetPoint("TOPLEFT",x,-y) end
    if w then t:SetSize(w,h) end
    if asset then t:SetTexture(asset) end
    return t
end
local function addGlow(parent,r,g,b,a)
    local t=tex(parent,"HIGHLIGHT",nil,nil,nil,nil,"Interface\\QuestFrame\\UI-QuestTitleHighlight")
    t:SetAllPoints()
    t:SetVertexColor(r,g,b,a)
    t:SetBlendMode("ADD")
    return t
end
local function button(parent,label,x,y,w,click,tab)
    local h=tab and 36 or 28
    local b=frm("Button",parent,x,y,w,h)
    b:SetScript("OnClick",click)
    b:HookScript("OnMouseUp",rightClick)
    b.label=text(b,tab and "GameFontNormalMed2" or "GameFontNormal",0,0,w,h,"CENTER",.89,.84,.68)
    b.label:SetText(label)
    b.under=fill(b,8,h-2,w-16,2,.87,.73,.43,.95)
    b.under:Hide()
    addGlow(b,.69,.89,.78,.32)
    return b
end
local function active(b,on)
    if b.pOn==on then return end
    b.pOn=on
    b.under:SetShown(on)
    if on then b.label:SetTextColor(1,.85,.52) else b.label:SetTextColor(.77,.84,.78) end
end
local function line(parent,x,y,w,h,sidebar)
    local b=frm("Button",parent,x,y,w,h)
    b:HookScript("OnMouseUp",rightClick)
    if sidebar then
        b.selected=tex(b,"BACKGROUND",nil,nil,nil,nil,"Interface\\QuestFrame\\UI-QuestTitleHighlight",0)
        b.selected:SetAllPoints()
        b.selected:SetVertexColor(1,.7,.22,.29)
        b.selected:SetBlendMode("ADD")
        b.stripe=tex(b,"ARTWORK",nil,nil,12,12,"Interface\\ChatFrame\\ChatFrameExpandArrow")
        b.stripe:SetPoint("LEFT",2,0)
        b.stripe:SetVertexColor(1,.81,.44)
    else
        b.selected=fill(b,0,2,w,h-5,.39,.70,.53,.13)
        b.stripe=fill(b,0,12,2,h-25,.57,.82,.66,.8,1)
    end
    b.selected:Hide()
    b.stripe:Hide()
    b.high=addGlow(b,.75,.89,.69)
    b.high:SetAlpha(highlightAlpha)
    return b
end

local doll,slots,slotLabel,model,fallback,modelReady
function G.isJournalTip(t)
    if t~=GameTooltip then return false end
    for _,row in ipairs(rows) do if t:IsOwned(row) then return true end end
    if slots then for _,b in ipairs(slots) do if t:IsOwned(b) then return true end end end
    return false
end
local function tipFor(row)
    local d=row.data
    if not d or d.section or not (d.id or d.inspectItemId or d.inspectLink or d.pin or d.tip) then
        if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
        return
    end
    local x=row.GetCenter and row:GetCenter()
    local left=x and x*row:GetEffectiveScale()>UIParent:GetWidth()*UIParent:GetEffectiveScale()/2
    GameTooltip:SetOwner(row,left and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
    local itemId=d.id or d.inspectItemId
    local link=d.inspectLink
    if not link and itemId then _,link=G.itemInfo(itemId) end
    if link then
        GameTooltip:SetHyperlink(link)
        if not G.db.tips then GameTooltip:AddLine(plain(d.tip or d.sub),1,1,1,true) end
    else
        GameTooltip:SetText(plain(d.name))
        GameTooltip:AddLine(plain(d.tip or d.sub),1,1,1,true)
        if itemId then
            if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemId) end
            GameTooltip:AddLine("Waiting for item details...",.8,.8,.8)
        end
    end
    if d.pin then GameTooltip:AddLine("Show "..d.pin[4].." on the map",1,.82,.4) end
    GameTooltip:Show()
end
function G.refreshHoverTip(itemId)
    if not (G.frame and G.frame:IsShown() and GameTooltip and GameTooltip:IsShown()) then return end
    for _,row in ipairs(rows) do
        if GameTooltip:IsOwned(row) and row.data and (row.data.id==itemId or row.data.inspectItemId==itemId) then
            tipFor(row)
            return
        end
    end
end

function G.resize()
    local f=G.frame
    if not f then return end
    local uw,uh=UIParent:GetWidth(),UIParent:GetHeight()
    if not uw or not uh or uw<=28 or uh<=20 then return end
    local scale=math.max(.25,math.min(1,(uw-28)/frameWidth,(uh-20)/628))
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
    if current and not key and ranking(page) then positions[page.."/"..index]=offset end
end
local function rememberWing(k)
    if (instance==2 and (k==2 or k==5)) or (instance==3 and (k==3 or k==4)) then wing=k end
end
local function selectPage(tab,k)
    remember()
    if G.clearInspectSlot then G.clearInspectSlot() end
    local run=activeRun()
    if tab==3 and k then rememberWing(k) end
    if ranking(tab) then lastBestMode=tab end
    if not k and (ranking(tab) or tab==G.enchantPage) and (ranking(page) or page==G.enchantPage) then k=index end
    page=tab
    index=k or (tab==3 and (run or 0)) or (tab==4 and math.min(G.nextStage()+1,6)) or last[tab] or 1
    last[tab],history,key,filter=index,{},nil,nil
    offset=positions[page.."/"..index] or 0
    G.render(not ranking(page))
end
function G.selectBestMode(tab)
    if not ranking(tab) then return end
    lastBestMode=tab
    if page==tab and not key then return end
    remember()
    page=tab
    last[tab],history,key,filter=index,{},nil,nil
    offset=positions[page.."/"..index] or 0
    G.render(false)
end
function G.pauseForAuction() resume=true G.frame:Hide() end
local function push(dest)
    remember()
    if key==dest then return end
    if G.clearInspectSlot then G.clearInspectSlot() end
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
    if page==6 and index==G.barsOption and current and current.barPrompt then G.barAction("cancel") return end
    if page==G.partyPage and G.hasInspectSlot and G.hasInspectSlot() then
        G.clearInspectSlot()
        G.render(true)
        return
    end
    local h=table.remove(history)
    if h then
        if G.clearInspectSlot then G.clearInspectSlot() end
        page,index,key,offset,filter=h.page,h.index,h.key,h.offset,h.filter
        G.render()
    elseif page==G.partyPage and (index~=1 or key) then
        if G.clearInspectSlot then G.clearInspectSlot() end
        selectPage(G.partyPage,1)
    elseif page==3 and index~=0 then selectPage(3,0)
    elseif onlyHistory~=true then selectPage(1) end
end
local function search(ids) local err=G.searchAH(ids) if err then G.say(G.amber..err.."|r") end end

local mapReturn,hookedMap
local function showDestination(pin,details)
    local message,placed=G.navigate(pin)
    G.say(message)
    if not placed or (InCombatLockdown and InCombatLockdown()) then if details then push(details) end return end
    if OpenWorldMap then OpenWorldMap(pin[1])
    elseif WorldMapFrame and WorldMapFrame.SetMapID and ShowUIPanel then
        ShowUIPanel(WorldMapFrame)
        WorldMapFrame:SetMapID(pin[1])
    end
    if WorldMapFrame and WorldMapFrame:IsShown() then
        if not hookedMap then
            WorldMapFrame:HookScript("OnHide",function() if mapReturn then mapReturn=nil G.frame:Show() G.render() end end)
            hookedMap=true
        end
        mapReturn=true
        G.frame:Hide()
    elseif details then push(details) end
end

local function switchRole(n)
    if G.roles[n]==G.role then return end
    G.activateRole(n)
    positions,last,history,key,filter={},{},{},nil,nil
    if G.resetNotices then G.resetNotices() end
end

local function rowClick(b)
    local r=b.data
    if not r then return end
    if (r.id or r.inspectItemId or r.inspectLink) and IsModifiedClick("CHATLINK") then
        local link=r.inspectLink
        local itemId=r.id or r.inspectItemId
        if not link and itemId then _,link=G.itemInfo(itemId) end
        if link then HandleModifiedItemClick(link) end
    elseif r.inspectSlot and G.selectInspectSlot then G.selectInspectSlot(r.inspectSlot)
    elseif r.inspectRole and G.cycleInspectRole then G.cycleInspectRole(r.inspectRole) G.render()
    elseif r.inspectUnit and G.scanUnit then G.scanUnit(r.inspectUnit,true) G.render()
    elseif r.role then
        switchRole(r.role)
        selectPage(lastBestMode,1)
    elseif r.to then
        if r.pvpMode then G.pvpVendorMode=r.pvpMode end
        push(r.to)
    elseif r.pin then showDestination(r.pin,r.link)
    elseif r.plan then G.editPlan(r.plan) G.render()
    elseif r.link then push(r.link)
    elseif r.buy then search({r.buy})
    elseif r.barAction then G.barAction(r.barAction,r.barValue)
    elseif r.option then
        G.db[r.option]=not G.db[r.option]
        if r.option=="minimap" then G.updateMinimap()
        elseif r.option=="bgRep" then
            local cur=1
            for n,role in ipairs(G.roles) do if role==G.role then cur=n break end end
            G.activateRole(cur)
            if G.resetInspectEval then G.resetInspectEval() end
            positions={}
            G.render(true)
            return
        end
        G.render()
    elseif r.preview then G.preview()
    elseif r.inspectLink then
        SetItemRef(r.inspectLink:match("|H([^|]+)"),r.inspectLink,"LeftButton")
    elseif r.id or r.inspectItemId then
        local _,link=G.itemInfo(r.id or r.inspectItemId)
        if link then SetItemRef(link:match("|H([^|]+)"),link,"LeftButton") end
    end
end

local function makeRow()
    local b=line(child,0,0,width,61)
    b.rim=fill(b,11,13,34,34,.57,.48,.31,.85,3)
    b.icon=tex(b,"ARTWORK",12,14,32,32)
    b.check=tex(b,"ARTWORK",nil,nil,nil,nil,"Interface\\Buttons\\UI-CheckBox-Check",1)
    b.check:SetAllPoints(b.icon)
    b.done=tex(b,"OVERLAY",nil,nil,nil,nil,G.checkTexture)
    b.more=button(b,"Details",width-87,0,80,function()
        local r=b.data
        if r and r.deletePreset then G.barAction("delete",r.barValue)
        elseif r and r.link then push(r.link) end
    end)
    b.more:ClearAllPoints()
    b.more:SetPoint("RIGHT",-3,0)
    b.more:Hide()
    b.mark=text(b,"GameFontNormalLarge",3,10,49,38,"CENTER",.94,.82,.54)
    b.name=text(b,"GameFontNormalMed2",56,4,365,21,nil,nil,nil,nil,true)
    b.state=text(b,"GameFontNormal",428,4,184,21,"RIGHT")
    b.sub=text(b,"GameFontHighlight",56,25,552,31,nil,nil,nil,nil,true)
    b:SetScript("OnEnter",tipFor)
    b:SetScript("OnLeave",function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
    b.flash=fill(b,0,1,width,46,.96,.70,.27,.19,2)
    b.flash:Hide()
    if b.flash.CreateAnimationGroup then
        b.pulse=b.flash:CreateAnimationGroup()
        local fade=b.pulse:CreateAnimation("Alpha")
        fade:SetFromAlpha(1) fade:SetToAlpha(0) fade:SetDuration(1.2)
        b.pulse:SetScript("OnFinished",function() b.flash:Hide() end)
    end
    b:SetScript("OnClick",rowClick)
    rows[#rows+1]=b
    return b
end

local function makeHeading()
    local b=frm("Frame",child,nil,nil,width,32)
    b.caption=text(b,"GameFontNormal",12,1,width-20,30,nil,.84,.76,.55)
    b.head=tex(b,"ARTWORK",nil,nil,27,27)
    b.head:SetPoint("LEFT",11,0)
    headings[#headings+1]=b
    return b
end

local function paint(b,r)
    if r.recent and b.pulse and G.consumeFlash(r.id) then
        b.pulse:Stop()
        b.flash:SetSize(width,r.h-2)
        b.flash:Show()
        b.pulse:Play()
        b.pFlash=true
    elseif b.pFlash and (not r.recent or not b.data or b.data.id~=r.id) then
        if b.pulse then b.pulse:Stop() end
        b.flash:Hide()
        b.pFlash=false
    end
    b.data=r
    b.high:SetAlpha((r.to or r.id or r.inspectItemId or r.inspectLink or r.inspectSlot or r.inspectRole or r.inspectUnit or r.link or r.option or r.role or r.barAction or r.plan or r.pin or r.buy or r.preview) and highlightAlpha or 0)
    local i=G.items[r.id]
    local hasArt,check,done=i~=nil or r.spellIcon~=nil,r.option~=nil,r.done==true
    local hasIcon=check or hasArt or (r.portrait~=nil and SetPortraitTextureFromCreatureDisplayID~=nil)
    b.more:SetShown(not not r.more)
    if r.more then
        b.more.label:SetText(r.deletePreset and "Delete" or "Details")
        b.more:SetAlpha(r.current and 1 or .72)
    end
    if b.pH~=r.h then
        b:SetSize(width,r.h)
        b.selected:SetSize(width,r.h-4)
        b.stripe:SetSize(2,math.max(1,r.h-20))
        b.pH=r.h
    end
    local side=r.required and 30 or r.badge and 43 or 12
    local size=r.feature and 54 or r.required and 24 or 34
    local top=math.floor((r.h-size)/2)
    if b.pSide~=side or b.pSize~=size or b.pTop~=top then
        box(b.icon,side,top,size,size)
        box(b.rim,side-1,top-1,size+2,size+2)
        b.pSide,b.pSize,b.pTop=side,size,top
    end
    local doneKey=r.grade and 4 or hasArt and (r.feature and 3 or r.required and 2 or 1) or 0
    if b.pDoneKey~=doneKey then
        b.done:ClearAllPoints()
        if r.grade then
            b.done:SetPoint("CENTER",b.mark,"CENTER",0,0)
            b.done:SetSize(21,21)
        elseif hasArt then
            b.done:SetPoint("CENTER",b.icon,"CENTER",0,0)
            local cs=r.feature and 36 or r.required and 18 or 24
            b.done:SetSize(cs,cs)
        else
            b.done:SetPoint("LEFT",16,0)
            b.done:SetSize(21,21)
        end
        b.pDoneKey=doneKey
    end
    b.done:SetShown(done)
    b.mark:SetSize(r.badge and 32 or 49,math.max(18,r.h-20))
    local font=r.feature and "GameFontNormalLarge" or "GameFontNormalMed2"
    if b.nameFont~=font then b.name:SetFontObject(font) b.nameFont=font end
    local topPad=math.max(5,math.floor((r.h-r.titleH-r.bodyH-1)/2))
    box(b.name,r.x,topPad,r.w,r.titleH)
    box(b.state,width-r.stateW-12-r.inset,topPad,r.stateW,r.titleH)
    box(b.sub,r.x,topPad+1+r.titleH,width-r.x-12-r.inset,r.bodyH)
    b.icon:SetShown(hasIcon)
    b.rim:SetShown(hasArt)
    b.check:SetShown(check and G.db[r.option]==true)
    if r.portrait and SetPortraitTextureFromCreatureDisplayID then
        if b.pCrop~=false then b.icon:SetTexCoord(0,1,0,1) b.pCrop=false end
        if b.pTex~="p"..r.portrait then b.icon:SetTexture(nil) SetPortraitTextureFromCreatureDisplayID(b.icon,r.portrait) b.pTex="p"..r.portrait end
    elseif check then
        if b.pCrop~=false then b.icon:SetTexCoord(0,1,0,1) b.pCrop=false end
        if b.pTex~="chk" then b.icon:SetTexture("Interface\\Buttons\\UI-CheckBox-Up") b.pTex="chk" end
    elseif hasArt then
        local asset=i and G.icon(i.id) or r.spellIcon
        if b.pCrop~=true then b.icon:SetTexCoord(.04,.96,.04,.96) b.pCrop=true end
        if b.pTex~=asset then b.icon:SetTexture(asset) b.pTex=asset end
    end
    local collected=done and hasArt
    if b.pCol~=collected then b.icon:SetDesaturated(collected) b.icon:SetAlpha(collected and .62 or 1) b.pCol=collected end
    local mark=r.badge
    if r.grade and done then mark=""
    elseif not mark and not hasIcon and not done then
        mark=r.number and string.format("%02d",r.number) or r.pin and "|A:Waypoint-MapPin-Tracked:24:24|a"
    end
    b.mark:SetText(mark or "")
    local tone=done and 1 or r.feature and 2 or 3
    if b.pTone~=tone then
        if tone==1 then b.name:SetTextColor(.75,.73,.70) b.sub:SetTextColor(.75,.72,.67)
        else
            if tone==2 then b.name:SetTextColor(.99,.85,.55) else b.name:SetTextColor(.97,.96,.89) end
            b.sub:SetTextColor(.74,.83,.78)
        end
        b.pTone=tone
    end
    local ch=(r.comparison or r.netPower) and (r.netPower or r.handDelta)
    local sTone=(ch and ch>0) and 2 or (ch and ch<0) and 3 or (done and 1 or 0)
    if b.pSTone~=sTone then
        if sTone==2 then b.state:SetTextColor(.63,.91,.77)
        elseif sTone==3 then b.state:SetTextColor(.98,.68,.50)
        elseif sTone==1 then b.state:SetTextColor(.64,.84,.64)
        else b.state:SetTextColor(.90,.80,.56) end
        b.pSTone=sTone
    end
    b.name:SetText(r.caption)
    b.state:SetText(r.displayState)
    b.sub:SetText(r.description)
    local cur=r.current or false
    b.selected:SetShown(cur)
    b.stripe:SetShown(cur)
    if GameTooltip:IsOwned(b) then tipFor(b) end
end

local function paintHeading(b,r)
    local portrait=r.portrait and SetPortraitTextureFromCreatureDisplayID
    local hasP=not not portrait
    if b.pHead~=hasP then
        b.head:SetShown(hasP)
        b.caption:ClearAllPoints()
        b.caption:SetPoint("TOPLEFT",hasP and 46 or 12,-1)
        b.pHead=hasP
    end
    if hasP and b.model~=r.portrait then b.head:SetTexture(nil) portrait(b.head,r.portrait) b.model=r.portrait end
    b.caption:SetText(r.name)
end
local function place(b,y)
    if b.pY~=y then b:ClearAllPoints() b:SetPoint("TOPLEFT",0,-y) b.pY=y end
    if not b:IsShown() then b:Show() end
end
local function recycleRow(b)
    if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
    b.data=nil
    if b:IsShown() then b:Hide() end
    freeRows[#freeRows+1]=b
end
local function clearMaps()
    for r in pairs(activeRows) do activeRows[r]=nil end
    for r in pairs(activeHeadings) do activeHeadings[r]=nil end
    for i=#freeRows,1,-1 do freeRows[i]=nil end
    for i=#freeHeadings,1,-1 do freeHeadings[i]=nil end
end

-- In-place deterministic render on view updates; zero-repaint viewport-diff recycling on scroll.
local function draw(full)
    local list=current.rows
    local n,bottom=#list,offset+height
    if n==0 then
        if full then
            clearMaps()
            for i=#rows,1,-1 do recycleRow(rows[i]) end
            for i=#headings,1,-1 do local b=headings[i] if b:IsShown() then b:Hide() end freeHeadings[#freeHeadings+1]=b end
        end
        scroll:SetVerticalScroll(offset)
        return
    end
    local lo,hi=1,n
    while lo<hi do
        local mid=math.floor((lo+hi)/2)
        if list[mid].y+list[mid].h<=offset then lo=mid+1 else hi=mid end
    end
    if full then
        clearMaps()
        local ri,hiCount=0,0
        for i=lo,n do
            local r=list[i]
            if r.y>=bottom then break end
            if r.y+r.h>offset then
                if r.section then
                    hiCount=hiCount+1
                    local b=headings[hiCount] or makeHeading()
                    paintHeading(b,r) place(b,r.y) activeHeadings[r]=b
                else
                    ri=ri+1
                    local b=rows[ri] or makeRow()
                    place(b,r.y) paint(b,r) activeRows[r]=b
                end
            end
        end
        for i=#rows,ri+1,-1 do recycleRow(rows[i]) end
        for i=#headings,hiCount+1,-1 do local b=headings[i] if b:IsShown() then b:Hide() end freeHeadings[#freeHeadings+1]=b end
    else
        for k in pairs(visibleSet) do visibleSet[k]=nil end
        for i=lo,n do
            local r=list[i]
            if r.y>=bottom then break end
            if r.y+r.h>offset then visibleSet[r]=true end
        end
        for r,b in pairs(activeRows) do if not visibleSet[r] then activeRows[r]=nil recycleRow(b) end end
        for r,b in pairs(activeHeadings) do if not visibleSet[r] then b:Hide() activeHeadings[r]=nil freeHeadings[#freeHeadings+1]=b end end
        for i=lo,n do
            local r=list[i]
            if r.y>=bottom then break end
            if visibleSet[r] then
                if r.section and not activeHeadings[r] then
                    local b=table.remove(freeHeadings) or makeHeading()
                    paintHeading(b,r) place(b,r.y) activeHeadings[r]=b
                elseif not r.section and not activeRows[r] then
                    local b=table.remove(freeRows) or makeRow()
                    place(b,r.y) paint(b,r) activeRows[r]=b
                end
            end
        end
    end
    scroll:SetVerticalScroll(offset)
end

local function move(value) if current then slider:SetValue(clamp(value)) end end

local angle=0
local function stopTurn(self) self:SetScript("OnUpdate",nil) self.origin=nil end
local function turn(self)
    if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then stopTurn(self) return end
    angle=(self.start+(GetCursorPosition()-self.origin)/self:GetEffectiveScale()*.019)%(math.pi*2)
    self:SetFacing(angle)
end
local function loadModelUnit(unit,cls,roleName)
    if not model or not doll:IsVisible() then return end
    lastModelUnit=unit or false
    local canShow=unit and (unit=="player" or not UnitIsVisible or UnitIsVisible(unit))
    if canShow then
        model:Show()
        modelReady=model:SetUnit(unit)~=false
    else
        modelReady=false
    end
    model:SetShown(modelReady)
    fallback:SetShown(not modelReady)
    if modelReady then
        model:SetFacing(angle)
    elseif canShow and SetPortraitTexture then
        fallback:SetTexCoord(0,1,0,1)
        SetPortraitTexture(fallback,unit)
    else
        fallback:SetTexCoord(.06,.94,.06,.94)
        fallback:SetTexture(roleIcons[(cls or G.class)..":"..(roleName or G.role.role)] or "Interface\\Icons\\INV_Misc_Book_04")
    end
end
function G.refreshPlayer()
    if not model or not doll:IsVisible() then return end
    if activeInsp and activeInsp.unit~="player" then return end
    if modelReady and lastModelUnit=="player" and model.RefreshUnit then model:RefreshUnit() model:SetFacing(angle)
    else loadModelUnit("player",G.class,G.role.role) end
end

function G.roleIcon(cls,roleName) return roleIcons[cls..":"..roleName] end

local dress,lastLevel,lastRole,lastSlotLbl={}
local function refreshSlots()
    local showDoll=gearPage()
    if doll.pShown~=showDoll then doll:SetShown(showDoll) doll.pShown=showDoll end
    if not showDoll then
        for _,b in ipairs(slots) do if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end
        return
    end
    local insp=activeInsp
    local cls=insp and insp.rec.class or G.class
    local rName=insp and insp.ev.role.role or G.role.role
    local multiRole=#(insp and insp.ev.idx.roles or G.roles)>1
    local targetUnit="player"
    if insp then targetUnit=insp.unit end
    local guid=insp and insp.rec.guid or nil
    if modelReady==nil or lastModelUnit~=(targetUnit or false) or doll.guid~=guid
        or (not modelReady and (doll.role~=rName or (targetUnit and (not UnitIsVisible or UnitIsVisible(targetUnit))))) then
        doll.guid,doll.role=guid,rName
        loadModelUnit(targetUnit,cls,rName)
    end
    local nm=insp and insp.rec.name or (UnitName("player") or "")
    if dollName and lastDollName~=nm then lastDollName=nm dollName:SetText(nm) end
    local lvlLine
    if insp then
        local lvl=(type(insp.rec.level)=="number" and insp.rec.level>0) and insp.rec.level or 60
        lvlLine=lvl.."  "..(classNames[cls] or cls)
    else
        local lvl=UnitLevel and UnitLevel("player") or ""
        lvlLine=lvl.."  "..(UnitRace and UnitRace("player") or "").." "..(UnitClass("player") or "")
    end
    if levelLine and lastLevel~=lvlLine then lastLevel=lvlLine levelLine:SetText(lvlLine) end
    local roleKey=cls..":"..rName..":"..(multiRole and "1" or "0")
    if roleButton and lastRoleKey~=roleKey then
        lastRoleKey=roleKey
        roleButton.icon:SetTexture(roleIcons[cls..":"..rName] or "Interface\\Icons\\INV_Misc_Book_04")
        roleButton.label:SetText(rName)
        roleButton.cue:SetText(multiRole and "Switch" or "")
        roleButton.high:SetAlpha(multiRole and .32 or 0)
    end
    local roleChanged=lastRole~=G.role
    if roleChanged then lastRole=G.role end
    local w=G.pass.worn
    for _,cell in ipairs(dress) do
        local asset,a
        if insp then
            local texId=insp.unit and GetInventoryItemTexture and GetInventoryItemTexture(insp.unit,cell.slot)
            asset=texId or cell.empty
            a=texId and .82 or .45
        else
            local id=G.worn(cell.slot)
            asset=(GetInventoryItemTexture and GetInventoryItemTexture("player",cell.slot)) or (id and G.icon(id)) or cell.empty
            a=id and .82 or .65
        end
        local dim=page==G.enchantPage
        if dim then a=.30 end
        if cell.pDim~=dim then cell.icon:SetDesaturated(dim) cell.pDim=dim end
        if cell.pTex~=asset then cell.icon:SetTexture(asset) cell.pTex=asset end
        if cell.pA~=a then cell.icon:SetAlpha(a) cell.pA=a end
    end
    local sl=slotName()
    if lastSlotLbl~=sl then slotLabel:SetText(sl) lastSlotLbl=sl end
    local isFilter=filtering()
    for k,b in ipairs(slots) do
        local s=G.paperDoll[k]
        if roleChanged then b.slotInfo=s end
        local asset,dim,a,selected
        if insp then
            local sr=insp.slotMap[s.slot]
            asset=(sr and sr.icon) or b.empty
            dim=false
            a=(sr and (sr.id or sr.twohand)) and 1 or .55
            selected=insp.slot==s.slot
        else
            local id=w[s.slot] or nil
            asset=(GetInventoryItemTexture and GetInventoryItemTexture("player",s.slot)) or (id and G.icon(id)) or b.empty
            dim=not not (isFilter and current.lit and not current.lit[s.index])
            if page==G.enchantPage then dim=not G.canEnchant(s.slot) end
            a=dim and .34 or id and 1 or .65
            selected=isFilter and s.index==filter or not isFilter and not dim and s.index==index
            b.data=nil
        end
        local status
        if insp then
            local sr=insp.slotMap[s.slot]
            if sr and sr.id then status=sr.done and "pick" or sr.tier=="notbis" and "review" end
        elseif ranking(page) then
            local id=w[s.slot]
            local i=G.items[id]
            if id then
                if i and page~=2 and G.endgameLabel(i) then status="pick"
                elseif page==G.endgamePage then status=nil
                elseif i then
                    local mode=G.tabs[page]
                    local rank=s.slot==17 and i.offhand and i.offhand.rankMap[mode][id] or G.rank(i,mode)
                    if (rank and rank<=G.pickLimit) or (page==2 and i.rank14) then status="pick" end
                elseif not G.set[id] then status="review" end
            end
        end
        if status~=b.gearStatus then
            b.gearStatus=status
            if status=="pick" then b.rim:SetColorTexture(.38,.83,.61)
            elseif status=="review" then b.rim:SetColorTexture(.9,.37,.29)
            else b.rim:SetColorTexture(.54,.48,.30) end
        end
        if b.pTex~=asset then b.image:SetTexture(asset) b.pTex=asset end
        if b.pA~=a then b.image:SetAlpha(a) b.pA=a end
        if b.pDim~=dim then b.image:SetDesaturated(dim) b.pDim=dim end
        if b.pSel~=selected then b.selection:SetShown(selected) b.tick:SetShown(selected) b.pSel=selected end
        if b.IsMouseOver and b:IsMouseOver() and GameTooltip:IsOwned(b) then b:GetScript("OnEnter")(b) end
    end
end

local function createSlots(f)
    doll=frm("Frame",f,6,96,sideWidth,512)
    -- Prominent role/school badge right above the character model.
    roleButton=frm("Button",doll,74,2,234,36)
    fill(roleButton,0,0,234,36,.64,.56,.35,.42,0)
    fill(roleButton,1,1,232,34,.042,.098,.085,.92,1)
    fill(roleButton,7,5,26,26,.64,.56,.35,.75,2)
    roleButton.icon=tex(roleButton,"ARTWORK",8,6,24,24)
    roleButton.icon:SetTexCoord(.06,.94,.06,.94)
    roleButton.label=text(roleButton,"GameFontNormalMed2",40,0,136,36,"LEFT",1,.88,.58)
    roleButton.cue=text(roleButton,"GameFontNormalSmall",176,0,50,36,"RIGHT",.68,.82,.75)
    roleButton.high=addGlow(roleButton,.69,.89,.78,.32)
    roleButton:HookScript("OnMouseUp",rightClick)
    roleButton:SetScript("OnClick",function()
        if activeInsp then
            if #activeInsp.ev.idx.roles>1 and G.cycleInspectRole then
                G.cycleInspectRole(activeInsp.rec.guid)
                G.render(true)
                if GameTooltip:IsOwned(roleButton) then roleButton:GetScript("OnEnter")(roleButton) end
            end
        elseif #G.roles>1 then
            for n,role in ipairs(G.roles) do
                if role==G.role then
                    switchRole(n%#G.roles+1)
                    G.render(true)
                    if GameTooltip:IsOwned(roleButton) then roleButton:GetScript("OnEnter")(roleButton) end
                    break
                end
            end
        end
    end)
    roleButton:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        if activeInsp then
            local cName=classNames[activeInsp.rec.class] or activeInsp.rec.class
            GameTooltip:SetText(activeInsp.ev.roleLabel.." "..cName)
            GameTooltip:AddLine(#activeInsp.ev.idx.roles>1 and "Click to switch which role this player is checked against." or "Only one role for this class.",.88,.90,.85,true)
        else
            GameTooltip:SetText(G.role.role)
            GameTooltip:AddLine(#G.roles>1 and "Click to switch to the next role or spell school." or "Only one role for this class.",.88,.90,.85,true)
        end
        GameTooltip:Show()
    end)
    roleButton:SetScript("OnLeave",function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)

    dollName=text(doll,"GameFontNormalLarge",66,334,sideWidth-132,26,"CENTER",1,.93,.78)
    dollName:SetText(UnitName("player"))
    levelLine=text(doll,"GameFontHighlight",66,360,sideWidth-132,22,"CENTER")
    slotLabel=text(doll,"GameFontNormalMed2",68,392,sideWidth-136,30,"CENTER",.96,.83,.57,true)
    fallback=tex(doll,"ARTWORK",nil,nil,112,112)
    fallback:SetPoint("TOP",0,-118) fallback:Hide()
    model=frm("PlayerModel",doll,nil,nil,228,284)
    model:SetPoint("TOP",0,-44) model:EnableMouse(true)
    model:SetScript("OnMouseDown",function(self,mouse)
        if mouse=="LeftButton" then self.origin,self.start=GetCursorPosition(),angle self:SetScript("OnUpdate",turn) end
    end)
    model:SetScript("OnMouseUp",function(self,mouse) stopTurn(self) rightClick(self,mouse) end)
    model:SetScript("OnModelLoaded",function(self) self:SetFacing(angle) end)
    model:SetScript("OnHide",stopTurn)
    model:SetScript("OnEnter",function() slotLabel:SetText("Drag to rotate") end)
    model:SetScript("OnLeave",function() if gearPage() then local sl=slotName() slotLabel:SetText(sl) lastSlotLbl=sl end end)
    doll:SetScript("OnHide",function() stopTurn(model) modelReady,lastModelUnit=nil,nil model:ClearModel() end)
    slots={}
    local info=C_PaperDollInfo and C_PaperDollInfo.GetInventorySlotInfo or GetInventorySlotInfo
    for _,s in ipairs(G.dressSlots) do
        fill(doll,s.x,s.y,38,38,.035,.065,.058)
        fill(doll,s.x+1,s.y+1,36,36,.54,.48,.30,1,1)
        fill(doll,s.x+2,s.y+2,34,34,.035,.065,.058,1,2)
        local empty=info and select(2,info(s.token))
        dress[#dress+1]={slot=s.slot,icon=tex(doll,"ARTWORK",s.x+3,s.y+3,32,32),
            empty=empty or "Interface\\PaperDoll\\UI-PaperDoll-Slot-"..(s.slot==4 and "Shirt" or "Tabard")}
    end
    for _,s in ipairs(G.paperDoll) do
        local b=frm("Button",doll,s.x,s.y,38,38)
        slots[#slots+1],b.slotInfo,b.empty=b,s,(info and select(2,info(s.token))) or 134400
        fill(b,0,0,38,38,.035,.065,.058)
        b.rim=fill(b,1,1,36,36,.54,.48,.30,1,1)
        b.selection=fill(b,-2,-2,42,42,.96,.79,.46,1,2)
        fill(b,2,2,34,34,.035,.065,.058,1,3)
        b.image=tex(b,"ARTWORK",nil,nil,32,32)
        b.image:SetPoint("CENTER") b.image:SetTexCoord(.04,.96,.04,.96)
        b.tick=tex(b,"OVERLAY",nil,nil,11,11,"Interface\\ChatFrame\\ChatFrameExpandArrow")
        b.tick:SetVertexColor(1,.83,.49) b.tick:SetPoint("RIGHT",b,"LEFT",0,0)
        b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
        b:SetScript("OnEnter",function(self)
            local slot=self.slotInfo
            if activeInsp then
                local sr=activeInsp.slotMap[slot.slot]
                local lbl=sr and sr.label or slot.name
                slotLabel:SetText(lbl) lastSlotLbl=lbl
                local cName=classNames[activeInsp.rec.class] or activeInsp.rec.class
                local tipHead=activeInsp.ev.role.role.." "..cName.."  •  "..(sr and sr.state or "")
                local tipSub=sr and (sr.detail..(sr.enchant and ("  •  "..sr.enchant) or "")) or ""
                self.data={inspectTip={tipHead,tipSub}}
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
                local link=sr and sr.link
                if not link and sr and sr.id then _,link=G.itemInfo(sr.id) end
                if link then
                    GameTooltip:SetHyperlink(link)
                    if not G.db.tips then GameTooltip:AddLine(plain(tipHead),1,.85,.48,true) end
                else
                    GameTooltip:SetText(sr and sr.name or lbl)
                    if tipSub~="" then GameTooltip:AddLine(plain(tipSub),.9,.85,.77,true) end
                    if sr and sr.id and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(sr.id) end
                end
                GameTooltip:AddLine("Click to see BiS rankings for this slot.",1,.82,.4)
                GameTooltip:Show()
                return
            end
            self.data=nil
            slotLabel:SetText(slot.name) lastSlotLbl=slot.name
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(slot.name)
            local id=G.worn(slot.slot)
            GameTooltip:AddLine(id and (G.name(id) or "Loading...") or "Empty",.9,.85,.77,true)
            if self.gearStatus=="review" then GameTooltip:AddLine("Outside the shortlist. Click to compare.",1,.61,.48)
            elseif self.gearStatus=="pick" then GameTooltip:AddLine("Recommended for this mode.",.59,.9,.72) end
            if page==G.enchantPage and id and not G.canEnchant(slot.slot) then
                GameTooltip:AddLine("No enchant recommended for this item and role.",.74,.83,.78,true)
            elseif filtering() then
                GameTooltip:AddLine((filter==slot.index and not key) and "Click to clear the filter."
                    or current.lit[slot.index] and "Click to see targets." or "No remaining targets.",1,.82,.4)
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            if gearPage() then local sl=slotName() slotLabel:SetText(sl) lastSlotLbl=sl end
        end)
        b:HookScript("OnMouseUp",rightClick)
        b:SetScript("OnClick",function(self)
            if activeInsp then
                if activeInsp.slot==self.slotInfo.slot then
                    if G.clearInspectSlot then G.clearInspectSlot() end
                    G.render(true)
                elseif G.selectInspectSlot then
                    G.selectInspectSlot(self.slotInfo.slot)
                end
                return
            end
            if page==G.enchantPage and not G.canEnchant(self.slotInfo.slot) then return end
            local k=self.slotInfo.index
            if filtering() then if key then push({page,index,k}) else filter=filter~=k and k or nil G.render(true) end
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
    local path=DressUpTexturePath and DressUpTexturePath("NightElf") or "Interface\\DressUpFrame\\DressUpBackground-NightElf"
    local w,h=sideWidth+102,568
    local x,y=math.floor(w*.8),math.floor(h*2/3)
    for n,r in ipairs({{0,60,x,y},{x,60,w-x,y},{0,60+y,x,h-y},{x,60+y,w-x,h-y}}) do
        tex(f,"BACKGROUND",r[1],r[2],r[3],r[4],path..n,-7):SetVertexColor(.64,.83,.67)
    end
    fade(f,0,60,w,120,"VERTICAL",0,1) fade(f,0,335,w,293,"VERTICAL",1,.05)
    fade(f,0,60,110,h,"HORIZONTAL",.85,0) fade(f,sideWidth-114,60,216,h,"HORIZONTAL",0,1)
    fill(f,0,0,frameWidth,60,.024,.064,.057,.98,2)
    fill(f,0,59,frameWidth,1,.64,.61,.43,.24,3)
    tex(f,"ARTWORK",24,13,34,34,"Interface\\Icons\\INV_Misc_Book_04"):SetTexCoord(.06,.94,.06,.94)
end

function G.hitChanged()
    if not G.frame or not G.frame:IsShown() or key or not current or (page~=1 and page~=G.raidPage) then return false end
    local total,rating,modifier=G.spellHit()
    return current.hit~=total or current.rating~=rating or current.modifier~=modifier
end
local function equipSig(pos)
    return (GetInventoryItemLink and GetInventoryItemLink("player",pos)) or GetInventoryItemID("player",pos) or false
end
function G.equipChanged(slot)
    if not G.frame or not G.frame:IsShown() then return false end
    if slot and slot>=1 and slot<=19 then return equipSig(slot)~=renderedEquip[slot] end
    for pos=1,19 do if equipSig(pos)~=renderedEquip[pos] then return true end end
    return false
end
function G.itemVisible(id)
    if not G.frame or not G.frame:IsShown() or not current then return false end
    if page~=G.partyPage then return G.items[id] end
    for _,r in ipairs(current.rows) do
        if r.inspectItemId==id or (r.inspectLink and G.parse(r.inspectLink)==id) then return true end
    end
    return false
end
function G.onEnchantsPage() return G.frame and G.frame:IsShown() and page==G.enchantPage end
function G.onPartyPage(sub) return G.frame and G.frame:IsShown() and page==G.partyPage and (not sub or index==sub) end
function G.pushDetail(dest) if G.frame and G.frame:IsShown() then push(dest) end end

local function editPreset(parent,initial)
    if not initial then
        if presetEditor and presetEditor:IsShown() then presetEditor.input:ClearFocus() presetEditor:Hide() end
        return
    end
    if not presetEditor then
        local panel=frm("Frame",parent,bodyX+36,155,610,40)
        presetEditor=panel panel:Hide()
        local input=frm("EditBox",panel,8,3,350,32,"InputBoxTemplate")
        panel.input=input input:SetAutoFocus(false) input:SetMaxLetters(24)
        local function save() G.barAction("save",input:GetText()) end
        local function cancel() G.barAction("cancel") end
        input:SetScript("OnEnterPressed",save) input:SetScript("OnEscapePressed",cancel)
        button(panel,"Save",379,5,100,save).under:Show()
        button(panel,"Cancel",489,5,100,cancel)
    end
    if not presetEditor:IsShown() then
        presetEditor:Show()
        presetEditor.input:SetText(initial)
        presetEditor.input:SetFocus()
        presetEditor.input:HighlightText()
    end
end

local tierOpen=true
local expanded={1,9,2,3,4,5,6,7,8}
local collapsed={1,9,6,7,8}
local function ensureNav(f,n)
    local b=nav[n]
    if b then return b end
    b=line(f,25,137+(n-1)*42,sideWidth-50,40,true)
    b.label=text(b,"GameFontNormalMed2",18,0,sideWidth-74,40,nil,.84,.79,.71)
    b:SetScript("OnClick",function()
        if page==6 then if G.closeBarPrompt then G.closeBarPrompt() end index=n G.render(true)
        elseif page==4 then
            local dest=b.dest
            if dest==9 then tierOpen=not tierOpen end
            selectPage(4,dest)
        else selectPage(page,n) end
    end)
    nav[n]=b
    return b
end

local function createSubHeaders(f)
    modeBar=frm("Frame",f,bodyX+24,142,width,30)
    fill(modeBar,10,29,width-20,1,.64,.61,.43,.18)
    modeBar:Hide()
    repBar=frm("Frame",f,bodyX+35,142,605,42)
    repBar.standing=text(repBar,"GameFontNormal",0,0,265,15,"LEFT",1,.88,.55)
    repBar.detail=text(repBar,"GameFontHighlightSmall",265,0,340,15,"RIGHT",.82,.88,.83)
    fill(repBar,0,17,605,12,.64,.61,.43,.28,0)
    fill(repBar,1,18,603,10,.02,.045,.04,.95,1)
    repBar.fill=fill(repBar,1,18,2,10,.34,.78,.36,.92,2)
    for k=1,3 do fill(repBar,math.floor(605*k/4),18,1,10,.92,.88,.72,.28,3) end
    repBar.goalMark=fill(repBar,302,15,2,16,1,.84,.32,1,4)
    local ticks={{4,"Neutral",0,"LEFT"},{5,"Friendly",151,"CENTER"},{6,"Honored",302,"CENTER"},{7,"Revered",454,"CENTER"},{8,"Exalted",605,"RIGHT"}}
    repBar.ticks={}
    for _,tk in ipairs(ticks) do
        local x=tk[4]=="LEFT" and 0 or tk[4]=="RIGHT" and 535 or tk[3]-35
        local lbl=text(repBar,"GameFontNormalSmall",x,30,70,12,tk[4],.58,.67,.62)
        lbl:SetText(tk[2])
        repBar.ticks[tk[1]]=lbl
    end
    repBar:Hide()
end

local function renderModes(modes)
    local show=modes and #modes>0 or false
    modeBar:SetShown(show)
    if not show then return false end
    local x=10
    for k,m in ipairs(modes) do
        local b=modeButtons[k]
        if not b then
            b=button(modeBar,"",x,0,80,function(self) if self.modeRun then self.modeRun() end end)
            modeButtons[k]=b
        end
        local w=math.max(66,#m.label*7+24)
        b:ClearAllPoints() b:SetPoint("TOPLEFT",x,0) b:SetSize(w,28)
        b.label:SetSize(w,28) b.label:SetText(m.label)
        b.under:ClearAllPoints() b.under:SetPoint("TOPLEFT",8,-26) b.under:SetSize(w-16,2)
        b.modeRun=m.run
        active(b,m.active==true)
        b:Show()
        x=x+w+6
    end
    for k=#modes+1,#modeButtons do modeButtons[k]:Hide() end
    return true
end

local function renderRepBar(info)
    local show=info~=nil
    repBar:SetShown(show)
    if not show then return false end
    local col=repColors[info.reaction] or {.72,.78,.74}
    repBar.standing:SetTextColor(col[1],col[2],col[3])
    repBar.standing:SetText(info.label..(info.reached and (info.tierGoal and "  •  Tier 0.5 standing met" or "  •  Goal reached") or ""))
    repBar.detail:SetText(info.detail..(not info.reached and info.goalLabel and ("  •  Goal  "..info.goalLabel) or ""))
    local fw=math.floor(603*(info.pct or 0))
    repBar.fill:SetShown(fw>0)
    if fw>0 then
        repBar.fill:SetWidth(math.max(2,fw))
        repBar.fill:SetColorTexture(col[1],col[2],col[3],.92)
    end
    local gx=math.max(1,math.min(602,math.floor(605*(info.goalPct or 1))-1))
    repBar.goalMark:ClearAllPoints() repBar.goalMark:SetPoint("TOPLEFT",gx,-15)
    for r,lbl in pairs(repBar.ticks) do
        if r==info.goal then lbl:SetTextColor(1,.86,.48)
        elseif info.reaction and r<=info.reaction then lbl:SetTextColor(.74,.86,.78)
        else lbl:SetTextColor(.52,.61,.56) end
    end
    return true
end

local function build()
    local f=frm("Frame",UIParent,nil,nil,frameWidth,628,nil,"BurgersGrimoireJournal")
    G.frame=f f:Hide() f:SetFrameStrata("DIALOG") f:SetToplevel(true) f:SetClampedToScreen(true)
    f:SetClampRectInsets(0,0,0,0) f:SetMovable(true) f:EnableMouse(true) f:EnableMouseWheel(true)
    f:HookScript("OnMouseUp",rightClick) f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving)
    f:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        local x,y=self:GetCenter()
        if x and y then G.db.position={x*self:GetScale(),y*self:GetScale()} end
    end)
    f:HookScript("OnHide",function()
        editPreset(f,nil)
        if G.closeBarPrompt then G.closeBarPrompt() end
        for _,b in ipairs(slots) do if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end
        for _,row in ipairs(rows) do if GameTooltip:IsOwned(row) then GameTooltip:Hide() end end
    end)
    f:SetScript("OnMouseWheel",function(_,d) move(offset-d*42) end)
    tinsert(UISpecialFrames,f:GetName())
    moonwell(f)
    local sizes={96,86,80,78,100,80,62}
    local gap=30
    local sum=gap*(#sizes-1)
    for _,w in ipairs(sizes) do sum=sum+w end
    local x=math.floor((frameWidth-sum)/2)
    for n,tab in ipairs(G.tabOrder) do
        local lbl=(G.tabLabels and G.tabLabels[tab]) or G.tabs[tab]
        tabs[tab]=button(f,lbl,x,12,sizes[n],function()
            if tab==1 then selectPage(lastBestMode)
            elseif tab==G.partyPage then selectPage(G.partyPage,1)
            else selectPage(tab) end
        end,true)
        x=x+sizes[n]+gap
    end
    opts=frm("Button",f,frameWidth-82,14,32,32)
    opts:HookScript("OnMouseUp",rightClick)
    opts:SetScript("OnClick",function() if page==6 then if #history>0 then goBack() else f:Hide() end else push("options") end end)
    opts.icon=tex(opts,"ARTWORK",nil,nil,20,20,"Interface\\Buttons\\UI-OptionsButton")
    opts.icon:SetPoint("CENTER")
    opts.icon:SetVertexColor(.89,.84,.68)
    opts.under=fill(opts,6,30,20,2,.87,.73,.43,.95)
    opts.under:Hide()
    addGlow(opts,.69,.89,.78,.32)
    opts:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(page==6 and "Close options" or "Options")
        GameTooltip:Show()
    end)
    opts:SetScript("OnLeave",function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
    button(f,"X",frameWidth-45,16,32,function() f:Hide() end)
    back=button(f,"< Back",bodyX+24,75,74,goBack)
    hideDone=button(f,"Hide completed",frameWidth-178,75,146,function() G.db.hideDone=not G.db.hideDone G.render(true) end)
    createSlots(f)
    createSubHeaders(f)
    navTitle=text(f,"GameFontNormalLarge",33,88,sideWidth-66,34)
    for n=1,math.max(9,#G.runOrder) do ensureNav(f,n) end
    title=text(f,"GameFontNormalLarge",bodyX+35,75,627,30,nil,.96,.84,.60)
    summary=text(f,"GameFontHighlight",bodyX+35,106,627,35,nil,.79,.86,.81,true)
    local function measure(font) local t=f:CreateFontString(nil,"OVERLAY",font) t:SetWordWrap(true) t:Hide() return t end
    measureName,measureSub,measureFont=measure("GameFontNormalMed2"),measure("GameFontHighlight"),"GameFontNormalMed2"
    scroll=frm("ScrollFrame",f,bodyX+24,150,width,height)
    child=frm("Frame",scroll,nil,nil,width,height)
    scroll:SetScrollChild(child)
    slider=frm("Slider",f,bodyX+654,151,19,height-2)
    slider:SetOrientation("VERTICAL") slider:SetValueStep(1)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    slider.track=fill(slider,8,0,3,height-2,.11,.055,.02,.45)
    slider:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
    slider:GetThumbTexture():SetSize(17,28)
    slider:SetScript("OnValueChanged",function(_,value) if current and not updating then offset=clamp(value) draw(false) end end)
    foot=text(f,"GameFontHighlight",bodyX+35,571,455,39,nil,.76,.84,.79,true)
    action=button(f,"",bodyX+506,579,162,function()
        if current.search then search(current.search)
        elseif current.pin then showDestination(current.pin)
        elseif current.actionFn then current.actionFn()
        elseif page==6 then G.db.position=nil G.resize() end
    end)
    G.resize()
end

local sections={"Best items","Best items","Dungeons","Progression","Reputations","Preferences","Best items","Vendors","Enchants","Party"}
local function renderPass(f,reset)
    for pos=1,19 do renderedEquip[pos]=equipSig(pos) end
    if (page~=6 or index~=G.barsOption) and G.closeBarPrompt then G.closeBarPrompt() end
    if page==G.enchantPage then
        local selected=G.enchantIndex(index)
        if index~=selected then
            index,last[page],history,key,reset=selected,selected,{},nil,true
        end
    end
    current=G.view(page,index,key,filter)
    if page==G.enchantPage and key and key:sub(1,2)=="en" and not current.key then
        history,key,reset={},nil,true
    end
    activeInsp=G.activeInspect and G.activeInspect(page,index,key) or nil
    if page==3 and key then local _,lit=G.runStats(index) current.lit=lit end
    local showHide=page==8 and index==2 and not key and (current.completed or G.db.hideDone) or false
    hideDone:SetShown(showHide)
    hideDone.label:SetText(G.db.hideDone and "Show completed" or "Hide completed")
    opts.under:SetShown(page==6)
    opts.icon:SetVertexColor(page==6 and 1 or .89,page==6 and .85 or .84,page==6 and .52 or .68)
    local showBack=(page==3 and index~=0) or #history>0 or current.barPrompt or (page==G.partyPage and activeInsp~=nil) or false
    back:SetShown(showBack)
    scroll:SetShown(not current.editPreset)
    editPreset(f,current.editPreset)
    refreshSlots()
    local gp=gearPage()
    navTitle:SetShown(not gp)
    if not gp then navTitle:SetText(sections[page]) end
    for n,b in pairs(tabs) do active(b,n==1 and ranking(page) or n==page) end
    local navList=not gp and G.nav[page] or nil
    if page==4 and index>=2 and index<=5 then tierOpen=true end
    local order=page==4 and (tierOpen and expanded or collapsed)
    for n=1,math.max(#nav,order and #order or navList and #navList or 0) do
        local dest=order and order[n] or (not order and n)
        local b,label=ensureNav(f,n),navList and navList[dest] or nil
        b.dest=dest
        b:SetShown(label~=nil)
        if label then
            local selected=index==dest
            local child=page==4 and dest>=2 and dest<=5
            local indent=child and 42 or 18
            box(b.label,indent,0,sideWidth-56-indent,40)
            if page==4 and dest==9 then
                local icon=tierOpen and "UI-MinusButton-Up" or "UI-PlusButton-Up"
                label="|TInterface\\Buttons\\"..icon..":16:16|t  "..label
            end
            b.selected:SetShown(selected) b.stripe:SetShown(selected)
            local cleared=child and G.stageDone(dest-1)
            b.label:SetText(cleared and ("|T"..G.checkTexture..":15:15|t |cffbdbab4"..label.."|r") or (selected and "|cfffff2ba"..label.."|r" or label))
        end
    end
    local titleX=showBack and (bodyX+104) or (bodyX+35)
    local rightEdge=showHide and (frameWidth-188) or (frameWidth-35)
    title:ClearAllPoints() title:SetPoint("TOPLEFT",titleX,-75) title:SetWidth(math.max(180,rightEdge-titleX))
    title:SetText(current.title) summary:SetText(current.summary)
    local hasModes=renderModes(not current.editPreset and current.modes or nil)
    local hasRep=not hasModes and renderRepBar(not current.editPreset and current.repBar or nil)
    if hasModes then repBar:Hide() end
    local cmd=current.search and "Search Auctionator"
        or current.pin and (not key or (key:byte(1)==105 and G.items[tonumber(key:sub(2))].stage)) and "Show on map"
        or current.actionLabel
        or page==6 and index==1 and "Center journal"
    action:SetShown(not not cmd)
    if cmd then action.label:SetText(cmd) end
    foot:SetWidth(cmd and 455 or 625) foot:SetText(current.foot)
    local compact=hasModes and current.summary==""
    if hasModes then
        modeBar:ClearAllPoints()
        modeBar:SetPoint("TOPLEFT",bodyX+24,compact and -109 or -142)
    end
    local topY=hasRep and 190 or compact and 145 or hasModes and 178 or 150
    local listHeight=((not cmd and current.foot=="") and 612 or 566)-topY
    if listHeight~=height or topY~=scrollTop then
        height,scrollTop=listHeight,topY
        scroll:ClearAllPoints() scroll:SetPoint("TOPLEFT",bodyX+24,-topY) scroll:SetSize(width,height)
        slider:ClearAllPoints() slider:SetPoint("TOPLEFT",bodyX+654,-(topY+1)) slider:SetSize(19,height-2)
        slider.track:SetSize(3,height-2)
    end
    local total,items=0,G.items
    for _,r in ipairs(current.rows) do
        if r.section then r.h=32
        else
            local item=items[r.id]
            r.caption=(item and not item.variant and not r.noSchool and G.schoolTag(item) or "")..r.name
            local state,rank=r.state,nil
            if not r.required and state:byte(1)==35 then
                if #state==2 then rank,state=state:sub(2),""
                else rank=state:match("^#(%d+)") if rank then state=state:gsub("^#%d+%s*",""):gsub("^•%s*","") end end
            end
            r.badge=r.grade or rank
            r.description=r.done and plain(r.sub) or r.sub
            if r.comparison then state=r.comparison if page~=G.raidPage then r.description=G.origin(item) end end
            r.displayState=(r.recent and "New  •  " or "")..(r.done and plain(state) or state)
            r.more=r.deletePreset or (r.pin and r.link)
            r.inset=r.more and 84 or 0
            local hasIcon=item or r.spellIcon or r.number or r.option or r.pin or r.done or (r.portrait and SetPortraitTextureFromCreatureDisplayID)
            r.x=(r.feature and hasIcon) and 83 or r.required and 68 or hasIcon and 56 or 12
            if r.badge then r.x=r.x+31 end
            r.stateW=r.displayState=="" and 1 or math.min(260,math.max(45,#plain(r.displayState)*8+10))
            r.w=width-r.x-r.stateW-21-r.inset
            local font=r.feature and "GameFontNormalLarge" or "GameFontNormalMed2"
            if measureFont~=font then measureName:SetFontObject(font) measureFont=font end
            if measureNameW~=r.w then measureName:SetWidth(r.w) measureNameW=r.w end
            measureName:SetText(r.caption)
            r.titleH=math.max(r.feature and 26 or 20,math.ceil(measureName:GetStringHeight())+1)
            if r.description=="" then r.bodyH=16
            else
                local sw=width-r.x-12-r.inset
                if measureSubW~=sw then measureSub:SetWidth(sw) measureSubW=sw end
                measureSub:SetText(r.description)
                r.bodyH=math.max(16,math.ceil(measureSub:GetStringHeight())+1)
            end
            r.h=math.max(r.feature and 80 or r.required and 49 or (item or r.spellIcon) and 54 or 47,r.titleH+r.bodyH+12)
        end
        r.y=total total=total+r.h
    end
    limit=math.max(0,total-height)
    local start=current.rows[current.start or 1]
    local saved=clamp(reset and (start and start.y or 0) or offset)
    child:SetSize(width,math.max(total,height))
    if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
    slider:SetMinMaxValues(0,math.max(1,limit))
    slider:SetShown(limit>0)
    offset=saved
    updating=true slider:SetValue(saved) updating=false
    draw(true)
end
function G.render(reset)
    local f=G.frame
    if not f or not f:IsShown() then return end
    local start=debugprofilestop and debugprofilestop()
    G.withPass(renderPass,f,reset)
    if start then G.measure("Journal",start) end
end

function G.open(tab,k,detailKey)
    mapReturn=nil
    if not G.frame then build() end
    if not tab and G.frame:IsShown() then G.frame:Hide() return end
    G.frame:Show()
    local restore=resume and not tab
    resume=nil
    if restore then G.render() return end
    if not tab then
        local run=activeRun()
        if run then tab,k=3,run elseif current and page~=3 and page~=6 then G.render() return else tab=1 end
    end
    if detailKey then
        remember()
        page,index,key,filter=tab,k or 1,detailKey,nil
        history={{page,index}}
        if G.clearInspectSlot then G.clearInspectSlot() end
        G.render(true)
        return
    end
    selectPage(tab,k)
end
function G.refreshBarsPage(reset) if page==6 and index==G.barsOption and G.frame and G.frame:IsShown() then G.render(reset) end end
function G.openOptions() if G.frame and G.frame:IsShown() then if page~=6 then push("options") end else G.open(6,1) end end
local slashTabs={guide=1,pve=1,raid=G.raidPage,endgame=G.endgamePage,pvp=2,runs=3,tier=4,rep=5,enchants=G.enchantPage,enchant=G.enchantPage,party=G.partyPage,inspect=G.partyPage}
function G.command(msg)
    local arg=(msg or ""):match("^%s*(%S*)"):lower()
    if arg=="test" then G.preview()
    elseif arg=="perf" then G.reportTiming()
    elseif arg=="reset" then G.db.position=nil G.resize() G.say("Journal centered.")
    elseif arg=="options" then G.openOptions()
    elseif arg=="bars" or arg=="retry" then
        if G.closeBarPrompt then G.closeBarPrompt() end
        G.open(6,G.barsOption)
        if arg=="retry" and G.barAction then G.barAction("retry") end
    elseif arg=="minimap" then
        G.db.minimap=not G.db.minimap G.updateMinimap()
        if page==6 then G.render() end
        G.say(G.db.minimap and "Minimap button shown." or "Minimap button hidden. Type /burger minimap to restore it.")
    elseif arg=="ah" then
        if G.mageSchool then G.open(1,10) push("i14152")
        elseif G.class=="WARRIOR" then G.open(1,6) push("i12640")
        else G.open(8,1) end
    elseif arg=="reals" then G.open(8,1)
    elseif arg=="honor" then G.open(8,2)
    elseif arg=="help" then G.say("/burger  •  pve, raid, pvp, endgame, runs, tier, rep, reals, honor, enchants, party, ah, bars, retry, options, minimap, test, perf, reset")
    elseif arg=="" then G.open()
    else
        local n=slashTabs[arg]
        if n then G.open(n) else G.say("Type /burger help for journal commands.") end
    end
end
