--[[
Illarion Server

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU Affero General Public License as published by the Free
Software Foundation, either version 3 of the License, or (at your option) any
later version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE.  See the GNU Affero General Public License for more
details.

You should have received a copy of the GNU Affero General Public License along
with this program.  If not, see <http://www.gnu.org/licenses/>.
]]
-- Monster kill flags are stored in quest ID 4200-4220
local common = require("base.common")
local M = {}
M.myMonsterHuntList = {
-- [1] monsterNumber [2] monsterID [3] monsterGroupEnglish [4] monsterGroupGerman [5] QuestID [6] Number of unique mobs in group [7] monsterLoreEnglish [8] monsterLoreGerman [9] monsterNameEN [10] monsterNameDE
{1,1,"Outlaw Human","",4101,5,"","","Human",""},
{2,2,"Outlaw Human","",4101,5,"","","Human Warrior",""},
{3,3,"Outlaw Human","",4101,5,"","","Human Mage",""},
{4,4,"Outlaw Human","",4101,5,"","","Human Necromancer",""},
{5,5,"Outlaw Human","",4101,5,"","","Human Thief",""},
{6,11,"Outlaw Dwarf","",4102,5,"","","Dwarf",""},
{7,12,"Outlaw Dwarf","",4102,5,"","","Dwarven Warrior",""},
{8,13,"Outlaw Dwarf","",4102,5,"","","Dwarven Priest",""},
{9,14,"Outlaw Dwarf","",4102,5,"","","Dwarven Smith",""},
{10,15,"Outlaw Dwarf","",4102,5,"","","Dwarven Hunter",""},
{11,21,"Outlaw Halfling","",4103,5,"","","Halfling",""},
{12,22,"Outlaw Halfling","",4103,5,"","","Halfling Warrior",""},
{13,23,"Outlaw Halfling","",4103,5,"","","Halfling Thief",""},
{14,24,"Outlaw Halfling","",4103,5,"","","Halfling Peasant",""},
{15,25,"Outlaw Halfling","",4103,5,"","","Halfling Hunter",""},
{16,31,"Outlaw Elf","",4104,5,"","","Elf",""},
{17,32,"Outlaw Elf","",4104,5,"","","Elf Warrior",""},
{18,33,"Outlaw Elf","",4104,5,"","","Elf Priest",""},
{19,34,"Outlaw Elf","",4104,5,"","","Elf Mage",""},
{20,35,"Outlaw Elf","",4104,5,"","","Elf Hunter",""},
{21,41,"Outlaw Orc","",4105,5,"","","Orc",""},
{22,42,"Outlaw Orc","",4105,5,"","","Orc Warrior",""},
{23,43,"Outlaw Orc","",4105,5,"","","Orc Thief",""},
{24,44,"Outlaw Orc","",4105,5,"","","Orc Hunter",""},
{25,45,"Outlaw Orc","",4105,5,"","","Orc Shaman",""},
{26,51,"Outlaw Lizardman","",4106,5,"","","Lizard",""},
{27,52,"Outlaw Lizardman","",4106,5,"","","Lizard Temple Warrior",""},
{28,53,"Outlaw Lizardman","",4106,5,"","","Lizard Mage",""},
{29,54,"Outlaw Lizardman","",4106,5,"","","Lizard Priest",""},
{30,55,"Outlaw Lizardman","",4106,5,"","","Lizard Thief",""},
{31,61,"Drow","",4107,6,"","","Drow Archer",""},
{32,62,"Drow","",4107,6,"","","Drow Warrior",""},
{33,63,"Drow","",4107,6,"","","Drow Mage",""},
{34,64,"Drow","",4107,6,"","","Drow Priest",""},
{35,65,"Drow","",4107,6,"","","Drow Leader",""},
{36,66,"Drow","",4107,6,"","","Drow Matriarch",""},
{37,91,"Trolls","",4108,11,"","","Forest Troll",""},
{38,92,"Trolls","",4108,11,"","","Forest Troll Warrior",""},
{39,93,"Trolls","",4108,11,"","","Forest Troll Shaman",""},
{40,94,"Trolls","",4108,11,"","","Forest Troll Hunter",""},
{41,95,"Trolls","",4108,11,"","","Forest Troll Forester",""},
{42,791,"Trolls","",4108,11,"","","Bridge Troll",""},
{43,792,"Trolls","",4108,11,"","","Bridge Troll Shaman",""},
{44,793,"Trolls","",4108,11,"","","Mountain Troll",""},
{45,794,"Trolls","",4108,11,"","","Mountain Troll Shaman",""},
{46,795,"Trolls","",4108,11,"","","Fire Spitter",""},
{47,796,"Trolls","",4108,11,"","","Keeper of Fire",""},
{48,101,"mummy","",4109,14,"English lore placeholder","","Mummy",""},
{49,102,"mummy","",4109,14,"English lore placeholder2","","Embalmed Slave",""},
{50,103,"mummy","",4109,14,"English lore placeholder3","","Embalmed Servant",""},
{51,104,"mummy","",4109,14,"English lore placeholder4","","Poisonous Mummy",""},
{52,105,"mummy","",4109,14,"English lore placeholder5","","Chergas Servant",""},
{53,106,"mummy","",4109,14,"English lore placeholder6","","Worker Mummy",""},
{54,108,"mummy","",4109,14,"English lore placeholder7","","Palace Guard",""},
{55,109,"mummy","",4109,14,"English lore placeholder8","","Forgotten Mummy",""},
{56,110,"mummy","",4109,14,"English lore placeholder9","","Dead King",""},
{57,151,"mummy","",4109,14,"English lore placeholder10","","Rotten Mummy",""},
{58,152,"mummy","",4109,14,"English lore placeholder11","","Smelly Mummy",""},
{59,171,"mummy","",4109,14,"English lore placeholder12","","Mummified Priest",""},
{60,172,"mummy","",4109,14,"English lore placeholder13","","Mummified Temple Servant",""},
{61,173,"mummy","",4109,14,"English lore placeholder14","","Mummified High Priest",""},
{62,111,"Skeletons","",4110,5,"","","Skeleton",""},
{63,112,"Skeletons","",4110,5,"","","Scruffy Skeleton",""},
{64,113,"Skeletons","",4110,5,"","","Armoured Skeleton",""},
{65,114,"Skeletons","",4110,5,"","","Crippled Skeleton",""},
{66,115,"Skeletons","",4110,5,"","","Mystic Skeleton",""},
{67,121,"Beholder","",4111,10,"","","Gazer",""},
{68,122,"Beholder","",4111,10,"","","Googly",""},
{69,123,"Beholder","",4111,10,"","","Eye of Horror",""},
{70,124,"Beholder","",4111,10,"","","Deadly Eye",""},
{71,125,"Beholder","",4111,10,"","","Terror Eye",""},
{72,131,"Beholder","",4111,10,"","","Shadow Eye",""},
{73,132,"Beholder","",4111,10,"","","Eye of Darkness",""},
{74,141,"Beholder","",4111,10,"","","Ghost Eye",""},
{75,142,"Beholder","",4111,10,"","","Unholy Ghost Eye",""},
{76,143,"Beholder","",4111,10,"","","Horrible Ghost Eye",""},
{77,181,"Livestock","",4112,12,"","","Sheep",""},
{78,182,"Livestock","",4112,12,"","","Lamb",""},
{79,371,"Livestock","",4112,12,"","","Cow",""},
{80,372,"Livestock","",4112,12,"","","Bull",""},
{81,241,"Livestock","",4112,12,"","","Pig",""},
{82,242,"Livestock","",4112,12,"","","Boar",""},
{83,243,"Livestock","",4112,12,"","","Young Boar",""},
{84,244,"Livestock","",4112,12,"","","Hog",""},
{85,373,"Livestock","",4112,12,"","","Young Bull",""},
{86,621,"Livestock","",4112,12,"","","Chicken",""},
{87,622,"Livestock","",4112,12,"","","Angry Chicken",""},
{88,623,"Livestock","",4112,12,"","","Crazy Chicken",""},
{89,191,"Spiders","",4113,13,"","","Dread Spider",""},
{90,192,"Spiders","",4113,13,"","","Pit Servant",""},
{91,193,"Spiders","",4113,13,"","","Tarantula",""},
{92,195,"Spiders","",4113,13,"","","Spider Queen",""},
{93,196,"Spiders","",4113,13,"","","Small Spider",""},
{94,211,"Spiders","",4113,13,"","","Fire Spider",""},
{95,221,"Spiders","",4113,13,"","","Gynkese Widow",""},
{96,222,"Spiders","",4113,13,"","","Juvenile Gynk Spider",""},
{97,223,"Spiders","",4113,13,"","","Giant Enforcer Spider",""},
{98,231,"Spiders","",4113,13,"","","King's Fright",""},
{99,232,"Spiders","",4113,13,"","","Shadow Muncher",""},
{100,261,"Spiders","",4113,13,"","","Nightmare Spider",""},
{101,262,"Spiders","",4113,13,"","","Soulpain",""},
{102,201,"Demon Skeletons","",4114,6,"","","Demon Skeleton",""},
{103,117,"Demon Skeletons","",4114,6,"","","Lich",""},
{104,202,"Demon Skeletons","",4114,6,"","","Mystic Demon Skeleton",""},
{105,203,"Demon Skeletons","",4114,6,"","","Unholy Acolyte",""},
{106,204,"Demon Skeletons","",4114,6,"","","Unholy Archmage",""},
{107,206,"Demon Skeletons","",4114,6,"","","Demon Skeleton Servant",""},
{108,271,"Wasps","",4115,5,"","","Wasp",""},
{109,272,"Wasps","",4115,5,"","","Hornet",""},
{110,273,"Wasps","",4115,5,"","","Wasp Queen",""},
{111,274,"Wasps","",4115,5,"","","Wasp Drone",""},
{112,278,"Wasps","",4115,5,"","","Fire Wasp",""},
{113,301,"Golems","",4116,10,"","","Stone Golem",""},
{114,302,"Golems","",4116,10,"","","Son of the Mountains",""},
{115,303,"Golems","",4116,10,"","","Clay Golem",""},
{116,304,"Golems","",4116,10,"","","Lava Golem",""},
{117,305,"Golems","",4116,10,"","","Silver Golem",""},
{118,306,"Golems","",4116,10,"","","Diamond Golem",""},
{119,561,"Golems","",4116,10,"","","Iron Golem",""},
{120,562,"Golems","",4116,10,"","","Steel Golem",""},
{121,563,"Golems","",4116,10,"","","Merinium Golem",""},
{122,564,"Golems","",4116,10,"","","Gold Golem",""},
{123,391,"Wolves","",4117,9,"","","Wolf",""},
{124,392,"Wolves","",4117,9,"","","Welp",""},
{125,393,"Wolves","",4117,9,"","","Young Wolf",""},
{126,394,"Wolves","",4117,9,"","","Giant Wolf",""},
{127,395,"Wolves","",4117,9,"","","Pack Leader",""},
{128,401,"Wolves","",4117,9,"","","Ghost Wolf",""},
{129,402,"Wolves","",4117,9,"","","Lamb Slaughterer",""},
{130,403,"Wolves","",4117,9,"","","Grey Tail",""},
{131,404,"Wolves","",4117,9,"","","Red Wolf",""},
{132,511,"Bears","",4118,6,"","","Grizzly Bear",""},
{133,512,"Bears","",4118,6,"","","Young Grizzly Bear",""},
{134,513,"Bears","",4118,6,"","","Silverback",""},
{135,514,"Bears","",4118,6,"","","Young Silverback",""},
{136,515,"Bears","",4118,6,"","","Black Bear",""},
{137,516,"Bears","",4118,6,"","","Young Black Bear",""},
{138,521,"Raptors","",4119,5,"","","Snapper",""},
{139,522,"Raptors","",4119,5,"","","Terror Beast",""},
{140,523,"Raptors","",4119,5,"","","Scale Beast",""},
{141,524,"Raptors","",4119,5,"","","Fire Raptor",""},
{142,525,"Raptors","",4119,5,"","","Ripper Tooth",""},
{143,531,"Zombies","",4120,10,"","","Walking Dead",""},
{144,532,"Zombies","",4120,10,"","","Limping Zombie",""},
{145,533,"Zombies","",4120,10,"","","Zombie",""},
{146,534,"Zombies","",4120,10,"","","Zombie Giant",""},
{147,535,"Zombies","",4120,10,"","","Bog Body",""},
{148,536,"Zombies","",4120,10,"","","Ragged Bog Body",""},
{149,537,"Zombies","",4120,10,"","","Poltergeist",""},
{150,538,"Zombies","",4120,10,"","","Horrible Poltergeist",""},
{151,539,"Zombies","",4120,10,"","","Coffin Guard",""},
{152,540,"Zombies","",4120,10,"","","Undead Warlock",""},
{153,551,"Imps","",4121,9,"","","Imp",""},
{154,552,"Imps","",4121,9,"","","Satyr",""},
{155,553,"Imps","",4121,9,"","","Cursed Imp",""},
{156,891,"Imps","",4121,9,"","","Fire Imp",""},
{157,892,"Imps","",4121,9,"","","Cursed Fire Imp",""},
{158,893,"Imps","",4121,9,"","","Mystic Fire Imp",""},
{159,901,"Imps","",4121,9,"","","Shadow Wimp",""},
{160,902,"Imps","",4121,9,"","","Shadow Imp",""},
{161,903,"Imps","",4121,9,"","","Shadow Dancer",""},
{162,571,"Ratmen","",4122,8,"","","Snuffler",""},
{163,572,"Ratmen","",4122,8,"","","Baiter",""},
{164,573,"Ratmen","",4122,8,"","","Sewer Rat",""},
{165,574,"Ratmen","",4122,8,"","","Giant Sewer Rat",""},
{166,575,"Ratmen","",4122,8,"","","Contaminated Ratchild",""},
{167,576,"Ratmen","",4122,8,"","","Contaminated Ratman",""},
{168,577,"Ratmen","",4122,8,"","","Crazy Rat Alchemist",""},
{169,578,"Ratmen","",4122,8,"","","Rat Priest",""},
{170,581,"Dogs","",4123,8,"","","Dog",""},
{171,582,"Dogs","",4123,8,"","","Vicious Dog",""},
{172,583,"Dogs","",4123,8,"","","Watchdog",""},
{173,951,"Dogs","",4123,8,"","","Attack Dog",""},
{174,952,"Dogs","",4123,8,"","","Hound",""},
{175,953,"Dogs","",4123,8,"","","Young Hound",""},
{176,954,"Dogs","",4123,8,"","","Orc Hound",""},
{177,955,"Dogs","",4123,8,"","","Young Orc Hound",""},
{178,981,"Beetles","",4124,7,"","","Corpse Eater",""},
{179,982,"Beetles","",4124,7,"","","Copperling",""},
{180,983,"Beetles","",4124,7,"","","Grave Reaper",""},
{181,984,"Beetles","",4124,7,"","","Bone Scraper",""},
{182,592,"Beetles","",4124,7,"","","Hunter Beetle",""},
{183,593,"Beetles","",4124,7,"","","Scarab",""},
{184,594,"Beetles","",4124,7,"","","Coffin Crawler",""},
{185,601,"Foxes","",4125,6,"","","Fox Cub",""},
{186,602,"Foxes","",4125,6,"","","Redfox",""},
{187,603,"Foxes","",4125,6,"","","Fox Mother",""},
{188,604,"Foxes","",4125,6,"","","Fire Ridge",""},
{189,605,"Foxes","",4125,6,"","","Grey Fox",""},
{190,606,"Foxes","",4125,6,"","","Young Grey Fox",""},
{191,611,"Slime","",4126,13,"","","Stinky Slime",""},
{192,612,"Slime","",4126,13,"","","Slimey Slime",""},
{193,613,"Slime","",4126,13,"","","Mouldy Slime",""},
{194,614,"Slime","",4126,13,"","","Cauterising Slime",""},
{195,1031,"Slime","",4126,13,"","","Blood Slime",""},
{196,1032,"Slime","",4126,13,"","","Wandering Pool of Blood",""},
{197,1033,"Slime","",4126,13,"","","Wandering Demon Blood",""},
{198,1041,"Slime","",4126,13,"","","Wandering Garbage",""},
{199,1042,"Slime","",4126,13,"",""," Wandering Sewage",""},
{200,1043,"Slime","",4126,13,"","","Corpse Bile",""},
{201,1051,"Slime","",4126,13,"","","Ectoplasm",""},
{202,1052,"Slime","",4126,13,"","","Malicious Ectoplasm",""},
{203,1053,"Slime","",4126,13,"","","Doomed Ectoplasm",""},
{204,631,"Undead Dragons","",4127,7,"","","Bone Dragon",""},
{205,632,"Undead Dragons","",4127,7,"","","Black Dragon Skeleton",""},
{206,633,"Undead Dragons","",4127,7,"","","Undead Fire Dragon",""},
{207,634,"Undead Dragons","",4127,7,"","","Nightmare Dragon",""},
{208,635,"Undead Dragons","",4127,7,"","","Undead Swamp Dragon",""},
{209,636,"Undead Dragons","",4127,7,"","","Shiny Death Dragon",""},
{210,637,"Undead Dragons","",4127,7,"","","Golden Bone Dragon",""},
{211,741,"Phantom Skeletons","",4128,4,"","","Phantom Skeleton",""},
{212,742,"Phantom Skeletons","",4128,4,"","","Bone Schemes",""},
{213,743,"Phantom Skeletons","",4128,4,"","","Bone Ghost",""},
{214,744,"Phantom Skeletons","",4128,4,"","","Phantom Archer",""},
{215,751,"Grave Guards","",4129,4,"","","Grave Guard",""},
{216,752,"Grave Guards","",4129,4,"","","Mystic Grave Guard",""},
{217,753,"Grave Guards","",4129,4,"","","Grave Guard Archer",""},
{218,754,"Grave Guards","",4129,4,"","","Ancient Grave Guard",""},
{219,761,"Swamp Horrors","",4130,4,"","","Armoured Swamp Horror",""},
{220,762,"Swamp Horrors","",4130,4,"","","Crippled Swamp Horror",""},
{221,763,"Swamp Horrors","",4130,4,"","","Scruffy Swamp Horror",""},
{222,764,"Swamp Horrors","",4130,4,"","","Mystic Swamp Horror",""},
{223,782,"Golden Skeletons","",4131,3,"","","Golden Legionnaire",""},
{224,783,"Golden Skeletons","",4131,3,"","","Golden Magus",""},
{225,784,"Golden Skeletons","",4131,3,"","","Golden Archer",""},
{226,541,"Hellhounds","",4132,15,"","","Crippled Demon Beast",""},
{227,542,"Hellhounds","",4132,15,"","","Demon Beast",""},
{228,543,"Hellhounds","",4132,15,"","","Giant Demon Beast",""},
{229,851,"Hellhounds","",4132,15,"","","Shadow Runner",""},
{230,852,"Hellhounds","",4132,15,"","","Giant Demon Beast",""},
{231,853,"Hellhounds","",4132,15,"","","Shadow Runner",""},
{232,861,"Hellhounds","",4132,15,"","","Shadow Fright",""},
{233,862,"Hellhounds","",4132,15,"","","Giant Shadow Runner",""},
{234,863,"Hellhounds","",4132,15,"","","Crippled Ghost Beast",""},
{235,871,"Hellhounds","",4132,15,"","","Ghost Beast",""},
{236,872,"Hellhounds","",4132,15,"","","Giant Ghost Beast",""},
{237,873,"Hellhounds","",4132,15,"","","Crippled Swamp Beast",""},
{238,881,"Hellhounds","",4132,15,"","","Swamp Beast",""},
{239,882,"Hellhounds","",4132,15,"","","Giant Swamp Beast",""},
{240,883,"Hellhounds","",4132,15,"","","Blood Hunter",""},
{241,1111,"Rats","",4133,6,"","","Rat",""},
{242,1112,"Rats","",4133,6,"","","Small Rat",""},
{243,1113,"Rats","",4133,6,"","","Aggressive Rat",""},
{244,1114,"Rats","",4133,6,"","","Muskrat",""},
{245,1115,"Rats","",4133,6,"","","Plague Rat",""},
{246,1116,"Rats","",4133,6,"","","Sewer Rat",""},
{247,1121,"Dragons","",4134,3,"","","Night Dragon",""},
{248,1122,"Dragons","",4134,3,"","","Shadow Dragon",""},
{249,1123,"Dragons","",4134,3,"","","Dragon of Death",""},
{250,1131,"Wildlife","",4135,11,"","","Rabbit",""},
{251,1132,"Wildlife","",4135,11,"","","Hare",""},
{252,1133,"Wildlife","",4135,11,"","","Forest Rabbit",""},
{253,1134,"Wildlife","",4135,11,"","","Forest Hare",""},
{254,1135,"Wildlife","",4135,11,"","","Desert Rabbit",""},
{255,1136,"Wildlife","",4135,11,"","","Desert Hare",""},
{256,1161,"Wildlife","",4135,11,"","","Red Deer",""},
{257,1162,"Wildlife","",4135,11,"","","White Tail Deer",""},
{258,1163,"Wildlife","",4135,11,"","","Mule Deer",""},
{259,1164,"Wildlife","",4135,11,"","","Eld's Deer",""},
{260,1165,"Wildlife","",4135,11,"","","Fallow Deer",""},
{261,1171,"Ettins","",4136,5,"","","Ettin",""},
{262,1172,"Ettins","",4136,5,"","","Deformed Ettin",""},
{263,1173,"Ettins","",4136,5,"","","Ettin Sorcerer",""},
{264,1174,"Ettins","",4136,5,"","","Ettin Cannibal",""},
{265,1175,"Ettins","",4136,5,"","","Evil Crazed Ettin",""},
{266,1151,"Fairies","",4137,5,"","","Fairy",""},
{267,1152,"Fairies","",4137,5,"","","Blood Fairy",""},
{268,1153,"Fairies","",4137,5,"","","Mystical Fairy",""},
{269,1154,"Fairies","",4137,5,"","","Elemental Fairy",""},
{270,1155,"Fairies","",4137,5,"","","Trickster Fairy",""},
{271,1141,"Akaltut","",4138,1,"","","Enraged Akaltut",""},
{272,6,"Friendly sentients","",4139,6,"","","Friendly Human",""},
{273,16,"Friendly sentients","",4139,6,"","","Friendly Dwarf",""},
{274,26,"Friendly sentients","",4139,6,"","","Friendly Halfling",""},
{275,36,"Friendly sentients","",4139,6,"","","Friendly Elf",""},
{276,46,"Friendly sentients","",4139,6,"","","Friendly Orc",""},
{277,56,"Friendly sentients","",4139,6,"","","Friendly Lizard",""},
{278,107,"Creatures of Madness","",4140,2,"","","Mummy of Madness",""},
{279,638,"Creatures of Madness","",4140,2,"","","Black Dragon Skeleton of Madness",""}
}
function M.getMonsterNameEN(monsterNumber)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monsterNumber)==M.myMonsterHuntList[i][1] then
            return M.myMonsterHuntList[i][9]
        end
    end
