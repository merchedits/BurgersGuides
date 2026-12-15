local _,G=...
-- Forever stores separate layouts by talent group, even for two Arcane builds.
-- Only the ordinary pages (including the second main page and bars 6-8).
local slots,regular={},{}
for _,page in ipairs({1,2,3,4,5,6,13,14,15}) do
    for button=1,12 do
        local slot=(page-1)*12+button
        slots[#slots+1],regular[slot]=slot,true
    end
end
local frame=CreateFrame("Frame")
local db,active,pending,previous,writing,hooked,dragging,changed
local message,confirm,retry
local function group()
    local get=C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup or GetActiveTalentGroup
    local n=get and get()
    if n==1 or n==2 then return n end
end
local function unavailable()
    if not group() or not GetActionInfo or not PlaceAction or not PickupAction or not GetCursorInfo or not ClearCursor or not hooksecurefunc then
        return "Action bars are unavailable. Reopen this page after loading."
    end
    if GetNumSpecGroups and GetNumSpecGroups()<2 then return "Unlock your second talent spec first." end
end
local function busy()
    if InCombatLockdown() then return "Leave combat first." end
    if GetCursorInfo() then return "Finish moving the button first." end
    if UnitCastingInfo("player") or UnitChannelInfo("player") then return "Finish casting first." end
    if C_ActionBar and ((C_ActionBar.HasOverrideActionBar and C_ActionBar.HasOverrideActionBar())
        or (C_ActionBar.HasVehicleActionBar and C_ActionBar.HasVehicleActionBar())
        or (C_ActionBar.IsPossessBarVisible and C_ActionBar.IsPossessBarVisible())) then
        return "Return to your normal action bars first."
    end
end
local function pickup(kind)
    if kind=="spell" then return C_Spell and C_Spell.PickupSpell or PickupSpell end
    if kind=="item" then return C_Item and C_Item.PickupItem or PickupItem end
    if kind=="macro" then return PickupMacro end
    if kind=="equipmentset" then return C_EquipmentSet and C_EquipmentSet.PickupEquipmentSet end
end
-- false is an explicitly empty slot. nil is a slot we must not touch.
local function read(slot)
    local kind,id,sub=GetActionInfo(slot)
    if not kind then
        local has=C_ActionBar and C_ActionBar.HasAction or HasAction
        if has and has(slot) then return nil end
        return false
    end
    if not pickup(kind) then return nil end
    local name
    if kind=="macro" then
        local text=C_ActionBar and C_ActionBar.GetActionText or GetActionText
        name=text and text(slot)
        if not name or name=="" then
            if sub=="spell" or sub=="item" then return nil end
            name=id and GetMacroInfo(id)
        end
        if not name then return nil end
        if sub=="spell" or sub=="item" or not id or GetMacroInfo(id)~=name then
            id=GetMacroIndexByName(name)
        end
        if not id or id==0 or GetMacroInfo(id)~=name then return nil end
    elseif kind=="equipmentset" then
        if type(id)=="string" then id=C_EquipmentSet.GetEquipmentSetID(id) end
        name=id and C_EquipmentSet.GetEquipmentSetInfo(id)
        if not name then return nil end
    end
    if type(id)~="number" then return nil end
    return {kind=kind,id=id,name=name}
end
local function same(a,b)
    if not a or not b then return a==b end
    return a.kind==b.kind and a.id==b.id and a.name==b.name
end
local function snapshot()
    local layout,count={},0
    for _,slot in ipairs(slots) do
        layout[slot]=read(slot)
        if layout[slot] then count=count+1 end
    end
    return layout,count
end
local function available(action)
    local kind,id=action.kind,action.id
    if kind=="spell" then
        local known=C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell or IsSpellKnown
        if not known or not known(id) then return end
    elseif kind=="macro" and GetMacroInfo(id)~=action.name then
        id=GetMacroIndexByName(action.name)
        if not id or id==0 or GetMacroInfo(id)~=action.name then return end
    elseif kind=="equipmentset" and C_EquipmentSet.GetEquipmentSetInfo(id)~=action.name then
        return
    end
    return id
end
local function place(slot,want,was)
    if want==false then
        PickupAction(slot)
    else
        local id=available(want)
        if not id then return false end
        pickup(want.kind)(id)
        local kind,ref,_,spell=GetCursorInfo()
        if kind~=want.kind or (kind=="spell" and spell and spell~=id)
            or ((kind=="item" or kind=="macro") and ref~=id) then return false end
        PlaceAction(slot)
        if id~=want.id then want={kind=want.kind,id=id,name=want.name} end
    end
    local now=read(slot)
    if same(now,want) then return true end
    -- If the client substituted a different rank, put back the displaced button.
    if not same(now,was) and not InCombatLockdown() then
        if was and GetCursorInfo()==was.kind then PlaceAction(slot)
        elseif was==false and now and not GetCursorInfo() then PickupAction(slot) end
    end
    return false
end
local function report(text,notify,canRetry)
    message,retry=text,canRetry
    if notify and text then G.say(text) end
    if G.refreshBarsPage then G.refreshBarsPage() end
end
local function apply(layout,n,restore)
    local current=snapshot()
    if not restore and not db.original[n] then db.original[n]=current end
    local skipped,matched,failed=0,0,0
    writing=true
    -- Fill before clearing. An unavailable spell or missing macro can never
    -- turn into a deletion, nor can a failed load blank an entire spec.
    for pass=1,2 do
        for _,slot in ipairs(slots) do
            local want,was=layout[slot],current[slot]
            if (pass==1 and want~=false) or (pass==2 and want==false) then
                if want==nil or was==nil then
                    skipped=skipped+1
                elseif same(want,was) then
                    if want then matched=matched+1 end
                elseif busy() or group()~=n or not same(read(slot),was) then
                    failed=failed+1
                elseif pass==2 and not restore and (matched==0 or failed>0) then
                    skipped=skipped+1
                else
                    local ok,placed=pcall(place,slot,want,was)
                    -- The cursor was empty on entry. Drop only our own pickup.
                    if GetCursorInfo() then ClearCursor() end
                    if not ok then failed=failed+1
                    elseif not placed then skipped=skipped+1
                    elseif want then matched=matched+1 end
                end
            end
        end
    end
    writing=false
    if failed>0 then
        report("Some buttons couldn't be placed. Open /burger bars to retry.",true,true)
    else
        local text=restore and "Original bars restored." or nil
        if skipped>0 then
            text=skipped.." unavailable "..(skipped==1 and "button" or "buttons").." skipped. "..(restore and "Restore again after learning spells." or "Use /burger retry after learning spells.")
        end
        report(text,restore)
    end
end
local function run(layout,n,restore)
    local ok=pcall(apply,layout,n,restore)
    writing=false
    if not ok then report("Bar sync interrupted. Check your bars and retry from /burger bars.",true,true) end
end

-- The client can replace all pages while switching. Never learn from those
-- events. Only user drags and explicit placements update the shared layout.
local function mark(slot)
    if not db or not db.on or writing or pending or not regular[slot] or active~=group() then return end
    changed=changed or {}
    changed[slot]=true
end
local function commit()
    if not changed or writing or pending or GetCursorInfo() then return end
    if active==group() then
        for slot in pairs(changed) do db.layout[slot]=read(slot) end
    end
    changed=nil
end
local function edited(slot)
    mark(slot)
    if changed then commit() end
end
local function watch()
    if hooked then return end
    hooked=true
    hooksecurefunc("PickupAction",edited)
    hooksecurefunc("PlaceAction",edited)
    if C_ActionBar and C_ActionBar.PutActionInSlot then hooksecurefunc(C_ActionBar,"PutActionInSlot",edited) end
end
local function cancel()
    frame:SetScript("OnUpdate",nil)
    pending,previous,changed,dragging,confirm=nil,nil,nil,nil,nil
end
local function tick()
    local n=group()
    if not db.on then cancel() return end
    if n~=pending then
        cancel()
        active=n
        report("Spec changed again. Apply the shared bars from /burger bars.",true,true)
        return
    end
    if busy() then previous=nil return end
    -- Wait for two consecutive matching reads, rather than assuming a
    -- particular spec cast length or server response time.
    local ok,current=pcall(snapshot)
    if not ok then
        cancel()
        report("Couldn't read your buttons. Retry from /burger bars.",true,true)
        return
    end
    if not previous then previous=current return end
    for _,slot in ipairs(slots) do
        if not same(previous[slot],current[slot]) then previous=current return end
    end
    cancel()
    active=n
    run(db.layout,n,false)
end
local function schedule(n)
    cancel()
    active=n
    if not db.on or not n then return end
    local reason=unavailable()
    if reason then report(reason) return end
    watch()
    pending=n
    frame:SetScript("OnUpdate",tick)
end
function G.initBars()
    db=G.db.sharedBars or {original={}}
    G.db.sharedBars=db
    active=group()
    if db.on and not unavailable() then watch() end
    for _,event in ipairs({"PLAYER_ENTERING_WORLD","ACTIVE_TALENT_GROUP_CHANGED","PLAYER_TALENT_UPDATE",
        "CURSOR_CHANGED","ACTIONBAR_SLOT_CHANGED","SPELLS_CHANGED"}) do frame:RegisterEvent(event) end
end
frame:SetScript("OnEvent",function(_,event,slot,second)
    if writing then return end
    if event=="ACTIVE_TALENT_GROUP_CHANGED" or (event=="PLAYER_ENTERING_WORLD" and (slot or not active or group()~=active or second))
        or (event=="PLAYER_TALENT_UPDATE" and group()~=active) then
        schedule(event=="ACTIVE_TALENT_GROUP_CHANGED" and slot or group())
        if G.refreshBarsPage then G.refreshBarsPage() end
    elseif db.on then
        if pending then previous=nil
        elseif event=="CURSOR_CHANGED" then
            if GetCursorInfo() then dragging=true
            elseif dragging then
                C_Timer.After(0,function()
                    if not GetCursorInfo() then dragging=nil commit() end
                end)
            end
        elseif event=="ACTIONBAR_SLOT_CHANGED" and dragging then mark(slot) end
    end
end)

function G.closeBarPrompt()
    confirm=nil
end
function G.barAction(action)
    if action=="off" then
        cancel()
        db.on=false
        report("Your current buttons stay where they are.")
        return
    end
    if action=="cancel" then confirm=nil G.refreshBarsPage() return end
    local reason=unavailable() or busy()
    if reason then confirm=nil report(reason,false,retry) return end
    local n=group()
    if action=="enable" and not db.on then
        local ok,layout,count=pcall(snapshot)
        if not ok then report("Couldn't read the bars. Reopen after your buttons load.") return end
        if count==0 then report("No buttons found. Arrange your bars first.") return end
        cancel()
        if not db.original[n] then
            -- Edits replace individual entries. Never let the live layout
            -- and the immutable first backup share their slot table.
            db.original[n]={}
            for slot,entry in pairs(layout) do db.original[n][slot]=entry end
        end
        db.layout,db.on,active=layout,true,n
        watch()
        report("Switch specs to copy these bars.")
    elseif action=="sync" and db.on then
        commit()
        cancel()
        active=n
        run(db.layout,n,false)
    elseif action=="restore" and db.original[n] then
        if confirm~=n then confirm=n G.refreshBarsPage() return end
        cancel()
        db.on=false
        run(db.original[n],n,true)
    end
end
function G.barOptions(v,add)
    local n=group()
    local issue=unavailable()
    local name=n==1 and "Primary" or n==2 and "Secondary" or "Unknown"
    v.summary=db.on and "Both specs use the same buttons." or "Each spec has its own buttons."
    v.foot=issue or (pending and "Waiting for your action bars to be ready.") or message or ""
    local function button(title,desc,state,action)
        add(v,title,desc,state).barAction=action
    end
    if confirm==n and n then
        button("Restore original bars?","Stops sharing and replaces this spec's buttons with its first backup.","Confirm restore","restore")
        button("Keep current buttons","Leave your bars and sharing settings unchanged.","Cancel","cancel")
        return
    end
    if db.on then
        button("Shared action bars","Changes on either spec carry over on your next switch.","Turn off","off")
        if retry then button("Apply shared bars","Try the missing buttons again.","Retry","sync") return end
    elseif not issue then
        button("Share these action bars","Copy this layout to both specs. Original buttons are backed up first.","Turn on","enable")
    end
    if n and db.original[n] then
        button(name.." backup","Return this spec to its original layout.","Restore","restore")
    end
end
