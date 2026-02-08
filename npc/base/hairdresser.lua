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

local M = {}

--[[Quest ID's
31,Target hairstyle
32,Natural hairstyle
33,Natural beardstyle
34,Natural haircolour
226,Time new hair colour disappear
227,Time new hair style disappear
228,Time new beard style disappear
229,Cooldown new or trimmed cut visible
230,Cooldown polished comb for lizards
]]

local globalvar = require("base.globalvar")
local money = require("base.money")
local common = require("base.common")
local hair = require("base.hair")

local chairPos = position(715,309,0)
local timeTrimVisible = 72 -- 6 h (5min cycles)
local timeCutVisible = 72 -- 6 h (5min cycles)
local timePolishVisible = 72 -- 6 h (5min cycles)
local silver = 100
local gold = 100 * silver
local priceTrim = 10 * silver
local pricePolish = 10 * silver
local priceCut = 2 * gold
local priceDyeShort = 1 * gold
local priceDyeLong = 4 * gold
local igMonth = 8 * 86400
local timeWashOutShort = 2 * igMonth
local timeWashOutLong = 7 * igMonth
local timeBeardRevert = 8 * igMonth
local timeHairRevert = 8 * igMonth

local function userIsWearingAHelmetOrHat(user, npc)
    local helmItem = user:getItemAt(1)
    if helmItem.id == 0 then
        return false
    else
        common.TalkNLS(npc,Character.say,
        "GERMAN TRANSLATION",
        "SUITABLE MESSAGE ABOUT REMOVING HELMET/HATS HERE")
        return true
    end
end

local function isUserOnChair(user, npc)

    if chairPos ~= user.pos then
        common.TalkNLS(npc,Character.say,
        "GERMAN TRANSLATION",
        "Please take a seat on the stool if you want me to work my magic on you.")
        return false
    end
    return true
end

local function aShapeshifterPotionIsActive(user)
    if user.effects:find(329) then
        user:inform(
            "[Info] Solange ein Verwandlungstrank wirkt kann die Friseuse nichts tun.",
            "[Info] The hairdresser can not do anything as long as a transformation potion is active.")
    end
end

local function passesRaceCheck(user, npc)
    local race = user:getRace()
    local permittedRaces = {
    globalvar.raceHUMAN,
    globalvar.raceDWARF,
    globalvar.raceHALFLING,
    globalvar.raceELF,
    globalvar.raceORC,
    globalvar.raceLIZARD}


    if not common.isInList(race,permittedRaces)then
        common.TalkNLS(npc,Character.say,
        "GERMAN TRANSLATION",
        "I'm not trained to serve your... kind.")
        return false
    end

    return true
end


local function passesAllChecks(user, npc)
    if userIsWearingAHelmetOrHat(user, npc) then
        return false
    end
    if not isUserOnChair(user, npc) then
        return false
    end
    if aShapeshifterPotionIsActive(user) then
        return false
    end
    if not passesRaceCheck(user, npc) then
        return false
    end

    return true
end

local function performService(user, quests, hairType, beard, theColour)

    for _, quest in pairs(quests) do
        user:setQuestProgress(quest.quest, quest.progress)
    end

    if hairType then
        user:setHair(hairType)
    end
    if theColour then
        user:setHairColour(theColour)
    end
    if beard then
        user:setBeard(beard)
    end
end

local function pay(user, npc, price, quests, emotes, informs, hairType, beard, theColour)
    local germanMoney, englishMoney = money.MoneyToString(price)

    if not money.CharHasMoney(user, price) then --not enough money!
        common.TalkNLS(npc,Character.say,
            "GERMAN TRANSLATION "..germanMoney..".",
            "You can't afford that. You'll need "..englishMoney..".")
        return
    end

    if not passesAllChecks(user, npc) then --in case the character changed anything after initiating the dialogue
        return
    end

    money.TakeMoneyFromChar(user, price)
    performService(user, quests, hairType, beard, theColour)
    common.TalkNLS(npc, Character.say, emotes.german, emotes.english)
    user:inform(informs.german, informs.english)
    common.TalkNLS(npc,Character.say,
        "GERMAN TRANSLATION",
        "Thank you for you patronage. Is there anything else I can do for you?")