end
function M.getMonsterNameDE(monsterNumber)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monsterNumber)==M.myMonsterHuntList[i][1] then
            return M.myMonsterHuntList[i][10]
        end
    end
end
function M.getLoreEN(monsterNumber)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monsterNumber)==M.myMonsterHuntList[i][1] then
            return M.myMonsterHuntList[i][7]
        end
    end
end
function M.getLoreDE(monsterNumber)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monsterNumber)==M.myMonsterHuntList[i][1] then
            return M.myMonsterHuntList[i][8]
        end
    end
end
function M.getMonsterNumber(monster)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monster:getMonsterType())==M.myMonsterHuntList[i][2] then
            return M.myMonsterHuntList[i][1]
        end
    end
end
function M.getMonsterGroupEN(monster)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monster:getMonsterType())==M.myMonsterHuntList[i][2] then
            return M.myMonsterHuntList[i][3]
        end
    end
end
function M.getMonsterGroupDE(monster)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monster:getMonsterType())==M.myMonsterHuntList[i][2] then
            return M.myMonsterHuntList[i][4]
        end
    end
end
function M.getQuestID(monster)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monster:getMonsterType())==M.myMonsterHuntList[i][2] then
            return M.myMonsterHuntList[i][5]
        end
    end
end
function M.getFinalQuestID(monster)
    for i = 1, #M.myMonsterHuntList do
        if tonumber(monster:getMonsterType())==M.myMonsterHuntList[i][2] then
            return M.myMonsterHuntList[i][6]
        end
    end
