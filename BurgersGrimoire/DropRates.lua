-- WoWhead Forever item tooltips, 2026-12-15. Each rate belongs to the named source.
-- https://nether.wowhead.com/forever/tooltip/item/{itemID}
-- Omit missing rates and ambiguous sources. Keep token odds on the token itself.
local _,G=...
function G.loadDropRates()
local rates={
    [11623]=25.24, -- Spritecaster Cape / Houndmaster Grebmar
    [11662]=24.85, -- Ban'thok Sash / Ok'thor the Breaker
    [11684]=1.04, -- Ironfoe / Emperor Dagran Thaurissan
    [11748]=21.80, -- Pyric Caduceus / Pyromancer Loregrain
    [11782]=21.95, -- Boreal Mantle / Warder Stilgiss
    [11815]=17.36, -- Hand of Justice / Emperor Dagran Thaurissan
    [11822]=20.71, -- Omnicast Boots / Golem Lord Argelmach
    [11924]=18.96, -- Robes of the Royal Crown / Emperor Dagran Thaurissan
    [12590]=1.62, -- Felstriker / Warchief Rend Blackhand
    [12602]=22.15, -- Draconian Deflector / General Drakkisath
    [12651]=13.90, -- Blackcrow / Shadow Hunter Vosh'gajin
    [12926]=19.24, -- Flaming Band / Pyroguard Emberseer
    [12929]=19.37, -- Emberfury Talisman / Pyroguard Emberseer
    [12930]=34.57, -- Briarwood Reed / Jed Runewatcher
    [12936]=17.70, -- Battleborn Armbraces / Warchief Rend Blackhand
    [13098]=23.21, -- Painweaver Band / General Drakkisath
    [13142]=22.61, -- Brigam Girdle / General Drakkisath
    [13162]=13.75, -- Reiver Claws / Overlord Wyrmthalak
    [13170]=14.75, -- Skyshroud Leggings / Highlord Omokk
    [13185]=30.98, -- Sunderseer Mantle / Crystal Fang
    [13213]=26.00, -- Smolderweb's Eye / Mother Smolderweb
    [13253]=10.35, -- Hands of Power / Quartermaster Zigris
    [13259]=20.12, -- Ribsteel Footguards / Urok Doomhowl
    [13314]=2.05, -- Alanna's Embrace / Ras Frostwhisper
    [13345]=14.65, -- Seal of Rivendare / Baron Rivendare
    [13373]=11.56, -- Band of Flesh / Ramstein the Gorger
    [13374]=10.45, -- Soulstealer Mantle / Ramstein the Gorger
    [13397]=32.44, -- Stoneskin Gargoyle Cape / Stonespine
    [13400]=17.94, -- Vambraces of the Sadist / Timmy the Cruel
    [13498]=21.60, -- Handcrafted Mastersmith Leggings / Goraluk Anvilcrack
    [13502]=20.65, -- Handcrafted Mastersmith Girdle / Goraluk Anvilcrack
    [13937]=1.85, -- Headmaster's Charge / Darkmaster Gandling
    [13938]=12.41, -- Bonecreeper Stylus / Darkmaster Gandling
    [13952]=14.46, -- Iceblade Hacker / Ras Frostwhisper
    [13964]=12.10, -- Witchblade / Darkmaster Gandling
    [14340]=14.25, -- Freezing Lich Robes / Ras Frostwhisper
    [14513]=18.77, -- Pattern: Robe of the Archmage / Firebrand Pyromancer
    [16682]=18.03, -- Magister's Boots / Hearthsinger Forresten
    [16686]=9.52, -- Magister's Crown / Darkmaster Gandling
    [16687]=9.45, -- Magister's Leggings / Baron Rivendare
    [16688]=10.21, -- Magister's Robes / General Drakkisath
    [16689]=17.37, -- Magister's Mantle / Ras Frostwhisper
    [16730]=9.84, -- Breastplate of Valor / General Drakkisath
    [16731]=9.90, -- Helm of Valor / Darkmaster Gandling
    [16732]=9.44, -- Legplates of Valor / Baron Rivendare
    [16733]=18.36, -- Spaulders of Valor / Warchief Rend Blackhand
    [16734]=22.44, -- Boots of Valor / Kirtonos the Herald
    [16737]=15.61, -- Gauntlets of Valor / Ramstein the Gorger
    [17067]=9.68, -- Ancient Cornerstone Grimoire / Onyxia
    [17713]=43.10, -- Blackstone Ring / Princess Theradras
    [17732]=29.54, -- Rotgrip Mantle / Rotgrip
    [18102]=18.01, -- Dragonrider Boots / Warchief Rend Blackhand
    [18307]=17.54, -- Riptide Shoes / Hydrospawn
    [18316]=21.08, -- Obsidian Bauble / Pusillin
    [18323]=19.11, -- Satyr's Bow / Zevrim Thornhoof
    [18353]=23.16, -- Stoneflower Staff / Tendris Warpwood
    [18385]=17.78, -- Robe of Everlasting Night / Immol'thar
    [18396]=19.43, -- Mind Carver / Prince Tortheldrin
    [18521]=22.05, -- Grimy Metal Boots / King Gordok
    [18696]=15.22, -- Intricately Runed Shield / Ras Frostwhisper
    [18727]=14.86, -- Crimson Felt Hat / Magistrate Barthilas
    [18738]=17.09, -- Carapace Spine Crossbow / Nerub'enkan
    [18761]=22.93, -- Oblivion's Touch / Death Knight Darkreaver
    [22231]=15.99, -- Kayser's Boots of Precision / War Master Voone
    [22253]=22.61, -- Tome of the Lost / General Drakkisath
    [22267]=22.71, -- Spellweaver's Turban / General Drakkisath
    [22268]=23.44, -- Draconic Infused Emblem / General Drakkisath
    [22311]=19.32, -- Ironweave Boots / The Beast
    [22321]=15.27, -- Heart of Wyrmthalak / Overlord Wyrmthalak
    [22335]=24.26, -- Lord Valthalak's Staff of Command / Lord Valthalak
    [22339]=24.06, -- Rune Band of Wizardry / Lord Valthalak
    [22403]=17.41, -- Nacreous Shell Necklace / Cannon Master Willey
    [22408]=17.08, -- Ritssyn's Wand of Bad Mojo / Baron Rivendare
    [22411]=17.07, -- Helm of the Executioner / Baron Rivendare
    [22412]=18.17, -- Thuzadin Mantle / Baron Rivendare
    [22433]=12.69, -- Don Mauricio's Band of Domination / Darkmaster Gandling
    [274615]=34.45, -- Heart of the Primeval / Primeval Elemental
    [274647]=31.22, -- Farraki Kris / Sergeant Bly
    [278210]=10.32, -- Moonwake Bands / Bandalar, Summit Guardian
    [278226]=10.25, -- Wand of Forgotten Wails / Old Gloomlurker
    [278304]=18.75, -- Prism of Duality / Anara Chillwind
    [278389]=12.50, -- Wildweave Pants / Tracker Stillwind
    [278539]=7.95, -- Astral Veil / Vaelorian
    [278659]=10.84, -- Webwoven Sash / Khalith the Dreadspinner
    [279028]=46.67, -- Corrupted Pauldrons of the Warden / Kathris
    [279030]=62.22, -- Corrupted Pauldrons of the Harbinger / Kathris
    [279031]=54.38, -- Corrupted Helm of the Warden / Onyxia
    [279033]=58.06, -- Corrupted Helm of the Harbinger / Onyxia
    [279040]=37.50, -- Corrupted Boots of the Warden / Tracker Stillwind
    [279042]=62.50, -- Corrupted Boots of the Harbinger / Tracker Stillwind
    [279047]=3.69, -- Black Court Bindings / Onyxia
    [280010]=49.68, -- Gargantuan Wristguards / Titanosaur
    [280020]=30.38, -- Deep Jungle Rifle / Thunderhoof
    [280022]=31.03, -- Scaleguard Scimitar / Direhorn Matriarch
    [280023]=31.11, -- Nanaya's Control Spire / Nanaya
    [280024]=31.38, -- Legplates of Reinforced Crystal / Nanaya
    [280025]=31.26, -- Leggings of Curation / Nanaya
    [280057]=31.86, -- Robes of Dark Summons / Impaan the Imprisoner
    [280063]=28.90, -- Bloodfur Bulwark / Withermaw
    [280072]=31.18, -- Cowl of Dark Ambition / Unbound Spirit
    [280082]=61.54, -- Staff of Sorrow / Mopes
}
if G.general then
    rates={}
    for id,i in pairs(G.items) do if i.dropRate then rates[id]=i.dropRate end end
end
for id,rate in pairs(rates) do
    local i=G.items[id]
    if i then
        local percent=rate<5 and string.format("%.2f",rate):gsub("0+$",""):gsub("%.$","").."%" or G.percent(rate)
        i.dropLabel="~"..percent.." drop"
    end
end
function G.withDrop(i,text)
    if not i.dropLabel then return text end
    return text.."  •  "..i.dropLabel
end
end
