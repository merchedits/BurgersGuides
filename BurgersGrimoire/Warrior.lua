local _,G=...
function G.loadWarrior()
if not G.warrior then return end
local item,items=G.add,G.items
local slot,encounter,reals,vendor=G.register.slot,G.register.encounter,G.register.reals,G.register.vendor
G.register=nil
local S,U,L,D,B,R,M,H=unpack(G.runOrder)
local T="Shaper's Terrace"
table.insert(G.runOrder,T)
G.runBoss[T]=262127
local function drop(id,name,zone,source,note,trade)
    return item(id,name,source,zone,note,trade)
end
drop(13952,"Iceblade Hacker",S,"Ras Frostwhisper","Frost damage adds threat. Carry a physical weapon for Frost-immune enemies.")
drop(280022,"Scaleguard Scimitar",T,"Direhorn Matriarch","Stamina and block value for a shield build.")
drop(11684,"Ironfoe",R,"Emperor Dagran Thaurissan","Rare extra-attack weapon. Take it if it drops, but don't wait for it.")
drop(12590,"Felstriker",U,"Warchief Rend Blackhand")
item(15806,"Mirah's Song","Kirtonos the Herald  •  Quest",S).rewardQuest=5384
item(22384,"Persuader","Blacksmithing or AH",nil,nil,true)
local av="Alterac Valley  •  Stormpike Guard  •  Exalted"
vendor(19321,"The Immovable Object",av,nil,"High block value for Shield Slam.")
drop(12602,"Draconian Deflector",U,"General Drakkisath","10 Defense. A practical shield while you work on Stormpike.")
drop(280063,"Bloodfur Bulwark",H,"Withermaw")
drop(18696,"Intricately Runed Shield",S,"Ras Frostwhisper")
drop(18323,"Satyr's Bow",M,"East • Zevrim Thornhoof")
drop(12651,"Blackcrow",B,"Shadow Hunter Vosh'gajin")
drop(280020,"Deep Jungle Rifle",T,"Thunderhoof")
drop(18738,"Carapace Spine Crossbow",D,"Nerub'enkan")
drop(13098,"Painweaver Band",U,"General Drakkisath")
drop(13373,"Band of Flesh",D,"Ramstein the Gorger")
drop(17713,"Blackstone Ring","Maraudon","Princess Theradras")
item(18466,"Royal Seal of Eldre'Thalas","Codex of Defense  •  Quest",M,"30 block value. Pairs with either Undermine trinket.").rewardQuest=7499
drop(11815,"Hand of Justice",R,"Emperor Dagran Thaurissan")
drop(22321,"Heart of Wyrmthalak",B,"Overlord Wyrmthalak")
vendor(20071,"Talisman of Arathor","Arathi Basin  •  League of Arathor  •  Friendly")
drop(22411,"Helm of the Executioner",D,"Baron Rivendare")
item(12640,"Lionheart Helm","Blacksmithing or AH",nil,"Strong threat option. No Stamina.",true)
item(275736,"Horn of Ve'han","Mount Hyjal  •  Work Well Done",nil,"Defense and hit in one slot.")
item(22150,"Beads of Ogre Might","Falrin's Vendetta",M).rewardQuest=8949
item(19491,"Amulet of the Darkmoon","Darkmoon Faire  •  1,200 tickets")
vendor(19097,"Stormpike Soldier's Pendant","Alterac Valley  •  Stormpike Guard  •  Honored")
item(20517,"Razorsteel Shoulders","Warrior quest  •  Voodoo Feathers")
drop(12557,"Ebonsteel Spaulders",R,"Princess Moira Bronzebeard")
drop(18495,"Redoubt Cloak",M,"North • Tribute chest")
drop(13397,"Stoneskin Gargoyle Cape",D,"Stonespine")
item(12895,"Breastplate of the Chromatic Flight","Western Plaguelands  •  Chromatic Flight quest",nil,"Requires a Pristine Hide of the Beast.")
item(15413,"Ornate Adamantium Breastplate","Western Plaguelands  •  In Dreams").rewardQuest=5944
drop(12936,"Battleborn Armbraces",U,"Warchief Rend Blackhand")
drop(280010,"Gargantuan Wristguards",T,"Titanosaur")
drop(13400,"Vambraces of the Sadist",L,"Timmy the Cruel")
vendor(19578,"Berserker Bracers","Warsong Gulch  •  Silverwing Sentinels  •  Exalted")
drop(13162,"Reiver Claws",B,"Overlord Wyrmthalak")
item(12639,"Stronghold Gauntlets","Blacksmithing or AH",nil,nil,true)
drop(13142,"Brigam Girdle",U,"General Drakkisath")
drop(13502,"Handcrafted Mastersmith Girdle",U,"Goraluk Anvilcrack")
vendor(19091,"Stormpike Plate Girdle","Alterac Valley  •  Stormpike Guard  •  Honored")
drop(13498,"Handcrafted Mastersmith Leggings",U,"Goraluk Anvilcrack")
vendor(22672,"Sentinel's Plate Legguards","Warsong Gulch  •  Silverwing Sentinels  •  Exalted")
drop(280024,"Legplates of Reinforced Crystal",T,"Nanaya")
drop(13259,"Ribsteel Footguards",B,"Urok Doomhowl")
drop(287033,"Furbolg Berserker's Boots",H,"Trash or AH","Threat option. Keep Sabatons for Stamina.",true)
drop(18521,"Grimy Metal Boots",M,"North • King Gordok")
reals(272415,"Stalwart Cloak",75)
reals(272414,"Howler's Furs",75)
reals(272409,"Ring of Awareness",75)
reals(272408,"Cutthroat's Signet",75)
reals(272403,"Valiant's Waistguard",100)
reals(272437,"Adaptive Combat Assistant",125)
reals(272440,"Defender's Grip Stabilizer",125)