end
function M.monsterToQuestprogress(monsterNumber)
    if monsterNumber < 2^31 then
        return monsterNumber
    else
        return 2^31- 1 - monsterNumber
    end
end

function M.QuestprogressToMonsters(qpg)
    if qpg<0 then
        return 2^31-1-qpg
    else
        return qpg
    end
end
function M.CheckMonster(Char,monsterNumber)
    local retVal=false;
    local monsterBase=4200+math.floor((monsterNumber-1)/32);  -- Monster 0 to 31 -> 0, 32-.. ->2 etc.
    local monsterBaseOffset=math.fmod(monsterNumber-1,32);  -- MonsterNr inside range
    local HasMonsters=M.QuestprogressToMonsters(Char:getQuestProgress(monsterBase));
    if bit32.btest(bit32.lshift(1, monsterBaseOffset), HasMonsters) then
        retVal=true;
    end
    return retVal;
end
function M.WriteMonster(Char,monsterNumber)
    local monsterBase=4200+math.floor((monsterNumber-1)/32);  -- Monster 0 to 31 -> 0, 32-.. ->2 etc.
    local monsterBaseOffset=math.fmod(monsterNumber-1,32);  -- MonsterNr inside range
    local currentMonsters=M.QuestprogressToMonsters(Char:getQuestProgress(monsterBase));
    Char:setQuestProgress(monsterBase,M.monsterToQuestprogress(bit32.bor(2^monsterBaseOffset,currentMonsters)));