end

local function colorRgbFromQuest(hairColor)
    local r = math.floor(hairColor/1000000)
    local g = math.floor((hairColor - r*1000000)/1000)
    local b = math.floor(hairColor - r*1000000 - g*1000)
    return r, g, b
end

local function colorQuestDataFromRgb(r,g,b)
    local questData = r*1000000 + g*1000 + b
    return questData
end

local function getHairColourFromList(user, npc, listId, timeWashOut, price)
    local currentTime = common.GetCurrentTimestamp()
    local r = hair.hairColorSimple[listId].r
    local g = hair.hairColorSimple[listId].g
    local b = hair.hairColorSimple[listId].b
    local theColour = colour(r, g, b)
    local germanMoney, englishMoney = money.MoneyToString(price)
    local quests = {
        { quest = 31, progress = colorQuestDataFromRgb(r,g,b)},
        { quest = 226, progress = currentTime + timeWashOut}
    }
    local informs = {}
    local emotes = {}
    emotes.german = "#me GERMAN HERE"
    emotes.english = "#me washes the hair, then applies some hair dye with great expertise."
    informs.german = "GERMAN HERE"..germanMoney.."."
    informs.english = "You have gotten your hair dyed, paying a total of "..englishMoney.."."

    pay(user, npc, price, quests, emotes, informs, false, false, theColour)
end

local function originalhairBack(user, npc)
    local hairColor = user:getQuestProgress(34)
    local r, g, b = colorRgbFromQuest(hairColor)
    local theColour = colour(r, g, b)
    local quests = {
        { quest = 226, progress = 0}
    }
    local informs = {}
    local emotes = {}
    local germanMoneyShort, englishMoneyShort = money.MoneyToString(priceDyeShort)
    emotes.german = "#me wäscht die Haare und entfernt die Reste der Haarfarbe."
    emotes.english = "#me washes the hair and removes the residual hair colouring."
    informs.german = "Du hast wieder deine ursprüngliche Haarfarbe und bezahlst"..germanMoneyShort.."."
    informs.english = "You have got your natural hair colour back and paid"..englishMoneyShort.."."

    pay(user, npc, priceDyeShort, quests, emotes, informs, false, false, theColour)

end

local function hairColoringSelector(user,npc,colorStart,dyeDuration,newColorId)
    local priceDye
    local textActionDe
    local textActionEn
    local timeWashOut
    local optionList = {}
    local selectedOption
    local dialogTitleText
    local dialogAddText

    if dyeDuration == 1 then
        priceDye = priceDyeShort
        textActionDe = "kurzer"
        textActionEn = "short"
        timeWashOut = timeWashOutShort
    else
        priceDye = priceDyeLong
        textActionDe = "langer"
        textActionEn = "long"
        timeWashOut = timeWashOutLong
    end
    local germanMoney, englishMoney = money.MoneyToString(priceDye)

    local callback = function(dialog)

        if (not dialog:getSuccess()) then
            return
        end

        local selected = dialog:getSelectedIndex()
        selectedOption = optionList[selected+1]
        newColorId = selectedOption-10
        getHairColourFromList(user, npc, newColorId, timeWashOut, priceDye)
    end

    dialogTitleText = common.GetNLS(user,"Friseur","Hair dresser")
    dialogAddText = common.GetNLS(user,
        "Bitte wähle aus, welche Farbe du haben möchtest.",
        "Please select what hair colour you wish to have.")


    dialogAddText = dialogAddText .. common.GetNLS(user,
                                                "\nFärben für " .. textActionDe .. " Wirkung kostet" .. germanMoney ..".",
                                                "\nDying with a " .. textActionEn .. " duration costs you" .. englishMoney ..".")
    local dialog = SelectionDialog(dialogTitleText, dialogAddText, callback)
    dialog:setCloseOnMove()
    optionList = {}
    local hairColour = user:getHairColour()
    local hairColourData = colorQuestDataFromRgb(hairColour.red, hairColour.green, hairColour.blue)
    local hairColourNewData
    for i, hairColorSimpleRow in pairs(hair.hairColorSimple) do
        hairColourNewData = colorQuestDataFromRgb(hairColorSimpleRow.r,hairColorSimpleRow.g,hairColorSimpleRow.b)
        if hairColourNewData ~= hairColourData then
            dialog:addOption(0, common.GetNLS(user,hairColorSimpleRow.nameDe,hairColorSimpleRow.nameEn))
            table.insert (optionList,10+i)
        end
    end
    user:requestSelectionDialog(dialog)