-- Shield tank throughout. The raid list balances survival with boss threat.
G.raidPicks={}
local function tank(name,pos,pve,pvp,raid,t1,other)
    slot(name,pos,pve,pvp,t1)
    local s=G.slots[#G.slots]
    s.pool,s.pair={},pos==11 or pos==13
    G.raidPicks[pos]=raid
    local seen={}
    for _,list in ipairs({pve,raid,pvp,other or {}}) do
        for _,id in ipairs(list) do
            local i=items[id]
            i.slot=s
            if i.epic then items[i.epic].slot=s end
            if not seen[id] then table.insert(s.pool,id) seen[id]=true end
        end
    end
end
tank("One-hand",16,{280022,13952,15806},{13952,280022,12590},{13952,280022,11684,15806,22384,12590})
tank("Shield",17,{19321,12602,280063},{19321,280063,12602},{19321,12602,280063,18696})
tank("Ranged",18,{18323,12651,280020},{18738,280020,12651},{18323,12651,280020,18738})
tank("Ring",11,{272409,19325,272408},{19325,13373,272408},{19325,272408,272409,17713,13098,13373})
tank("Trinket",13,{18466,272437,272440},{274445,20071,272437},{272437,18466,272440,11815,22321})
tank("Head",1,{226869,22411,12640},{272738,226869,22411},{22411,226869,12640},280910)
tank("Neck",2,{275736,22150,19491},{274969,19097,275736},{275736,19491,22150,19097})
tank("Shoulders",3,{226867,12557,20517},{272741,226867,16733},{226867,20517,12557},280909)
tank("Back",15,{272415,18495,272414},{272699,272415,272698},{272415,272414,18495,13397})
tank("Chest",5,{226872,12895,15413},{272739,226872,12895},{12895,226872,15413},280908)
tank("Wrists",9,{226865,280010,12936},{272828,19578,226865},{226865,280010,12936,13400})
tank("Hands",10,{226870,13162,12639},{272717,12639,226870},{226870,13162,12639},280905)
tank("Waist",6,{226866,272403,13142},{273325,226866,19091},{272403,13142,226866,13502})
tank("Legs",7,{226868,13498,22672},{272740,22672,226868},{13498,226868,22672,280024},280907)
tank("Feet",8,{226871,13259,18521},{272716,226871,13259},{226871,287033,13259,18521},280906)
for _,id in ipairs(G.tier) do
    local base=items[id]
    base.slot=items[base.reward].slot
    base.slot.base=id
end
-- The alternative Heroism rewards share the set, but are not tank recommendations.
for index,id in ipairs({226863,226864,226861,226857,226859,226858,226860,226862}) do
    G.set[id]="Heroism"
    items[G.tier[index]].alternate=id
end
for craft,raid in pairs({[273948]=280907,[273949]=280905,[273950]=280909,[273951]=280906}) do
    local reward=items[raid]
    local i=item(craft,reward.name,"Blacksmithing 300 or AH",nil,"Check the Blacksmithing plans for the required specialization.",true)
    i.raidVersion,i.slot=raid,reward.slot
    reward.crafted=craft
    G.set[craft]="Glory"
    table.insert(G.artisan,craft)
end
table.sort(G.artisan)
function G.raidTarget(i) return i.slot and i.slot.raid==i.id end
function G.extraRank() end
function G.power() end
function G.schoolTag() return "" end
G.weaponCrit,G.armorPower={},{}
G.raidHit={[12640]=2,[12651]=0.9,[12936]=1,[13142]=1,[17713]=1,[18323]=1,[19325]=1,[20517]=1,[22150]=1,[22384]=1,[22411]=1.5,[22672]=1,[226871]=0.7,[272408]=1,[272414]=1,[272415]=1,[275736]=1.3,[280010]=0.8,[280020]=0.5,[280908]=1}
G.raidUsage={top={},hyjalCount=4766,hyjalChecked="2026-12-15",hyjal={
    [13952]=25.8,[280022]=25.4,[15806]=7.7,[19321]=45.3,[12602]=31.4,[280063]=5,
    [18323]=35.5,[12651]=18.8,[280020]=17.8,[272437]=68.3,[18466]=44.8,[272440]=10.9,
    [19325]=55.1,[272408]=51.2,[17713]=15.6,[22411]=33.9,[226869]=30.6,[12640]=10.9,
    [275736]=73.9,[22150]=13.1,[19491]=2,[226867]=55.7,[16733]=20,[20517]=7.8,
    [272414]=37.3,[272415]=37,[18495]=5.6,[226872]=19.7,[12895]=19.2,
    [226865]=62.7,[280010]=9.1,[12936]=8.2,[226870]=69.1,[16737]=9,
    [226866]=33.8,[13142]=31.1,[272403]=17.8,[13498]=33.6,[226868]=33.4,
    [226871]=50,[16734]=17.9,
}}
encounter(1853,11070,"Darkmaster Gandling",16731)
encounter(10506,143673,"Kirtonos the Herald",16734)
encounter(10508,7919,"Ras Frostwhisper",13952,18696)
encounter(10363,10115,"General Drakkisath",16730,12602,13098,13142)
encounter(10429,9778,"Warchief Rend Blackhand",16733,12590,12936)
encounter(10899,10222,"Goraluk Anvilcrack",13498,13502)
encounter(10813,10691,"Balnazzar")
encounter(10808,571,"Timmy the Cruel",13400)
encounter(10439,12818,"Ramstein the Gorger",16737,13373)
encounter(10440,10729,"Baron Rivendare",16732,22411)
encounter(10437,nil,"Nerub'enkan",18738)
encounter(10809,nil,"Stonespine",13397)
encounter(9196,11565,"Highlord Omokk")
encounter(9236,9732,"Shadow Hunter Vosh'gajin",12651)
encounter(10584,11583,"Urok Doomhowl",13259)
encounter(9568,8711,"Overlord Wyrmthalak",13162,22321)
encounter(9019,8807,"Emperor Dagran Thaurissan",11684,11815)
encounter(8929,8705,"Princess Moira Bronzebeard",12557)
encounter(11490,11335,"Zevrim Thornhoof",18323)
encounter(11501,nil,"King Gordok",18521)
encounter(247195,140708,"Withermaw",280063)
encounter(253201,142989,"Titanosaur",280010)
encounter(261812,144514,"Thunderhoof",280020)
encounter(262127,144515,"Direhorn Matriarch",280022)
G.runBoss[H],G.runBoss[M],G.runBoss[L],G.runBoss[B]=247195,11490,10808,9568
end
