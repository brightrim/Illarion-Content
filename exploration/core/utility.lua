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

-- This module holds the core functions for tracking what marker stones a player has found
-- The questIDs start at 4000 and go to 4099. This means we can have up to 3200 explorer stones before running out of space.

local common = require("base.common")
local stoneList = require("exploration.core.stoneList")

local M = {}

M.michellePosition = position(703, 308, 0)
M.lecternPosition = position(704, 307, 0)

function M.StoneToQuestprogress(StoneNumber)
    if StoneNumber < 2^31 then
        return StoneNumber
    else
        return 2^31- 1 - StoneNumber
    end
end

function M.QuestprogressToStones(qpg)
    if qpg<0 then
        return 2^31-1-qpg
    else
        return qpg
    end
end

function M.CheckStone(Char,StoneNumber)
    local retVal=false
    local StoneBase=4000+math.floor((StoneNumber-1)/32)
    local StoneBaseOffset=math.fmod(StoneNumber-1,32)
    local HasStones=M.QuestprogressToStones(Char:getQuestProgress(StoneBase))
    if bit32.btest(bit32.lshift(1, StoneBaseOffset), HasStones) then
        retVal=true
    end
    return retVal
end

function M.WriteStone(Char,StoneNumber)
    local StoneBase=4000+math.floor((StoneNumber-1)/32)
    local StoneBaseOffset=math.fmod(StoneNumber-1,32)
    local currentStones=M.QuestprogressToStones(Char:getQuestProgress(StoneBase))
    Char:setQuestProgress(StoneBase,M.StoneToQuestprogress(bit32.bor(2^StoneBaseOffset,currentStones)))
end

function M.checkForAndUpdateStonePlacements()

    local markerStone = 66

    for _, stone in pairs(stoneList.stones) do
        local foundStone = false
        local location = stone.location
        local field = world:getField(location)
        local itemsOnField = field:countItems()
        if itemsOnField >= 1 then
            local theStone= field:getStackItem(itemsOnField - 1)

            if theStone.id == markerStone then --if it is a marker stone on top with nothing covering it
                foundStone = true
            end
        end

        if not foundStone then
            world:createItemFromId(markerStone,1,location, true, 999,nil)
        end
    end
end

function M.getMaxStones(questID)

    local count = 0

    for _, stone in pairs(stoneList.stones) do
        if stone.quest == questID then
            count = count+1
        end
    end

    return count

end

function M.getStoneZoneName(stoneQuest)
    for _, zone in pairs(stoneList.zones) do
        if zone.quest == stoneQuest then
            return zone.name.english, zone.name.german
        end
    end
end

function M.getQuestInfo(questID)

    local maxStones = M.getMaxStones(questID)
    local zoneEnglish, zoneGerman = M.getStoneZoneName(questID)

    local title = {}

    title[Player.german] = ""..zoneGerman..""
    title[Player.english] = "Explorer's guild: "..zoneEnglish.."Marker Stones"

    local description = {}

    description[Player.german] = {}
    description[Player.english] = {}

    for i = 1, maxStones-1 do
        description[Player.english][i] = "There are still more marker stones for you to find in the "..zoneEnglish..". You have currently found "..i.." out of "..maxStones.."."
        description[Player.german][i] = ""..zoneGerman..""..i..""..maxStones..""
    end
    description[Player.english][maxStones] = "You've found all marker stones in "..zoneEnglish..". Return to the Explorer's Guild for your reward!"
    description[Player.german][maxStones] = ""..zoneGerman..""

    description[Player.english][maxStones + 1] = "Michelle Ravenhart, the guild master of the Explorer's Guild, has presented you with a quiz on all the knowledge you've gathered from the "..zoneEnglish.." marker stones. Complete it at the Explorer's Guild Archive Book, situated on the lectern next to Michelle Ravenheart herself in Troll's Haven, for a reward!"
    description[Player.german][maxStones + 2] = "You've completed the quiz for "..zoneEnglish.." and answered all the questions correctly! Speak to Michelle Ravenheart in Troll's Haven for a reward!"

    local questTarget = {}
    questTarget[maxStones] = M.michellePosition
    questTarget[maxStones + 1] = M.lecternPosition
    questTarget[maxStones + 2] = M.michellePosition

    local final_quest_status = maxStones + 3

    return title, description, questTarget, final_quest_status
