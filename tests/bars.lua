-- Simulate the Forever client with two independent talent-group layouts.
return function(G,barFrame,clickText,rowFor)
    local n,combat,casting,cursor,writes,block=1,false,false,nil,0
    local macroNames={[1]="Burst"}
    local bars={
        {[1]={"spell",116},[2]={"spell",12042},[3]={"macro",1},[4]={"item",123},
         [61]={"spell",1953},[145]={"equipmentset",0},[180]={"item",882},
         [72]={"flyout",3}},
        {[1]={"spell",133},[2]={"spell",122},[13]={"spell",10},[61]={"item",55},
         [73]={"spell",99},[121]={"spell",99},[72]={"spell",10}}}
    local function fire(event,...) barFrame:Fire("OnEvent",event,...) end
    local function tick() barFrame:Fire("OnUpdate") end
    local function swap(which)
        local prev=n
        n=which
        fire("ACTIVE_TALENT_GROUP_CHANGED",n,prev)
        fire("ACTIONBAR_SLOT_CHANGED",0)
        fire("SPELLS_CHANGED")
    end
    function GetNumSpecGroups() return 2 end
    C_SpecializationInfo={GetActiveSpecGroup=function() return n end}
    function GetActionInfo(slot)
        if bars[n][slot] then return unpack(bars[n][slot]) end
    end
    function InCombatLockdown() return combat end
    function UnitCastingInfo() return casting end
    function UnitChannelInfo() end
    function GetCursorInfo()
        if cursor then return cursor[1],cursor[2],nil,cursor[1]=="spell" and cursor[2] or nil end
    end
    local function setCursor(v) cursor=v fire("CURSOR_CHANGED") end
    function ClearCursor() setCursor(nil) end
    function GetMacroInfo(id) return macroNames[id] end
    function GetMacroIndexByName(name) for k,v in pairs(macroNames) do if name==v then return k end end return 0 end
    function PickupMacro(id) setCursor({"macro",id}) end
    C_SpellBook={IsSpellKnown=function(id) return id~=12042 or n==1 end}
    C_Spell={PickupSpell=function(id) setCursor({"spell",id}) end}
    C_Item.PickupItem=function(id) setCursor({"item",id}) end
    C_EquipmentSet={GetEquipmentSetInfo=function(id) if id==0 then return "PvE" end end,
        PickupEquipmentSet=function(id) setCursor({"equipmentset",id}) end}
    function PlaceAction(slot)
        assert(not combat and not casting and cursor)
        if block==slot then error("Placement unavailable") end
        writes=writes+1
        local old=bars[n][slot]
        bars[n][slot]=cursor
        fire("ACTIONBAR_SLOT_CHANGED",slot)
        setCursor(old)
    end
    function PickupAction(slot)
        assert(not combat and not casting and not cursor)
        writes=writes+1
        local old=bars[n][slot]
        bars[n][slot]=nil
        fire("ACTIONBAR_SLOT_CHANGED",slot)
        setCursor(old)
    end
    local db=G.db.barPresets
    local function input()
        for _,f in ipairs(G.frame.children) do
            if f.input and f.input:IsVisible() then return f.input end
        end
        error("Missing preset name field")
    end
    local function save(name)
        clickText("Save preset")
        local box=input()
        assert(box:HasFocus())
        box:SetText(name)
        box:Fire("OnEnterPressed")
    end
    -- PvE and PvP are also top-level journal tabs.
    local function presetRow(name)
        for _,child in ipairs(G.frame.children) do
            if child.kind=="ScrollFrame" then
                for _,row in ipairs(child.content.children) do
                    if row:IsVisible() and row.data and row.data.barAction=="select" and row.data.name==name then return row end
                end
            end
        end
        error("Missing preset "..name)
    end
    local function selectPreset(spec,name)
        clickText(spec)
        if db.saved[name] then presetRow(name):Fire("OnClick") else clickText(name) end
    end
    swap(2) tick() tick() swap(1)
    assert(not next(db.assigned) and writes==0)
    G.command("bars")
    combat=true
    clickText("Save preset")
    assert(not pcall(input) and not next(db.saved))
    combat=false
    clickText("Save preset")
    local field=input()
    field:SetText("  ")
    clickText("Save")
    assert(not next(db.saved) and input()==field)
    field:SetText("|cff123456")
    clickText("Save")
    assert(not next(db.saved))
    field:SetText("No preset")
    clickText("Save")
    assert(not next(db.saved) and input()==field)
    field:SetText("Raiding")
    G.render()
    assert(input():GetText()=="Raiding")
    field:Fire("OnEscapePressed")
    assert(not field:HasFocus() and not next(db.saved))
    save("  PvE  ")
    assert(writes==0 and db.assigned[1]=="PvE" and not db.assigned[2])
    assert(rowFor("Primary spec").data.current and rowFor("Primary spec").data.sub=="PvE")
    assert(rowFor("Secondary spec").data.sub=="No preset")
    C_Spell.PickupSpell(2136) PlaceAction(1) ClearCursor()
    assert(db.saved.PvE[1].id==116)
    save("pve")
    clickText("Cancel")
    assert(db.saved.PvE[1].id==116)
    save("PvE")
    clickText("Replace saved buttons")
    assert(db.saved.PvE[1].id==2136)
    -- A second spec without an assignment still uses its own bars.
    swap(2) tick() tick()
    assert(bars[2][1][2]==133 and not db.original[2])
    save("PvP")
    assert(db.assigned[1]=="PvE" and db.assigned[2]=="PvP")
    swap(1) tick() tick()
    local before=writes
    selectPreset("Secondary spec","PvE")
    assert(writes==before and db.assigned[2]=="PvE")
    macroNames[1],macroNames[2]="Unrelated","Burst"
    swap(2)
    combat=true tick() tick()
    combat=false casting=true tick() tick()
    casting=false setCursor({"item",990}) tick() tick()
    assert(cursor[2]==990 and bars[2][1][2]==133 and not db.original[2])
    ClearCursor() tick()
    bars[2][61]={"item",77}
    fire("ACTIONBAR_SLOT_CHANGED",61)
    tick() assert(not db.original[2])
    tick()
    assert(db.original[2][61].id==77 and bars[2][61][2]==1953)
    assert(bars[2][1][2]==2136 and bars[2][2][2]==122 and bars[2][3][2]==2)
    assert(bars[2][4][2]==123 and not bars[2][13] and bars[2][145][2]==0 and bars[2][180][2]==882)
    assert(bars[2][73][2]==99 and bars[2][121][2]==99 and bars[2][72][2]==10)
    assert(not cursor and db.saved.PvE[2].id==12042)
    PickupAction(61) PlaceAction(62)
    PickupAction(4) ClearCursor()
    assert(db.saved.PvE[61].id==1953 and db.saved.PvE[62]==false and db.saved.PvE[4].id==123)
    swap(1) tick() tick()
    assert(bars[1][61][2]==1953 and bars[1][4][2]==123 and not bars[1][62])
    -- Rapid swaps cancel the queued layout for the old talent group.
    swap(2) tick() swap(1) tick() tick()
    assert(bars[2][62] and bars[1][1][2]==2136)
    swap(2) tick() tick()
    -- A failed placement must not cause later deletions or claim a new selection.
    block=1 selectPreset("Secondary spec","PvP")
    assert(db.assigned[2]=="PvE" and bars[2][4] and not cursor)
    block=nil presetRow("PvP"):Fire("OnClick")
    assert(db.assigned[2]=="PvP" and bars[2][1][2]==133 and not bars[2][4])
    assert(bars[2][61][2]==55 and db.original[2][61].id==77)
    selectPreset("Secondary spec","Original bars")
    clickText("Cancel")
    assert(db.assigned[2]=="PvP")
    selectPreset("Secondary spec","Original bars")
    clickText("Restore original bars")
    assert(not db.assigned[2] and bars[2][61][2]==77)
    assert(db.assigned[1]=="PvE" and bars[2][13][2]==10)
    selectPreset("Primary spec","No preset")
    assert(not next(db.assigned))
    clickText("Primary spec")
    presetRow("PvP").more:Fire("OnClick")
    clickText("Cancel")
    assert(db.saved.PvP)
    clickText("Primary spec")
    presetRow("PvP").more:Fire("OnClick")
    clickText("Delete preset")
    assert(not db.saved.PvP and db.saved.PvE)
    clickText("Save preset")
    swap(1) tick() tick()
    assert(not pcall(input) and not next(db.assigned))
    -- Migrate the old shared layout and both first backups without writing
    -- on login or changing the stored snapshot on the next drag.
    local old={on=true,layout=db.saved.PvE,original=db.original}
    G.db.sharedBars,G.db.barPresets=old,nil
    before=writes
    G.initBars()
    fire("PLAYER_ENTERING_WORLD",true,false) tick() tick()
    db=G.db.barPresets
    assert(not G.db.sharedBars and db.assigned[1]=="Shared layout" and db.assigned[2]=="Shared layout")
    assert(db.original[2][61].id==77 and writes==before)
    selectPreset("Secondary spec","No preset")
    G.initBars()
    assert(G.db.barPresets==db and db.assigned[1]=="Shared layout" and not db.assigned[2])
    -- A previously disabled link must stay disabled on upgrade.
    old.on=false
    G.db.sharedBars,G.db.barPresets=old,nil
    G.initBars()
    swap(2) tick() tick()
    assert(not next(G.db.barPresets.assigned) and G.db.barPresets.saved["Shared layout"] and writes==before)
    -- Duplicate-named macros (e.g. " ") must be left untouched rather than corrupted, and global override bars must block writes.
    db=G.db.barPresets
    swap(1) tick() tick()
    GetNumMacros=function() return 2,1 end
    macroNames[1],macroNames[2],macroNames[121]="Burst"," "," "
    bars[1][5]={"macro",2,"spell"}
    bars[1][6]={"macro",121,"spell"}
    bars[2][5]={"spell",116}
    save("DupTest")
    assert(db.saved.DupTest[5]==nil and db.saved.DupTest[6]==nil,"Ambiguous duplicate-named macros must stay unmanaged")
    HasOverrideActionBar=function() return true end
    local wBefore=writes
    selectPreset("Primary spec","DupTest")
    assert(writes==wBefore,"Global HasOverrideActionBar must block bar writes")
    HasOverrideActionBar,GetNumMacros=nil,nil
end
