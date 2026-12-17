return function(G,equip,bag,bank,complete,active,hover,event)
    assert(G.warrior and G.db and not G.items[226929] and not G.items[22383])
    assert(#G.slots==15 and #G.paperDoll==17)
    assert(G.nav[1][2]=="Shield" and G.nav[1][3]=="Ranged")
    assert(hover(11684):find("Pre%-raid #1") and hover(13952):find("Pre%-raid #2") and not hover(13952):find("SP"))
    assert(hover(16731):find("Faceguard of Heroism") and not hover(16731):find("Magister"))
    assert(G.raidUsage.hyjal[19321]==45.3 and G.raidUsage.hyjal[13952]==25.8)
    assert(G.bossTargets(10508)[1].id==13952)
    assert(G.bossTargets(10508)[1].note:find("14.5% drop",1,true) and not G.bossTargets(10508)[1].note:find("~",1,true))
    assert(hover(11684,true):find("1.04% drop",1,true) and not hover(11684,true):find("~",1,true))
    -- Skullflame Shield (1168) and Force Reactive Disk (18168) must be ranked for Protection Warrior
    assert(G.items[1168] and G.rank(G.items[1168],"PvE") and G.rank(G.items[1168],"Raid"),"Skullflame Shield missing from Prot Warrior")
    assert(G.items[18168] and G.rank(G.items[18168],"PvE") and G.rank(G.items[18168],"Raid"),"Force Reactive Disk missing from Prot Warrior")
    -- The Watchers tank signet rings (Vigilance) must appear in Watchers rep + Raid rings
    assert(G.items[275984] and G.rank(G.items[275984],"Raid")==2,"Warden's Signet of Vigilance should be Pre-raid #2 for Prot Warrior")
    assert(#(G.repItems[2819] or {})==4,"Prot Warrior should have all 4 Watchers rings")
    assert(not G.items[15806].dropLabel)
    assert(G.view(7,2).rows[2].id==19321 and G.view(1,2).rows[2].id==19321)
    for _,slot in ipairs(G.slots) do
        for _,mode in ipairs({"PvE","PvP","Raid"}) do
            local ids=G.list(slot,mode)
            assert(#ids>=3,slot.name)
            for n,id in ipairs(ids) do
                assert(G.items[id].slot==slot and G.rank(G.items[id],mode)==n,id)
            end
        end
    end
    for tab,nav in ipairs(G.nav) do
        for k=1,#nav do
            G.open(tab,k)
            for _,row in ipairs(G.view(tab,k).rows) do
                assert(not (row.name..row.sub..row.state):find("Sorcerer"),row.name)
                if row.link then assert(G.view(tab,k,row.link).title) end
            end
        end
    end
    G.open(3,0)
    for id,i in pairs(G.items) do
        if not i.material then
            assert(G.view(1,1,"i"..id).title)
            assert(not hover(id,true):find("spell power"),id)
        end
    end
    for n,id in ipairs({84154,84170,84186,84202}) do
        assert(G.nextStage()==n)
        local rows=G.stages[n].steps
        assert(rows[#rows][1]==id and G.questPin(rows[#rows])==G.deliana)
        complete[id]=true
    end
    assert(G.nextStage()==5)
    assert(G.supplies[84154][1][1]==16735 and G.supplies[84170][2][1]==16737)
    assert(G.items[279033].reward==280910 and G.items[280910].name=="Greathelm of Glory")
    complete[98970]=true
    assert(not G.tokenStatus(G.items[279033]))
    complete[98969]=true
    assert(G.tokenStatus(G.items[279033])=="Complete")
    assert(G.recipes[12640].parts[3][2]==12 and not G.recipes[14152])
    equip[9],equip[10],equip[8],equip[3]=226865,226870,226871,226867
    assert(G.change(G.items[12936]):find("Lose Heroism 4"))
    assert(G.setCount("Heroism")==4)
    equip[3],equip[5],equip[1],equip[7]=272741,272739,272738,272740
    assert(G.pvpBonus():find("Intercept") and not G.pvpBonus():find("Blink"))
    assert(G.honorPlan().base==25500)
    equip[3]=272789
    assert(G.honorPlan().base==25500 and G.honorPlan().seals==14400)
    local plan=G.realsPlan()
    assert(plan.cost==375 and plan.short==312 and #plan.options==3)
    G.editPlan(G.realChoice(272440))
    assert(G.realsPlan().next.id==272440)
    bank[272440]=1
    assert(G.realsPlan().remaining==250 and G.realsPlan().next.id==272415)
    print("Passed: Protection Warrior rankings, journal, tier progress, gear advice, Reals and Honor.")
end
