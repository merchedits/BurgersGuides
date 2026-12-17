-- Offline Lua 5.1 fixture. The optional second argument points at an unpacked Auctionator release.
local folder=arg[1] or "BurgersGrimoire"
local G,frames,messages,timers,tipLines={},{},{},{},{}
local equip,bag,bank,complete,active,rolls,loot={},{},{},{},{},{},{}
local mt={}
local barFrame
mt.__index=mt
function CreateFrame(kind,name,parent,template)
    local f=setmetatable({name=name,kind=kind,parent=parent,template=template,visible=true,scripts={},children={}},mt)
    if parent then table.insert(parent.children,f) end
    if name then _G[name]=f end
    table.insert(frames,f)
    return f
end
for name in ("SetClampRectInsets SetTextColor SetVertexColor SetShadowOffset SetBlendMode SetFontObject HighlightText SetFrameStrata SetToplevel SetClampedToScreen SetMovable EnableMouse RegisterForDrag StartMoving StopMovingOrSizing EnableMouseWheel SetPortraitToAsset SetScale ClearAllPoints SetAutoFocus SetMaxLetters SetFocus ClearFocus SetJustifyH SetJustifyV SetWordWrap SetAllPoints SetColorTexture SetTexCoord SetHighlightTexture SetBackdrop SetBackdropColor SetBackdropBorderColor SetOwner SetHyperlink SetTexture RegisterEvent LockHighlight UnlockHighlight SetEnabled"):gmatch("%S+") do mt[name]=function() end end
function mt:SetUnit(unit) self.unit=unit return not self.unavailable end
function mt:ClearModel() self.unit=nil end
function mt:RefreshUnit() self.refreshed=(self.refreshed or 0)+1 end
function mt:SetFacing(v) self.facing=v end
function mt:GetEffectiveScale() return 1 end
function mt:GetParent() return self.parent end
function mt:GetScript(k) return self.scripts[k] end
function mt:GetFrameLevel() return 1 end
function mt:SetFrameLevel(n) self.level=n end
function mt:RegisterForClicks(...) self.clicks={...} end
function mt:SetScript(k,v) self.scripts[k]=v end
function mt:SetMaxLines(n) self.maxLines=n end
function mt:SetDesaturated(v) self.desaturated=v end
function mt:SetAlpha(a) self.alpha=a end
function mt:RegisterUnitEvent(name,unit) self[name]=unit end
function mt:HookScript(k,fn)
    local original=self.scripts[k]
    self.scripts[k]=function(...)
        if original then original(...) end
        fn(...)
    end
end
function mt:Fire(k,...) if self.scripts[k] then return self.scripts[k](self,...) end end
function mt:CreateFontString() return CreateFrame("Font",nil,self) end
function mt:CreateTexture(_,layer,_,sub)
    local f=CreateFrame("Texture",nil,self)
    f.layer,f.sub=layer,sub or 0
    return f
end
function mt:SetTexture(asset) self.asset=asset end
function mt:SetFocus() self.focus=true end
function mt:ClearFocus() self.focus=false end
function mt:HasFocus() return self.focus end
function mt:IsVisible() return self.visible and (not self.parent or self.parent:IsVisible()) end
ChatFrameUtil={InsertLink=function() end}
ChatEdit_InsertLink=ChatFrameUtil.InsertLink
function hooksecurefunc(t,k,fn)
    if type(t)=="string" then t,k,fn=_G,t,k end
    local original=t[k]
    t[k]=function(...) original(...) fn(...) end
end
function PanelTemplates_SelectTab(b) b.active=true end
function PanelTemplates_DeselectTab(b) b.active=false end
function mt:GetName() return self.name end
function mt:GetWidth() return self.w or 1200 end
function mt:GetHeight() return self.h or 800 end
function mt:SetScrollChild(child) self.content=child end
function mt:SetVerticalScroll(px) self.scroll=px end
function mt:SetThumbTexture(asset) self.thumb=self:CreateTexture() self.thumb:SetTexture(asset) end
function mt:GetThumbTexture() return self.thumb end
function mt:SetOrientation(o) self.orientation=o end
function mt:SetValueStep(v) self.step=v end
function mt:SetMinMaxValues(m,n) self.limit=n end
function mt:SetValue(v)
    assert(v>=0 and v<=self.limit)
    if v~=self.value then self.value=v self:Fire("OnValueChanged",v) end
