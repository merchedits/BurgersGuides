local _,G=...

local basePages={1,2,3,4,5,6,13,14,15}
local classPages={WARRIOR={7,8,9},DRUID={7,8,9,10},ROGUE={7},PRIEST={7}}
local slots={}
local function buildSlots(class)
    for i=#slots,1,-1 do slots[i]=nil end
    for _,page in ipairs(basePages) do
        for b=1,12 do slots[#slots+1]=(page-1)*12+b end
    end
    for _,page in ipairs(class and classPages[class] or {}) do
        for b=1,12 do slots[#slots+1]=(page-1)*12+b end
    end
end
buildSlots()
local frame=CreateFrame("Frame")
local db,active,pending,previous,writing
local screen,target,choice,message
local spec={"Primary spec","Secondary spec"}
local throttle=0

local function group()
    local get=C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup or GetActiveTalentGroup
    local n=get and get()
    if n==1 or n==2 then return n end
end
local function unavailable()
    if not group() or not GetActionInfo or not PlaceAction or not PickupAction or not GetCursorInfo or not ClearCursor then
        return "Action bars are unavailable. Reopen this page after loading."
    end
end
local function barFlag(k,fallback)
    local f=(C_ActionBar and C_ActionBar[k]) or fallback
    return f and f()
end
local function busy()
    if InCombatLockdown() then return "Leave combat first." end
    if GetCursorInfo() then return "Finish moving the button first." end
    if UnitCastingInfo("player") or UnitChannelInfo("player") then return "Finish casting first." end
    if barFlag("HasOverrideActionBar",HasOverrideActionBar)
        or barFlag("HasVehicleActionBar",HasVehicleActionBar)
        or barFlag("IsPossessBarVisible",IsPossessBarVisible) then
        return "Return to your normal action bars first."
    end
end
local function pickup(kind)
    if kind=="spell" then return C_Spell and C_Spell.PickupSpell or PickupSpell end
    if kind=="item" then return C_Item and C_Item.PickupItem or PickupItem end
    if kind=="macro" then return PickupMacro end
    if kind=="equipmentset" then return C_EquipmentSet and C_EquipmentSet.PickupEquipmentSet end
end

local function uniqueMacro(name)
    if not name or name=="" or not GetMacroInfo then return end
    if not GetNumMacros then
        local id=GetMacroIndexByName and GetMacroIndexByName(name)
        return (id and id>0 and GetMacroInfo(id)==name) and id or nil
    end
    local gen,chr=GetNumMacros()
    local found,count=nil,0
    for i=1,(gen or 0) do
        if GetMacroInfo(i)==name then count=count+1 found=i if count>1 then return end end
    end
    for i=121,120+(chr or 0) do
        if GetMacroInfo(i)==name then count=count+1 found=i if count>1 then return end end
    end
    return count==1 and found or nil
end

local function read(slot)
    local kind,id,sub=GetActionInfo(slot)
    if not kind then
        local has=C_ActionBar and C_ActionBar.HasAction or HasAction
        return (has and has(slot)) and nil or false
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
        if not name or name=="" then return nil end
        id=uniqueMacro(name)
        if not id then return nil end
    elseif kind=="equipmentset" then
        if not C_EquipmentSet or not C_EquipmentSet.GetEquipmentSetInfo then return nil end
        if type(id)=="string" then id=C_EquipmentSet.GetEquipmentSetID and C_EquipmentSet.GetEquipmentSetID(id) end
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
        local v=read(slot)
        layout[slot]=v
        if v then count=count+1 end
    end
    return layout,count
end
local function available(action)
    local kind,id=action.kind,action.id
    if kind=="spell" then
        local known=C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell or IsSpellKnown
        if not known or not known(id) then return end
    elseif kind=="macro" then
        id=uniqueMacro(action.name)
        if not id then return end
    elseif kind=="equipmentset" then
        if not (C_EquipmentSet and C_EquipmentSet.GetEquipmentSetInfo) then return end
        if C_EquipmentSet.GetEquipmentSetInfo(id)~=action.name then
            id=C_EquipmentSet.GetEquipmentSetID and C_EquipmentSet.GetEquipmentSetID(action.name)
            if not id or C_EquipmentSet.GetEquipmentSetInfo(id)~=action.name then return end
        end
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
    if not same(now,was) and not InCombatLockdown() then
        if was and GetCursorInfo()==was.kind then PlaceAction(slot)
        elseif was==false and now and not GetCursorInfo() then PickupAction(slot) end
    end
    return false
end

local function refresh(reset) if G.refreshBarsPage then G.refreshBarsPage(reset) end end
function G.closeBarPrompt() screen,target,choice,message=nil,nil,nil,nil end
local function show(page,n,name,feedback) screen,target,choice,message=page,n,name,feedback refresh(true) end
local function notice(text,notify) message=text if notify then G.say(text) end refresh() end
local function specCount()
    local get=GetNumSpecGroups or GetNumTalentGroups
    return math.max(1,(get and get()) or (group()==2 and 2 or 1))
end
local function hasButtons(layout)
    if type(layout)~="table" then return false end
    for _,slot in ipairs(slots) do if type(layout[slot])=="table" then return true end end
    return false
end
local function presets()
    if G.db.barPresets then return G.db.barPresets end
    local old=G.db.sharedBars
    local data={saved={},assigned={},original=old and old.original or {}}
    if old and hasButtons(old.layout) then
        data.saved["Shared layout"]=old.layout
        if old.on then data.assigned={"Shared layout","Shared layout"} end
    end
    G.db.barPresets,G.db.sharedBars=data,nil
    return data
end

local function apply(layout,n)
    local current=snapshot()
    if not db.original[n] then db.original[n]=current end
    local skipped,matched,failed=0,0,0
    for pass=1,2 do
        for _,slot in ipairs(slots) do
            local want,was=layout[slot],current[slot]
            if (pass==1 and want~=false) or (pass==2 and want==false) then
                if want==nil then
                elseif was==nil then skipped=skipped+1
                elseif same(want,was) then
                    if want then matched=matched+1 end
                elseif busy() or group()~=n or not same(read(slot),was) then
                    failed=failed+1
                elseif pass==2 and (matched==0 or failed>0) then
                    skipped=skipped+1
                else
                    local ok,placed=pcall(place,slot,want,was)
                    if GetCursorInfo() then ClearCursor() end
                    if not ok then failed=failed+1
                    elseif not placed then skipped=skipped+1
                    elseif want then matched=matched+1 end
                end
            end
        end
    end
    return matched,skipped,failed
end

local function load(n,name,auto)
    local layout=name and db.saved[name] or db.original[n]
    if not hasButtons(layout) then notice("No saved buttons to load. Save a preset first.",auto) return end
    local reason=unavailable() or busy()
    if reason or pending or n~=group() then notice(reason or "Finish switching specs first.",auto) return end
    writing=true
    local ok,matched,skipped,failed=pcall(apply,layout,n)
    writing=false
    if not ok or failed>0 or matched==0 then
        notice(name and "Some buttons couldn't load. Check your bars and select the preset again."
            or "Some buttons couldn't load. Check your bars and try Restore again.",true)
        return
    end
    db.assigned[n]=name
    local result=name and ("Loaded "..name..".") or "Original bars restored. No preset selected."
    if skipped>0 then result=result.." "..skipped.." unavailable "..(skipped==1 and "button" or "buttons").." left alone." end
    show(nil,nil,nil,result)
    if auto and skipped>0 then G.say(result) end
end

local function stop()
    frame:SetScript("OnUpdate",nil)
    pending,previous,throttle=nil,nil,0
end
-- Throttle OnUpdate checks in live play (~80ms) while letting offline tests pass elapsed=nil.
local function tick(_,elapsed)
    if elapsed then
        throttle=throttle+elapsed
        if throttle<.08 then return end
        throttle=0
    end
    local n=pending
    if not n or group()~=n or not db.assigned[n] then stop() refresh() return end
    if busy() then previous=nil return end
    local ok,current=pcall(snapshot)
    if not ok then stop() notice("Couldn't read the bars. Select the preset again in /burger bars.",true) return end
    if not previous then previous=current return end
    for _,slot in ipairs(slots) do
        if not same(previous[slot],current[slot]) then previous=current return end
    end
    stop()
    load(n,db.assigned[n],true)
end
local function changed(n)
    stop()
    G.closeBarPrompt()
    active=n
    if n and db.assigned[n] and not unavailable() then
        pending=n
        frame:SetScript("OnUpdate",tick)
    end
    refresh(true)
end
function G.initBars()
    stop()
    G.closeBarPrompt()
    buildSlots(G.class)
    db,active=presets(),group()
    for _,event in ipairs({"PLAYER_ENTERING_WORLD","ACTIVE_TALENT_GROUP_CHANGED","PLAYER_TALENT_UPDATE","ACTIONBAR_SLOT_CHANGED","SPELLS_CHANGED"}) do
        frame:RegisterEvent(event)
    end
end
frame:SetScript("OnEvent",function(_,event)
    if writing then return end
    if event=="ACTIVE_TALENT_GROUP_CHANGED" or event=="PLAYER_TALENT_UPDATE" or event=="PLAYER_ENTERING_WORLD" then
        local n=group()
        if n and n~=active then
            if active then changed(n) else active=n refresh() end
        end
    end
    if pending then previous=nil end
end)

local function save(n,name)
    local reason=unavailable() or busy()
    if reason or pending or group()~=n then notice(reason or "Finish switching specs first.") return end
    local ok,layout,count=pcall(snapshot)
    if not ok then notice("Couldn't read your buttons. Try again after loading.") return end
    if count==0 then notice("Place at least one button before saving.") return end
    db.saved[name],db.assigned[n]=layout,name
    show(nil,nil,nil,"Saved "..name.." for your "..spec[n]:lower()..".")
end
local function usage(name)
    local a,b=db.assigned[1]==name,db.assigned[2]==name
    return a and b and "Both specs" or a and spec[1] or b and spec[2] or "Unassigned"
end

function G.barAction(action,value)
    local n=group()
    if action=="cancel" then show() return end
    if action=="none" and target then
        if pending==target then stop() end
        db.assigned[target]=nil
        show(nil,nil,nil,"No preset for "..spec[target]:lower()..". Your buttons stay in place.")
        return
    end
    if action=="delete" and screen=="choose" and db.saved[value] then show("delete",target,value) return end
    if action=="remove" and screen=="delete" then
        for k=1,2 do
            if db.assigned[k]==choice then
                if pending==k then stop() end
                db.assigned[k]=nil
            end
        end
        db.saved[choice]=nil
        show(nil,nil,nil,"Preset deleted. Your buttons stay in place.")
        return
    end
    local reason=unavailable()
    if reason then notice(reason) return end
    if action=="choose" and spec[value] and value<=specCount() then show("choose",value)
    elseif action=="select" and screen=="choose" and db.saved[value] then
        if target==n then load(n,value)
        elseif target<=specCount() then
            db.assigned[target]=value
            show(nil,nil,nil,value.." will load when you switch to your "..spec[target]:lower()..".")
        end
    elseif action=="new" then
        local blocked=pending and "Finish switching specs first." or busy()
        if blocked then notice(blocked) return end
        local number,names=1,{}
        for name in pairs(db.saved) do names[name:lower()]=true end
        while names["preset "..number] do number=number+1 end
        show("save",n,db.assigned[n] or "Preset "..number)
    elseif action=="save" and screen=="save" then
        local name=(value or ""):match("^%s*(.-)%s*$")
        if name=="" then notice("Enter a name for your preset.") return end
        if name:find("[|%c]") then notice("Enter a name without formatting codes.") return end
        local key=name:lower()
        if key=="no preset" or key=="original bars" or key=="cancel" then
            notice("Choose a different name. This one is a menu option.")
            return
        end
        for existing in pairs(db.saved) do
            if existing:lower()==key then show("replace",target,existing) return end
        end
        save(target,name)
    elseif action=="replace" and screen=="replace" then save(target,choice)
    elseif action=="original" and target==n and db.original[n] then show("restore",n)
    elseif action=="restore" and screen=="restore" then load(target,nil)
    elseif action=="retry" then
        if db.assigned[n] then load(n,db.assigned[n]) else notice("Select a preset first.") end
    end
end

function G.barOptions(v,add)
    local n,issue=group(),unavailable()
    v.barPrompt=screen~=nil
    v.summary=n and (spec[n].." active") or "Action bars unavailable"
    v.foot=issue or message or (pending and "Waiting for your action bars to be ready.") or ""
    if issue then return end
    local function row(name,sub,state,action,value)
        local r=add(v,name,sub,state)
        r.barAction,r.barValue=action,value
        return r
    end
    if screen=="save" then
        v.title,v.summary,v.editPreset="Save preset","Name your current "..spec[target]:lower().." layout.",choice
        return
    end
    if screen=="replace" or screen=="delete" or screen=="restore" then
        local restore,replace=screen=="restore",screen=="replace"
        v.title=restore and "Restore original bars?" or (replace and "Replace " or "Delete ")..choice.."?"
        v.summary=restore and spec[target] or usage(choice)
        if restore then row("Restore original bars","Load the first backup and stop loading presets for this spec.","Restore","restore")
        elseif replace then row("Replace saved buttons","Every spec using this preset will load the new buttons.","Replace","replace")
        else row("Delete preset","Your current buttons will stay in place.","Delete","remove") end
        row("Cancel","","","cancel")
        return
    end
    if screen=="choose" then
        v.title="Select preset"
        v.summary=spec[target]..(target==n and "   /   Loads immediately" or "   /   Loads on next switch")
        local names={}
        for name in pairs(db.saved) do names[#names+1]=name end
        table.sort(names,function(a,b) return a:lower()<b:lower() end)
        for _,name in ipairs(names) do
            local selected=db.assigned[target]==name
            local r=row(name,usage(name),selected and (target==n and "Reload" or "Selected") or "Select","select",name)
            r.current,r.deletePreset=selected,true
        end
        if db.assigned[target] then row("No preset","Keep your buttons as they are.","Stop loading","none") end
        if target==n and hasButtons(db.original[n]) then
            row("Original bars","First backup of your "..spec[n]:lower()..".","Restore","original")
        end
        row("Cancel","","","cancel")
        return
    end
    local any=next(db.saved)~=nil
    if db.assigned[1] and db.assigned[1]==db.assigned[2] and specCount()>1 then
        v.summary=v.summary.."   •   Both specs use the same preset"
    end
    row("Save preset","Save your current buttons.","+","new")
    for k=1,math.min(2,specCount()) do
        local name=db.assigned[k]
        local canSelect=any or (k==n and hasButtons(db.original[k]))
        local r=row(spec[k],name or "No preset",canSelect and "Select preset" or "",canSelect and "choose" or nil,k)
        r.current=k==n
    end
    if v.foot=="" and any then v.foot="Presets load when you switch specs. Save any changes first." end
end
