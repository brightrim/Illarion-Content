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

local common = require("base.common")
local utility = require("exploration.core.utility")
local stoneList = require("exploration.core.stoneList")
local quizList = require("exploration.core.quizList")

local M = {}

M.pos = utility.lecternPosition

local function checkForStonesFoundInZone(user, zone)

    local list = {}

    for _, stone in ipairs(stoneList.stones) do
        if stone.quest == zone.quest and utility.CheckStone(user, stone.id) then
            table.insert(list, stone)
        end
    end

    return list

end

local function dialogueStonesInZone(user, zone)

    local listOfFoundStones = checkForStonesFoundInZone(user, zone)


    local callback = function(dialog)

        if (not dialog:getSuccess()) then
            return
        end

        local selected = dialog:getSelectedIndex() + 1

        for index, stone in ipairs(listOfFoundStones) do
            if index == selected then
                utility.viewStone(user, stone)
            end
        end
    end

    local title = {english = "Archived Stones - "..zone.name.english, german = "GERMAN TRANSLATION - "..zone.name.german}
    local text = {english = "Select the archived stone you wish to view", german = "GERMAN TRANSLATION"}

    local dialog = SelectionDialog(common.GetNLS(user, title.german, title.english), common.GetNLS(user, text.german, text.english), callback)

    for _, stone in ipairs(listOfFoundStones) do
        dialog:addOption(66, common.GetNLS(user, stone.title.german.."             ", stone.title.english.."             "))
    end

    if #listOfFoundStones > 0 then
        user:requestSelectionDialog(dialog)
    else
        callback = function(Mdialog)
        end

        text.english = "You have not found any marker stones in this zone yet, so the archive is empty."
        text.german = "GERMAN TRANSLATION"

        local Mdialog = MessageDialog(common.GetNLS(user, title.german, title.english), common.GetNLS(user, text.german, text.english), callback)
        user:requestMessageDialog(Mdialog)
    end


end

local function dialogueListingZonesByRegion(user, region)
    local callback = function(dialog)

        if (not dialog:getSuccess()) then
            return
        end

        local selected = dialog:getSelectedIndex() + 1

        local index = 0

        for _, zone in ipairs(stoneList.zones) do
            if zone.region == region then
                index = index + 1
                if index == selected then
                    dialogueStonesInZone(user, zone)
                end
            end
        end
    end

    local title = {english = "Archived Stones - Zone Selection", german = "GERMAN TRANSLATION"}
    local text = {english = "Select the zone to peruse", german = "GERMAN TRANSLATION"}

    local dialog = SelectionDialog(common.GetNLS(user, title.german, title.english), common.GetNLS(user, text.german, text.english), callback)

    for _, zone in ipairs(stoneList.zones) do
        if zone.region == region then
            local _, stonePercentage = utility.getCompletionPercentage(user, zone.quest)
            dialog:addOption(66, common.GetNLS(user, zone.name.german.."("..stonePercentage.."%)             ", zone.name.english.."("..stonePercentage.."%)             "))
        end
    end

    user:requestSelectionDialog(dialog)
end

local function archivedStonesDialogue(user)

    local runewickStones, cadomyrStones, galmairStones, neutralStones = utility.getStoneProgressForRegions(user)

    local region

    local callback = function(dialog)

        if (not dialog:getSuccess()) then
            return
        end

        local selected = dialog:getSelectedIndex() + 1

        if selected == 1 then
            region = "runewick"
        elseif selected == 2 then
            region = "cadomyr"
        elseif selected == 3 then
            region = "galmair"
        elseif selected == 4 then
            region = "neutral"
        end
        dialogueListingZonesByRegion(user, region)
    end

    local title = {english = "Archived Stones - Region Selection", german = "GERMAN TRANSLATION"}
    local text = {english = "Select the region to peruse", german = "GERMAN TRANSLATION"}

    local dialog = SelectionDialog(common.GetNLS(user, title.german, title.english), common.GetNLS(user, text.german, text.english), callback)

    dialog:addOption(1083, common.GetNLS(user, "GERMAN TRANSLATION", "Runewick Territory".."("..tostring(runewickStones).."%)"))
    dialog:addOption(1067, common.GetNLS(user, "GERMAN TRANSLATION", "Cadomyr Territory".."("..tostring(cadomyrStones).."%)"))
    dialog:addOption(1075, common.GetNLS(user, "GERMAN TRANSLATION", "Galmair Territory".."("..tostring(galmairStones).."%)"))
    dialog:addOption(505, common.GetNLS(user, "GERMAN TRANSLATION".."             ", "Neutral Territory".."("..tostring(neutralStones).."%)             "))

    user:requestSelectionDialog(dialog)