end
function mt:SetSize(w,h) self.w=w self.h=h end
function mt:SetWidth(w) self.w=w end
function mt:SetPoint(anchor,x,y,dx,dy) self.anchor=anchor self.x=x self.y=y self.dx=dx self.dy=dy end
function mt:SetTitle(t) self.title=t end
function mt:SetText(t) self.text=t self:Fire("OnTextChanged") end
function mt:GetStringHeight() return self.text=="" and 0 or 15*math.max(1,math.ceil(#self.text*7/self.w)) end
function mt:GetText() return self.text end
function mt:SetShown(v) self.visible=v end
function mt:IsShown() return self.visible end
function mt:Show() self.visible=true end
function mt:Hide() self.visible=false self:Fire("OnHide") end
function mt:IsOwned() return false end
function mt:GetOwner() return nil end
function mt:AddLine(s) table.insert(tipLines,s) end
function mt:NumLines() return #tipLines end
function mt:AddMessage(s) table.insert(messages,s) end
function mt:GetItem() return "loot",self.link end
UIParent=CreateFrame("UI")
GameTooltip=CreateFrame("Tooltip")
ItemRefTooltip=CreateFrame("Tooltip")
ShoppingTooltip1=CreateFrame("Tooltip")
ShoppingTooltip2=CreateFrame("Tooltip")
DEFAULT_CHAT_FRAME=CreateFrame("Chat")
AuctionFrame=CreateFrame("AH")
UISpecialFrames,SlashCmdList,tinsert={},{},table.insert
function UnitName() return "Aldric" end
local class,faction=os.getenv("GRIMOIRE_CLASS") or "MAGE","Alliance"
function UnitClass() return "Mage",class end
function UnitFactionGroup() return faction end
function GetInventoryItemID(_,pos) return equip[pos] end
function GetInstanceInfo() return "Scholomance","party",nil,nil,nil,nil,nil,289 end
local now=51
function GetTime() return now end
function GetNumLootItems() return #loot end
local function link(id) if id then return "|cff0070dd|Hitem:"..id..":0|h[Example]|h|r" end end
function GetLootSlotLink(n) return link(loot[n]) end
function GetLootRollItemLink(n) return link(rolls[n]) end
function GetLootRollItemInfo(n) return 0,"test",1,3,true,n~=5 end
function IsModifiedClick() return false end
function SetItemRef(id) assert(id:match("^item:")) end
C_Timer={After=function(n,fn) if n==0 then fn() else timers[#timers+1]=fn end end}
local unlisted={
    [900001]={"INVTYPE_WEAPON",2,7},[900002]={"INVTYPE_2HWEAPON",2,10},
    [900003]={"INVTYPE_WEAPON",2,15},[900004]={"INVTYPE_RANGEDRIGHT",2,19},
    [900005]={"INVTYPE_ROBE",4,1},[900006]={"INVTYPE_FINGER",4,0},
    [900007]={"INVTYPE_BODY",4,1},[900008]={"INVTYPE_PLATE",4,4}
}
C_Item={
    GetItemInfoInstant=function(id)
        local t=unlisted[id]
        if t then return id,nil,nil,t[1],nil,t[2],t[3] end
    end,
    GetItemInfo=function(id) return G.items[id] and G.items[id].name,link(id) end,
    GetItemIconByID=function(id) return id end,
    GetItemCount=function(id,include)
        local total=(bag[id] or 0)+(include and (bank[id] or 0) or 0)
        for _,v in pairs(equip) do if id==v then total=total+1 end end
        return total
    end
}
C_QuestLog={IsQuestFlaggedCompleted=function(q) return complete[q] end,IsOnQuest=function(q) return active[q] end}
C_CurrencyInfo={GetCurrencyInfo=function()return {quantity=63} end}
local post,unitPost
if not os.getenv("LEGACY") then
    Enum={TooltipDataType={Item=0,Unit=2}}
    TooltipDataProcessor={AddTooltipPostCall=function(kind,fn) if kind==0 then post=fn else unitPost=fn end end}
end
local function hover(id,detail)
    IsAltKeyDown=function() return detail end
    tipLines={}
    GameTooltip.link=link(id)
    GameTooltip:Fire("OnTooltipCleared")
    GameTooltip:Show()
    for n=1,2 do
        if post then post(GameTooltip,{id=id}) else GameTooltip:Fire("OnTooltipSetItem") end
    end
    IsAltKeyDown=nil
    return table.concat(tipLines," ")
end
for file in io.lines(folder.."/BurgersGrimoire.toc") do
    if file:match("%.lua$") then assert(loadfile(folder.."/"..file))("BurgersGrimoire",G) end
    if file=="Bars.lua" then barFrame=frames[#frames] end
end
local bus=frames[#frames]
local function event(...) bus:Fire("OnEvent",...) end
equip={[1]=10041,[2]=7673,[3]=13013,[5]=272722,[6]=16702,[7]=272723,[8]=272701,[9]=16703,[10]=16705,[11]=11977,[12]=17768,[13]=17774,[14]=18371,[15]=13860,[16]=274647,[17]=221344,[18]=287036}
class="DEATHKNIGHT"
event("PLAYER_LOGIN")
assert(not G.db and not SlashCmdList.BURGERSGRIMOIRE)
class,faction=os.getenv("GRIMOIRE_CLASS") or "MAGE","Neutral"
event("PLAYER_LOGIN")
assert(not G.db and not SlashCmdList.BURGERSGRIMOIRE)
faction=os.getenv("GRIMOIRE_FACTION") or "Alliance"
Minimap=CreateFrame("Minimap",nil,UIParent)
Minimap:SetSize(140,140)
function Minimap:GetCenter() return 300,300 end
function Minimap:GetEffectiveScale() return .75 end
local marketChanged
Auctionator={API={v1={RegisterForDBUpdate=function(_,fn) marketChanged=fn end}}}
event("PLAYER_LOGIN")
Auctionator=nil
-- Fixture ready
if os.getenv("GRIMOIRE_GUIDES") then
    equip,bag,bank={},{},{}
    dofile("tests/classes.lua")(G,equip,bag,bank,complete,active,hover,event,frames)
    return
end
if class=="WARRIOR" then
    equip,bag,bank={},{},{}
    dofile("tests/warrior.lua")(G,equip,bag,bank,complete,active,hover,event)
    return
end
do
    local function showsRate(view,id)
        for _,r in ipairs(view.rows) do
            if r.id==id and r.sub:find("9.5% drop",1,true) and not r.sub:find("~",1,true) then return true end
        end
    end
    assert(showsRate(G.view(1,6,"i16686"),16686))
    assert(showsRate(G.view(1,6,"i226935"),16686))
    assert(showsRate(G.view(3,1),16686))
    assert(hover(16686,true):find("9.5% drop",1,true) and not hover(16686,true):find("~",1,true))
    assert(not hover(16686):find("9.5% drop",1,true))
    -- Dungeon Tier 0 drops should show "Tier 0" + drop % without "Save for stage" or duplicated set-swap text
    local savedEq=equip
    equip={[3]=272724,[5]=272722,[1]=272721,[7]=272723}
    local strat=G.view(3,4)
    local foundT0
    for _,r in ipairs(strat.rows) do
        if r.id==16687 then foundT0=r end
        assert(not (r.sub and r.sub:find("Save for stage",1,true)),"Dungeon row should not say Save for stage")
        assert(not (r.sub and r.sub:find("Lose ",1,true)),"Dungeon row should not duplicate set-swap Lose text")
    end
    assert(foundT0 and foundT0.sub:match("^%d+%.?%d*%% drop$") and foundT0.state:find("Tier 0",1,true),foundT0 and (foundT0.state.." / "..foundT0.sub) or "missing 16687")
    equip=savedEq
    assert(not G.items[226935].dropLabel and not G.items[16683].dropLabel and not G.items[272411].dropLabel)
    local original,api=equip,C_CurrencyInfo
    equip={}
    C_CurrencyInfo={GetCurrencyInfo=function(id) return {quantity=({[3469]=80,[1792]=5000})[id]} end}
    local plan=G.realsPlan()
    assert(plan.cost==375 and plan.short==295 and plan.next.id==272411)
    G.editPlan(plan.next)
    assert(G.realsPlan().remaining==300 and G.realsPlan().next.id==272406)
    G.editPlan(G.realChoice(272411))
    bank[272411]=1
    assert(G.realsPlan().short==220 and G.realsPlan().next.id==272406)
    bank[272411]=nil
    local honor=G.honorPlan()
    assert(honor.base==59200 and honor.seals==16650 and honor.short==70850)
    equip[3],bank[272749],bag[275229]=272724,1,1
    honor=G.honorPlan()
    assert(honor.base==45350 and honor.seals==12150 and honor.marks[20559]==25 and honor.marks[20558]==25)
    bank[272749],bag[275229]=nil,nil
    local link="currency:3469"
    GetMerchantNumItems=function() return 3 end
    GetMerchantItemID=function(n) return ({272411,272724,275229})[n] end
    GetMerchantItemCostInfo=function(n) return n==2 and 2 or 1 end
    GetMerchantItemCostItem=function(n,k)
        if n==1 then return nil,85,link end
        if k==2 then return nil,14,"item:20559" end
        return nil,n==2 and 6450 or 2000,"currency:1792"
    end
    G.readVendor()
    assert(G.realsPlan().cost==385 and G.db.offers[272724].marks==14 and G.honorPlan().seals==16400)
    link="item:272407"
    G.readVendor()
    assert(G.realsPlan().cost==385)
    link=nil
    G.readVendor()
    assert(G.realsPlan().cost==385)
    C_CurrencyInfo=nil
    assert(not G.realsPlan().short and not G.honorPlan().short)
    GetMerchantNumItems,GetMerchantItemID,GetMerchantItemCostInfo,GetMerchantItemCostItem=nil,nil,nil,nil
    G.db.offers,G.db.realPlans=nil,nil
    equip,C_CurrencyInfo=original,api
end
do
    local function boss(n,alt)
        local guid="Creature-0-1-289-0-"..n.."-abc"
        tipLines={}
        GameTooltip:Fire("OnTooltipCleared")
        GameTooltip.GetUnit=function() return "Boss","mouseover" end
        UnitGUID=function() return guid end
        IsAltKeyDown=function() return alt end
        for pass=1,2 do
            if unitPost then unitPost(GameTooltip,{guid=guid}) else GameTooltip:Fire("OnTooltipSetUnit") end
        end
        IsAltKeyDown,UnitGUID,GameTooltip.GetUnit=nil,nil,nil
        return table.concat(tipLines," ")
    end
    local text=boss(1853)
    assert(text:find("Magister's Crown") and text:find("Alt") and select(2,text:gsub("Bonecreeper Stylus",""))==1)
    assert(boss(1853,true):find("Witchblade") and boss(1853,true):find("Headmaster") and boss(11070)=="")
    local necklace=boss(10997)
    assert(necklace:find("Nacreous Shell Necklace") and necklace:find("Pre%-raid #1") and necklace:find("|T22403:"))
    assert(boss(10440):find("Tier 0") and boss(9030):find("Check set"))
    -- Some unit frames only pass a token to SetUnit. A tooltip can rebuild without clearing.
    tipLines={}
    UnitGUID=function(token) assert(token=="target") return "Creature-0-1-329-0-10997-abc" end
    GameTooltip:SetUnit("target")
    GameTooltip:SetUnit("target")
    assert(select(2,table.concat(tipLines):gsub("Nacreous Shell Necklace",""))==1)
    tipLines={}
    GameTooltip:SetUnit("target")
    assert(table.concat(tipLines):find("Nacreous Shell Necklace"))
    local previous=#tipLines
    GameTooltipTextLeft2={GetText=function() return tipLines[2] end}
    for j=1,previous do tipLines[j]="Other tooltip content" end
    GameTooltip:SetUnit("target")
    assert(table.concat(tipLines):find("Nacreous Shell Necklace"))
    -- Another tooltip addon shifting lines above our heading must not trigger a duplicate block.
    local shifted=#tipLines
    table.insert(tipLines,1,"Addon header")
    for j=1,#tipLines do _G["GameTooltipTextLeft"..j]={GetText=function() return tipLines[j] end} end
    GameTooltip:SetUnit("target")
    assert(#tipLines==shifted+1,"Shifted boss tooltip must stay deduplicated")
    for j=1,#tipLines do _G["GameTooltipTextLeft"..j]=nil end
    GameTooltipTextLeft2=nil
    UnitGUID=nil
    if unitPost then
        unitPost(GameTooltip,true)
        tipLines={}
        TooltipUtil={GetDisplayedUnit=function() return "Boss","mouseover","Creature-0-1-329-0-10440-abc" end}
        unitPost(GameTooltip,{})
        assert(table.concat(tipLines):find("Magister's Leggings"))
        TooltipUtil=nil
        tipLines={}
        unitPost(GameTooltip,{guid="Player-1-123"})
        assert(#tipLines==0)
    end
    G.db.bossTips=false
    assert(boss(1853)=="")
    G.db.bossTips=true
    -- Dire Maul has no Magister drops. A weak backup, a one-time reward
    -- and a second build should not all count as reasons to queue there.
    local wrist,robe,mainW=equip[9],equip[5],equip[16]
    equip[9],equip[5]=nil,14152
    -- With hard BG rep gear hidden by default, Rod of the Ogre Magi is PvE #2 Staff (wanted alongside Sublime Wristguards).
    assert(G.runStats(0)[7].count==2 and boss(14326):find("Sublime"))
    equip[16]=13937
    assert(G.runStats(0)[7].count==1 and boss(14326):find("Sublime"))
    for _,place in ipairs({equip,bag,bank}) do
        local pos=place==equip and 9 or 226929
        place[pos]=place==equip and 226929 or 1
        assert(G.nextStage()==2)
        assert(G.runStats(0)[7].count==0 and boss(14326):find("No wanted drops"))
        assert(not G.rollLine(G.items[18497],true))
        assert(hover(18497):find("Sorcerer's Bindings") and not hover(18497):find("Keep"))
        assert(G.view(3,0).summary:find("1/8"))
        for _,r in ipairs(G.view(3,7).rows) do assert(not r.feature) end
        place[pos]=nil
    end
    equip[16]=mainW
    bank[16683]=1
    assert(not G.rollLine(G.items[18497],true) and G.nextStage()==1)
    bank[16683]=nil
    complete[84165]=true
    assert(G.nextStage()==3 and G.view(3,0).summary:find("3/8"))
    assert(G.view(3,0).rows[1].name=="Scholomance")
    active[8950]=true
    local first=G.view(3,0).rows[1]
    assert(first.name=="Dire Maul" and first.grade=="S" and first.sub:find("West"))
    local task=G.view(3,7).rows[1]
    assert(task.link=="q3-7" and G.view(3,7,task.link).title=="The Instigator's Enchantment")
    assert(not G.runStats(0,1)[7].quest)
    bag[22224]=1
    assert(not G.runStats(0)[7].quest)
    bag[22224],active[8950]=nil,nil
    active[8945]=true
    assert(G.view(3,0).rows[1].name=="Stratholme Undead")
    C_QuestLog.ReadyForTurnIn=function(id) return id==8945 end
    assert(not G.runStats(0)[4].quest)
    C_QuestLog.ReadyForTurnIn=nil
    active[8945],active[8990]=nil,true
    assert(G.runStats(0)[7].quest.label:find("Isalien"))
    active[8990],complete[84165]=nil,nil
    equip[9],equip[5]=wrist,robe
    local shoulders=G.view(1,8,"i16689")
    assert(shoulders.rows[1].to[2]==1 and shoulders.rows[1].state=="Open dungeon")
    assert(G.view(2,1,"i20069").rows[1].to[1]==5)
    local scholo=G.runStats(0)[1]
    assert(scholo.grade=="S" and scholo.count>scholo.slots)
    local weapons=G.runStats(0,1)[1]
    assert(weapons.count==2 and weapons.slots==1 and weapons.score<=3)
    for _,id in ipairs(G.runs[scholo.name]) do bag[id]=1 end
    assert(G.runStats(0)[1].score==0 and boss(1853):find("No wanted drops"))
    bag={}
    local before=equip
    equip={[1]=16686,[3]=16689,[8]=16682}
    bag[16687]=1
    assert(G.preserve(G.items[18681]):find("Magister's Leggings"))
    bag[16687]=nil
    assert(G.preserve(G.items[18681]):find("current Magister"))
    equip=before
end
assert(G.powerText(G.items[274647])=="70 SP total")
assert(G.powerText(G.items[221344],true)=="70 SP")
do
    local saved=C_Item
    GetItemInfo,GetItemInfoInstant,GetItemIcon,GetItemCount=saved.GetItemInfo,saved.GetItemInfoInstant,saved.GetItemIconByID,saved.GetItemCount
    C_Item=nil
    assert(G.catalogName(13938)=="Bonecreeper Stylus" and G.icon(13938)==13938)
    assert(select(2,G.itemInfo(13938))==link(13938) and G.unrankedGear(900001))
    assert(G.view(1,1).rows[2].id==22383)
    C_Item=saved
    GetItemInfo,GetItemInfoInstant,GetItemIcon,GetItemCount=nil,nil,nil,nil
end
do
    local original=C_Item.GetItemCount
    C_Item.GetItemCount=function(id,include,uses,reagent,account)
        local qty=original(id,include)
        if account and id==13938 then return qty+1 end
        if id==14342 then return qty+(reagent and 2 or 0)+(account and 3 or 0) end
        return qty
    end
    assert(G.count(14342)==0 and G.basket({{14342,6}}).rows[1].need==1)
    assert(not G.owned(13938) and G.rollLine(G.items[13938],true))
    C_Item.GetItemCount=original
end
issecretvalue=function(v) return v==13938 or v==link(13938) end
assert(hover(13938)=="")
issecretvalue=nil
for _,id in ipairs(G.raid) do
    local t=G.items[id]
    for _,item in ipairs({id,t.reward}) do
        local tip=hover(item)
        assert(tip:find(G.origin(t),1,true) and tip:find("Loren Ravenlock") and tip:find(t.run,1,true),tip)
        if item~=id then assert(tip:find(t.name,1,true)) end
    end
end
assert(G.rank(G.items[19308],"PvE")==1 and G.rank(G.items[19308],"PvP")==2)
assert(G.view(4,7).pin[1]==1453)
assert(bus.UNIT_SPELLCAST_SUCCEEDED=="player")
assert(G.view(5,7).rows[1].id==274379 and G.view(5,7).pin[4]=="Rhylin Stonethorn")
for k=1,#G.reputations do assert(G.view(5,k).pin) end
for _,stage in ipairs(G.stages) do
    for _,row in ipairs(stage.steps) do assert(G.questPin(row),row[2]) end
end
for _,test in ipairs({{3,8962,1451},{3,8963,1452},{3,8964,1423},{3,8965,1424},
    {5,8970,1445},{6,8985,1452},{6,8986,1451},{6,8987,1423},{6,8988,1424},
    {4,8966,1428},{4,8967,1444},{4,8968,1423},{4,8969,1422},
    {7,8989,1428},{7,8990,1444},{7,8991,1423},{7,8992,1422}}) do
    local row=G.stages[4].steps[test[1]]
    active[test[2]]=true
    assert(G.questPin(row)[1]==test[3],test[2])
    C_QuestLog.ReadyForTurnIn=function(q) return q==test[2] end
    assert(G.questPin(row)[1]==1428,test[2])
    C_QuestLog.ReadyForTurnIn=nil
    active[test[2]]=nil
end
for id,count in pairs({[16685]=4,[16683]=1}) do
    local pins=0
    for _,r in ipairs(G.view(1,1,"i"..id).rows) do if r.pin and not r.link then pins=pins+1 end end
    assert(count==pins)
end
assert(not G.db.spec and SlashCmdList.BURGERSGRIMOIRE)
assert(G.change(G.items[272724]):find("Blink"))
for _,tooltip in ipairs({GameTooltip,ItemRefTooltip,ShoppingTooltip1,ShoppingTooltip2}) do
    tipLines={}
    tooltip.link=link(13938)
    if post then post(tooltip,{id=13938}) else tooltip:Fire("OnTooltipSetItem") end
    assert(table.concat(tipLines):find("PvE #1"))
end
for id=900001,900006 do assert(hover(id,true):find("Outside your shortlists")) end
assert(hover(900007)=="" and hover(900008)=="")
assert(hover(226929,true):find("Deliana, Ironforge  •  Stage 1"))
assert(hover(14513,true):find("Firebrand Pyromancer or AH"))
assert(not hover(274445,true):find("rolling") and hover(274445,true):find("PvP target"))
assert(not hover(22383,true):find("group") and hover(22383,true):find("Craft or buy"))
assert(hover(279047):find("Fire") and not hover(279047):find("Raid alternative"))
assert(hover(18307):find("Frost"))
for _,q in ipairs({7202,8271}) do
    complete[q]=true
    assert(hover(19108):find("Quest already completed"))
    complete[q]=nil
end
assert(hover(18468):find("Arcane"))
complete[7500]=true
assert(hover(18468):find("Quest already completed"))
complete[7500]=nil
local instance=GetInstanceInfo
GetInstanceInfo=function() return "The Temple of Atal'Hakkar","party",nil,nil,nil,nil,nil,109 end
assert(not G.runIndex())
GetInstanceInfo=instance
assert(G.reputation(G.reputations[1])=="Unknown")
C_Reputation={GetFactionDataByID=function(id)
    assert(id==529)
    return {reaction=5,currentStanding=7400,nextReactionThreshold=9000}
end}
assert(select(2,G.reputation(G.reputations[1])):find("1600 to Honored"))
do
    local bar=G.repBarInfo(G.reputations[1])
    assert(bar.goalPct==.5 and math.abs(bar.pct-(1+4400/6000)/4)<0.0001 and not bar.reached)
    C_Reputation.GetFactionDataByID=function() return {reaction=8,currentStanding=42000} end
    bar=G.repBarInfo(G.reputations[1])
    assert(bar.pct==1 and bar.reached)
end
C_Reputation=nil
local old=equip
equip={[1]=272750,[3]=272753,[5]=272722,[7]=272723}
assert(G.setCount("Premier")==2 and G.setCount("Field Marshal")==2)
assert(G.change(G.items[226935]):find("20 Stamina") and not G.change(G.items[226935]):find("Blink"))
equip[10]=272749
assert(G.change(G.items[226935]):find("Shorter Blink cooldown"))
equip={[16]=22383,[17]=19315}
local msg,tone=G.rollLine(G.items[13937],true)
assert(tone=="caution" and msg:find("%-33"))
equip={[16]=13937}
assert(not G.rollLine(G.items[13964],true))
equip=old
assert(G.handPower()==70 and G.compareHands(G.items[13937])==20)
bank[20070]=1
assert(not G.rollLine(G.items[13964],true))
bank[20070]=nil
assert(G.compareHands(G.items[18316])==-1 and G.compareHands(G.items[13964])==18)
assert(G.rollLine(G.items[13937],true):find("%+20 base spell power"))
equip[16],equip[17]=13937,nil
assert(G.compareHands(G.items[22383])==nil and G.compareHands(G.items[19315])==nil)
assert(G.compareHands(G.items[20069])==-2)
equip[16],equip[17]=274647,99999
assert(not G.handPower() and not G.compareHands(G.items[13937]))
assert(not G.compareHands(G.items[13964]))
equip[17]=221344
equip[6],equip[9]=272748,272747
assert(G.setCount("Premier")==3 and G.location(272702)=="Upgraded")
equip[6],equip[9]=16702,16703
assert(G.rollLine(G.items[16683],true):find("Ask first"))
assert(not G.rollLine(G.items[12930],true))
G.db.situational=true
assert(G.rollLine(G.items[12930],true):find("Swamp"))
G.db.situational=false
assert(G.change(G.items[226930]):find("18 spell power"))
assert(G.setCount("Premier")==3 and G.setCount("Dreadmist")==3)
assert(hover(16689):find("Keep for stage 3"))
assert(hover(279031):find("Manaflare Crown"))
assert(hover(999999)=="")
local line=hover(13938)
assert(select(2,line:gsub("PvE #1",""))==1)
assert(hover(272406):find("12 short"))
assert(not G.marketAvailable() and G.basket(G.supplies[8921]).unknown==3)
assert(G.searchAH({14342}):match("Enable"))
assert(G.rank(G.items[19108],"PvE")==1 and select(2,G.advice(G.items[19108])))
assert(G.rank(G.items[19311],"PvE")==1 and select(2,G.advice(G.items[19311])))
assert(G.schoolTag(G.items[19308]):find("Arcane") and G.schoolTag(G.items[13938])=="")
assert(G.compareHands(G.items[944])==30 and G.power(944)==nil)
for _,slot in ipairs(G.slots) do
    for _,mode in ipairs({"PvE","PvP"}) do
        local list=G.list(slot,mode)
        assert(#list==3)
        for rank,id in ipairs(list) do
            assert(G.items[id].slot==slot and G.rank(G.items[id],mode)==rank,id)
        end
    end
end
do
    local saved=equip
    local function row(v,id)
        for _,r in ipairs(v.rows) do if r.id==id then return r end end
        error("missing item "..id)
    end
    for _,sample in ipairs({G.raidUsage.top,G.raidUsage.hyjal}) do
        for id,n in pairs(sample) do assert(G.items[id] and n>0 and n<=100) end
    end
    -- With hard BG rep gear off by default, Ironbark Staff is excluded from Raid weapons so Witchblade is #4.
    assert(G.rank(G.items[13964],"Raid")==4 and G.rank(G.items[22253],"Raid")==2)
    assert(G.rank(G.items[226929],"PvE")==1 and G.rank(G.items[226936],"PvE")==1)
    assert(not G.rank(G.items[19595],"PvE") and not G.rank(G.items[20069],"PvE") and not G.rank(G.items[20070],"PvE"))
    assert(G.rank(G.items[22408],"PvE")==2 and G.rank(G.items[22408],"Raid")==2)
    assert(not row(G.view(1,1),13964).sub:find("top mages"))
    equip={[1]=226935,[3]=226936,[7]=226933}
    assert(G.rank(G.items[226930],"PvE")==1)
    assert(G.view(1,12).summary=="")
    equip[10]=226930
    assert(G.view(1,12).summary=="")
    assert(not G.sorcererDelta(G.items[13253]) and not G.rollLine(G.items[13253],true))
    equip[8]=226931
    assert(G.rank(G.items[13253],"PvE")==1)
    assert(G.rank(G.items[226934],"Raid")==1 and G.view(7,13).summary=="")
    equip[9]=226929
    local gloves=G.view(1,12)
    assert(row(gloves,226930).state:match("^#1") and row(gloves,13253).state:find("%-12 SP net"))
    assert(G.rank(G.items[13253],"PvE")==2 and hover(13253):find("%-12 SP net"))
    assert(not select(2,G.farmTarget(G.items[13253])))
    assert(G.sorcererDelta(G.items[19595])==-8)
    G.db.hideDone=true
    for _,tab in ipairs({1,7}) do
        local filtered=G.view(tab,12)
        assert(not row(filtered,13253).feature and row(filtered,13253).netPower==-12)
    end
    G.db.hideDone=false
    assert(G.rank(G.items[226934],"Raid")==4 and G.rank(G.items[226934],"PvP")==2)
    equip[10]=13253
    assert(G.sorcererDelta(G.items[226930])==12 and row(G.view(7,12),226930).state:find("%+12 SP net"))
    equip[5]=226932
    assert(G.sorcererDelta(G.items[14152])==1 and G.rank(G.items[14152],"PvE")==1)
    equip[10]=226930
    assert(G.rank(G.items[13253],"PvE")==1 and not G.sorcererDelta(G.items[13253]))
    equip=saved
end
for id,i in pairs(G.items) do hover(id) end
bank[13938]=1
assert(not select(2,G.advice(G.items[13938])))
bank[13938]=nil
-- A hit-heavy raid piece cannot retire a dungeon target just by being epic.
bag[278659],bag[280453],bag[279047]=1,1,1
for _,id in ipairs({18405,13170,226929}) do assert(G.decision(G.items[id])=="gear",id) end
bag[278659],bag[280453],bag[279047]=nil,nil,nil
assert(G.decision(G.items[11662])=="raid" and G.decision(G.items[22403])=="raid")
assert(G.rank(G.items[20037],"PvE")==1 and G.rank(G.items[22403],"PvE")==3)
assert(G.rank(G.items[12543],"PvE")==1 and not G.rank(G.items[272406],"PvE"))
bag[22433]=1
assert(select(2,G.advice(G.items[13001])))
bag[12543]=1
assert(not select(2,G.advice(G.items[13001])))
assert(select(2,G.advice(G.items[272406])))
bag[12543],bag[22433]=nil,nil
complete[5102],complete[4363],complete[8253]=true,true,true
for _,id in ipairs({13968,12543,20036,20037}) do
    assert(not select(2,G.advice(G.items[id])) and hover(id):find("Quest already completed"))
end
bank[13968]=1
assert(hover(13968):find("Bank") and not hover(13968):find("Quest already completed"))
bank[13968]=nil
complete={}
assert(hover(13968):find("Quest reward"))
complete[84149]=true
assert(G.basket(G.supplies[84149]).unknown==0 and G.nextStage()==2 and not select(2,G.advice(G.items[16683])))
assert(G.view(4,2).rows[1].done and G.view(4,2).rows[3].done)
for n,stage in ipairs(G.stages) do
    for k=1,#stage.steps do
        local v=G.view(4,n+1,"q"..n.."-"..k)
        local rewards=false
        for _,r in ipairs(v.rows) do
            assert(not (r.link and r.link:match("^q%d+%-")),v.title)
            if r.name=="Turn-ins and rewards" then rewards=true end
        end
        assert(rewards==(k==#stage.steps),v.title)
    end
end
assert(G.view(4,2,"q1-1").rows[1].done and not G.view(4,3).rows[1].done)
complete[8947]=true
assert(G.basket(G.supplies[8947],G.done(8947)).unknown==0 and G.basket(G.supplies[8950]).unknown==2)
active[8967]=true
assert(G.nextStep(4)==4 and select(2,G.step(G.stages[4].steps[4])):find("Isalien"))
C_QuestLog.ReadyForTurnIn=function(id) return id==8967 end
assert(G.step(G.stages[4].steps[4])=="Turn in" and G.nextStep(4)==4)
C_QuestLog.ReadyForTurnIn=nil
local token=G.items[279034]
assert(token.source=="Ravus" and G.bossTargets(259905)[1].id==token.id)
assert(G.power(17067)==21 and G.raidHit[280450]==1.2 and G.raidHit[280451]==1.1)
assert(G.raidHit[278389]==1.6 and G.raidHit[278495]==1.1 and G.items[278495].source:find("Valdrus"))
C_QuestLog.GetNumQuestLogEntries=function() return 2 end
C_QuestLog.GetInfo=function(n) return {title=token.quest,isHeader=n==1} end
assert(G.tokenStatus(token)=="On quest")
C_QuestLog.GetInfo=function() error("Repeated quest scan without an update") end
assert(G.tokenStatus(token)=="On quest")
for _,r in ipairs(G.view(4,6).rows) do
    if r.id==token.id then assert(not r.done) end
end
C_QuestLog.GetInfo=function() return {title=token.quest,isHeader=true} end
event("QUEST_LOG_UPDATE")
assert(not G.tokenStatus(token))
C_QuestLog.GetNumQuestLogEntries,C_QuestLog.GetInfo=nil,nil
bag[280455]=1
assert(not select(2,G.advice(G.items[279031])))
active,complete,bag={},{},{}
do
    local original=equip
    equip={[1]=280455,[3]=280454,[5]=280450}
    assert(G.change(G.items[273904]):find("Gain Manaflare 4%-piece"))
    equip[7]=273904
    assert(G.setCount("Manaflare")==4 and not G.tokenStatus(G.items[279037]))
    assert(G.change(G.items[16687]):find("Lose Manaflare 4%-piece"))
    assert(not G.change(G.items[280453]))
    bag[274379]=1
    local warning=hover(273905)
    assert(warning:find("Rousing Seed Pod") and warning:find("Gain Manaflare 5%-piece"))
    issecretvalue=function(v) return v==1293805 end
    event("UNIT_SPELLCAST_SUCCEEDED","player","cast",1293805)
    issecretvalue=nil
    assert(not G.db.pod)
    bag[274379]=nil
    event("UNIT_SPELLCAST_SUCCEEDED","player","cast",1293805)
    assert(G.db.pod and not G.artisanWarning(G.items[273905]) and G.collected(G.seedPod)=="Used")
    G.db.pod=nil
    equip[10]=273905
    event("PLAYER_EQUIPMENT_CHANGED",10,true)
    assert(G.db.pod and G.artisanWarning(G.items[273907]) and not G.artisanWarning(G.items[273905]))
    for _,r in ipairs(G.view(5,7,"i274379").rows) do assert(r.option~="pod") end
    G.db.pod=nil
    assert(not G.artisanWarning(G.items[273905]))
    equip[10]=nil
    for _,id in ipairs({273904,273905,273906,273907}) do
        assert(hover(id):find("Crafted Tier 1"))
        local parts=G.basket(G.recipes[id].parts)
        assert(#parts.rows==4 and parts.rows[4].id==274030 and parts.rows[4].need==(id==273904 and 5 or 3))
    end
    equip=original
end
do
    assert(#G.tabOrder==7 and G.tabLabels[G.tabOrder[1]]=="Best items" and G.tabs[G.tabOrder[4]]=="Vendors" and G.tabs[G.tabOrder[7]]=="Party")
    assert(#G.nav[8]==2 and G.nav[G.enchantPage]==G.gearNav)
    -- Best items mode switcher (PvE / Raid / PvP)
    local bestV=G.view(1,1)
    assert(bestV.modes and #bestV.modes==4 and bestV.modes[4].label=="Endgame" and bestV.modes[1].label=="PvE" and bestV.modes[2].label=="Pre-raid" and bestV.modes[3].label=="PvP")
    -- Merged Vendors PvP armor tab (Blue set | Epic upgrades)
    G.pvpVendorMode="blue"
    local vBlue=G.view(8,2)
    assert(vBlue.modes and #vBlue.modes==2 and vBlue.modes[1].active and not vBlue.modes[2].active)
    vBlue.modes[2].run()
    local vEpic=G.view(8,2)
    assert(vEpic.title:find("Epic upgrades",1,true) and vEpic.modes[2].active)
    G.pvpVendorMode="blue"
    -- Reputations: Argent Dawn rewards + visual repBar + The Watchers (2819) rings
    local vAD=G.view(5,1)
    assert(vAD.repBar and vAD.repBar.goal==6)
    local adIds={}
    for _,r in ipairs(vAD.rows) do if r.id then adIds[r.id]=true end end
    assert(adIds[18172] and adIds[18173] and adIds[18182],"Argent Dawn must show Revered & Exalted shoulder mantles")
    local wIdx=G.repByFaction[2819]
    assert(wIdx,"The Watchers faction 2819 must be registered")
    local vWatch=G.view(5,wIdx)
    assert(vWatch.summary:find("8 Enchanted Thorium Bars",1,true))
    assert(vWatch.repBar and vWatch.repBar.goal==8 and vWatch.pin==G.vendors[2819])
    local wIds={}
    for _,r in ipairs(vWatch.rows) do if r.id then wIds[r.id]=true end end
    assert(wIds[275969] and wIds[275973] and wIds[275977] and wIds[275982],"Mage Watchers rings must all appear")
    bank[16687]=1
    local legs
    for _,r in ipairs(G.view(1,14).rows) do if r.id==16687 then legs=r end end
    assert(legs.id==16687 and legs.required and select(2,legs.state:gsub("Bank",""))==1,legs.state)
    bank[16687]=nil
    for mode=1,2 do
        local pairsFound=0
        for slot=1,#G.nav[mode] do
            local rows=G.view(mode,slot).rows
            local seen={}
            for j,r in ipairs(rows) do
                if r.id then
                    assert(not seen[r.id],"duplicate gear "..r.id)
                    seen[r.id]=true
                    local i=G.items[r.id]
                    assert(not (i.phase or i.token or i.raidVersion))
                    if i.base then
                        local need=rows[j+1]
                        assert(need.id==i.base and need.required and need.link=="i"..i.base)
                        assert(need.sub:find(G.items[i.base].source,1,true))
                        assert(G.view(mode,slot,r.link).rows[1].id==i.base)
                        assert(not need.state:find("#") or G.rank(G.items[need.id],G.tabs[mode]))
                        pairsFound=pairsFound+1
                    end
                end
            end
        end
        assert(pairsFound==8)
    end
    assert(G.view(1,1).rows[2].sub:find("110 SP total") and G.view(1,1).rows[2].sub:find("%+40"))
end
messages={}
loot={16686,111,279031}
event("LOOT_READY")
event("LOOT_OPENED")
rolls[1]=16686
event("START_LOOT_ROLL",1,45000)
assert(#messages==2 and messages[1]:find("Keep") and messages[2]:find("Tier 1"))
event("LOOT_CLOSED")
event("START_LOOT_ROLL",2,45000)
rolls[2]=13938
event("GET_ITEM_INFO_RECEIVED",13938,true)
assert(#messages==3 and messages[3]:find("PvE #1"))
event("START_LOOT_ROLL",3,45000)
event("CANCEL_LOOT_ROLL",3)
rolls[3]=16687
event("GET_ITEM_INFO_RECEIVED",16687,true)
rolls[4]=272722
event("START_LOOT_ROLL",4,45000)
assert(#messages==3)
G.db.alerts=false
loot={22268}
event("LOOT_OPENED")
rolls[5]=22268
event("START_LOOT_ROLL",5,45000)
assert(#messages==5 and messages[5]:find("Need unavailable"))
event("LOOT_CLOSED")
G.db.alerts=true
for _,fn in ipairs(timers) do fn() end

timers,messages={},{}
local sounds=0
G.db.sound=true
SOUNDKIT={IG_QUEST_LIST_OPEN=1,UI_EPICLOOT_TOAST=2}
function PlaySound(kit) assert(kit==2) sounds=sounds+1 end
loot={18727}
event("LOOT_OPENED")
local banner
for _,f in ipairs(frames) do if f.visible and f.detail and f.label.text==G.name(18727) then banner=f end end
assert(banner and banner.alpha<1 and banner.dy>-82)
banner:Fire("OnUpdate",.09)
local partial=banner.alpha
assert(partial>.2 and partial<1)
rolls[6]=18727
event("START_LOOT_ROLL",6,45000)
assert(banner.alpha==partial)
banner:Fire("OnUpdate",.2)
assert(banner.alpha==1 and banner.dy==-82 and not banner:GetScript("OnUpdate"))
assert(#messages==1 and messages[1]:find(link(18727),1,true) and sounds==1)
timers[1]()
local function notice(name)
    for _,f in ipairs(frames) do if f.visible and f.detail and f.label.text==name then return f.detail.text end end
end
assert(notice(G.name(18727)):find("Worth a roll"))
now=now+12
event("LOOT_CLOSED")
event("LOOT_OPENED")
assert(#messages==1 and notice(G.name(18727)):find("Worth a roll"))
rolls[7]=18727
event("START_LOOT_ROLL",7,45000)
assert(#messages==2 and sounds==2)
event("CANCEL_LOOT_ROLL",7)
assert(notice(G.name(18727)))
now=now+10
event("CANCEL_LOOT_ROLL",6)
assert(not notice(G.name(18727)))
assert(not banner:IsShown() and not banner:GetScript("OnUpdate"))
event("LOOT_CLOSED")
event("LOOT_OPENED")
assert(#messages==2 and sounds==2 and not notice(G.name(18727)))
event("LOOT_CLOSED")
rolls[8]=18727
event("START_LOOT_ROLL",8,45000)
assert(#messages==3 and sounds==3 and notice(G.name(18727)))
event("CANCEL_LOOT_ROLL",8)
do
    now=now+20
    G.db.log=false
    local before=#messages
    rolls[9]=13937
    event("START_LOOT_ROLL",9,45000)
    loot={16689,16686,13938,22433,18727}
    event("LOOT_OPENED")
    assert(notice(G.name(13937)) and #messages==before)
    event("LOOT_CLOSED")
    for n,id in ipairs({16689,16686,13938,22433}) do
        rolls[9+n]=id
        event("START_LOOT_ROLL",9+n,45000)
    end
    assert(notice(G.name(13937)) and notice(G.name(22433)) and #messages==before)
    for n=9,13 do event("CANCEL_LOOT_ROLL",n) end
    G.db.log=true
end
do
    now=now+20
    local n=sounds
    bag[13938]=1
    LOOT_ITEM_SELF="You receive loot: %s."
    event("CHAT_MSG_LOOT","Someone receives loot: "..link(13938))
    assert(sounds==n and not notice(G.name(13938)))
    event("CHAT_MSG_LOOT","You receive loot: "..link(13938))
    assert(notice(G.name(13938)):find("Looted") and sounds==n+1)
    event("CHAT_MSG_LOOT","You receive loot: "..link(13938))
    assert(sounds==n+1)
    bag[13938]=nil
    for _,id in ipairs({G.raid[1],G.items[G.raid[1]].reward,G.artisan[1]}) do
        now=now+20
        event("CHAT_MSG_LOOT","You receive loot: "..link(id))
        assert(notice(G.name(id)):find("Endgame") and hover(id):find("Endgame"),id)
    end
    local time=0
    debugprofilestop=function() time=time+12 return time end
    event("LOOT_CLOSED")
    G.command("perf")
    assert(messages[#messages]:find("LOOT_CLOSED 12.00 ms",1,true))
    debugprofilestop=nil
end
G.db.sound=false
local prices={["14342"]=100099,["15407"]=5012}
local db={GetPrice=function(_,key)return prices[key] end,GetPriceAge=function()return 3 end}
local api={}
Auctionator={Database=db,API={v1=api}}
if arg[2] then
    dofile(arg[2].."/Source/API/Internal.lua")
    dofile(arg[2].."/Source/API/v1/GetAuctionPrice.lua")
    dofile(arg[2].."/Source/API/v1/GetAuctionAge.lua")
else
    api.GetAuctionPriceByItemID=function(_,id) return prices[tostring(id)] end
    api.GetAuctionAgeByItemID=function() return 3 end
end
local getPrice=api.GetAuctionPriceByItemID
api.GetAuctionPriceByItemID=function() error("Scan not available") end
assert(G.basket(G.supplies[8947]).failed and hover(14342):find("Price unavailable"))
G.db.prices=false
assert(hover(14342)=="")
G.db.prices=true
api.GetAuctionPriceByItemID=getPrice
local terms
api.MultiSearchExact=function(_,names) terms=names end
bag[14342],bank[14342]=1,1
local basket=G.basket(G.supplies[8947])
assert(basket.cost==100099+4*5012 and basket.old and basket.unknown==2)
assert(hover(14342):find("3d ago"))
local function rowFor(name)
    for _,f in ipairs(frames) do
        if f:IsVisible() and f.kind=="Button" and (f.text==name or (f.label and f.label.text==name) or (f.data and f.data.name==name)) then return f end
    end
    error("Missing button "..name)
end
local function clickText(t) rowFor(t):Fire("OnClick") end
G.open(5,7)
clickText("Rousing Seed Pod")
clickText("Rousing Seed Pod used")
assert(G.db.pod and rowFor("Rousing Seed Pod used").check:IsVisible())
clickText("Rousing Seed Pod used")
assert(not G.db.pod)
local function checkView(v)
    assert(v.title and v.summary and v.foot)
    for _,r in ipairs(v.rows) do
        assert(r.name and r.sub and r.state)
        if r.id then assert(G.items[r.id]) end
        if r.pin then assert(r.pin[2]>0 and r.pin[2]<100 and r.pin[3]>0 and r.pin[3]<100) end
    end
end
for tab,nav in ipairs(G.nav) do
    for k=1,math.max(1,#nav) do
        G.open(tab,k)
        G.frame:Fire("OnMouseWheel",-1)
        local v=G.view(tab,k)
        checkView(v)
        for _,r in ipairs(v.rows) do if r.link then checkView(G.view(tab,k,r.link)) end end
    end
end
do
    G.open(4,1)
    local parent,step
    for _,b in ipairs(frames) do
        if b:IsVisible() and b.dest==9 then parent=b end
        if b:IsVisible() and b.dest==4 then step=b end
    end
    assert(parent and step and step.label.text:find("Boots, leggings and shoulders"))
    parent:Fire("OnClick")
    assert(#G.view(4,9).rows==8 and step.dest~=4)
    parent:Fire("OnClick")
    assert(step.dest==4)
    G.open(3,0)
    G.frame:Fire("OnMouseWheel",-100)
    local skipped=false
    for _,b in ipairs(frames) do
        if b:IsVisible() and b.data and b.data.grade and b.data.done then
            assert(b.mark.text=="" and b.done:IsVisible())
            assert(b.done.anchor=="CENTER" and b.done.x==b.mark and b.done.y=="CENTER")
            skipped=true
        end
    end
    assert(skipped,"Expected a completed dungeon in the overview")
end
do
    G.open(1,1)
    local buttons={}
    for _,f in ipairs(frames) do if f.slotInfo and f:IsVisible() then buttons[f.slotInfo.slot]=f end end
    assert(not buttons[4] and not buttons[19])
    assert(#G.dressSlots==2 and G.dressSlots[1].slot==4 and G.dressSlots[2].slot==19)
    assert(G.dressSlots[1].y==buttons[5].slotInfo.y+50 and G.dressSlots[2].y==buttons[9].slotInfo.y-50)
    for pos=1,18 do
        if pos~=4 then
            local b=assert(buttons[pos],pos)
            b:Fire("OnClick")
            assert(b.selection:IsVisible() and b.image.asset==equip[pos])
        end
    end
    buttons[12]:Fire("OnClick")
    clickText("PvP")
    assert(buttons[11].selection:IsVisible() and buttons[12].selection:IsVisible())
    buttons[14]:Fire("OnClick")
    assert(buttons[13].selection:IsVisible() and buttons[14].selection:IsVisible())
    equip[17]=nil
    event("PLAYER_EQUIPMENT_CHANGED")
    assert(buttons[17].image.asset==134400)
    equip[17]=221344
    do
        local model
        for _,f in ipairs(frames) do if f.kind=="PlayerModel" then model=f end end
        assert(model and model.unit=="player" and model:IsVisible())
        local x=100
        GetCursorPosition=function() return x,280 end
        model:Fire("OnMouseDown","LeftButton")
        x=136
        model:Fire("OnUpdate")
        model:Fire("OnMouseUp","LeftButton")
        assert(not model:GetScript("OnUpdate") and model.facing>0)
        local turns,refreshes=model.facing,model.refreshed or 0
        event("PLAYER_EQUIPMENT_CHANGED",1,true)
        assert(model.refreshed==refreshes+1 and model.facing==turns)
        model:Fire("OnHide")
        model.parent:Fire("OnHide")
        model.unavailable=true
        G.render()
        assert(not model:IsShown())
        model.unavailable=false
        event("UNIT_MODEL_CHANGED","player")
        assert(model:IsVisible() and model.unit=="player" and model.facing==turns)

        local bonus,modifier=6.3,6
        GetCombatRatingBonus=function(n) assert(n==8) return bonus end
        GetSpellHitModifier=function() return modifier end
        clickText("PvE")
        assert(G.view(1,1).foot:find("6.3%% over"))
        bonus=0
        assert(G.hitChanged())
        event("COMBAT_RATING_UPDATE")
        assert(not G.hitChanged() and G.view(1,1).foot:find("Capped"))
        assert(G.dungeonHit(4):find("2%% short"))
        bonus=6.3
        buttons[16]:Fire("OnClick")
        clickText("Pre-raid")
        assert(buttons[16].selection:IsVisible())
        assert(not pcall(rowFor,"Budget") and not pcall(rowFor,"Spell hit"))
        assert(rowFor("Sageblade").data.displayState=="110 SP (+40)")
        assert(rowFor("Headmaster's Charge").data.displayState=="90 SP (+20)")
        assert(not pcall(rowFor,"Ironbark Staff"))
        equip[16],equip[17]=13937,nil
        event("PLAYER_EQUIPMENT_CHANGED")
        assert(rowFor("Sageblade").data.displayState=="94 SP alone")
        equip[16],equip[17]=274647,221344
        event("PLAYER_EQUIPMENT_CHANGED")
        for k,title in ipairs(G.nav[1]) do
            local v=G.view(G.raidPage,k)
            checkView(v)
            assert(v.title==title and v.foot:find("4.7%% to go"))
            local ids,count={},0
            for j,r in ipairs(v.rows) do
                if r.section then
                    assert(r.name==(count==0 and "Pre-raid picks" or "Alternatives") and (count==0 or count==3))
                else
                assert(r.id and not ids[r.id],title)
                ids[r.id]=true
                local item=G.items[r.id]
                assert(item.slot.pos==(k==1 and 16 or G.slots[k+1].pos),item.name)
                assert(not (item.phase or item.token or item.raidVersion),item.name)
                if not r.required then
                    count=count+1
                    assert(G.rank(item,"Raid")==count and tonumber(r.state:match("^#(%d+)"))==(count<=3 and count or nil),item.name)
                    if item.base then
                        assert(v.rows[j+1].required and v.rows[j+1].id==item.base)
                    end
                end
                end
            end
            assert(count>=4 and (k~=1 or count>=12),title)
            if k==1 then assert(ids[13964] and ids[280082] and ids[22335]) end
        end
        assert(hover(18405):find("Pre%-raid #1") and hover(272393):find("Pre%-raid #2") and hover(11662):find("Pre%-raid #3"))
        assert(rowFor("Witchblade").data.description:find("15%% of top Arcane mages"))
        assert(not pcall(rowFor,"Ironbark Staff"))
        clickText("Witchblade")
        local figures=rowFor("Raid usage").data.sub
        assert(figures:find("15%% of 195") and figures:find("21.4%% of 5195"))
        clickText("< Back")
        clickText("Sageblade")
        clickText("< Back")
        assert(buttons[16].selection:IsVisible())
        buttons[2]:Fire("OnClick")
        assert(rowFor("Nacreous Shell Necklace").data.badge=="1")
        assert(rowFor("Star of Mystaria").data.sub:find("1.3%% hit"))
        clickText("PvE")
        assert(buttons[2].selection:IsVisible() and rowFor("Arcane Crystal Pendant").data.badge=="1")
        clickText("Pre-raid")
        assert(buttons[2].selection:IsVisible())
        bonus=11
        assert(G.hitChanged())
        event("COMBAT_RATING_UPDATE")
        assert(not G.hitChanged() and G.view(G.raidPage,2).foot:find("At cap"))
        modifier=7.5
        event("UNIT_AURA","player")
        assert(G.view(G.raidPage,1).foot:find("1.5%% over cap"))
        bonus=nil
        event("PLAYER_TALENT_UPDATE")
        assert(not G.raidHit[13968] and G.view(G.raidPage,1).foot:find("unavailable"))
        GetCombatRatingBonus,GetSpellHitModifier=nil,nil
        clickText("Tier sets")
        clickText("Raid boss loot")
        local bosses=G.view(4,8)
        local boss,seen
        for _,r in ipairs(bosses.rows) do
            if r.section then boss=r.name end
            if r.id then
                local item=G.items[r.id]
                local drop=G.items[item.token] or item
                assert(drop.zone and boss==G.origin(drop))
                if item.id==280455 then seen=true end
            end
        end
        assert(seen and not bosses.hit and not G.hitChanged())
    end
    clickText("Dungeons")
    assert(buttons[17]:IsVisible())
    buttons[18]:Fire("OnClick")
    assert(buttons[18].selection:IsVisible() and rowFor("Bonecreeper Stylus"))
    buttons[18]:Fire("OnClick")
    assert(not buttons[18].selection:IsVisible())
    assert(not pcall(rowFor,"All runs"))
    clickText("< Back")
    buttons[18]:Fire("OnClick")
    clickText("Scholomance")
    local wand=rowFor("Bonecreeper Stylus")
    assert(buttons[18].selection:IsVisible() and buttons[2].image.desaturated)
    wand:Fire("OnMouseUp","RightButton")
    assert(rowFor("Scholomance") and buttons[18].selection:IsVisible())
end
G.open(1,1)
assert(rowFor("Sageblade") and rowFor("Headmaster's Charge"))
local scroll,input
for _,f in ipairs(G.frame.children) do
    if f.kind=="ScrollFrame" then scroll=f end
    if f.kind=="EditBox" then input=f end
end
G.frame:Fire("OnMouseWheel",100)
G.frame:Fire("OnMouseWheel",-1)
assert(scroll.scroll==42)
clickText("Sageblade")
assert(rowFor("Arcanite Bar") and scroll.scroll==0)
clickText("< Back")
assert(scroll.scroll==42)
G.open(1,3)
G.open(1,1)
assert(scroll.scroll==42)
assert(not input)
G.open(1,8)
clickText("Sorcerer's Mantle")
assert(rowFor("Magister's Mantle").data.sub:find("Ras Frostwhisper"))
clickText("Magister's Mantle")
clickText("< Back")
assert(rowFor("Magister's Mantle").data.required)
G.open(1,3)
bank[13938]=1
event("PLAYERBANKSLOTS_CHANGED")
assert(rowFor("Bonecreeper Stylus").data.state:find("Bank"))
local collected=rowFor("Bonecreeper Stylus")
assert(collected.done:IsVisible() and collected.icon.desaturated and collected.icon.alpha<1)
assert(collected.done.anchor=="CENTER" and collected.done.x==collected.icon and collected.done.y=="CENTER")
assert(collected.done.dx==0 and collected.done.dy==0)
bank[13938]=nil
event("PLAYERBANKSLOTS_CHANGED")
assert(not collected.done:IsVisible() and not collected.icon.desaturated and collected.icon.alpha==1)
complete[84149]=true
G.open(4,2)
local finished=rowFor("An Earnest Proposition")
assert(finished.done:IsVisible() and rowFor("Magister's Bindings").done:IsVisible())
clickText("An Earnest Proposition")
assert(rowFor("Objective").done:IsVisible())
complete[84149]=nil
G.command("options")
do
    local book=BurgersGrimoireMinimapButton
    assert(book:IsVisible() and book.clicks[2]=="RightButtonUp")
    book:Fire("OnClick","LeftButton")
    assert(not G.frame:IsVisible())
    book:Fire("OnClick","LeftButton")
    assert(G.frame:IsVisible())
    book:Fire("OnClick","RightButton")
    clickText("Minimap button")
    assert(not book:IsVisible() and not G.db.minimap)
    G.command("minimap")
    assert(book:IsVisible() and rowFor("Minimap button").check:IsVisible())
    book:Fire("OnDragStart")
    book.parent=UIParent
    book:Fire("OnUpdate")
    assert(not book:GetScript("OnUpdate"))
    book:Fire("OnDragStart")
    assert(not book:GetScript("OnUpdate"))
    book.parent=Minimap
    GetCursorPosition=function() return 300,225 end
    book:Fire("OnDragStart")
    book:Fire("OnUpdate")
    book:Fire("OnDragStop")
    assert(not book:GetScript("OnUpdate") and G.db.mapAngle==0 and book.dx==75)
    Minimap:SetSize(160,160)
    Minimap:Fire("OnSizeChanged")
    assert(book.dx==85 and book.dy==0)
    clickText("Item tooltips")
    clickText("Disenchant estimates")
    assert(not G.db.de)
    clickText("Disenchant estimates")
    clickText("Journal & Loot")
    local settings=G.view(6,1)
    assert(#settings.rows==7 and settings.rows[7].preview)
    for _,label in ipairs({"Minimap button","Hard BG rep gear","Show drop notices","Alert sound","Chat reminders","Situational drops"}) do
        local option=assert(rowFor(label).data.option)
        local original=G.db[option]
        clickText(label)
        assert(G.db[option]==not original)
        clickText(label)
        assert((not G.db[option])==(not original))
    end
    assert(not pcall(rowFor,"Move the journal") and not pcall(rowFor,"Stored gear"))
end
local check=rowFor("Show drop notices")
assert(check.icon.asset:find("CheckBox%-Up") and check.check:IsVisible())
clickText("Show drop notices")
assert(not G.db.alerts and not check.check:IsVisible() and check.icon:IsVisible())
clickText("Show drop notices")
do
    local cog
    for _,f in ipairs(frames) do
        if f:IsVisible() and f.icon and f.icon.asset=="Interface\\Buttons\\UI-OptionsButton" then cog=f break end
    end
    assert(cog and cog.under:IsVisible(),"Options cog button should be visible and highlighted on Options page")
    cog:Fire("OnClick","LeftButton")
    assert(G.frame:IsShown() and not cog.under:IsVisible(),"Clicking Options cog while on Options should return to previous page")
    G.frame:Hide()
    G.openOptions()
    assert(G.frame:IsShown() and cog.under:IsVisible())
    cog:Fire("OnClick","LeftButton")
    assert(not G.frame:IsShown(),"Clicking Options cog with no prior page should close the journal")
end
G.command("tier")
clickText("An Earnest Proposition")
BurgersGrimoireMinimapButton:Fire("OnClick","RightButton")
clickText("< Back")
local dest=rowFor("Deliana").data.pin
assert(rowFor("Deliana").high.alpha==.20 and rowFor("Objective").high.alpha==0)
local arrows={}
TomTom={profile={arrow={arrival=24}}}
function TomTom:WaypointExists(map,x,y,title)
    assert(map==1455 and x==0.425 and y==0.521 and title=="Deliana")
    return self.pin~=nil
end
function TomTom:SetCrazyArrow(uid,distance,title)
    arrows[#arrows+1]={uid,distance,title}
end
function TomTom:AddWaypoint(map,x,y,opts)
    assert(opts.from=="Burger's Guides" and not opts.persistent)
    opts.arrivaldistance=opts.arrivaldistance or self.profile.arrow.arrival
    if self.pin then return self.pin end
    self.pin={map,x,y,title=opts.title}
    if opts.crazy then self:SetCrazyArrow(self.pin,opts.arrivaldistance,opts.title) end
    return self.pin
end
clickText("Deliana")
assert(#arrows==1 and arrows[1][2]==24 and arrows[1][3]=="Deliana")
TomTom.profile.arrow.arrival=31
clickText("Deliana")
assert(#arrows==2 and arrows[2][1]==arrows[1][1] and arrows[2][2]==31)
TomTom=nil
assert(G.navigate(dest):find("No pin"))
local pin
C_Map={CanSetUserWaypointOnMap=function() return true end,SetUserWaypoint=function(p) pin=p end,GetUserWaypoint=function()return pin end}
UiMapPoint={CreateFromCoordinates=function(m,x,y) return {uiMapID=m,x=x,y=y} end}
assert(G.navigate(dest):find("Map pin") and pin.uiMapID==1455)
G.open(4,4)
WorldMapFrame=CreateFrame("Frame")
function OpenWorldMap(id) WorldMapFrame.mapID=id WorldMapFrame:Show() end
clickText("Anthion's Strange Request")
assert(G.frame:IsShown() and rowFor("Objective") and not WorldMapFrame.mapID)
for _,b in ipairs(frames) do
    if b:IsVisible() and b.data and b.data.pin and b.data.pin[1]==1423 then b:Fire("OnClick") break end
end
assert(WorldMapFrame.mapID==1423 and pin.uiMapID==1423 and not G.frame:IsShown())
WorldMapFrame:Hide()
assert(G.frame:IsShown())
assert(rowFor("Objective"))
AuctionFrame:Hide()
assert(G.searchAH(basket.missing):find("Open"))
AuctionFrame:Show()
clickText("Search Auctionator")
assert(#terms==4 and terms[2]=="Mooncloth" and not G.frame:IsShown())
G.open()
assert(rowFor("Objective") and rowFor("Mooncloth"))
do
    local saved=api.GetAuctionPriceByItemID
    api.GetAuctionPriceByItemID=function() return 10000 end
    local q=G.view(4,3,"q2-2")
    assert(q.foot:find("55g") and q.foot:find("40g"),q.foot)
    local ash=false
    for _,r in ipairs(q.rows) do if r.sub=="25 Volcanic Ash" then ash=true end end
    assert(ash and #q.search==3)
    api.GetAuctionPriceByItemID=saved
end
assert(G.money(0)=="0s" and G.money(120000)=="12g" and G.money(1501)=="15s" and G.money(9999)=="1g" and G.money(25)=="<1s")
local lookup=C_Item.GetItemInfo
local requested={}
C_Item.GetItemInfo=function(id) requested[id]=true end
terms=nil
assert(G.searchAH({944,14342,15407}):find("Waiting") and terms==nil)
assert(requested[944] and requested[14342] and requested[15407])
C_Item.GetItemInfo=lookup
local robe=G.view(1,10,"i14152")
assert(robe.search[1]==14513 and #robe.search==8)
G.db.pattern=true
assert(#G.view(1,10,"i14152").search==7)
G.db.pattern=false
if arg[2] then
    local captured,listener,updates
    Auctionator.Utilities={}
    Auctionator.Shopping={Tab={Events={ListSearchRequested=1}},ListManager={
        GetIndexForName=function() end,Create=function() end,GetByName=function()
            return {AppendItems=function(_,t) captured=t end}
        end}}
    Auctionator.IncrementalScan={Events={PricesProcessed=2}}
    AuctionHouseFrame=AuctionFrame
    AuctionFrame=nil
    Auctionator.FullScan={Events={ScanComplete=3}}
    Auctionator.EventBus={
        RegisterSource=function(self) return self end,
        UnregisterSource=function() end,
        Fire=function(self,_,ev) assert(ev==1) return self end,
        Register=function(_,obj,events) assert(events[1]==2 and events[2]==3) listener=obj end}
    AuctionatorTabs_Shopping={Click=function() end}
    AUCTIONATOR_L_TEMPORARY_LOWER_CASE="temporary"
    dofile(arg[2].."/Source/Utilities/VerifyListTypes.lua")
    dofile(arg[2].."/Source/API/v1/MultiSearch.lua")
    dofile(arg[2].."/Source_ModernAH/API/v1/RegisterForDBUpdate.lua")
    G.watchMarket(function() updates=true end)
    listener:ReceiveEvent()
    assert(updates and not G.searchAH(basket.missing) and captured[2]=='"Mooncloth"')
end
do
    for _,classID in ipairs({2,4}) do
        for quality=2,4 do
            for level=quality==4 and 40 or 5,99 do
                local sum=0
                for _,v in ipairs(G.deOutcomes(quality,level,classID)) do
                    assert(v[1] and v[3]>0 and v[4]>=v[3])
                    sum=sum+v[2]
                end
                assert(sum==100)
            end
        end
    end
    assert(G.deOutcomes(2,55,4)[1][1]==11176 and G.deOutcomes(2,56,4)[1][1]==16204)
    assert(G.deOutcomes(2,60,2)[1][3]==1 and G.deOutcomes(2,61,2)[1][3]==2)
    assert(G.deOutcomes(3,20,4)[1][1]==10940 and G.deOutcomes(3,21,2)[1][1]==10978)
    assert(G.deOutcomes(4,40,4)[1][1]==11177 and G.deOutcomes(4,56,4)[1][1]==20725)
    assert(not G.deOutcomes(1,60,2) and not G.deOutcomes(2,100,4) and not G.deOutcomes(3,60,7))
    local saved=C_Item.GetItemInfo
    local q,ilvl,cl,vendor,bind,age=2,60,4,1000,1,0
    local sub,stack=1,1
    C_Item.GetItemInfo=function(key)
        if type(key)~="string" then return saved(key) end
        return "Test",key,q,ilvl,50,nil,nil,stack,"INVTYPE_CHEST",nil,vendor,cl,sub,bind
    end
    local oldAge=db.GetPriceAge
    db.GetPriceAge=function() return age end
    api.GetAuctionAgeByItemID=function() return age end
    prices["16204"],prices["16203"],prices["14344"]=1000,20000,50000
    local id=900008
    local text=hover(id)
    assert(text:find("75%%  1%-2 Illusion Dust") and text:find(G.green.."DE ",1,true) and text:find("88s") and not text:find("%dc"),text)
    assert(not text:find("Outside your shortlists") and #tipLines==3)
    local details=hover(id,true)
    assert(details:find("22%%  1%-2 Greater Eternal Essence") and details:find("3%%  Large Brilliant Shard"))
    assert(not details:find("each") and not details:find("AH cut"))
    bag[19108]=1
    q,vendor,prices["14344"]=3,44327,18820
    local wand=hover(19108)
    assert(#tipLines==4 and wand:find("Frost") and wand:find("Keep") and wand:find("One%-time"),wand)
    assert(wand:find("PvE #1") and wand:find("PvP #2") and wand:find("DE avg 1g 79s"),wand)
    assert(wand:find(G.grey.."Vendor 4g 43s",1,true) and not wand:find(G.checkTexture,1,true),wand)
    local spare=hover(id)
    assert(not spare:find(G.checkTexture,1,true) and spare:find(G.green.."Vendor 4g 43s",1,true),spare)
    q,vendor,prices["14344"]=2,1000,50000
    assert(hover(19108,true):find("One%-time"))
    bag[19108]=nil
    assert(G.view(1,1).rows[6].sub:find("90 SP") and G.view(2,1).rows[6].sub:find("90 SP"))
    cl=2
    assert(hover(id):find("75%%  1%-2 Greater Eternal Essence"))
    cl=4
    q=3
    assert(hover(id):find("4g 75s"))
    prices["14344"]=500
    GameTooltip.RefreshDataNextUpdate=function() error("Another tooltip addon failed") end
    marketChanged()
    GameTooltip.RefreshDataNextUpdate=function() hover(id) end
    marketChanged()
    assert(table.concat(tipLines," "):find(G.green.."Vendor ",1,true))
    local called=false
    GameTooltip.RefreshDataNextUpdate=function() called=true end
    GameTooltip.IsOwned=function(_,owner) return owner.data~=nil end
    marketChanged()
    assert(not called)
    GameTooltip.IsOwned=nil
    G.db.tips=false
    local deOnly=hover(16689)
    assert(deOnly:find("Large Brilliant Shard") and not deOnly:find("Keep for stage 3"),deOnly)
    marketChanged()
    assert(called)
    called=false
    G.db.prices=false
    marketChanged()
    assert(not called and hover(id):find("Large Brilliant Shard") and not hover(id):find("Vendor"))
    G.db.de=false
    assert(hover(16689)=="" and hover(14342)=="")
    G.db.prices=true
    assert(hover(14342):find("AH"))
    prices["942"]=120000
    C_Item.GetItemNameByID=function() return nil end
    assert(hover(942):find("12g") and not hover(942):find("Frost damage"))
    assert(G.hasVariant(942,"item:942::::::::14:1485::1:1:12757:1:28:5239:::::"))
    assert(G.hasVariant(id,link(id)))
    C_Item.GetItemNameByID=nil
    prices["942"]=nil
    G.db.de,G.db.tips=true,true
    GameTooltip.RefreshDataNextUpdate=nil
    for _,reward in ipairs({274445,19086,19098,272698,272699,274969,272702,19308}) do
        assert(not hover(reward):find("Large Brilliant Shard"))
    end
    cl,sub=2,16
    assert(hover(id)=="")
    cl,sub,stack=4,1,10
    assert(hover(id)=="")
    stack=1
    C_Item.GetDetailedItemLevelInfo=function() return 55 end
    assert(hover(id):find("Small Brilliant Shard"))
    C_Item.GetDetailedItemLevelInfo=nil
    GameTooltip.GetProcessingTooltipInfo=function() return {getterName="GetInventoryItem",getterArgs={"target",1}} end
    assert(hover(id)=="")
    GameTooltip.GetProcessingTooltipInfo=nil
    prices["14344"]=nil
    assert(hover(id):find("DE avg %?") and not hover(id):find(G.green.."Vendor ",1,true))
    prices["14344"]=50000
    age=2
    assert(hover(id):find("Rescan") and not hover(id):find(G.green.."DE ",1,true))
    age=0
    assert(hover(16689):find("Keep") and not hover(16689):find(G.green.."DE ",1,true))
    assert(not hover(10041):find(G.green.."DE ",1,true) and not hover(10041):find("Keep equipped"))
    q=4
    prices["20725"]=500000
    assert(hover(id):find("Nexus Crystal") and not hover(id):find(G.green.."DE ",1,true))
    q=3
    bind=2
    local item={isBound=false,itemID=id,hyperlink=link(id)}
    local oldLink,oldLinkAge=api.GetAuctionPriceByItemLink,api.GetAuctionAgeByItemLink
    api.GetAuctionPriceByItemLink=function(_,l) assert(G.parse(l)==id) return 100000 end
    api.GetAuctionAgeByItemLink=function() return 1 end
    assert(hover(id):find("AH if unbound") and not hover(id):find(G.green.."AH ",1,true))
    GameTooltip.GetProcessingTooltipInfo=function() return {getterName="GetBagItem",getterArgs={0,4}} end
    C_Container={GetContainerItemInfo=function(b,s) assert(b==0 and s==4) return item end}
    assert(hover(id):find(G.green.."AH ",1,true) and hover(id):find("9g 50s"))
    local oldHead=equip[1]
    equip[1]=id
    local duplicate=hover(id)
    assert(duplicate:find(G.green.."AH ",1,true) and not duplicate:find("Keep equipped"),duplicate)
    item.hyperlink="item:900008::::::-99:0"
    assert(hover(id):find("exact AH variant"))
    item.hyperlink=link(id)
    equip[1]=oldHead
    for _,binding in ipairs({7,8,9}) do
        bind=binding
        local account=hover(id)
        assert(account:find(G.green.."DE ",1,true) and not account:find("9g 50s"),account)
    end
    bind=2
    C_Item.IsItemBindToAccountUntilEquip=function(l) assert(l==item.hyperlink) return true end
    assert(hover(id):find(G.green.."DE ",1,true) and not hover(id):find(G.green.."AH ",1,true))
    C_Item.IsItemBindToAccountUntilEquip=nil
    bind=nil
    assert(hover(id):find("Check binding") and not hover(id):find(G.green.."DE ",1,true))
    bind=2
    local goodPrice=api.GetAuctionPriceByItemLink
    api.GetAuctionPriceByItemLink=function() error("Item lookup failed") end
    local broken=hover(id)
    assert(broken:find("Item price unavailable") and broken:find("DE avg 4g 75s") and not broken:find(G.green.."DE ",1,true),broken)
    api.GetAuctionPriceByItemLink=goodPrice
    api.GetAuctionAgeByItemLink=function() return 2 end
    assert(hover(id):find("Rescan item") and not hover(id):find(G.green.."AH ",1,true))
    api.GetAuctionAgeByItemLink=function() return 0 end
    api.IsAuctionDataExactByItemLink=function() return false end
    assert(hover(id):find("exact AH variant") and not hover(id):find("9g 50s"))
    api.IsAuctionDataExactByItemLink=nil
    C_Item.GetItemNameByID=function(k) return type(k)=="string" and "Test of Frost" or "Test" end
    assert(hover(id):find("exact AH variant"))
    C_Item.GetItemNameByID=nil
    local forever="item:10259::::::::14:1485::1:1:12757:1:28:5239:::::"
    item.itemID,item.hyperlink=10259,forever
    api.GetAuctionPriceByItemLink=function() return 500 end
    api.IsAuctionDataExactByItemLink=function() return true end
    local guarded=hover(10259)
    assert(guarded:find("exact AH variant") and not guarded:find(G.green.."DE ",1,true) and not guarded:find("AH 5s"),guarded)
    if arg[2] then
        -- Exercise the real Auctionator 359 generic fallback on a pending item load.
        local instant=C_Item.GetItemInfoInstant
        C_Item.GetItemInfoInstant=function() return 10259,nil,nil,nil,nil,4 end
        Auctionator.Constants={IsForever=true,IsLegacyAH=false}
        Auctionator.Utilities.IsEquipment=function(c) return c==4 end
        Item={CreateFromItemLink=function() return {
            IsItemEmpty=function() return false end,ContinueOnItemLoad=function() end} end}
        strsplit=function(_,value) return value:match("^(%w+):(%d+)") end
        dofile(arg[2].."/Source/Utilities/DBKeyFromLink.lua")
        dofile(arg[2].."/Source/API/v1/IsAuctionDataExact.lua")
        api.GetAuctionPriceByItemLink,api.GetAuctionAgeByItemLink=oldLink,oldLinkAge
        prices["10259"]=500
        assert(api.IsAuctionDataExactByItemLink("Test",forever) and G.price(10259,forever)==500)
        assert(hover(10259):find("exact AH variant") and not hover(10259):find(G.green.."DE ",1,true))
        C_Item.GetItemInfoInstant,Item,strsplit=instant,nil,nil
    end
    api.GetAuctionPriceByItemLink,api.IsAuctionDataExactByItemLink=goodPrice,nil
    item.itemID=id
    item.hyperlink="item:900008::::::-99:0"
    assert(hover(id):find("exact AH variant"))
    item.isBound=true
    assert(hover(id):find(G.green.."DE ",1,true) and not hover(id):find("9g 50s"))
    item.isLocked=true
    assert(not hover(id):find(G.green.."DE ",1,true))
    GameTooltip.GetProcessingTooltipInfo,C_Container=nil,nil
    G.db.prices=false
    assert(hover(id):find("Large Brilliant Shard") and not hover(id):find("Vendor"))
    G.db.prices=true
    local market=Auctionator
    Auctionator=nil
    assert(hover(id):find("Enable Auctionator"))
    Auctionator=market
    G.db.de=false
    assert(hover(id)=="")
    G.db.de=true
    C_Item.GetItemInfo,db.GetPriceAge=saved,oldAge
    api.GetAuctionPriceByItemLink,api.GetAuctionAgeByItemLink=oldLink,oldLinkAge
end
G.command("test")
do
    G.open(1,3)
    event("BANKFRAME_OPENED")
    bag[13938]=1
    event("BAG_UPDATE_DELAYED")
    assert(not G.isRecent(13938))
    bag[13938]=nil
    event("BANKFRAME_CLOSED")
    bag[13938]=1
    event("BAG_UPDATE_DELAYED")
    assert(rowFor("Bonecreeper Stylus").data.recent and G.consumeFlash(13938) and not G.consumeFlash(13938))
    assert(not pcall(rowFor,"Hide completed"))
    G.db.hideDone=true
    assert(rowFor("Bonecreeper Stylus").data.done)
    G.db.hideDone=false
    now=now+181
    assert(not G.isRecent(13938))
end
dofile("tests/bars.lua")(G,barFrame,clickText,rowFor)
-- 8.9.4 safety checks: withPass cleanup on error & minimized window resize safety
do
    local ok=pcall(G.withPass,function() error("boom") end)
    assert(not ok and not G.pass,"withPass must clear G.pass even after an error")
    local ow,oh=UIParent:GetWidth(),UIParent:GetHeight()
    UIParent:SetSize(0,0)
    G.resize()
    UIParent:SetSize(ow,oh)
    G.resize()
end
-- 8.9.5 checks: Mage Tier 0.5 Wrists/Shoulders #1 in PvE & Hard BG rep gear toggle
do
    assert(not G.db.bgRep,"Hard BG rep gear should default to Off")
    -- Wrists PvE default: #1 Sorcerer's Bindings, #2 Sublime Wristguards, #3 Runecloth Cuffs; Dryad's hidden even from Alternatives
    local wOff=G.view(1,11)
    assert(wOff.rows[2].id==226929 and wOff.rows[2].state:match("^#1"))
    for _,r in ipairs(wOff.rows) do assert(r.id~=19595,"WSG Exalted wrists must be hidden when Hard BG rep gear is Off") end
    -- Shoulders PvE default: #1 Sorcerer's Mantle
    assert(G.rank(G.items[226936],"PvE")==1)
    -- Hard BG rep stays visible in PvP and Reputations while Off
    assert(G.rank(G.items[20069],"PvP")==2)
    -- 8.9.6 checks: Arcane PvP Wand, Ring and Staff no longer favor stale zero-SP/lower-SP picks
    assert(G.rank(G.items[22408],"PvP")==1 and G.rank(G.items[13938],"PvP")==2 and G.rank(G.items[287036],"PvP")==3)
    assert(G.rank(G.items[22433],"PvP")==1 and G.rank(G.items[22339],"PvP")==2 and G.rank(G.items[272406],"PvP")==3)
    assert(G.rank(G.items[13937],"PvP")==1 and G.rank(G.items[19102],"PvP")==3)
    assert(not G.items[19325],"Mage should not list melee Attack Power Don Julio's Band")
    local wsgPage=G.view(5,4)
    local hasDryad=false
    for _,r in ipairs(wsgPage.rows) do if r.id==19595 then hasDryad=true end end
    assert(hasDryad,"Reputations tab must still show WSG rewards when Hard BG rep gear is Off")
    -- AV stays on while Hard BG rep gear is Off
    assert(G.rank(G.items[19315],"PvE")==1 and G.rank(G.items[19315],"Raid")==1)
    -- Toggle Hard BG rep gear On via Options > Journal & Loot
    G.open(6,1)
    clickText("Hard BG rep gear")
    assert(G.db.bgRep==true)
    assert(G.rank(G.items[19595],"PvE")==2 and G.rank(G.items[226929],"PvE")==1)
    assert(G.rank(G.items[20069],"PvE")==1 and G.rank(G.items[20070],"PvE")==3)
    assert(G.rank(G.items[13964],"Raid")==5 and G.rank(G.items[20069],"Raid")==2)
    assert(G.rank(G.items[22752],"PvE")==3 and G.rank(G.items[22752],"Raid")==3)
    G.open(G.raidPage,1)
    assert(rowFor("Ironbark Staff").data.description:find("2%% crit") and not rowFor("Ironbark Staff").data.description:find("top mages"))
    -- Toggle back Off and verify immediate cleanup
    G.open(6,1)
    clickText("Hard BG rep gear")
    assert(G.db.bgRep==false)
    assert(not G.rank(G.items[19595],"PvE") and not G.rank(G.items[20069],"Raid") and G.rank(G.items[13964],"Raid")==4)
end
print("Passed: dual spec bars, Moonwell model and controls, raid slot rankings and hit, dungeon rankings, boss hovers, set swaps, recent items, gear, tier chain, alerts, tooltips, shopping, journal, disenchant estimates, minimap. Tooltip mode: "..(post and "processor" or "classic"))