end


function M.flagMonster(player, monster)
    local displayText
    local monsterdata = M.getMonsterNumber(monster)
    local monsterGroupNameEN = M.getMonsterGroupEN(monster)
    local monsterGroupNameDE = M.getMonsterGroupDE(monster)
    local questID = M.getQuestID(monster)
    local finalQuestID = M.getFinalQuestID(monster)
    if tonumber(monsterdata) then
        if not M.CheckMonster(player,monsterdata) then
            M.WriteMonster(player,tonumber(monsterdata));
            if player:getQuestProgress(tonumber(questID)) == tonumber(finalQuestID) then
                displayText = common.GetNLS( player,
                ""..monsterGroupNameDE.."",
                "[Inform] You've killed all "..monsterGroupNameEN..". \z
                 New lore has been added to your journal at the Explorer's Guild.\z
                 \n[New Quest] See quest log for more details.")
            else
                displayText = common.GetNLS( player,
                ""..monsterGroupNameDE.."",
                "[Inform] You killed a "..monsterGroupNameEN.." you have not killed before. \z
                 New lore has been added to your journal at the Explorer's Guild.")
            end
            player:inform(displayText);
            player:setQuestProgress(tonumber(questID),player:getQuestProgress(tonumber(questID))+1);
        end
    end
end

return M