end

local function saveNaturalStyle(user)
    if user:getQuestProgress(32) == 0 and user:getQuestProgress(33) == 0 and user:getQuestProgress(34) == 0 then -- no natural hair color saved yet
        user:setQuestProgress(32,user:getHair())
        user:setQuestProgress(33,user:getBeard())
        local hairColour = user:getHairColour()
        local hairColourData = colorQuestDataFromRgb(hairColour.red, hairColour.green, hairColour.blue)
        user:setQuestProgress(34,hairColourData)
    end
end

local function hairdye(user, npc)
    saveNaturalStyle(user)

    local germanMoneyShort, englishMoneyShort = money.MoneyToString(priceDyeShort)
    local germanMoneyLong, englishMoneyLong = money.MoneyToString(priceDyeLong)

    local callback = function(dialog)
        if (not dialog:getSuccess()) then
            return
        end
        local selected = dialog:getSelectedIndex()+1

        if selected == 1 then
            hairColoringSelector(user,npc,user:getHairColour(),1,0)
        elseif selected == 2 then
            hairColoringSelector(user,npc,user:getHairColour(),0,0)
        elseif selected == 3 then
            originalhairBack(user, npc)
        end
    end

    local dialog = SelectionDialog(common.GetNLS(user,"Friseur","Hair dresser"),
                                   common.GetNLS(user,
                                                "Bitte wähle aus, welche Farbe du haben möchtest." ..
                                                "\nKurz haltende Farbe (2 Monate):" .. germanMoneyShort ..
                                                "\nLang haltende Haarfarbe (7 Monate):" .. germanMoneyLong ..
                                                "\nZurück zur natürliche Farbe:" .. germanMoneyShort,
                                                "Please select what hair colour you wish to have." ..
                                                "\nShort term colour (2 month):" .. englishMoneyShort ..
                                                "\nLong term colour (7 month):" .. englishMoneyLong) ..
                                                "\nBack to natural colour:" .. englishMoneyShort, callback)
    dialog:setCloseOnMove()
    dialog:addOption(0, common.GetNLS(user,"Kurzzeit Haarfarbe", "Short lasting hair colour"))
    dialog:addOption(0, common.GetNLS(user,"Lang haltende Haarfarbe", "Long lasting hair colour"))
    local hairColour = user:getHairColour()
    local hairColourData = colorQuestDataFromRgb(hairColour.red, hairColour.green, hairColour.blue)
    if hairColourData ~= user:getQuestProgress(34) then
        dialog:addOption(0, common.GetNLS(user,"Natürliche Haarfarbe", "Natural hair colour"))
    end
    user:requestSelectionDialog(dialog)
end