end

-- For display purposes in the overview of a players own progress
function M.getCompletionPercentage(user, questID)

    local quizPercentage = 0

    local stonePercentage

    local totalPercentage

    local maxStones = M.getMaxStones(questID)

    local _, _, _, final_quest_status = M.getQuestInfo(questID)

    local progress = user:getQuestProgress(questID)

    local quizCompletion = final_quest_status - maxStones

    local quizProgress = progress - maxStones

    if quizProgress == quizCompletion then
        quizPercentage = 100
    end

    if progress >= maxStones then
        stonePercentage = 100
    else
        stonePercentage = math.floor((progress/maxStones)*100)
    end

    if progress == final_quest_status then
        totalPercentage = 100
    else
        totalPercentage = math.floor((progress/final_quest_status)*100)
    end

    return totalPercentage, stonePercentage, quizPercentage
end

--While the rank list will display a percentage value, it has to be stored via the accumulated quest completion for when we add more zones
function M.getAccumulatedQuestStatus(user)

    local accumulatedProgress = 0

    for _, zone in pairs(stoneList.zones) do
        local progress = user:getQuestProgress(zone.quest)
        accumulatedProgress = accumulatedProgress + progress
    end

    return accumulatedProgress
end

local function getMaxProgressPossible()

    local maxProgressPossible = 0

    for _, zone in pairs(stoneList.zones) do
        local _, _, _, final_quest_status = M.getQuestInfo(zone.quest)
        maxProgressPossible = maxProgressPossible + final_quest_status
    end

    return maxProgressPossible
end

function M.convertAccumulatedQuestStatusIntoPercentageOfTotalCompletion(accumulatedProgress)

    local maxProgressPossible = getMaxProgressPossible()

    if accumulatedProgress == maxProgressPossible then
        return 100
    else
        return math.floor((accumulatedProgress/maxProgressPossible)*100)
    end
end

-- For display purposes in the overview of a players own progress
function M.getStoneProgressForRegions(user)
    local dividedBy = { runewick = 0, cadomyr = 0, galmair = 0, neutral = 0}
    local accumulated = {runewick = 0, cadomyr = 0, galmair = 0, neutral = 0}

    for _, zone in pairs(stoneList.zones) do
        local _, stone, _ = M.getCompletionPercentage(user, zone.quest)
        dividedBy[zone.region] = dividedBy[zone.region] + 1
        accumulated[zone.region] = accumulated[zone.region] + stone
    end

    local stones = {}

    for _, region in pairs(stoneList.regions) do
        stones[region] = accumulated[region]/dividedBy[region]
    end

    return stones.runewick, stones.cadomyr, stones.galmair, stones.neutral
end

-- For display purposes in the overview of a players own progress
function M.getTotalCompletionPercentage(user)

    local dividedBy = #stoneList.zones
    local accumulatedPercentagesTotal = 0
    local accumulatedPercentagesStone = 0
    local accumulatedPercentagesQuiz = 0

    for _, zone in pairs(stoneList.zones) do
        local total, stone, quiz = M.getCompletionPercentage(user, zone.quest)
        accumulatedPercentagesTotal = accumulatedPercentagesTotal + total
        accumulatedPercentagesStone = accumulatedPercentagesStone + stone
        accumulatedPercentagesQuiz = accumulatedPercentagesQuiz + quiz
    end

    local totalCompletionPercentage = accumulatedPercentagesTotal/dividedBy
    local totalStonesPercentage = accumulatedPercentagesStone/dividedBy
    local totalQuizPercentage = accumulatedPercentagesQuiz/dividedBy

    return totalCompletionPercentage, totalStonesPercentage, totalQuizPercentage
