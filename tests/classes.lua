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
            click(function(b) return b.cue and b.cue.text=="Switch" end)
        end
        assert(G.db.gearRole==role.role and G.role==role)
        if #G.roles>1 then assert(G.view(6,4).rows[n].role==n) end
        local label=G.class.." "..role.role
        local inspected=G.activeInspect(G.partyPage,3)
        for i=1,#G.roles do
            if inspected.ev.role.role==role.role then break end
            G.cycleInspectRole(inspected.rec.guid)
            inspected=G.activeInspect(G.partyPage,3)
        end
        local r=inspected.ev.role
        assert(r.role==role.role)
        local modes=G.view(G.partyPage,3).modes
        local restore={}
        for pos,id in pairs(r.t1BySlot) do
            restore[pos]=equip[pos] or false
            equip[pos]=id
        end
        for _,mode in ipairs({1,2,3,4}) do
            modes[mode].run()
            local scan=G.activeInspect(G.partyPage,3)
            for pos,id in pairs(r.t1BySlot) do
                local slot=scan.slotMap[pos]
                assert(slot.id==id and slot.state:find("Tier 1") and (not not slot.done)==(mode~=3),label.." tier inspection "..mode.." "..pos)
            end
        end
        for pos,id in pairs(restore) do equip[pos]=id or nil end
        modes[2].run()
        local cloak,cape=G.horde and 272578 or 272698,G.horde and 272589 or 272699
        local back=G.items[cloak].slot
        assert(back.pos==15 and G.items[cape].slot==back,label)
        for _,id in ipairs({cloak,cape}) do
            local rank=G.rank(G.items[id],"PvP")
            assert(rank and r.pvp[15][id]==rank and G.itemPin(G.items[id])==G.hall,label)
            if role.role=="Enhancement" and id==cloak then assert(rank==1,label) end
            for _,tab in ipairs({1,2,7}) do
                local hits=0
                for _,row in ipairs(G.view(tab,back.index).rows) do
                    if row.id==id then hits=hits+1 end
                end
                assert(hits==(tab==2 and 1 or 0),label.." wrong cloak count on "..G.tabs[tab])
            end
        end
        local commerce=G.view(5,assert(G.repByFaction[G.horde and 2587 or 2586]))
        assert(commerce.repBar and commerce.pin==G.enchantPins.commerce and #commerce.rows>0,label)
        local tierCount,drops,rankRewards,epics=0,0,0,0
        for k,s in ipairs(G.byIndex) do
            local pos=s.pos
            for _,row in ipairs(G.view(11,k).rows) do
                if row.id then
                    local i=G.items[row.id]
                    if i.token then tierCount=tierCount+1 elseif i.phase then drops=drops+1 end
                    assert(G.ranks(i):find("Endgame") and G.keepGear(i),label.." missing Endgame "..row.id)
                    assert(r.t1[row.id] or r.raidLoot[pos]==row.id or r.raidExtra[pos]==row.id,label.." Endgame mismatch "..row.id)
                end
            end
            for _,tab in ipairs({1,2,7}) do
                local mode=G.tabs[tab]
                local ranks=tab==7 and r.raid or tab==1 and r.pve or r.pvp
                for _,row in ipairs(G.view(tab,k).rows) do
                    if row.id then
                        local id=row.id
                        local item=G.items[id]
                        assert(not (item.token or item.phase or item.raidVersion),label.." raid item "..id.." in "..mode)
                        if item.rank14 then
                            rankRewards=rankRewards+1
                            assert(tab==2 and G.keepGear(item) and G.itemPin(item)==G.hall and G.ranks(item):find("Rank 14"),label)
                            assert(item.name:find(G.horde and "High Warlord" or "Grand Marshal"),label)
                            local found=false
                            for _,wid in ipairs(r.weapons[pos]) do if wid==id then found=true end end
                            assert(found,label.." missing Party reward "..id)
                        elseif item.blue and tab==2 then
                            epics=epics+1
                            assert(r.upgrades[item.blue]==id and G.rank(item,"PvP")==r.pvp[pos][id],label)
                        end
                        local rank=tonumber(row.state:match("^#(%d+)"))
                        assert(not rank or rank<=3 and ranks[pos][id]==rank,label.." Party mismatch "..mode.." "..id)
                    end
                end
            end
        end
        assert(drops>0 and epics==8 and (rankRewards>0 or role.role=="Bear" or role.role=="Cat"),label.." "..drops.." "..epics.." "..rankRewards)
        assert(tierCount==6,label.." missing Tier 1 "..tierCount)
        assert(#G.tier==8 and #G.raid==6 and #G.honorGear==8,label)
        assert(G.repByFaction[2819] and #(G.repItems[2819] or {})==4,label.." missing 4 Watchers rings")
        assert(G.view(5,G.repByFaction[2819]).repBar,label.." missing repBar")
        assert(G.view(1,1).modes and #G.view(1,1).modes==4,label.." missing Best items modes")
        assert(G.deliana[1]==(G.horde and 1454 or 1455))
        assert(G.itemPin(G.items[G.insignia])==G.hall)
        for _,s in ipairs(G.slots) do
            for _,mode in ipairs({"PvE","PvP","Raid"}) do
                local l=G.list(s,mode)
                if s.pos~=17 then assert(#l>=1,label..s.name) end
                for k,id in ipairs(l) do
                    local i=G.items[id]
                    if s.pos==17 and i.slot.pos==16 then
                        assert(G.class=="ROGUE" and s.rankMap[mode][id]==k,label.." off-hand "..id)
                    else
                        assert(i.source and (i.slot==s or G.mage and i.slot.pos==16 and s.pos==16) and G.rank(i,mode)==k,label.." "..id.." "..mode)
                    end
                end
            end
        end
        -- Reputation entries must not override the role's raid order, and the
        -- two best trinkets must be wearable together.
        local trinkets=G.raidPicks[13]
        assert(not (G.items[trinkets[1]].reals and G.items[trinkets[2]].reals),label)
        local dawn=G.view(5,G.repByFaction[529],"i18182")
        assert(dawn.pin==G.vendors[529] and dawn.summary:find("Exalted"),label)
        for _,id in ipairs(G.tier) do
            local slot=G.items[id].slot
            local first=G.list(slot,"PvE")[1]
            equip[slot.pos]=first
            for _,row in ipairs(G.view(1,slot.index).rows) do assert(not row.feature,label.." lower pick highlighted") end
            equip[slot.pos]=nil
            local raid=G.items[G.list(slot,"Raid")[1]]
            if raid.boss and not raid.stage and G.rollLine(raid,true) then
                bag[G.items[id].reward]=1
                assert(G.rollLine(raid,true),label.." hidden raid pick "..raid.id)
                bag[G.items[id].reward]=nil
            end
        end
        if role.role=="Elemental" then
            equip[1],equip[7]=280963,276538
            assert(G.setCount("Spiritcaller")==2 and #G.artisan==4)
            equip[1],equip[7]=nil,nil
        elseif role.role=="Holy" then
            assert(G.view(5,G.repByFaction[G.horde and 510 or 509]).repBar.goal==5)
        elseif role.role=="Shadow" or role.role=="Caster" or role.role=="Balance" then
            assert(G.rank(G.items[G.horde and 12545 or 12543],"PvE")==2)
        end
        if G.class=="HUNTER" then
            assert(G.bossTargets(12201)[1].id==17713)
            assert(G.items[279910].rewardQuest==(G.horde and 95926 or 95925))
            assert(G.rank(G.items[279910],"PvE")==1)
        elseif role.role=="Bear" then
            assert(G.raidPicks[11][1]==260216 and G.raidPicks[11][2]==(G.horde and 12544 or 15855))
        elseif role.role=="Arms" then
            assert(G.raidPicks[16][1]==647 and G.rank(G.items[19323],"PvP")==1)
        elseif role.role=="Healing" then
            assert(G.items[15805].rewardQuest==5384 and G.items[18469].rewardQuest==7504)
            assert(G.itemPin(G.items[18469])[4]=="Dire Maul North entrance")
        end
        if G.class=="MAGE" then
            local robe,belt=G.items[14152],G.items[18405]
            local function checkChest()
                for _,tab in ipairs({1,G.raidPage}) do
                    local mode=G.tabs[tab]
                    local v=G.view(tab,robe.slot.index)
                    local first
                    for _,row in ipairs(v.rows) do
                        first=first or row.id
                        assert(not row.feature or row.id==robe.id,label.." misleading chest highlight")
                    end
                    assert(first==robe.id and G.rank(robe,mode)==1,label.." "..mode.." chest")
                    assert(G.ranks(robe):find(G.modeLabel[mode].." #1",1,true))
                end
            end
            checkChest()
            for _,id in ipairs({226935,226936,226929,226930,226933,226931}) do
                equip[G.items[id].slot.pos]=id
                for _,chest in ipairs({226932,14152}) do
                    equip[5]=chest
                    checkChest()
                end
            end
            equip[6]=belt.id
            assert(G.setCount("Sorcerer")==6 and G.rank(belt,"PvE")==1)
            assert(G.view(1,belt.slot.index).summary=="")
            G.db.hideDone=true
            local hidden=G.view(1,robe.slot.index)
            assert(hidden.summary=="" and hidden.rows[2].id==robe.id)
            for _,row in ipairs(hidden.rows) do assert(not row.feature) end
            G.db.hideDone=false
            equip[8],equip[6]=nil,226934
            assert(G.sorcererDelta(belt)==-14 and G.rank(belt,"PvE")==2)
            equip[5],equip[6]=226932,nil
            assert(G.sorcererDelta(robe)==1 and not G.preserve(robe):find("Keep your current"))
            for key in pairs(equip) do equip[key]=nil end
        end
        if G.class=="MAGE" and role.role~="Arcane" then
            local fire=role.role=="Fire"
            assert(G.raidPicks[6][1]==(fire and 11662 or 18405))
            local tome=G.items[fire and 19311 or 19310]
            local wand=G.items[fire and 13938 or 19108]
            local boots=G.items[fire and 13369 or 18307]
            assert(G.mageSchool==role.role and G.raidUsage.topCount==(fire and 190 or 193))
            assert(G.itemPin(tome)==G.vendors[G.horde and 729 or 730])
            for _,mode in ipairs({"PvE","PvP","Raid"}) do
                assert(G.rank(tome,mode)==1 and G.rank(wand,mode)==1)
                assert(not G.rank(G.items[19308],mode))
                for _,slot in ipairs(G.slots) do
                    for _,id in ipairs(G.list(slot,mode)) do
                        local school=G.items[id].school
                        assert(not school or school==role.role,label.." wrong school "..id)
                    end
                end
            end
            assert(G.rank(G.items[944],"Raid")==1 and G.rank(G.items[22383],"Raid")==2)
            assert(G.rank(G.items[G.insignia],"PvP")==1 and G.rank(boots,"PvE")==1)
            assert(G.rank(G.items[226931],"Raid")==1)
            assert(G.rank(G.items[fire and 18408 or 11782],"PvE")==1)
            assert(G.recipes[fire and 18408 or 14136])
            assert(select(2,G.farmTarget(boots)) and boots.boss==(fire and 10813 or 13280))
            assert(hover(tome.id):find(role.role) and hover(tome.id):find("Pre-raid #1",1,true))
            local sample=false
            for _,row in ipairs(G.view(G.raidPage,1).rows) do
                if row.id==944 then sample=row.sub:find("of top "..role.role.." mages",1,true) end
            end
            assert(sample,label.." usage")
            equip[16],equip[17]=22383,tome.id
            assert(G.handPower()==(fire and 131 or 125))
            assert(G.compareHands(G.items[944])==(fire and -31 or -25))
            equip[16],equip[17]=944,nil
            assert(G.handPower()==100 and G.compareHands(tome)==nil)
            equip[16]=nil
            for _,id in ipairs({226935,226936,226929,226930,226933}) do equip[G.items[id].slot.pos]=id end
            assert(G.rank(G.items[226931],"PvE")==1,label.." six-piece swap")
            equip[8]=226931
            assert(G.sorcererDelta(boots)==(fire and -15 or -20))
            for key in pairs(equip) do equip[key]=nil end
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
        -- Verify epic PvP (Field Marshal / Warlord) 3-piece detection on both factions.
        for k=1,3 do
            local epicId=G.items[G.honorGear[k]].epic
            equip[G.items[epicId].slot.pos]=epicId
        end
        assert(G.pvpBonus():find("3 epic",1,true),label.." epic PvP bonus missing: "..G.pvpBonus())
        for key in pairs(equip) do equip[key]=nil end
        if G.horde then
            for _,st in ipairs(G.stages) do
                for _,row in ipairs(st.steps) do
                    assert(not row[3]:find("in the Grommash Hold",1,true),label.." Grommash typo")
                end
            end
        end
        if G.class=="WARLOCK" then
            -- 6-piece Deathmist Alt+hover on Robe of the Void must not crash or leak G.pass.
            for _,id in ipairs({226906,226907,226905,226911,226908,226910}) do equip[G.items[id].slot.pos]=id end
            assert(hover(14153,true):find("+12 SP net",1,true) and not G.pass,label.." Warlock 6pc Alt+hover failed")
            for key in pairs(equip) do equip[key]=nil end
        elseif G.class=="ROGUE" and role.role=="Daggers" then
            equip[16]=12590
            local _,want=G.advice(G.items[13368])
            assert(want and G.rollLine(G.items[13368],true),label.." Bonescraper should remain wanted for empty off-hand")
            equip[16]=nil
        elseif G.class=="PALADIN" and role.role=="Protection" then
            assert(G.items[272408].slot and G.items[272408].slot.pos==11,label.." Prot Paladin Cutthroat's Signet needs Ring slot")
            equip[11]=272408
            assert(G.location(272408)=="Equipped",label.." Prot Paladin 272408 must read Equipped")
            equip[11]=nil
        elseif G.class=="MAGE" and role.role=="Fire" then
            assert(not G.items[19310] or G.items[19310].wrongSchool)
            for _,id in ipairs(G.repItems[G.horde and 729 or 730] or {}) do
                assert(id~=19308 and id~=19310,label.." wrong-school AV tome leaked")
            end
        end
    end
    assert(G.instance[3001]=="Shaper's Terrace")
    G.activateRole(1)
    assert(#G.list(G.slots[2],"PvE")==first)
    if G.class=="MAGE" then
        assert(#G.roles==3 and G.mageSchool=="Arcane")
        assert(not G.rank(G.items[944],"Raid"))
        assert(G.raidUsage.topCount==195)
    end
    G.open(1,1)
    print(G.class,faction,#G.roles)
end