end

local function findAvailableQuizzes(user)

    local list = {}

    for _, zone in pairs(stoneList.zones) do
        local progress = user:getQuestProgress(zone.quest)
        local maxStones = utility.getMaxStones(zone.quest)
        local quizStarted = maxStones+1

        if progress == quizStarted then
            for _, quiz in pairs(quizList.quiz) do
                if quiz.quest == zone.quest then
                    table.insert(list, quiz)
                end
            end
        end
    end

    return list
end

local function checkIfQuizStillValid(user, quest)
    for _, zone in pairs(stoneList.zones) do
        if zone.quest == quest then
            local progress = user:getQuestProgress(quest)
            local maxStones = utility.getMaxStones(quest)
            local quizStarted = maxStones+1

            if progress == quizStarted then
                return true
            else
                return false
            end
        end
    end
end

local function finishQuiz(user, correctSoFar, quest)

    local message

    local sessionStillValid = checkIfQuizStillValid(user, quest)

    if not sessionStillValid then
        return --In case someone opens the quiz twice, completes it once and then tries to complete it again, this is a failsafe to ensure the questprogress does not skip the reward stage
    end

    if correctSoFar then
        local progress = user:getQuestProgress(quest)
        user:setQuestProgress(quest, progress+1)
        message = common.GetNLS(user, "GERMAN TRANSLATION", "You've completed the quiz and all your answers were correct, congratulations! You can talk to Michelle Ravenheart to receive your reward!")
    else
        message = common.GetNLS(user, "GERMAN TRANSLATION", "Uh oh! You completed the quiz, but some of your answers were incorrect! Have no fear, you can still retake the quiz to earn your reward. You can always go look up the answers in the archived stones at the very same lectern!")
    end

    user:inform(message)
end

function M.startQuiz(user, quiz, currentQuestion, correctSoFar)

    local question = quiz.questions[currentQuestion]

    local callback = function(dialog)

        if (not dialog:getSuccess()) then
            return
        end

        local selected = dialog:getSelectedIndex() + 1

        if selected ~= question.correct then
            correctSoFar = false
        end

        if #quiz.questions == currentQuestion then
            finishQuiz(user, correctSoFar, quiz.quest)
        else
            M.startQuiz(user, quiz, currentQuestion+1, correctSoFar)
        end
    end

    local englishTitle, germanTitle = utility.getStoneZoneName(quiz.quest)

    local dialog = SelectionDialog(common.GetNLS(user, germanTitle.."GERMAN TRANSLATION", "The "..englishTitle.." quiz"), common.GetNLS(user, question.german, question.english), callback)

    for _, answer in ipairs(question.answers) do
        dialog:addOption(0, common.GetNLS(user, answer.german.."              ", answer.english).."               ")
    end

    user:requestSelectionDialog(dialog)

end