local function selectHaircut(user,npc)
    local currentTime = common.GetCurrentTimestamp()
    local race = user:getRace()
    local gender = user:increaseAttrib("sex", 0)
    local hairTable = hair.hairStyles[race][gender]
    local currentHair
    local optionList = {}
    local selectedOption
    local dialogTitleText
    local dialogAddText
    local hairStyleStart = user:getHair()
    local germanMoneyCut, englishMoneyCut = money.MoneyToString(priceCut)

    local callback = function(dialog)
        if not dialog:getSuccess() then
            return
        end
        local selected = dialog:getSelectedIndex()+1
        selectedOption = optionList[selected]
        local hairStyle = selectedOption-10
        local quests = {
            {quest = 227, progress = currentTime + timeHairRevert},
            {quest = 229, progress = timeCutVisible}
        }
        local emotes = {}
        local informs = {}
        if hairStyleStart == 0 then
            emotes.english = "#me brings out a salve, rubbing it over the bald head. Et voila, new hair grows."
            emotes.german = "GERMAN HERE"
            informs.english = "Who would have thought you could grow hair like that? Those "..englishMoneyCut.." were surely worth it."
            informs.german = ""
        else
            emotes.english = "#me brings out a pair of scissors, her skilled hands moving swiftly across the hair."
            emotes.german = "#me GERMAN HERE"
            informs.english = "Your head feels a lot lighter after that haircut. Those "..englishMoneyCut.." were surely worth it."
            informs.german = ""
        end

        pay(user, npc, priceCut, quests, emotes, informs, hairStyle)
    end

    dialogTitleText = common.GetNLS(user,"Friseur","Hair dresser")
    dialogAddText = common.GetNLS(user, "Bitte wähle aus, welche Frisur du haben möchtest.", "Please choose the hairstyle you want.")

    dialogAddText = dialogAddText .. common.GetNLS(user,
                                                "\nNeue Frisur:" .. germanMoneyCut,
                                                "\nNew hair style:" .. englishMoneyCut)
    local dialog = SelectionDialog(dialogTitleText, dialogAddText, callback)
    dialog:setCloseOnMove()
    currentHair = user:getHair()


    for i, _ in pairs(hairTable) do
        if i ~= currentHair and i ~= hairStyleStart then
            dialog:addOption(0, common.GetNLS(user, hairTable[i].nameDe, hairTable[i].nameEn))
            table.insert(optionList,10+i)
        end
    end
    user:requestSelectionDialog(dialog)
end

local function trimHair(user,npc)
    local hairStyleStart = user:getHair()
    local quests = { {quest = 229, progress = timeTrimVisible}}
    local emotes = {}
    local informs = {}

    local germanMoneyTrim, englishMoneyTrim = money.MoneyToString(priceTrim)

    if hairStyleStart == 0 then
        emotes.german = "#me poliert die Glatze mit weichen, gutriechenden Tüchern."
        emotes.english = "#me polishes the bald head using a soft, scented cloth."
        informs.english = "Your head is sparkling and feels smooth like a baby's butt. Those "..englishMoneyTrim.." were surely worth it."
        informs.german = ""..germanMoneyTrim
    else
        emotes.german = "#me stutzt und kämmt die Haare mit geübten Griffen."
        emotes.english = "#me's skilled hands trim and comb the hair."
        informs.english = "Your head feels a lot lighter after your hair was freshened up with a trim. Those "..englishMoneyTrim.." were surely worth it."
        informs.german = ""..germanMoneyTrim
    end

    pay(user, npc, priceTrim, quests, emotes, informs)
end

local function polish(user, npc)
    local quests = {{quest = 230, progress = timePolishVisible}}
    local emotes = {}
    local informs = {}
    emotes.english = "#me polishes the comb using a soft, scented cloth."
    emotes.german = "#me poliert den Kamm mit weichen, gutriechenden Tüchern."
    informs.english = "What's that? That's your sparkling comb! Time to show off to all the other lizardmen."
    informs.german = "GERMAN HERE"

    pay(user, npc, pricePolish, quests, emotes, informs)
end

local function trim(user,npc)
    local quests = {{quest = 229, progress = timeTrimVisible}}
    local emotes = {}
    local informs = {}
    informs.english = "You never knew your beard could look so masculine, so handsome! Looking in the mirror, you almost find yourself falling in love with yourself!"
    informs.german = "GERMAN HERE"
    emotes.german = "#me GERMAN HERE"
    emotes.english = "#me carefully cuts the beard back into its proper shape, giving it a neat looking trim."

    pay(user, npc, priceTrim, quests, emotes, informs)
end

