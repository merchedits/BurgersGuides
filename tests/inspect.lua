-- Behavioral tests for Party & Target BiS inspection across all 9 classes, role detection,
-- 2H weapon handling, InspectFrame tooltip hooks, Hide completed filtering, and zero player-state mutation.
-- Usage: lua5.1 tests/inspect.lua [folder]
local folder=arg[1] or "BurgersGrimoire"

local function loadSession(class,faction)
    local units={}
    local inCombat=false
    local notified={}
    local cleared=0
    local env={
        _VERSION=_VERSION,assert=assert,error=error,ipairs=ipairs,next=next,pairs=pairs,pcall=pcall,
        select=select,setmetatable=setmetatable,tonumber=tonumber,tostring=tostring,type=type,unpack=unpack,
        math=math,string=string,table=table,
        tinsert=table.insert,UISpecialFrames={},
        NUM_BAG_SLOTS=4,CR_HIT_SPELL=8,SOUNDKIT={IG_QUEST_LIST_OPEN=1},
        Enum={TooltipDataLineType={ItemEnchantmentPermanent=15}},
        GetTime=function() return 100 end,
        IsAltKeyDown=function() return false end,
        IsModifiedClick=function() return false end,
        InCombatLockdown=function() return inCombat end,
        GetActiveTalentGroup=function() return 1 end,
        GetNumSpecGroups=function() return 2 end,
        GetInstanceInfo=function() return "World","none",0,"",0,0,false,0 end,
        GetCombatRatingBonus=function() return 0 end,
        GetSpellHitModifier=function() return 0 end,
        PlaySound=function() end,
        GetInventorySlotInfo=function(token) return 1,"empty:"..token end,
        C_Timer={After=function() end},
        SlashCmdList={},
        DEFAULT_CHAT_FRAME={AddMessage=function() end},
    }
    env._G=env
    local frames={}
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
        function w:Show() self.shown=true self:Fire("OnShow") end
        function w:Hide() self.shown=false self:Fire("OnHide") end
        function w:SetShown(v) if v then self:Show() else self:Hide() end end
        function w:IsShown() return self.shown end
        function w:IsVisible() return self.shown end
        function w:GetParent() return self.parent end
        function w:GetName() return self.name end
        function w:SetSize(a,b) self.w,self.h=a,b end
        function w:SetWidth(a) self.w=a end
        function w:SetHeight(a) self.h=a end
        function w:GetWidth() return self.w or 1280 end
        function w:GetHeight() return self.h or 720 end
        function w:SetScale(s) self.scale=s end
        function w:GetScale() return self.scale or 1 end
        function w:GetEffectiveScale() return 1 end
        function w:GetCenter() return 640,360 end
        function w:ClearAllPoints() self.points={} end
        function w:SetPoint(...) self.points=self.points or {} self.points[#self.points+1]={...} end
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
        function w:SetOwner(o) self.owner=o self.lines={} self.hyperlink=nil self:Fire("OnTooltipCleared") end
        function w:GetOwner() return self.owner end
        function w:IsOwned(o) return self.owner==o end
        function w:SetHyperlink(l) self.hyperlink=l self.itemLink=l self:Fire("OnTooltipSetItem") end
        function w:AddLine(t) self.lines[#self.lines+1]=t end
        function w:GetItem() return self.itemName,self.itemLink end
        frames[#frames+1]=w
        return w
    end

    env.CreateFrame=makeWidget
    env.UIParent=makeWidget("Frame","UIParent")
    env.Minimap=makeWidget("Frame","Minimap")
    for _,tn in ipairs({"GameTooltip","ItemRefTooltip","ShoppingTooltip1","ShoppingTooltip2","ItemRefShoppingTooltip1","ItemRefShoppingTooltip2"}) do
        makeWidget("GameTooltip",tn)
    end
    env.InspectFrame=makeWidget("Frame","InspectFrame")
    env.InspectFrame.shown=false
    env.InspectHeadSlot=makeWidget("Button","InspectHeadSlot",env.InspectFrame)

    units.player={guid="Player-1",name="Aldric",class=class,faction=faction,items={},links={},tips={},talents={31,0,20}}

    local activeInspectUnit=nil
    env.UnitExists=function(u) return units[u]~=nil end
    env.UnitIsPlayer=function(u) return units[u]~=nil end
    env.UnitIsConnected=function(u) return units[u]~=nil and units[u].offline~=true end
    env.UnitGUID=function(u) return units[u] and units[u].guid end
    env.UnitName=function(u) return units[u] and units[u].name end
    env.UnitLevel=function(u) return units[u] and units[u].level or 60 end
    env.UnitRace=function() return faction=="Horde" and "Orc" or "Human" end
    env.UnitFactionGroup=function(u) return units[u] and units[u].faction or faction end
    env.UnitClass=function(u)
        local c=units[u] and units[u].class or class
        return c:sub(1,1)..c:sub(2):lower(),c
    end
    env.CanInspect=function(u) return units[u]~=nil and units[u].outOfRange~=true end
    env.IsInGroup=function() return units.party1~=nil end
    env.IsInRaid=function() return false end
    env.GetNumSubgroupMembers=function()
        local n=0
        for i=1,4 do if units["party"..i] then n=n+1 end end
        return n
    end
    env.NotifyInspect=function(u) notified[#notified+1]=u activeInspectUnit=u end
    env.ClearInspectPlayer=function() cleared=cleared+1 activeInspectUnit=nil end
    env.GetNumTalentTabs=function() return 3 end
    env.GetTalentTabInfo=function(i,isInspect)
        local u=isInspect and activeInspectUnit or "player"
        local pts=units[u] and units[u].talents
        return i,"Tree"..i,"",0,pts and pts[i] or 0
    end
    env.GetInventoryItemID=function(u,pos) return units[u] and units[u].items[pos] end
    env.GetInventoryItemLink=function(u,pos)
        local rec=units[u]
        if not rec or not rec.items[pos] then return nil end
        return rec.links[pos] or ("|cff0070dd|Hitem:"..rec.items[pos]..":0:0:0:0:0:0:0|h[Item "..rec.items[pos].."]|h|r")
    end
    env.GetInventoryItemTexture=function(u,pos) return units[u] and units[u].items[pos] end
    env.C_TooltipInfo={
        GetInventoryItem=function(u,pos)
            local t=units[u] and units[u].tips and units[u].tips[pos]
            if not t then return {lines={}} end
            return {lines={{leftText="Item",type=0},{leftText=t,type=15,leftColor={r=0,g=1,b=0}}}}
        end
    }
    env.C_QuestLog={IsQuestFlaggedCompleted=function() return false end,IsOnQuest=function() return false end,ReadyForTurnIn=function() return false end,GetNumQuestLogEntries=function() return 0 end}
    env.C_Container={GetContainerNumSlots=function() return 0 end,GetContainerItemID=function() return nil end}
    env.C_Reputation={GetFactionDataByID=function() return {reaction=6,currentStanding=100,nextReactionThreshold=6000} end}
    env.C_CurrencyInfo={GetCurrencyInfo=function() return {quantity=200} end}

    local slotMeta={[1168]="INVTYPE_SHIELD",[944]="INVTYPE_2HWEAPON",[13937]="INVTYPE_2HWEAPON",[19321]="INVTYPE_SHIELD",[12602]="INVTYPE_SHIELD",[18805]="INVTYPE_WEAPON"}
    local subMeta={[19321]={4,6},[12602]={4,6},[18805]={2,15}}
    env.C_Item={
        IsItemDataCachedByID=function() return true end,
        GetItemIconByID=function(id) return id end,
        GetItemCount=function() return 0 end,
        GetItemInfoInstant=function(id)
            local sm=subMeta[id]
            return id,nil,nil,slotMeta[id] or "INVTYPE_CHEST",nil,sm and sm[1] or 4,sm and sm[2] or 1
        end,
        GetItemInfo=function(key)
            local id=type(key)=="number" and key or tonumber(tostring(key):match("item:(%d+)"))
            local nm="Item "..tostring(id)
            return nm,"|cff0070dd|Hitem:"..id..":0:0:0:0:0:0:0|h["..nm.."]|h|r",3,60,60,nil,nil,1,slotMeta[id] or "INVTYPE_CHEST",id,15000,4,1,1
        end,
    }

    local G={}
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
    local function fire(ev,...)
        for _,f in ipairs(frames) do if f.scripts.OnEvent then f:Fire("OnEvent",ev,...) end end
    end
    fire("PLAYER_LOGIN")
    return G,env,units,frames,fire,function(c) inCombat=c end,notified,function(u) activeInspectUnit=u end
end

-- 1. Alliance Mage inspects a full 5-man party of OTHER classes (Prot Warrior, Healing Priest, Fire Mage with 2H staff, Out-of-range Rogue)
do
    local G,env,units,frames,fire,setCombat,notified,setActive=loadSession("MAGE","Alliance")
    local mageItemCount=0
    for _ in pairs(G.items) do mageItemCount=mageItemCount+1 end

    -- Populate party1: Protection Warrior with Tier 1 helm, Lionheart alt? No: Heroism chest, Immovable Object shield, random non-BiS belt, empty neck, Wild Leather Kit on chest!
    units.party1={
        guid="Player-WAR-1",name="Ironshield",class="WARRIOR",faction="Alliance",talents={11,5,35},
        items={
            [1]=280910, -- Battleplate of Glory Helm (Tier 1!)
            [5]=226872, -- Heroism Chestguard (Tier 0.5 / Raid BiS!)
            [16]=13952, -- Iceblade Hacker (Pre-raid #2 / PvE #2 BiS!)
            [17]=19321, -- The Immovable Object (Shield #1 BiS!)
            [6]=999001, -- Random green belt (Not BiS!)
            -- [2] Neck intentionally empty!
        },
        links={
            [1]="|cffa335ee|Hitem:280910:0:0:0:0:0:0:0|h[Helm of Glory]|h|r",
            [5]="|cff0070dd|Hitem:226872:8719:0:0:0:0:0:0|h[Breastplate of Heroism]|h|r",
            [16]="|cff0070dd|Hitem:13952:1900:0:0:0:0:0:0|h[Iceblade Hacker]|h|r",
            [17]="|cffa335ee|Hitem:19321:0:0:0:0:0:0:0|h[The Immovable Object]|h|r",
            [6]="|cff1eff00|Hitem:999001:0:0:0:0:0:0:0|h[Green Belt of the Whale]|h|r",
        },
        tips={
            [5]="+4 Defense and +10 Stamina", -- Wild Leather Armor Kit (BiS!)
            [16]="Crusader",                  -- BiS!
        },
    }
    -- party2: Fire Mage wearing 2H Elemental Mage Staff (944) -> slot 17 must NOT count as Empty!
    units.party2={
        guid="Player-MAGE-2",name="Pyro",class="MAGE",faction="Alliance",talents={17,34,0},
        items={[16]=944,[5]=14152,[1]=3075,[10]=18408},
        links={
            [16]="|cffa335ee|Hitem:944:7662:0:0:0:0:0:0|h[Elemental Mage Staff]|h|r",
            [5]="|cffa335ee|Hitem:14152:1892:0:0:0:0:0:0|h[Robe of the Archmage]|h|r",
        },
        tips={[16]="+65 Spell Power",[5]="+10 Stamina"},
    }
    -- party3: Out-of-range Rogue
    units.party3={guid="Player-ROG-3",name="Sneaky",class="ROGUE",faction="Alliance",outOfRange=true,items={},links={},tips={}}

    -- Combat lock must block NotifyInspect!
    setCombat(true)
    assert(not G.scanUnit("party1",true) and #notified==0,"Combat must block NotifyInspect")
    setCombat(false)

    -- Slash command /burger party opens Party tab and scans party1
    G.command("party")
    assert(G.onPartyPage(1),"/burger party should open Group overview")
    assert(#notified>=1 and notified[1]=="party1","Opening Party tab should queue party1")

    -- Simulate INSPECT_READY for party1 and party2
    setActive("party1")
    fire("INSPECT_READY","Player-WAR-1")
    setActive("party2")
    fire("INSPECT_READY","Player-MAGE-2")

    -- Verify ZERO mutation of logged-in Mage's own state!
    assert(G.class=="MAGE" and G.role.role=="Arcane","Inspecting others must never mutate player class/role")
    local afterCount=0
    for _ in pairs(G.items) do afterCount=afterCount+1 end
    assert(afterCount==mageItemCount,"Inspecting others must never pollute player G.items")

    -- Check Group overview shows Ironshield, Pyro, and out-of-range Sneaky
    local ov=G.view(G.partyPage,1)
    local warLink,mageLink,rogRow
    for _,r in ipairs(ov.rows) do
        if r.name:find("Ironshield",1,true) then warLink=r.link assert(r.sub:find("Protection Warrior",1,true),r.sub) end
        if r.name:find("Pyro",1,true) then mageLink=r.link assert(r.sub:find("Fire Mage",1,true),r.sub) end
        if r.name:find("Sneaky",1,true) then rogRow=r end
    end
    assert(warLink=="pPlayer-WAR-1" and mageLink=="pPlayer-MAGE-2")
    assert(rogRow and rogRow.state=="Out of range",rogRow and rogRow.state)

    -- Check Protection Warrior slot-by-slot detail view
    local wv=G.view(G.partyPage,1,warLink)
    assert(wv.title:find("Protection Warrior",1,true),wv.title)
    assert(wv.summary:find("4 / 17 gear picks",1,true),wv.summary)
    assert(wv.summary:find("2/4 first-choice enchants",1,true),wv.summary)
    local helmRow,beltRow,neckRow,shieldRow
    for _,r in ipairs(wv.rows) do
        if r.sub:find("^Head") then helmRow=r
        elseif r.sub:find("^Waist") then beltRow=r
        elseif r.sub:find("^Neck") then neckRow=r
        elseif r.sub:find("^Shield") then shieldRow=r end
    end
    assert(helmRow and helmRow.done and helmRow.state:find("Endgame  •  Tier 1",1,true),helmRow and helmRow.state)
    assert(shieldRow and shieldRow.done,shieldRow and shieldRow.state)
    assert(beltRow and not beltRow.done and beltRow.state:find("Unranked",1,true) and beltRow.sub:find("Top pick:",1,true),beltRow and beltRow.sub)
    assert(neckRow and not neckRow.done and neckRow.state:find("Empty",1,true),neckRow and neckRow.state)

    G.db.hideDone=true
    assert(#G.view(G.partyPage,1,warLink).rows==#wv.rows)
    G.db.hideDone=false
    wv.modes[1].run()
    assert(G.activeInspect(G.partyPage,1,warLink).slotMap[1].done)
    wv.modes[3].run()
    local pvpHelm=G.activeInspect(G.partyPage,1,warLink).slotMap[1]
    assert(not pvpHelm.done and pvpHelm.state:find("Tier 1"))
    wv.modes[4].run()
    local ended=G.activeInspect(G.partyPage,1,warLink)
    assert(ended.ev.total==13 and ended.slotMap[1].done and ended.ev.bis==1)
    wv.modes[2].run()

    -- Cycle Warrior role: Protection -> Fury -> Arms -> Protection
    G.cycleInspectRole("Player-WAR-1")
    local wvFury=G.view(G.partyPage,1,warLink)
    assert(wvFury.title:find("Fury (manual) Warrior",1,true),wvFury.title)
    G.cycleInspectRole("Player-WAR-1")
    assert(G.view(G.partyPage,1,warLink).title:find("Arms (manual) Warrior",1,true))
    G.cycleInspectRole("Player-WAR-1")
    assert(G.view(G.partyPage,1,warLink).title:find("Protection Warrior",1,true))

    -- Check Fire Mage 2H Staff handling: 16 slots total (slot 17 = 2H equipped, done=true), BiS enchant on staff + Non-BiS (+10 Stamina) on chest!
    local mv=G.view(G.partyPage,1,mageLink)
    assert(mv.summary:find("4 / 16 gear picks",1,true),mv.summary)
    local ohRow,chestRow
    for _,r in ipairs(mv.rows) do
        if r.sub:find("^Off%-hand") then ohRow=r
        elseif r.sub:find("^Chest") then chestRow=r end
    end
    assert(ohRow and ohRow.done and ohRow.state=="2H equipped",ohRow and ohRow.state)
    assert(chestRow and chestRow.done and chestRow.sub:find("+10 Stamina",1,true),chestRow and chestRow.sub)

    -- Native InspectFrame integration + inspectBar anchored below InspectFrame + InspectHeadSlot tooltip
    env.InspectFrame.unit="party1"
    setActive("party1")
    env.InspectFrame:Show()
    fire("INSPECT_READY","Player-WAR-1")
    local bar=env.InspectFrame.children[#env.InspectFrame.children]
    assert(bar and bar.points and bar.points[1][1]=="TOPLEFT" and bar.points[1][3]=="BOTTOMLEFT","inspectBar must sit below InspectFrame")
    env.GameTooltip:SetOwner(env.InspectHeadSlot)
    env.GameTooltip:SetHyperlink(units.party1.links[1])
    local tipTxt=table.concat(env.GameTooltip.lines,"\n")
    assert(tipTxt:find("Protection Warrior",1,true) and tipTxt:find("Tier 1",1,true),"InspectFrame tooltip failed: "..tipTxt)
    env.InspectFrame:Hide()

    -- Hovering a rendered Party detail row shows THEIR BiS verdict and exact hyperlink!
    G.open(G.partyPage,1)
    G.pushDetail(warLink)
    local rowBtn
    for _,f in ipairs(frames) do
        if f:IsShown() and f.data and f.data.inspectLink==units.party1.links[1] then rowBtn=f break end
    end
    assert(rowBtn,"Expected rendered inspect gear row")
    rowBtn:Fire("OnEnter")
    assert(env.GameTooltip.hyperlink==units.party1.links[1])
    local jTip=table.concat(env.GameTooltip.lines,"\n")
    assert(jTip:find("Protection Warrior",1,true) and jTip:find("Tier 1",1,true),"Journal inspect hover failed: "..jTip)
end

-- 2. Inspect ALL 9 classes (both Alliance & Horde) from a single Mage session — verifies lazy loading & gear-only role fallback
do
    local G,env,units,frames,fire,_,_,setActive=loadSession("MAGE","Horde")
    local allClasses={"PALADIN","SHAMAN","PRIEST","WARRIOR","DRUID","ROGUE","HUNTER","WARLOCK","MAGE"}
    for n,cls in ipairs(allClasses) do
        units.target={
            guid="Player-ALL-"..n,name="Tester"..n,class=cls,faction="Horde",
            talents={0,0,0}, -- force gear-only role fallback!
            items={[11]=12545,[1]=999002},
            links={[11]="|cff0070dd|Hitem:12545:0:0:0:0:0:0:0|h[Eye of Orgrimmar]|h|r",[1]="|cff1eff00|Hitem:999002:0:0:0:0:0:0:0|h[Junk Helm]|h|r"},
            tips={},
        }
        setActive("target")
        G.onInspectReady("Player-ALL-"..n)
        local tv=G.view(G.partyPage,2)
        assert(tv and tv.title:find("Tester"..n,1,true) and #tv.rows>=17,"Failed inspecting "..cls)
        if cls=="MAGE" then
            -- Horde Mage must recognize Eye of Orgrimmar (12545) as BiS!
            tv.modes[1].run()
            tv=G.view(G.partyPage,2)
            local ringOk=false
            for _,r in ipairs(tv.rows) do if r.name=="Eye of Orgrimmar" and r.done then ringOk=true end end
            assert(ringOk,"Horde Mage inspect must recognize Eye of Orgrimmar as BiS")
        end
    end
end

-- 3. Deep paper-doll & slot BiS inspect + Skullflame Shield (1168) + Watchers rings (275984 / 275971)
do
    local G,env,units,frames,fire,_,_,setActive=loadSession("MAGE","Alliance")
    units.party1={
        guid="Player-2-BASTION",name="Bastion",class="WARRIOR",faction="Alliance",
        talents={10,5,36}, -- Protection
        items={
            [16]=13952,   -- Iceblade Hacker (Pre-raid #2)
            [17]=1168,    -- Skullflame Shield (ranked for Prot Warrior)
            [11]=275984,  -- Warden's Signet of Vigilance (Watchers Exalted)
            [12]=275971,  -- Initiate's Signet of Vigilance (Watchers Friendly)
            [1]=280910,   -- Greathelm of Glory (Tier 1)
        },
        links={
            [17]="|cffa335ee|Hitem:1168:0:0:0:0:0:0:0|h[Skullflame Shield]|h|r",
            [11]="|cffa335ee|Hitem:275984:0:0:0:0:0:0:0|h[Warden's Signet of Vigilance]|h|r",
        },
        tips={},
    }
    setActive("party1")
    G.onInspectReady("Player-2-BASTION")
    G.open(G.partyPage,1)
    G.pushDetail("pPlayer-2-BASTION")
    local ai=G.activeInspect(G.partyPage,1,"pPlayer-2-BASTION")
    assert(ai and ai.rec.name=="Bastion" and ai.ev.role.role=="Protection","activeInspect must load Bastion Prot Warrior")
    assert(ai.slotMap[17].tier~="notbis","Skullflame Shield (1168) must NOT be flagged Not BiS for Prot Warrior, got "..ai.slotMap[17].tier)
    assert(ai.slotMap[11].tier=="high" or ai.slotMap[11].tier=="bis","Warden's Signet of Vigilance (275984) should be high/bis, got "..ai.slotMap[11].tier)
    assert(ai.slotMap[12].tier=="alt","Initiate's Signet of Vigilance (275971) should be recognized Watchers alt, got "..ai.slotMap[12].tier)

    -- Deep slot inspect: select Shield slot (17) -> full Shield BiS list with All slots | PvE | Raid | PvP modes & real item hover!
    G.selectInspectSlot(17)
    assert(G.hasInspectSlot(),"Slot 17 should be selected")
    local vShield=G.view(G.partyPage,1,"pPlayer-2-BASTION")
    assert(vShield.title:find("Shield",1,true),vShield.title)
    assert(vShield.modes and #vShield.modes==4 and vShield.modes[1].label=="PvE" and vShield.modes[2].label=="Pre-raid")
    local foundImmov,foundSkull
    for _,r in ipairs(vShield.rows) do
        if r.inspectItemId==19321 then foundImmov=r end
        if r.inspectItemId==1168 then foundSkull=r end
    end
    local shieldEnchant=false
    for _,r in ipairs(vShield.rows) do
        if r.name=="Shield - Excellent Stamina" and r.sub=="+12 Stamina" then shieldEnchant=true end
    end
    assert(shieldEnchant,"Party detail must name the enchant for the inspected role")
    local shieldNote=false
    for _,r in ipairs(vShield.rows) do if r.sub:find("packs",1,true) then shieldNote=true end end
    assert(shieldNote)
    assert(foundImmov,"Shield BiS list should include The Immovable Object (19321)")
    assert(foundSkull and foundSkull.done,"Shield BiS list should mark Bastion's equipped Skullflame Shield as equipped")
    -- Hide completed on slot detail must keep "Currently equipped" visible instead of mislabeling the enchant row.
    G.db.hideDone=true
    local vShieldHide=G.view(G.partyPage,1,"pPlayer-2-BASTION")
    assert(vShieldHide.rows[1].section and vShieldHide.rows[1].name=="Currently equipped" and vShieldHide.rows[2].inspectLink,
        "Currently equipped row must stay visible when Hide completed is enabled")
    G.db.hideDone=false
    vShield.modes[1].run()
    local vShieldPve=G.view(G.partyPage,1,"pPlayer-2-BASTION")
    assert(vShieldPve.modes[1].active and vShieldPve.summary=="",vShieldPve.summary)
    -- Hover a rendered recommended BiS row (inspectItemId) and verify real SetHyperlink + Prot Warrior verdict!
    local recBtn
    for _,f in ipairs(frames) do
        if f:IsShown() and f.data and f.data.inspectItemId==19321 and f:GetScript("OnEnter") then recBtn=f break end
    end
    assert(recBtn,"Expected rendered recommended BiS item row on inspected player's Shield view")
    recBtn:Fire("OnEnter")
    assert(env.GameTooltip.hyperlink and env.GameTooltip.hyperlink:find("item:"..recBtn.data.inspectItemId,1,true),
        "Hovering recommended BiS item in Party inspect must call SetHyperlink")
    local sTip=table.concat(env.GameTooltip.lines,"\n")
    assert(sTip:find("Protection Warrior",1,true),"Recommended BiS hover must show Protection Warrior verdict: "..sTip)
    -- A cached player's gear must still be evaluated against their selected role.
    units.party1=nil
    G.cycleInspectRole("Player-2-BASTION")
    local cached=G.activeInspect(G.partyPage,1,"pPlayer-2-BASTION")
    assert(cached.ev.role.role=="Fury" and not cached.slotMap[17].target)
    assert(not cached.unit and cached.slotMap[16].target.name=="Weapon - Crusader")
    G.clearInspectSlot()
    assert(not G.hasInspectSlot(),"clearInspectSlot should return to all-slots overview")
end

do
    local G,env,units,_,_,_,requests,activate=loadSession("MAGE","Horde")
    local later={}
    env.C_Timer.After=function(_,fn) later[#later+1]=fn end
    local guest={guid="Player-TEST",name="Guest",class="MAGE",faction="Alliance",talents={17,34,0},
        items={[3]=18720,[10]=14146,[1]=18727},links={}}
    units.target=guest
    G.scanUnit("target",true)
    G.scanUnit("target",true)
    activate("target")
    G.onInspectReady(guest.guid)
    later[1]()
    assert(#requests==1)
    local slots=G.activeInspect(G.partyPage,2).slotMap
    assert(slots[10].state:find("Pre-raid #3",1,true))
    G.view(G.partyPage,2).modes[1].run()
    assert(G.activeInspect(G.partyPage,2).slotMap[3].state:find("PvE #2",1,true))
    env.GetTime=function() return 1000 end
    G.view(G.partyPage,2)
    assert(#requests==2)
    guest.items={[10]=18408}
    G.onInspectReady(guest.guid)
    assert(G.view(G.partyPage,2).foot:find("Incomplete scan",1,true))
    slots=G.activeInspect(G.partyPage,2).slotMap
    assert(slots[3].id==18720 and slots[10].id==18408)
    G.onInspectReady(guest.guid)
    assert(not G.activeInspect(G.partyPage,2).slotMap[3].id)
    guest.items={[1]=226935,[3]=226936,[10]=226930,[7]=226933,[8]=226931,[6]=226934}
    G.onInspectReady(guest.guid)
    assert(G.activeInspect(G.partyPage,2).slotMap[6].state:find("PvE #1",1,true))
    guest.items[6]=18405
    G.onInspectReady(guest.guid)
    assert(G.activeInspect(G.partyPage,2).slotMap[6].state:find("PvE #2",1,true))
    -- 8.9.4 guards: non-table owner.data, forbidden owner, and secret combat GUIDs/names must never error.
    assert(not G.inspectTooltipLines({data=42},18405,{}))
    assert(not G.inspectTooltipLines({IsForbidden=function() return true end},18405,{}))
    env.issecretvalue=function(v) return v=="SECRET" end
    units.target={guid="SECRET",name="SECRET",class="WARRIOR",faction="Alliance",items={},links={}}
    assert(not G.onInspectReady("Player-OTHER"))
    assert(G.view(G.partyPage,2).title)
    env.issecretvalue=nil
    units.target=guest
    -- 8.9.5 Party Inspect respects Hard BG rep gear toggle while still recognizing equipped WSG/AB gear as Alt.
    G.view(G.partyPage,2).modes[2].run()
    guest.items={[9]=19595,[16]=20069}
    guest.links={[9]="|cffa335ee|Hitem:19595:0:0:0:0:0:0:0|h[Dryad's Wrist Bindings]|h|r",[16]="|cffa335ee|Hitem:20069:0:0:0:0:0:0|h[Ironbark Staff]|h|r"}
    G.onInspectReady(guest.guid)
    local offSlots=G.activeInspect(G.partyPage,2).slotMap
    assert(offSlots[9].tier=="alt" and not offSlots[9].state:find("Pre-raid #2",1,true),"Equipped WSG wrists stay Alt (not Unranked) when bgRep is Off")
    G.selectInspectSlot(9)
    local offDetail=G.view(G.partyPage,2)
    for _,r in ipairs(offDetail.rows) do
        if r.inspectItemId==19595 then error("Hidden WSG wrists must not appear in Party Raid/PvE shortlist while bgRep is Off") end
    end
    G.db.bgRep=true
    G.resetInspectEval()
    local onSlots=G.activeInspect(G.partyPage,2).slotMap
    assert(onSlots[9].state:find("Pre-raid #2",1,true),"Enabling bgRep must immediately restore WSG Pre-raid #2 in Party Inspect")
    G.clearInspectSlot()
    G.db.bgRep=false
    G.resetInspectEval()
end

do
    local G,env,units,_,fire,_,_,activate=loadSession("MAGE","Alliance")
    local guest={guid="Player-ICE",class="MAGE",name="Ice",faction="Alliance",
        items={[16]=944,[13]=274445},links={[16]="|Hitem:944:8216:0|h[Staff]|h"}}
    units.target=guest
    activate("target")
    env.C_SpecializationInfo={GetActiveSpecGroup=function(inspect) return inspect and 2 or 1 end}
    env.GetTalentTabInfo=function(i,inspect,pet,group)
        local points=group==2 and {10,0,41} or {41,0,10}
        return "Tree"..i,0,points[i]
    end
    fire("INSPECT_READY",guest.guid)
    assert(not G.activeInspect(G.partyPage,2),"Unsolicited inspection while closed")
    G.onInspectReady(guest.guid)
    local function target() return G.activeInspect(G.partyPage,2) end
    assert(target().ev.role.role=="Frost" and not target().slotMap[13].done)
    assert(target().slotMap[16].enchant:find("Insight") and target().slotMap[16].target.name:find("Spellblasting"))
    G.view(G.partyPage,2)
    G.selectInspectSlot(16)
    local v=G.view(G.partyPage,2)
    assert(v.rows[2].sub:find("Insight") and not v.rows[2].sub:find("Spellblasting"))
    local backup=false
    for _,row in ipairs(v.rows) do
        if row.name=="Alternatives" then backup=true end
        if backup then assert(not row.state:match("^#")) end
    end
    assert(backup)
    v.modes[3].run()
    assert(target().slotMap[13].done and not target().slotMap[16].target)
    v.modes[2].run()
    assert(not target().slotMap[13].done)
    G.selectInspectSlot(7)
    for _,row in ipairs(G.view(G.partyPage,2).rows) do assert(row.inspectItemId~=280453 and row.inspectItemId~=278389) end
    v.modes[4].run()
    local legs={}
    for _,row in ipairs(G.view(G.partyPage,2).rows) do if row.inspectItemId then legs[row.inspectItemId]=true end end
    assert(legs[280453] and legs[278389])
end

-- The inspected faction determines the Rank 3 item, even when the viewer is a Mage.
for _,horde in ipairs({true,false}) do
    local G,env,units,_,_,_,_,activate=loadSession("MAGE",horde and "Alliance" or "Horde")
    local cloak=horde and 272578 or 272698
    units.target={guid="Player-STORM",name="Storm",class="SHAMAN",faction=horde and "Horde" or "Alliance",
        talents=horde and {0,40,11} or {0,0,0},items={[1]=227021,[15]=cloak},links={}}
    activate("target")
    G.onInspectReady(units.target.guid)
    local v=G.view(G.partyPage,2)
    v.modes[3].run()
    G.selectInspectSlot(15)
    local picks=G.view(G.partyPage,2)
    local ai=G.activeInspect(G.partyPage,2)
    assert(ai.ev.role.role=="Enhancement" and ai.slotMap[15].done and ai.slotMap[15].state:find("PvP #1",1,true))
    local seen=0
    for _,row in ipairs(picks.rows) do
        if row.inspectItemId==cloak then
            assert(row.done and row.state:find("^#1") and row.sub:find("Rank 3") and row.sub:find(horde and "Orgrimmar" or "Stormwind"))
            seen=seen+1
        end
    end
    assert(seen==1)
    v.modes[2].run()
    assert(not G.activeInspect(G.partyPage,2).slotMap[15].done)
end

print("Passed: Party & Target BiS inspect suite (all 9 classes, talent + gear role detection, manual role toggle, 2H staff, Hide completed, native InspectFrame + tooltips, deep paper-doll slot inspect, Skullflame Shield & Watchers rings, zero player-state mutation).")