end

function M.viewStone(user, stone)

    local callback = function(dialog)
    end

    local dialog = MessageDialog(common.GetNLS(user, stone.title.german, stone.title.english), common.GetNLS(user, stone.description.german, stone.description.english), callback)

    user:requestMessageDialog(dialog)
end

function M.getStoneByLocation(location)

    for _, stone in pairs(stoneList.stones) do
        if stone.location == location then
            return stone
        end
    end

end

local function userIsntAlreadyOnList(user)
    for i = 1, 10 do
        local foundExplorerId, explorerId = ScriptVars:find("explorer"..i.."id")

        if not foundExplorerId or common.IsNilOrEmpty(explorerId) then
            break
        end

        explorerId = tonumber(explorerId)

        if explorerId == user.id then
            return false
        end
    end

    return true
end

local function updateExplorer(number, id, name, time, score)
    ScriptVars:set("explorer"..number.."id", tostring(id))
    ScriptVars:set("explorer"..number.."name", tostring(name))
    ScriptVars:set("explorer"..number.."time", tostring(time))
    ScriptVars:set("explorer"..number.."score", tostring(score))
    ScriptVars:save()
end

local function placeUserOnList(user, userScore)

    local time = world:getTime("unix")

    for i = 1, 10 do
        local found, id = ScriptVars:find("explorer"..i.."id")
        if not found or common.IsNilOrEmpty(id) then
            updateExplorer(i, user.id, user.name, time, userScore)
            break
        end
    end
end

local function updateUserScore(user, userScore)

    local time = world:getTime("unix")

    for i = 1, 10 do
        local foundId, explorerId = ScriptVars:find("explorer"..i.."id")
        if foundId and tonumber(explorerId) == user.id then
            updateExplorer(i, user.id, user.name, time, userScore)
        end
    end
end

local function replaceLastPlaceWithUser(user, userScore)

    local time = world:getTime("unix")

    updateExplorer(10, user.id, user.name, time, userScore)

end

local function sortList()

    local currentList = {}

    for i = 1, 10 do
        local foundTime, explorerTime = ScriptVars:find("explorer"..i.."time")
        local foundId, explorerId = ScriptVars:find("explorer"..i.."id")
        local foundName, explorerName = ScriptVars:find("explorer"..i.."name")
        local foundScore, explorerScore = ScriptVars:find("explorer"..i.."score")

        if foundScore and foundTime and foundId and foundName then
            table.insert(currentList, {time = tonumber(explorerTime), Id = tonumber(explorerId), name = explorerName, score = tonumber(explorerScore)})
        end
    end

    for i = 1, 10 do
        local highest
        local removeNumber
        for index, explorer in pairs(currentList) do
            if not highest then
                highest = explorer
                removeNumber = index
            else
                if highest.score < explorer.score then
                    highest = explorer
                    removeNumber = index
                end
                if highest.score == explorer.score and highest.time > explorer.time then
                    highest = explorer
                    removeNumber = index
                end
            end
        end

        table.remove(currentList, removeNumber)

        if not highest then
            break
        end
        updateExplorer(i, highest.Id, highest.name, highest.time, highest.score)
    end
end

function M.updateHighscoreList(user)

    local foundLastPlace, lastPlace = ScriptVars:find("explorer10score")
    local userScore = M.getAccumulatedQuestStatus(user)

    if not foundLastPlace or common.IsNilOrEmpty(lastPlace) then
        if userIsntAlreadyOnList(user) then
            placeUserOnList(user, userScore)
        else
            updateUserScore(user, userScore)
        end
        sortList()
        return
    end

    lastPlace = tonumber(lastPlace)

    if userScore <= lastPlace then
        return
    end

    if userScore > lastPlace then
        if userIsntAlreadyOnList(user) then
            replaceLastPlaceWithUser(user, userScore)
        else
            updateUserScore(user, userScore)
        end
        sortList()
        return
    end
end

return M
