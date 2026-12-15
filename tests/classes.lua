return function(G,equip,bag,bank,complete,active,hover,event,frames)
    assert(G.db and G.roles and G.role==G.roles[1])
    local faction=os.getenv("GRIMOIRE_FACTION")
    assert(G.horde==(faction=="Horde"))
    local function click(match)
        for _,b in ipairs(frames) do
            if b:IsShown() and b:GetScript("OnClick") and match(b) then
                b:Fire("OnClick","LeftButton")
                return
            end
        end
        error("Missing role control for "..G.class)
    end
    G.open(1,1)
    local first=#G.list(G.slots[2],"PvE")
    for n,role in ipairs(G.roles) do
        if n>1 then
            G.open(1,1)
            click(function(b) return b.label and b.label.text and b.label.text:find("Change role") end)
            click(function(b) return b.data and b.data.role==n end)
        end
        assert(G.db.gearRole==role.role and G.role==role)
        if #G.roles>1 then assert(G.view(6,5).rows[n].role==n) end
        local label=G.class.." "..role.role
        assert(#G.tier==8 and #G.raid==6 and #G.honorGear==8,label)
        assert(G.deliana[1]==(G.horde and 1454 or 1455))
        assert(G.itemPin(G.items[G.insignia])==G.hall)
        for _,s in ipairs(G.slots) do
            for _,mode in ipairs({"PvE","PvP","Raid"}) do
                local l=G.list(s,mode)
                if s.pos~=17 then assert(#l>=1,label..s.name) end
                for k,id in ipairs(l) do
                    local i=G.items[id]
                    assert(i.source and (i.slot==s or G.mage and i.slot.pos==16 and s.pos==16) and G.rank(i,mode)==k,label.." "..id.." "..mode)
                end
            end
        end
        for tab,nav in ipairs(G.nav) do
            for k=1,#nav do
                G.open(tab,k)
                for _,row in ipairs(G.view(tab,k).rows) do
                    assert(row.name and row.sub and row.state)
                    if row.link then assert(G.view(tab,k,row.link).title) end
                    if G.horde then assert(not (row.name..row.sub):find("Deliana"),row.name) end
                end
            end
        end
        G.open(3,0)
        for id,i in pairs(G.items) do
            if not i.material then
                assert(i.source and i.source~="",label.." "..id)
                assert(G.view(1,1,"i"..id).title)
                hover(id,true)
            end
        end
        for _,id in ipairs(G.tier) do
            local i=G.items[id]
            assert(i.zone or i.zones or i.trade,i.name)
        end
        for id,recipe in pairs(G.recipes) do
            local b=G.basket(recipe.parts,false)
            for _,missing in ipairs(b.missing) do assert(not G.items[missing].gather,id) end
        end
        if G.general then
            for k=2,4 do
                local v=G.view(5,k)
                assert(#v.rows>0 and v.pin,label)
            end
        end
        for id in pairs(G.bosses) do G.bossTargets(id) end
        for _,id in ipairs(G.tier) do
            local b=G.items[id]
            assert(b.slot and G.items[b.reward].slot==b.slot and G.items[b.reward].base==id)
        end
        for _,id in ipairs(G.raid) do
            local token=G.items[id]
            assert(G.items[token.reward].token==id and G.items[token.reward].slot)
        end
        for step,id in ipairs(G.profile.exchange) do
            local steps=G.stages[step].steps
            assert(G.nextStage()==step and steps[#steps][1]==id and G.questPin(steps[#steps])==G.deliana,label)
            complete[id]=true
        end
        assert(G.nextStage()==5)
        for _,id in ipairs(G.profile.exchange) do complete[id]=nil end
        local p=G.realsPlan()
        bag[p.next.id]=1
        assert(G.realsPlan().remaining==p.remaining-p.next.cost)
        bag[p.next.id]=nil
        local amount=G.honorPlan().base
        for k,id in ipairs(G.honorGear) do
            local i=G.items[id]
            assert(i.epic and i.slot and G.items[i.epic].blue==id)
            if k<=4 then equip[i.slot.pos]=id end
        end
        assert(G.honorPlan().base<amount and G.setCount("Premier")==4 and G.pvpBonus():find(G.profile.effect or G.profile.skill,1,true),label)
        for key in pairs(equip) do equip[key]=nil end
    end
    G.activateRole(1)
    assert(#G.list(G.slots[2],"PvE")==first)
    G.open(1,1)
    print(G.class,faction,#G.roles)
end
