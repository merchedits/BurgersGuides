-- Focused offline regression tests for the 8.3.0 comprehensive audit fixes.
-- Usage: lua5.1 tests/audit830.lua [folder]
local folder=arg[1] or "BurgersGrimoire"

local function loadSession(class,faction,extraEnv)
    local env={
        _VERSION=_VERSION,assert=assert,error=error,ipairs=ipairs,next=next,pairs=pairs,pcall=pcall,
        select=select,setmetatable=setmetatable,tonumber=tonumber,tostring=tostring,type=type,unpack=unpack,
        math=math,string=string,table=table,
        tinsert=table.insert,UISpecialFrames={},
        NUM_BAG_SLOTS=4,CR_HIT_SPELL=8,SOUNDKIT={IG_QUEST_LIST_OPEN=1},
        UnitClass=function() return class:sub(1,1)..class:sub(2):lower(),class end,
        UnitFactionGroup=function() return faction end,
        UnitName=function() return "Tester" end,
        UnitLevel=function() return 60 end,
        UnitRace=function() return faction=="Horde" and "Orc" or "Human" end,
        GetTime=function() return 100 end,
        IsAltKeyDown=function() return false end,
        IsModifiedClick=function() return false end,
        InCombatLockdown=function() return false end,
        GetCursorInfo=function() return nil end,
        ClearCursor=function() end,
        UnitCastingInfo=function() return nil end,
        UnitChannelInfo=function() return nil end,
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
    local equip,bag,bank,completed={},{},{},{}
    env._state={equip=equip,bag=bag,bank=bank,completed=completed,frames={}}

    local function makeWidget(kind,name,parent)
        local w={kind=kind,name=name,parent=parent,shown=true,scripts={},children={},lines={}}
        if name then env[name]=w end
        if parent and parent.children then parent.children[#parent.children+1]=w end
        function w:SetScript(ev,fn) self.scripts[ev]=fn end
        function w:GetScript(ev) return self.scripts[ev] end
        function w:HookScript(ev,fn)
            local prev=self.scripts[ev]
            self.scripts[ev]=prev and function(...) prev(...) fn(...) end or fn
        end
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
        function w:SetAutoFocus() end
        function w:SetMaxLetters() end
        function w:SetFocus() end
        function w:ClearFocus() end
        function w:HighlightText() end
        function w:SetUnit() return true end
        function w:SetFacing() end
        function w:RefreshUnit() end
        function w:ClearModel() end
        function w:CreateTexture() return makeWidget("Texture",nil,self) end
        function w:CreateFontString() return makeWidget("FontString",nil,self) end
        function w:SetOwner(o) self.owner=o self.lines={} end
        function w:IsOwned(o) return self.owner==o end
        function w:SetHyperlink() end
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
    env.GetInventoryItemTexture=function(_,pos) return equip[pos] end
    env.C_QuestLog={
        IsQuestFlaggedCompleted=function(q) return completed[q]==true end,
        IsOnQuest=function() return false end,
        ReadyForTurnIn=function() return false end,
        GetNumQuestLogEntries=function() return 0 end,
    }
    env.C_Container={
        GetContainerNumSlots=function() return 0 end,
        GetContainerItemID=function() return nil end,
    }
    env.C_Reputation={GetFactionDataByID=function() return {reaction=6,currentStanding=100,nextReactionThreshold=6000} end}
    env.C_CurrencyInfo={GetCurrencyInfo=function() return {quantity=200} end}

    local customInfo={
        [900001]={name="Test Cloth Helm",q=2,ilvl=60,slot="INVTYPE_HEAD",vendor=10000,cls=4,sub=1,bind=2},
        [900002]={name="Test Leather Helm",q=2,ilvl=60,slot="INVTYPE_HEAD",vendor=10000,cls=4,sub=2,bind=2},
        [900003]={name="Test Mail Helm",q=2,ilvl=60,slot="INVTYPE_HEAD",vendor=10000,cls=4,sub=3,bind=2},
        [900004]={name="Test Plate Helm",q=2,ilvl=60,slot="INVTYPE_HEAD",vendor=10000,cls=4,sub=4,bind=2},
        [900005]={name="Test Shield",q=3,ilvl=60,slot="INVTYPE_SHIELD",vendor=15000,cls=4,sub=6,bind=1},
        [900006]={name="Test Wand",q=3,ilvl=60,slot="INVTYPE_RANGEDRIGHT",vendor=15000,cls=2,sub=19,bind=1},
        [900008]={name="Test Green Armor",q=2,ilvl=58,slot="INVTYPE_CHEST",vendor=12000,cls=4,sub=1,bind=2},
        [900009]={name="Test Epic Armor",q=4,ilvl=65,slot="INVTYPE_CHEST",vendor=50000,cls=4,sub=1,bind=1},
    }
    env.C_Item={
        IsItemDataCachedByID=function() return true end,
        GetItemIconByID=function(id) return id end,
        GetItemCount=function(id,inc) return (bag[id] or 0)+(inc and (bank[id] or 0) or 0) end,
        GetItemInfoInstant=function(id)
            local c=customInfo[id]
            if c then return id,nil,nil,c.slot,nil,c.cls,c.sub end
            return id,nil,nil,"INVTYPE_CHEST",nil,4,1
        end,
        GetItemInfo=function(key)
            local id=type(key)=="number" and key or tonumber(tostring(key):match("item:(%d+)"))
            local c=customInfo[id]
            if c then
                return c.name,"|cff1eff00|Hitem:"..id..":0:0:0:0:0:0:0|h["..c.name.."]|h|r",c.q,c.ilvl,60,nil,nil,1,c.slot,id,c.vendor,c.cls,c.sub,c.bind
            end
            local it=env._G_addon and env._G_addon.items and env._G_addon.items[id]
            local nm=it and it.name or ("Item "..tostring(id))
            return nm,"|cff0070dd|Hitem:"..id..":0:0:0:0:0:0:0|h["..nm.."]|h|r",3,60,60,nil,nil,1,"INVTYPE_CHEST",id,15000,4,1,1
        end,
    }
    if extraEnv then for k,v in pairs(extraEnv) do env[k]=v end end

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

local function hasInAnySlotList(G,id)
    for _,s in ipairs(G.slots) do
        for _,mode in ipairs({s.PvE,s.PvP,G.raidPicks[s.pos] or {}}) do
            for _,x in ipairs(mode) do if x==id then return true end end
        end
    end
    return false
end

-- 1. Disenchant hover on level 60 green (16204 Illusion Dust) AND epic (20725 Nexus Crystal) across ALL 9 classes & both factions!
local classes={"PALADIN","SHAMAN","PRIEST","WARRIOR","DRUID","ROGUE","HUNTER","WARLOCK","MAGE"}
local allRealsChecked=0
for _,cls in ipairs(classes) do
    for _,fac in ipairs({"Alliance","Horde"}) do
        local G,env=loadSession(cls,fac)
        for r=1,#G.roles do
            G.activateRole(r)
            -- Verify DE hover never crashes on green (16204) or epic (20725)
            local linesG,linesE={},{}
            G.addDisenchant(linesG,env.GameTooltip,900008,"|cff1eff00|Hitem:900008:0:0:0:0:0:0:0|h[Test Green Armor]|h|r",true)
            local txtG=table.concat(linesG,"\n")
            assert(txtG:find("Illusion Dust",1,true),cls.." "..fac.." green DE failed: "..txtG)
            G.addDisenchant(linesE,env.GameTooltip,900009,"|cffa335ee|Hitem:900009:0:0:0:0:0:0:0|h[Test Epic Armor]|h|r",true)
            local txtE=table.concat(linesE,"\n")
            assert(txtE:find("Nexus Crystal",1,true),cls.." "..fac.." epic DE failed: "..txtE)
            -- Verify every Booty Bay Reals item has a non-empty purchaseNote
            for _,id in ipairs(G.profile.order) do
                assert(G.purchaseNote(id) and G.purchaseNote(id)~="",cls.." "..G.role.role.." missing purchaseNote for "..id)
                allRealsChecked=allRealsChecked+1
            end
            if G.profile.swap then
                for _,id in pairs(G.profile.swap) do
                    assert(G.purchaseNote(id) and G.purchaseNote(id)~="",cls.." "..G.role.role.." missing swap purchaseNote for "..id)
                    allRealsChecked=allRealsChecked+1
                end
            end
        end
    end
end
assert(allRealsChecked>=100)

-- 2. Timbermaw Hold reputation link on 19050 opens valid view across Balance Druid, Shadow Priest, Warlock, and Horde Mage!
for _,spec in ipairs({{"DRUID","Horde",4},{"PRIEST","Alliance",2},{"WARLOCK","Horde",1},{"MAGE","Horde",1}}) do
    local G=loadSession(spec[1],spec[2])
    G.activateRole(spec[3])
    assert(G.items[19050],spec[1].." missing 19050")
    assert(G.repByFaction[576],spec[1].." missing Timbermaw Hold repByFaction[576]")
    local det=G.view(1,8,"i19050")
    local repTarget
    for _,r in ipairs(det.rows) do if r.to and r.to[1]==5 then repTarget=r.to end end
    assert(repTarget,spec[1].." 19050 detail missing Reputation link")
    local repView=G.view(repTarget[1],repTarget[2])
    assert(repView and repView.title=="Timbermaw Hold",spec[1].." Timbermaw view broken")
end

-- 3. Horde Mage parity & Forever accuracy (Blink bonus, Hypewire topCount=195, Eye of Orgrimmar, quest 4974, Mokvar, /burger ah)
do
    local G,env=loadSession("MAGE","Horde")
    assert(G.mageSchool=="Arcane" and not G.mage)
    assert(G.raidUsage.topCount==195 and G.raidUsage.top[272411]==99)
    assert(next(G.raidUsage.hyjal)==nil,"Horde Mage must not show Alliance Archon Hyjal records")
    assert(G.items[12545] and hasInAnySlotList(G,12545),"Horde Mage missing 12545 Eye of Orgrimmar")
    assert(G.items[272578] and G.items[272589] and G.items[274968],"Horde Mage missing Horde Rank 3/4 PvP items")
    assert(G.items[13968].rewardQuest==4974,"Horde Eye of the Beast must use quest 4974")
    assert(G.bonuses.Premier[4]=="Shorter Blink cooldown")
    assert(G.pvpBonus():find("Blink bonus",1,true))
    env._state.equip[1],env._state.equip[3],env._state.equip[5],env._state.equip[7]=272457,272680,272459,272458
    assert(G.pvpBonus():find("Shorter Blink cooldown",1,true))
    env._state.equip[1],env._state.equip[3],env._state.equip[5],env._state.equip[7]=nil,nil,nil,nil
    -- Dreadmist tooltip on Horde mentions Mokvar, not Deliana
    env.GameTooltip:SetOwner(env.UIParent)
    env.GameTooltip.itemName,env.GameTooltip.itemLink="Dreadmist Mask","|cff0070dd|Hitem:16698:0:0:0:0:0:0:0|h[Dreadmist Mask]|h|r"
    env.GameTooltip:Fire("OnTooltipSetItem")
    local dm=table.concat(env.GameTooltip.lines,"\n")
    assert(dm:find("Mokvar",1,true) and not dm:find("Deliana",1,true),"Horde Dreadmist tip should say Mokvar: "..dm)
    -- /burger ah opens Robe of the Archmage (14152) on Horde Mage
    G.command("ah")
    assert(G.frame and G.frame:IsShown())
    -- Travel pins for DM North items 22149 and 18468
    assert(G.itemPin(G.items[22149])[4]=="Dire Maul North entrance")
    assert(G.itemPin(G.items[18468])[4]=="Dire Maul North entrance")
end

-- 4. Horde Protection Warrior parity + role-switch slotInfo sync
do
    local G,env=loadSession("WARRIOR","Horde")
    assert(G.warrior==true,"Horde Protection Warrior must activate G.warrior")
    assert(G.items[19321] and hasInAnySlotList(G,19321),"Horde Prot War missing The Immovable Object")
    assert(G.items[19325] and hasInAnySlotList(G,19325),"Horde Prot War missing Don Julio's Band")
    assert(G.items[18466] and hasInAnySlotList(G,18466),"Horde Prot War missing Royal Seal of Eldre'Thalas")
    assert(G.raidHit[12640]==2,"Horde Prot War missing G.raidHit")
    assert(next(G.raidUsage.hyjal)==nil,"Horde Prot War must not show Alliance Archon records")
    assert(not hasInAnySlotList(G,1169) and not hasInAnySlotList(G,12945),"Horde Prot War still has erroneous 1169/12945")
    assert(G.itemPin(G.items[18466])[4]=="Dire Maul North entrance")
    -- Role switch updates paper-doll Shield <-> Off-hand label on live buttons
    G.open(1,2)
    local function findOffhandSlotName()
        for _,f in ipairs(env._state.frames) do
            if f.slotInfo and f.slotInfo.slot==17 then return f.slotInfo.name end
        end
    end
    assert(findOffhandSlotName()=="Shield","Protection Warrior slot 17 should be Shield")
    G.activateRole(2) -- Fury
    G.render(true)
    assert(findOffhandSlotName()=="Off-hand","Fury Warrior slot 17 should update to Off-hand")
    G.activateRole(1) -- Back to Protection (tests roleCache restore too!)
    G.render(true)
    assert(findOffhandSlotName()=="Shield","Returning to Protection must restore Shield")
    G.command("ah")
    assert(G.frame:IsShown())
end

-- 5. Audited item accuracy across Holy Priest, Healers, Ret/Prot/Holy Paladin, Shaman, Balance/Resto Druid, Arms Warrior
do
    -- Holy Priest: zero FR pollution, zero 18734/13349
    local G=loadSession("PRIEST","Alliance")
    for _,bad in ipairs({11808,16309,12905,11812,12609,13369,16979,16980,18263,19165,18734,13349}) do
        assert(not hasInAnySlotList(G,bad),"Holy Priest still lists removed item "..bad)
    end
    -- Paladin: Holy has 18717 & 272405 in Reals (no 228175, no 18734); Prot has 19321 & NO 272405; Ret has NO 18717 & HAS 19325
    local GP=loadSession("PALADIN","Alliance")
    assert(hasInAnySlotList(GP,18717) and not hasInAnySlotList(GP,18734))
    local hp=GP.realsPlan()
    local hpIds={}
    for _,r in ipairs(hp.rows) do hpIds[r.id]=true end
    for _,r in ipairs(hp.options) do hpIds[r.id]=true end
    assert(hpIds[272405] and not hpIds[228175],"Holy Pal Reals plan wrong")
    GP.activateRole(2) -- Protection
    assert(hasInAnySlotList(GP,19321) and not hasInAnySlotList(GP,272405))
    local pp=GP.realsPlan()
    for _,r in ipairs(pp.rows) do assert(r.id~=272405,"Prot Pal must not have Holy waist 272405 in Reals") end
    GP.activateRole(3) -- Retribution
    assert(not hasInAnySlotList(GP,18717) and GP.items[19325],"Ret Pal wrong items")

    -- Shaman: Resto no 18734; Ele no 228176 in Reals & no 22315; Enh no 18717 & no cloth 22231
    local GS=loadSession("SHAMAN","Horde")
    assert(not hasInAnySlotList(GS,18734) and not hasInAnySlotList(GS,13349))
    GS.activateRole(2) -- Elemental
    assert(not hasInAnySlotList(GS,22315))
    local ep=GS.realsPlan()
    for _,r in ipairs(ep.rows) do assert(r.id~=228176) end
    for _,r in ipairs(ep.options) do assert(r.id~=228176,"Ele Sham must not have Enchanting BoP 228176 in Reals") end
    GS.activateRole(3) -- Enhancement
    assert(not hasInAnySlotList(GS,18717) and not hasInAnySlotList(GS,22231) and GS.items[19325])

    -- Druid: Resto no 18734, no crafted T1 in slot lists, six="+23 spell power"; Balance no 13404, six="+23 spell power"
    local GD=loadSession("DRUID","Horde")
    assert(not hasInAnySlotList(GD,18734))
    assert(not hasInAnySlotList(GD,273892) and not hasInAnySlotList(GD,273893) and not hasInAnySlotList(GD,273894))
    assert(GD.profile.six=="+23 spell power" and GD.bonuses.Feralheart[6]=="+23 spell power")
    GD.activateRole(4) -- Balance
    assert(not hasInAnySlotList(GD,13404) and GD.profile.six=="+23 spell power")
    -- Switch back to Resto (roleCache test) and check bonuses/views
    GD.activateRole(1)
    assert(GD.bonuses.Grovekeeper[4]=="+26 healing" and GD.view(4,6).title=="Grovekeeper • Tier 1")
    GD.activateRole(4)
    assert(GD.bonuses.Grovekeeper[4]=="+14 SP and +21 vs demons")

    -- Arms Warrior DOES keep 18734 Pale Moon Cloak
    local GW=loadSession("WARRIOR","Alliance")
    GW.activateRole(3)
    assert(hasInAnySlotList(GW,18734),"Arms Warrior should keep 18734 Pale Moon Cloak")
end

-- 6. G.unrankedGear enforces real 9-class weapon & armor proficiency
do
    local GM=loadSession("MAGE","Alliance")
    assert(GM.unrankedGear(900001)==true,"Mage wears Cloth")
    assert(GM.unrankedGear(900002)==false,"Mage cannot wear Leather")
    assert(GM.unrankedGear(900003)==false,"Mage cannot wear Mail")
    assert(GM.unrankedGear(900004)==false,"Mage cannot wear Plate")
    assert(GM.unrankedGear(900005)==false,"Mage cannot wear Shield")
    assert(GM.unrankedGear(900006)==true,"Mage uses Wands")

    local GR=loadSession("ROGUE","Horde")
    assert(GR.unrankedGear(900001)==true and GR.unrankedGear(900002)==true)
    assert(GR.unrankedGear(900003)==false and GR.unrankedGear(900004)==false and GR.unrankedGear(900005)==false and GR.unrankedGear(900006)==false)

    local GS=loadSession("SHAMAN","Horde")
    assert(GS.unrankedGear(900003)==true and GS.unrankedGear(900004)==false and GS.unrankedGear(900005)==true and GS.unrankedGear(900006)==false)

    local GW=loadSession("WARRIOR","Alliance")
    assert(GW.unrankedGear(900004)==true and GW.unrankedGear(900005)==true and GW.unrankedGear(900006)==false)
end

-- 7. Bars.lua nil-safety for missing C_EquipmentSet, shifted equipment-set ID recovery, and OnUpdate throttling
do
    local actionSlot={[1]={"equipmentset",5}}
    local setNames={[5]="Raid Tank"}
    local pickedSet=nil
    local specGroup=1
    local G,env=loadSession("WARRIOR","Alliance",{
        GetActionInfo=function(slot) local a=actionSlot[slot] if a then return a[1],a[2] end end,
        HasAction=function(slot) return actionSlot[slot]~=nil end,
        PlaceAction=function(slot)
            if pickedSet then actionSlot[slot]={"equipmentset",pickedSet} pickedSet=nil
            else actionSlot[slot]=nil end
        end,
        PickupAction=function(slot) actionSlot[slot]=nil end,
        GetCursorInfo=function() if pickedSet then return "equipmentset",pickedSet end end,
        ClearCursor=function() pickedSet=nil end,
        GetActiveTalentGroup=function() return specGroup end,
        C_EquipmentSet={
            GetEquipmentSetInfo=function(id) return setNames[id] end,
            GetEquipmentSetID=function(name) for k,v in pairs(setNames) do if v==name then return k end end end,
            PickupEquipmentSet=function(id) pickedSet=id end,
        },
    })
    -- Save preset with equipment set ID 5
    G.barAction("new")
    G.barAction("save","Tank Bars")
    assert(G.db.barPresets.saved["Tank Bars"][1].name=="Raid Tank")
    -- Shift equipment set ID from 5 -> 9 (simulating set deletion/reorder) and clear slot 1
    setNames={[9]="Raid Tank"}
    actionSlot={}
    -- Reload preset: must recover ID 9 by name!
    G.barAction("choose",1)
    G.barAction("select","Tank Bars")
    assert(actionSlot[1] and actionSlot[1][2]==9,"Bars.lua failed to recover shifted equipment set ID by name")
    -- Missing C_EquipmentSet must not crash
    env.C_EquipmentSet=nil
    actionSlot={[1]={"equipmentset",9}}
    G.barAction("new")
    G.barAction("save","NoEquipAPI")
    -- Verify OnUpdate throttle: assign preset to spec 2, switch to spec 2, fire OnUpdate with 0.04s (must NOT run yet)
    env.C_EquipmentSet={GetEquipmentSetInfo=function(id) return setNames[id] end,GetEquipmentSetID=function() return 9 end,PickupEquipmentSet=function(id) pickedSet=id end}
    G.barAction("choose",2)
    G.barAction("select","Tank Bars")
    actionSlot={}
    specGroup=2
    local barFrame
    for _,f in ipairs(env._state.frames) do
        if f.scripts.OnEvent then f:Fire("OnEvent","ACTIVE_TALENT_GROUP_CHANGED") end
        if f.scripts.OnUpdate then barFrame=f end
    end
    assert(barFrame,"Bars frame should attach OnUpdate when pending spec load")
    barFrame:Fire("OnUpdate",0.04)
    assert(barFrame.scripts.OnUpdate~=nil and actionSlot[1]==nil,"0.04s tick should be throttled")
    barFrame:Fire("OnUpdate",0.05) -- 0.09s >= 0.08s: captures first snapshot
    assert(barFrame.scripts.OnUpdate~=nil,"First stable snapshot captured, waiting for confirm tick")
    barFrame:Fire("OnUpdate",0.08) -- Confirm tick: loads preset!
    assert(barFrame.scripts.OnUpdate==nil and actionSlot[1] and actionSlot[1][2]==9,"Second tick should load preset")
end

print("Passed: audit830 regressions (DE across 18x44 roles, Timbermaw links, Horde Mage/Prot War parity, item accuracy, Reals notes, 9-class proficiency, Bars set-ID remap & throttling, role-switch sync & cache).")