local function shave(user, npc)
    local currentTime = common.GetCurrentTimestamp()
    local race = user:getRace()
    local beardTable = hair.beardStyles[race]
    local currentBeard
    local optionList = {}
    local selectedOption
    local dialogTitleText
    local dialogAddText
    local beardStyleStart = user:getBeard()
    local germanMoneyCut, englishMoneyCut = money.MoneyToString(priceCut)

    local callback = function(dialog)
        if (not dialog:getSuccess()) then
            return
        end
        local selected = dialog:getSelectedIndex()
        selectedOption = optionList[selected+1]
        local quests = {
            {quest = 228, progress = currentTime + timeBeardRevert},
            {quest = 229, progress = timeCutVisible}}
        local beard = selectedOption-10
        local emotes = {}
        if beard == 0 then
            emotes.german = "GERMAN HERE"
            emotes.english = "#me brings out a razor and some kind of foam, shaving off the beard with chilling efficiency."
        else
            emotes.german = "GERMAN HERE"
            emotes.english = "#me carefully trims the beard into the desired shape using a razor."
        end
        local informs = {}

        informs.english = "After a shave, you feel like a new man. Those "..englishMoneyCut.." were surely worth it."
        informs.german = ""

        pay(user, npc, priceCut, quests, emotes, informs, false, beard)
    end

    dialogTitleText = common.GetNLS(user,"Friseur","Hair dresser")
    dialogAddText = common.GetNLS(user,
        "Bitte wähle aus, welche Rasur du haben möchtest.",
        "Please select what beard style you wish to have.")

    dialogAddText = dialogAddText..common.GetNLS(user,
        "\nNeue Rasur:"..germanMoneyCut,
        "\nNew beard style:"..englishMoneyCut)

    local dialog = SelectionDialog(dialogTitleText, dialogAddText, callback)
    dialog:setCloseOnMove()
    currentBeard = user:getBeard()

    for i, _ in pairs(beardTable) do
        if i ~= currentBeard and i ~= beardStyleStart then
            dialog:addOption(0, common.GetNLS(user, beardTable[i].nameDe, beardTable[i].nameEn))
            table.insert(optionList,10+i)
        end
    end
    user:requestSelectionDialog(dialog)
end

local function selectService(user, npc)

    saveNaturalStyle(user)
    local race = user:getRace()
    local gender = user:increaseAttrib("sex", 0)
    local male = gender == 0

    local isLizard = race == globalvar.raceLIZARD
    local isDwarf = race == globalvar.raceDWARF
    local isHuman = race == globalvar.raceHUMAN


    local callback = function(dialog)
        if not dialog:getSuccess() then
            return
        end

        local index = dialog:getSelectedIndex()+1

        if isLizard then
            if index == 1 then
                polish(user, npc)
            end
        else
            if index == 1 then
                selectHaircut(user, npc)
            elseif index == 2 then
                hairdye(user, npc)
            elseif index == 3 then
                trimHair(user, npc)
            elseif male then
                if index == 4 then
                    trim(user, npc)
                elseif isDwarf or isHuman then
                    shave(user, npc)
                end
            end
        end
    end
    local germanMoneyTrim, englishMoneyTrim = money.MoneyToString(priceTrim)
    local germanMoneyPolish, englishMoneyPolish = money.MoneyToString(pricePolish)

    local dialog = SelectionDialog(
        common.GetNLS(user, "GERMAN TRANSLATION", "Hairdresser"),
        common.GetNLS(user, "GERMAN TRANSLATION", "Select the service you want Erza to perform."),
        callback)
    dialog:setCloseOnMove()
    if isLizard then
        dialog:addOption(0, common.GetNLS(user, "GERMAN HERE"..germanMoneyPolish, "Polish Comb ["..englishMoneyPolish).."]")
    else
        dialog:addOption(0, common.GetNLS(user, "GERMAN HERE", "Cut hair"))
        dialog:addOption(0, common.GetNLS(user, "GERMAN HERE", "Dye hair"))
        dialog:addOption(0, common.GetNLS(user, "GERMAN HERE"..germanMoneyTrim, "Trim hair ["..englishMoneyTrim).."]")
        if male then
            dialog:addOption(0, common.GetNLS(user, "GERMAN HERE"..germanMoneyTrim, "Trim beard ["..englishMoneyTrim).."]")
            if isDwarf or isHuman then
                dialog:addOption(0, common.GetNLS(user, "GERMAN HERE", "Shave beard"))
            end
        end
    end
    user:requestSelectionDialog(dialog)
end

