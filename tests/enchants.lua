-- Behavioral tests for the Enchants tab (all 9 classes x 22 roles x 2 factions, live enchant detection,
-- Enchanting skill detection, 1H/2H weapon switching, BoP/Phase-1 hygiene, and Auctionator shopping lists).
-- Usage: lua5.1 tests/enchants.lua [folder]
local folder=arg[1] or "BurgersGrimoire"

local forbidden={
    [22749]=true,[22750]=true,[25073]=true,[25079]=true,[25080]=true,[25084]=true,
    [19788]=true,[19789]=true,[20078]=true,[23545]=true,[18251]=true,
    [273604]=true,[273606]=true,[273623]=true,[289559]=true,
}
local bopIds={
    [8411]=true,[11563]=true,[11951]=true,[11952]=true,[12735]=true,[12753]=true,
    [12938]=true,[13180]=true,[16207]=true,[16243]=true,
}

local function loadSession(class,faction,opts)
    opts=opts or {}
    local equip,links,tips,bag,bank={},{},{},{},{}
    local enchSkill=opts.skill
    local env={BurgersGrimoireDB=opts.saved,
        _VERSION=_VERSION,assert=assert,error=error,ipairs=ipairs,next=next,pairs=pairs,pcall=pcall,
        select=select,setmetatable=setmetatable,tonumber=tonumber,tostring=tostring,type=type,unpack=unpack,
        math=math,string=string,table=table,
        tinsert=table.insert,UISpecialFrames={},
        NUM_BAG_SLOTS=4,CR_HIT_SPELL=8,SOUNDKIT={IG_QUEST_LIST_OPEN=1},
        Enum={TooltipDataLineType={ItemEnchantmentPermanent=15}},
        UnitClass=function() return class:sub(1,1)..class:sub(2):lower(),class end,
        UnitFactionGroup=function() return faction end,
        UnitName=function() return "Tester" end,
        UnitLevel=function() return 60 end,
        UnitRace=function() return faction=="Horde" and "Orc" or "Human" end,
        GetTime=function() return 100 end,
        IsAltKeyDown=function() return false end,
        IsModifiedClick=function() return false end,
        InCombatLockdown=function() return false end,
        GetActiveTalentGroup=function() return 1 end,
        GetNumSpecGroups=function() return 2 end,
        GetInstanceInfo=function() return "World","none",0,"",0,0,false,0 end,
        GetCombatRatingBonus=function() return 0 end,
        GetSpellHitModifier=function() return 0 end,
        PlaySound=function() end,
        GetInventorySlotInfo=function(token) return 1,"empty:"..token end,
        C_Timer={After=function(_,fn) fn() end},
        SlashCmdList={},
        DEFAULT_CHAT_FRAME={AddMessage=function() end},
    }
    env._G=env
    env._state={equip=equip,links=links,tips=tips,bag=bag,bank=bank,frames={},setSkill=function(v) enchSkill=v end}

    local function makeWidget(kind,name,parent)
        local w={kind=kind,name=name,parent=parent,shown=true,scripts={},children={},lines={}}
        if name then env[name]=w end
        if parent and parent.children then parent.children[#parent.children+1]=w end
        function w:SetScript(ev,fn) self.scripts[ev]=fn end
        function w:GetScript(ev) return self.scripts[ev] end
        function w:HookScript(ev,fn) local p=self.scripts[ev] self.scripts[ev]=p and function(...) p(...) fn(...) end or fn end
        function w:Fire(ev,...) if self.scripts[ev] then return self.scripts[ev](self,...) end end
        function w:RegisterEvent() end
        function w:RegisterUnitEvent() end
        function w:Show() self.shown=true end
        function w:Hide() self.shown=false self:Fire("OnHide") end
        function w:SetShown(v) if v then self:Show() else self:Hide() end end
        function w:IsShown() return self.shown end
        function w:IsVisible() return self.shown end
        function w:GetParent() return self.parent end
        function w:GetName() return self.name end
        function w:SetSize(a,b) self.w,self.h=a,b end
        function w:SetWidth(a) self.w=a end
        function w:GetWidth() return self.w or 1280 end
        function w:GetHeight() return self.h or 720 end
        function w:SetScale(s) self.scale=s end
        function w:GetScale() return self.scale or 1 end
        function w:GetEffectiveScale() return 1 end
        function w:GetCenter() return 640,360 end
        function w:ClearAllPoints() end
        function w:SetPoint() end
        function w:SetAllPoints() end
        function w:SetFrameStrata() end
        function w:SetFrameLevel() end
        function w:GetFrameLevel() return 1 end
        function w:SetToplevel() end
        function w:SetClampedToScreen() end
        function w:SetClampRectInsets() end
        function w:SetMovable() end
        function w:EnableMouse() end
        function w:EnableMouseWheel() end
        function w:RegisterForDrag() end
        function w:RegisterForClicks() end
        function w:SetHighlightTexture() end
        function w:SetBackdrop() end
        function w:SetBackdropColor() end
        function w:SetBackdropBorderColor() end
        function w:SetScrollChild(c) self.child=c end
        function w:SetVerticalScroll(v) self.scroll=v end
        function w:SetOrientation() end
        function w:SetValueStep() end
        function w:SetMinMaxValues(a,b) self.min,self.max=a,b end
        function w:SetValue(v) self.val=v self:Fire("OnValueChanged",v) end
        function w:GetValue() return self.val or 0 end
        function w:SetThumbTexture() self.thumb=makeWidget("Texture",nil,self) end
        function w:GetThumbTexture() return self.thumb end
        function w:SetTexture(t) self.asset=t end
        function w:SetColorTexture() end
        function w:SetTexCoord() end
        function w:SetVertexColor() end
        function w:SetBlendMode() end
        function w:SetAlpha(a) self.alpha=a end
        function w:SetDesaturated(d) self.desat=d end
        function w:SetText(t) self.text=t end
        function w:GetText() return self.text or "" end
        function w:SetTextColor() end
        function w:SetFontObject() end
        function w:SetJustifyH() end
        function w:SetJustifyV() end
        function w:SetWordWrap() end
        function w:SetMaxLines() end
        function w:GetStringHeight() return 18 end
        function w:SetUnit() return true end
        function w:SetFacing() end
        function w:RefreshUnit() end
        function w:ClearModel() end
        function w:CreateTexture() return makeWidget("Texture",nil,self) end
        function w:CreateFontString() return makeWidget("FontString",nil,self) end
        function w:SetOwner(o) self.owner=o self.lines={} self.hyperlink=nil end
        function w:IsOwned(o) return self.owner==o end
        function w:SetHyperlink(l) self.hyperlink=l end
        function w:AddLine(t) self.lines[#self.lines+1]=t end
        function w:GetItem() return self.itemName,self.itemLink end
        env._state.frames[#env._state.frames+1]=w
        return w
    end

    env.CreateFrame=makeWidget
    env.UIParent=makeWidget("Frame","UIParent")
    env.Minimap=makeWidget("Frame","Minimap")
    for _,tn in ipairs({"GameTooltip","ItemRefTooltip","ShoppingTooltip1","ShoppingTooltip2","ItemRefShoppingTooltip1","ItemRefShoppingTooltip2"}) do
        makeWidget("GameTooltip",tn)
    end
    env.GetInventoryItemID=function(_,pos) return equip[pos] end
    env.GetInventoryItemLink=function(_,pos)
        if links[pos] then return links[pos] end
        if equip[pos] then return "|cff0070dd|Hitem:"..equip[pos]..":0:0:0:0:0:0:0|h[Equipped]|h|r" end
    end
    env.GetInventoryItemTexture=function(_,pos) return equip[pos] end
    env.C_TooltipInfo={
        GetInventoryItem=function(_,pos)
            local t=tips[pos]
            if not t then return {lines={}} end
            if type(t)=="table" then return t end
            return {lines={{leftText="Equipped Item",type=0},{leftText=t,type=15,leftColor={r=0,g=1,b=0}}}}
        end
    }
    if opts.useProfessionsAPI then
        env.GetProfessions=function() return 1,2 end
        env.GetProfessionInfo=function(idx)
            if idx==1 then return "Tailoring",1,250,300,0,0,197 end
            if idx==2 and enchSkill then return "Enchanting",1,enchSkill,300,0,0,333 end
        end
    else
        env.GetNumSkillLines=function() return enchSkill and 3 or 2 end
        env.GetSkillLineInfo=function(n)
            if n==1 then return "Professions",true,0,0,0,0,0 end
            if n==2 then return "Tailoring",false,0,255,0,0,300 end
            if n==3 and enchSkill then return "Enchanting",false,0,enchSkill,0,0,300 end
        end
    end
    env.C_QuestLog={
        IsQuestFlaggedCompleted=function() return false end,
        IsOnQuest=function() return false end,
        ReadyForTurnIn=function() return false end,
        GetNumQuestLogEntries=function() return 0 end,
    }
    env.C_Container={GetContainerNumSlots=function() return 0 end,GetContainerItemID=function() return nil end}
    env.C_Reputation={GetFactionDataByID=function() return {reaction=6,currentStanding=100,nextReactionThreshold=6000} end}
    env.C_CurrencyInfo={GetCurrencyInfo=function() return {quantity=200} end}
    local twoHandIds={[13937]=true,[944]=true,[20069]=true,[22335]=true}
    env.C_Item={
        IsItemDataCachedByID=function() return true end,
        GetItemIconByID=function(id) return id end,
        GetItemCount=function(id,inc) return (bag[id] or 0)+(inc and (bank[id] or 0) or 0) end,
        GetItemInfoInstant=function(id)
            return id,nil,nil,twoHandIds[id] and "INVTYPE_2HWEAPON" or id==1168 and "INVTYPE_SHIELD" or "INVTYPE_CHEST",nil,4,1
        end,
        GetItemInfo=function(key)
            local id=type(key)=="number" and key or tonumber(tostring(key):match("item:(%d+)"))
            local it=env._G_addon and env._G_addon.items and env._G_addon.items[id]
            local nm=it and it.name or ("Item "..tostring(id))
            return nm,"|cff0070dd|Hitem:"..id..":0:0:0:0:0:0:0|h["..nm.."]|h|r",3,60,60,nil,nil,1,twoHandIds[id] and "INVTYPE_2HWEAPON" or "INVTYPE_CHEST",id,15000,4,1,1
        end,
    }

    local G={}
    env._G_addon=G
    local toc=assert(io.open(folder.."/BurgersGrimoire.toc"))
    for line in toc:lines() do
        line=line:gsub("\r$","")
        if line~="" and not line:match("^#") and line:match("%.lua$") then
            local fn=assert(loadfile(folder.."/"..line))
            setfenv(fn,env)
            fn("BurgersGrimoire",G)
        end
    end
    toc:close()
    for _,f in ipairs(env._state.frames) do
        if f.scripts.OnEvent then f:Fire("OnEvent","PLAYER_LOGIN") end
    end
    return G,env
end

-- 1. Exhaustive sweep across ALL 9 classes x 22 roles x 2 factions (44 combinations)
local classes={"PALADIN","SHAMAN","PRIEST","WARRIOR","DRUID","ROGUE","HUNTER","WARLOCK","MAGE"}
local roleCount=0
for _,cls in ipairs(classes) do
    for _,fac in ipairs({"Alliance","Horde"}) do
        local G,env=loadSession(cls,fac,{skill=300})
        local prices={[252487]=120000,[279258]=250000,[20725]=500000,[16204]=8000,[14344]=40000}
        env.Auctionator={API={v1={
            GetAuctionPriceByItemID=function(_,id) return prices[id] end,
            GetAuctionAgeByItemID=function() return 0 end,
            MultiSearchExact=function() end,
        }}}
        for r=1,#G.roles do
            G.activateRole(r)
            roleCount=roleCount+1
            local tag=cls.." "..G.role.role.." ("..fac..")"
            for bad in pairs(forbidden) do
                assert(not G.items[bad],tag.." contains forbidden Phase2/PTR item "..bad)
            end
            local st=env._state
            for pos=1,18 do st.equip[pos]=10000+pos end
            st.equip[16]=22383
            if G.role.role=="Protection" then st.equip[17]=1168 end
            assert(not G.canEnchant(6) and not G.canEnchant(11) and not G.canEnchant(13),tag)
            for _,id in ipairs({22383,13937}) do
                st.equip[16]=id
                if id==13937 then assert(not G.canEnchant(17),tag) end
                for sub,slot in ipairs(G.byIndex) do
                    if G.canEnchant(slot.pos) then
                        G.open(G.enchantPage,sub)
                        local v=G.view(G.enchantPage,sub)
                        assert(v.rows[2].feature and v.rows[2].link,tag)
                        if slot.pos==16 and (cls=="MAGE" or cls=="WARLOCK") then
                            assert(v.rows[2].name==(id==13937 and "2H Weapon - Spellblasting" or "Weapon - Revelation"),tag)
                        end
                        for _,row in ipairs(v.rows) do
                            if row.link then
                                assert(row.sub~="" and row.state~="" and not row.state:find("Alynsia") and not row.state:find("Beneris"),tag)
                                if id==22383 then assert(not row.name:find("2H Weapon") and row.id~=6043,tag) end
                                local dv=G.view(G.enchantPage,sub,row.link)
                                assert(dv.title==row.name and #dv.rows>0,tag.." detail "..row.link)
                                for _,sid in ipairs(dv.search or {}) do
                                    assert(not bopIds[sid] and not G.items[sid].gather,tag.." BoP search "..sid)
                                end
                                for _,d in ipairs(dv.rows) do
                                    local blob=d.name.." "..d.sub.." "..d.state
                                    if fac=="Horde" then
                                        assert(not blob:find("Alynsia",1,true) and not blob:find("Mythrin'dir",1,true),tag)
                                    else
                                        assert(not blob:find("Beneris",1,true) and not blob:find("Daniel Bartlett",1,true),tag)
                                    end
                                    if d.id then assert(G.items[d.id],tag.." missing item "..d.id) end
                                    if d.pin then assert(d.pin[1]>0 and d.pin[2]>0 and d.pin[2]<100 and d.pin[3]>0 and d.pin[3]<100,tag) end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end
assert(roleCount==44)

local function slotView(G,pos,key)
    for k,slot in ipairs(G.byIndex) do
        if slot.pos==pos then return G.view(G.enchantPage,k,key) end
    end
    error("Missing slot "..pos)
end

do
    local G,env=loadSession("MAGE","Alliance",{skill=255})
    local st=env._state
    local searched
    env.Auctionator={API={v1={
        GetAuctionPriceByItemID=function() return 7500 end,
        GetAuctionAgeByItemID=function() return 0 end,
        MultiSearchExact=function(_,names) searched=names end,
    }}}
    env.AuctionFrame={IsShown=function() return true end}
    G.command("enchants")
    assert(G.onEnchantsPage() and #slotView(G,16).rows==0)
    st.equip[16],st.equip[17],st.equip[2],st.equip[5],st.equip[11]=22383,19308,7673,14152,11977
    G.render()
    local buttons,role={},nil
    local function visibleRow(link)
        for _,b in ipairs(st.frames) do
            if b:IsShown() and b.data and b.data.link==link then return b end
        end
    end
    for _,b in ipairs(st.frames) do
        if b.slotInfo then buttons[b.slotInfo.slot]=b end
        if b.cue then role=b end
    end
    assert(buttons[11].image.desat and not buttons[2].image.desat)
    buttons[2]:Fire("OnClick")
    buttons[11]:Fire("OnClick")
    G.open(1)
    assert(buttons[2].selection:IsShown() and not buttons[11].image.desat)
    G.open(G.enchantPage)
    local neck=assert(visibleRow("enneckSP"))
    assert(neck.data.sub=="+6 Spell Power" and neck.data.state=="Merchant's Favor")
    neck:Fire("OnClick")
    local pin
    for _,b in ipairs(st.frames) do
        if b:IsShown() and b.data and b.data.pin then pin=b end
    end
    assert(pin and pin.data.name=="Alynsia" and pin.mark.text:find("MapPin"))
    local destination
    G.navigate=function(p) destination=p return "Waypoint set",true end
    pin:Fire("OnClick")
    assert(destination==G.enchantPins.commerce)
    local commerce=assert(G.repByFaction[2586])
    local rep=G.view(5,commerce)
    assert(rep.summary:find("200 Merchant's Favor") and rep.repBar.reached and rep.pin==G.enchantPins.commerce)
    local formula
    for _,row in ipairs(rep.rows) do if row.link=="enneckSP" then formula=row end end
    assert(formula and formula.state=="120 Favor")
    assert(G.view(5,commerce,formula.link).rows[2].state:find("Enough"))
    local needs=slotView(G,2,"enneckSP").rows
    assert(needs[2].name:find("200 / 120") and needs[2].state:find("Enough"))
    assert(needs[3].sub:find("Friendly") and needs[3].state:find("Honored"))
    local currency=env.C_CurrencyInfo.GetCurrencyInfo
    env.C_CurrencyInfo.GetCurrencyInfo=function(id) assert(id==3402) return {quantity=115} end
    assert(slotView(G,2,"enneckSP").rows[2].state=="5 short")
    env.C_CurrencyInfo.GetCurrencyInfo=function() end
    assert(slotView(G,2,"enneckSP").rows[2].state=="Balance unavailable")
    env.C_CurrencyInfo.GetCurrencyInfo=currency
    for _,school in ipairs({"Fire","Frost","Arcane"}) do
        role:Fire("OnClick")
        assert(G.db.gearRole==school and G.onEnchantsPage() and visibleRow("enneckSP"))
    end
    assert(role.icon.asset:find("Spell_Nature_StarFall"))
    assert(slotView(G,5).summary:find("No enchant"))
    st.links[5]="item:14152:1892:0"
    assert(G.equipChanged(5))
    assert(slotView(G,5).summary:find("+10 Stamina",1,true))
    st.tips[5]="+16 Spell Power"
    assert(not slotView(G,5).rows[2].done)
    st.links[5]="item:14152:8492:0"
    G.db.hideDone=true
    assert(slotView(G,5).rows[2].done)
    st.links[5]="item:14152:1893:0"
    local alt=slotView(G,5)
    assert(not alt.rows[2].done and alt.rows[4].done)
    st.links[5]="item:14152:999999:0"
    assert(slotView(G,5).summary:find("Unrecognized"))
    st.links[5]="item:99999:0:0"
    assert(slotView(G,5).summary:find("unavailable"))
    G.db.hideDone=false
    buttons[16]:Fire("OnClick")
    visibleRow("eninsight"):Fire("OnClick")
    st.equip[16]=13937
    G.render()
    assert(not G.canEnchant(17) and buttons[17].image.desat and visibleRow("enspellblasting"))
    assert(not slotView(G,16,"eninsight").key)
    local staff=slotView(G,16,"enspellblasting")
    assert(staff.rows[1].name=="Ask an enchanter" and staff.rows[1].state=="Enchanting 300")
    assert(staff.search and #staff.search>0 and not G.searchAH(staff.search) and #searched==#staff.search)
    st.setSkill(300)
    st.bag[16207]=1
    local learned=slotView(G,16,"enspellblasting")
    assert(learned.rows[1].name=="Apply the enchant")
    for _,row in ipairs(learned.rows) do assert(row.pin~=G.enchantPins.moonglade) end
    -- Regression: hovering a rendered journal item row must call SetHyperlink and NOT say "Waiting for item details..."
    G.open(1,1)
    local itemBtn
    for _,f in ipairs(st.frames) do
        if f:IsShown() and f.data and f.data.id and f:GetScript("OnEnter") then itemBtn=f break end
    end
    assert(itemBtn,"Expected a rendered item row on PvE Main weapon page")
    itemBtn:Fire("OnEnter")
    assert(env.GameTooltip.hyperlink and env.GameTooltip.hyperlink:find("item:"..itemBtn.data.id,1,true),
        "Hovering a cached journal item must call SetHyperlink")
    for _,ln in ipairs(env.GameTooltip.lines) do
        assert(not ln:find("Waiting for item details",1,true),"Cached item hover must not show Waiting for item details")
    end
    -- Also verify Enchant tab row hover with cached item works
    G.open(G.enchantPage,1)
    local enchBtn
    for _,f in ipairs(st.frames) do
        if f:IsShown() and f.data and f.data.id and f:GetScript("OnEnter") then enchBtn=f break end
    end
    assert(enchBtn,"Expected a rendered enchant row with item icon")
    enchBtn:Fire("OnEnter")
    assert(env.GameTooltip.hyperlink and env.GameTooltip.hyperlink:find("item:"..enchBtn.data.id,1,true),
        "Hovering a cached enchant row must call SetHyperlink")

    local saved=env.GetInventoryItemLink
    env.GetInventoryItemLink=function() return nil end
    local missing=G.view(G.enchantPage,1)
    assert(missing.summary:find("unavailable"))
    env.GetInventoryItemLink=saved
    env.issecretvalue=function() return true end
    assert(slotView(G,16).summary:find("unavailable"))
end

do
    local G,env=loadSession("WARRIOR","Horde",{useProfessionsAPI=true})
    local st=env._state
    st.equip[5],st.equip[17],st.equip[2]=14624,1168,7673
    st.links[5]="item:14624:8719:0"
    assert(slotView(G,5).rows[2].done and slotView(G,17).rows[2].name=="Shield - Excellent Stamina")
    local neck=slotView(G,2,"enneckAgi")
    assert(neck.rows[1].name=="Ask an enchanter" and neck.pin[4]=="Beneris")
    st.setSkill(300)
    assert(G.enchantingSkill()==300)
end

do
    local G,env=loadSession("HUNTER","Alliance",{})
    local st=env._state
    st.equip[16],st.equip[17],st.equip[18]=1,2,3
    env.C_Item.GetItemInfoInstant=function(id)
        if id==3 then return id,nil,nil,"INVTYPE_RANGEDRIGHT",nil,2,18 end
        return id,nil,nil,"INVTYPE_WEAPON",nil,2,7
    end
    assert(slotView(G,17).rows[2].name=="Weapon - Agility")
    local scope=slotView(G,18)
    assert(scope.rows[2].name=="SAF-T Ultra Precision Scope")
    st.links[18]="item:3:664:0"
    local applied=slotView(G,18)
    assert(applied.rows[4].id==10548 and applied.rows[4].done)
end

for _,cls in ipairs({"SHAMAN","PALADIN"}) do
    local G,env=loadSession(cls,"Horde",{skill=300})
    local st=env._state
    env.C_Item.GetItemInfoInstant=function(id)
        return id,nil,nil,id==12602 and "INVTYPE_SHIELD" or "INVTYPE_HOLDABLE",nil,4,6
    end
    for n,role in ipairs(G.roles) do
        if cls=="SHAMAN" or role.role=="Holy" then
            G.activateRole(n)
            st.equip[17],st.links[17]=12602,"item:12602:7664:0"
            local shield=slotView(G,17)
            assert(G.canEnchant(17) and shield.rows[2].done and shield.rows[2].id==274400)
            local detail=slotView(G,17,shield.rows[2].link)
            assert(detail.rows[2].name:find("Dust to Dust",1,true))
            assert(G.evalUnitEnchant(cls,role.role,17,12602,"item:12602:1886:0",false)=="alt")
            st.equip[17],st.links[17]=19312,"item:19312:7659:0"
            if role.role=="Enhancement" then assert(not G.canEnchant(17))
            else
                local hand=slotView(G,17)
                assert(hand.rows[2].id==274393 and hand.rows[4].done and hand.rows[5].id==274392)
            end
        end
    end
end

do
    local saved={gearRole="Protection",realSkip={[272403]=true},realChoices={[272415]=272414}}
    local G=loadSession("WARRIOR","Horde",{saved=saved})
    assert(G.role.role=="Protection" and not G.realChoice(272403).included)
    assert(G.realChoice(272414).selected)
    G.activateRole(2)
    assert(G.realChoice(272403).included)
    local reopened=loadSession("WARRIOR","Horde",{saved=saved})
    assert(reopened.role.role=="Fury" and reopened.realChoice(272403).included)
    reopened.activateRole(1)
    assert(reopened.realChoice(272414).selected)
    assert(not reopened.realChoice(272403).included)
end

print("Passed: gear-based enchants, 44 role/faction combinations, detection, school cycling, weapon swaps, waypoints and searches.")
