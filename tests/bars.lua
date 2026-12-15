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
    local db=G.db.sharedBars
    swap(2) tick() tick() swap(1)
    assert(not db.on and writes==0)
    G.command("bars")
    combat=true
    clickText("Share these action bars")
    assert(not db.on)
    combat=false
    clickText("Share these action bars")
    assert(db.on and writes==0 and db.original[1][1].id==116)
    assert(rowFor("Shared action bars"))
    -- An edit on the initial spec must never rewrite its original backup.
    C_Spell.PickupSpell(2136) PlaceAction(1) ClearCursor()
    assert(db.layout[1].id==2136 and db.original[1][1].id==116)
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
    assert(not cursor and db.layout[2].id==12042)
    PickupAction(61) PlaceAction(62)
    PickupAction(4) ClearCursor()
    assert(db.layout[61]==false and db.layout[62].id==1953 and db.layout[4]==false)
    -- Automatic game changes cannot overwrite the source.
    bars[2][1]=nil
    fire("ACTIONBAR_SLOT_CHANGED",1)
    swap(1) tick() tick()
    assert(bars[1][1][2]==2136 and bars[1][2][2]==12042 and not bars[1][4])
    assert(bars[1][62][2]==1953 and not bars[1][61] and bars[1][72][1]=="flyout")
    -- A failed placement stops deletions. Retrying is safe.
    block=1 swap(2) tick() tick()
    assert(not cursor and not bars[2][1] and G.view(6,4).foot:find("retry"))
    block=nil clickText("Apply shared bars")
    assert(bars[2][1][2]==2136 and db.original[2][1].id==133)
    clickText("Secondary backup")
    clickText("Keep current buttons")
    assert(db.on)
    clickText("Secondary backup")
    clickText("Restore original bars?")
    assert(not db.on and bars[2][1][2]==133 and bars[2][61][2]==77 and not bars[2][62])
    assert(bars[2][13][2]==10 and not bars[2][180] and bars[2][72][2]==10)
    swap(1) tick() tick()
    clickText("Primary backup")
    clickText("Restore original bars?")
    assert(bars[1][1][2]==116 and bars[1][61][2]==1953 and bars[1][4][2]==123)
    assert(not bars[1][62] and not db.on)
    clickText("Share these action bars")
    swap(2) tick()
    clickText("Shared action bars")
    tick()
    assert(not db.on and bars[2][1][2]==133)
end