function M.initiateService(user, npc)

    if not passesAllChecks(user, npc) then
        return
    end

    selectService(user, npc)
end

local function addTextToInform(theInform, english, german, isGerman, readyToSend)

    if theInform ~= "" and not readyToSend then
        theInform = theInform.." "
    end

    if isGerman then
        if not readyToSend then
            theInform = theInform..german
        else
            theInform = german.." "..theInform
        end
    else
        if not readyToSend then
            theInform = theInform..english
        else
            theInform = english.." "..theInform
        end
    end

    return theInform
end

function M.hairOnLogin(user)
    local currentTime = common.GetCurrentTimestamp()
    saveNaturalStyle(user)

    local isGerman = user:getPlayerLanguage() == Player.german

    local daysRemaining

    local theInform = ""

    local hairStyleTimeStamp = user:getQuestProgress(227)
    if hairStyleTimeStamp > 0 then
        if hairStyleTimeStamp <= currentTime then
            user:setQuestProgress(227,0)
            local targetHair = user:getQuestProgress(32)
            user:setHair(targetHair)
            local german = "GERMAN TRANSLATION"
            local english = "Over time your hair style has reverted back to normal."
            theInform = addTextToInform(theInform, english, german, isGerman)
        else
            daysRemaining = math.ceil((hairStyleTimeStamp-currentTime)/86400)
            local german = "GERMAN TRANSLATION"..tostring(daysRemaining)..(daysRemaining == 1 and " Tag" or " Tagen").."GERMAN TRANSLATION"
            local english = "In about "..tostring(daysRemaining)..(daysRemaining == 1 and " day" or " days").." your hair style will revert to its natural state."
            theInform = addTextToInform(theInform, english, german, isGerman)
        end
    end

    local beardStyleTimeStamp = user:getQuestProgress(228)
    if beardStyleTimeStamp > 0 then
        if beardStyleTimeStamp <= currentTime then
            user:setQuestProgress(228,0)
            local targetBeard = user:getQuestProgress(33)
            user:setBeard(targetBeard)
            local german = "Dein Bart hat wieder seinen natürlichen Stil."
            local english = "Over time your beard style has reverted back to normal."
            theInform = addTextToInform(theInform, english, german, isGerman)
        else
            daysRemaining = math.ceil((beardStyleTimeStamp-currentTime)/86400)
            local german = "GERMAN TRANSLATION"..tostring(daysRemaining)..(daysRemaining == 1 and " Tag" or " Tagen").." GERMAN TRANSLATION"
            local english = "In about "..tostring(daysRemaining)..(daysRemaining == 1 and " day" or " days").." your beard style will revert back to its natural state."
            theInform = addTextToInform(theInform, english, german, isGerman)
        end
    end

    local hairColorTimeStamp = user:getQuestProgress(226)
    local hairColor
    local r, g, b
    if hairColorTimeStamp > 0 then
        if hairColorTimeStamp <= currentTime then
            user:setQuestProgress(226,0)
            hairColor = user:getQuestProgress(34)
            r, g, b = colorRgbFromQuest(hairColor)
            user:setHairColour(colour(r, g, b))
            local german = "GERMAN TRANSLATION"
            local english = "Over time as your hair has grown, your dyed hair has been replaced with your natural hair colour once more."
            theInform = addTextToInform(theInform, english, german, isGerman)
        else
            daysRemaining = math.ceil((hairColorTimeStamp-currentTime)/86400)
            local german = "GERMAN TRANSLATION "..tostring(daysRemaining)..(daysRemaining == 1 and " Tag" or " Tagen").." GERMAN TRANSLATION"
            local english = "As your hair grows, it will take about "..tostring(daysRemaining)..(daysRemaining == 1 and " day" or " days").." more before your currently dyed hair is entirely replaced with that of your natural haircolour"
            theInform = addTextToInform(theInform, english, german, isGerman)
        end
    end

    if theInform ~= "" then
        local german = "[Friseur]"
        local english = "[Hairdresser]"
        theInform = addTextToInform(theInform, english, german, isGerman, true)
        user:inform(theInform)
    end
end

return M