local function quizDialogue(user)

    local availableQuizzes = findAvailableQuizzes(user)

    local callback = function(dialog)

        if (not dialog:getSuccess()) then
            return
        end

        local selected = dialog:getSelectedIndex() + 1

        for index, quiz in ipairs(availableQuizzes) do
            if selected == index then
                M.startQuiz(user, quiz, 1, true)
            end
        end
    end

    local title = {english = "Knowledge Quizzes", german = ""}
    local text = {english = "Select the quiz you wish to take.", german = ""}

    local dialog = SelectionDialog(common.GetNLS(user, title.german, title.english), common.GetNLS(user, text.german, text.english), callback)

    for _, quiz in ipairs(availableQuizzes) do
        local english, german = utility.getStoneZoneName(quiz.quest)
        dialog:addOption(463, common.GetNLS(user, german.."             ", "The "..english.." quiz".."             "))
    end

    if #availableQuizzes > 0 then

        user:requestSelectionDialog(dialog)

    else

        callback = function(Mdialog)
        end

        text.english = "There are currently no quizzes for you to take.\n "
        text.german = "GERMAN TRANSLATION"

        local Mdialog = MessageDialog(common.GetNLS(user, title.german, title.english), common.GetNLS(user, text.german, text.english), callback)
        user:requestMessageDialog(Mdialog)
    end
end

local function convertTimeIntoAppropraiteTimeString(timeForConversion)

    local year, month, day = common.getTime(false, timeForConversion)

    local monthString = common.Month_To_String(month)

    local lastDigit = day % 10 --Is it st, nd or rd?

    local extensionString
    if lastDigit == 1 and day ~= 11 then
        extensionString = "st"
    elseif lastDigit == 2 and day ~= 12 then
        extensionString = "nd"
    elseif lastDigit == 3 and day ~= 13 then
        extensionString = "rd"
    else
        extensionString = "th" --default
    end

    return day..extensionString.." "..monthString.." year "..year
end

local function highscoreDialogue(user)

    local title = {english = "Renowned explorers", german = ""}
    local text = common.GetNLS(user, "", "The top ten explorers of Illarion:")
    local rank = common.GetNLS(user, "Rang ", "Rank ")
    local completion = common.GetNLS(user, "", "Completion: ")

    for i = 1, 10 do
        local foundTime, timeForConversion = ScriptVars:find("explorer"..i.."time")
        local foundName, name = ScriptVars:find("explorer"..i.."name")
        local foundScore, scoreForConversion = ScriptVars:find("explorer"..i.."score")
        local score
        local time

        if foundScore then
            score = utility.convertAccumulatedQuestStatusIntoPercentageOfTotalCompletion(scoreForConversion)
        end

        if foundTime then
            time = convertTimeIntoAppropraiteTimeString(timeForConversion)
        end

        if foundName then
            text = text.."\n"..rank..i..": ".."\n"..name.."\n"..completion..score.."% ".."\n"..time
        end
    end

    local callback = function(dialog) end

    local dialog = MessageDialog(common.GetNLS(user, title.german, title.english), text, callback)

    user:requestMessageDialog(dialog)

end


function M.explorerGuildBookUseItem(user, sourceItem)

    utility.updateHighscoreList(user)

    local _, stone, quiz = utility.getTotalCompletionPercentage(user)

    local callback = function(dialog)

        if (not dialog:getSuccess()) then
            return
        end

        local selected = dialog:getSelectedIndex() + 1

        if selected == 1 then
            archivedStonesDialogue(user)
        elseif selected == 2 then
            quizDialogue(user)
        elseif selected == 3 then
            highscoreDialogue(user)
        end
    end

    local title = {english = "Explorer's Guild Archive", german = "GERMAN TRANSLATION"}
    local text = {english = "Select a topic to peruse.", german = "GERMAN TRANSLATION"}

    local dialog = SelectionDialog(common.GetNLS(user, title.german, title.english), common.GetNLS(user, text.german, text.english), callback)

    dialog:addOption(66, common.GetNLS(user, "GERMAN TRANSLATION".."             ", "Archived Stones".."("..tostring(stone).."%)             "))
    dialog:addOption(463, common.GetNLS(user, "GERMAN TRANSLATION", "Knowledge Quizzes".."("..tostring(quiz).."%)"))
    dialog:addOption(225, common.GetNLS(user, "GERMAN TRANSLATION", "Renowned Explorers"))

    user:requestSelectionDialog(dialog)
end

return M
