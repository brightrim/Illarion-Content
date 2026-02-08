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

local lookat = require("base.lookat")
local utility = require("exploration.core.utility")
local common = require("base.common")

local M = {}



function M.UseItem(user, item, actionState)

    local stone = utility.getStoneByLocation(item.pos)

    if not stone then -- not a valid stone
        return
    end

    utility.viewStone(user, stone)

    local maxStones = utility.getMaxStones(stone.quest)
    local stoneCheckedBefore = utility.CheckStone(user, stone.id)
    local questInform

    if not stoneCheckedBefore then
        utility.WriteStone(user, stone.id)
        local questStatus = user:getQuestProgress(stone.quest)
        local newQuestStatus = questStatus+1
        user:setQuestProgress(stone.quest, newQuestStatus)
        utility.updateHighscoreList(user)
        local english, german = utility.getStoneZoneName(stone.quest)
        if newQuestStatus == maxStones then
            questInform = {
                english = "You found an explorer stone belonging to "..english.." You have found all the explorer stones in this area. Return to the Explorer's guild for your reward.",
                german = ""..german}
        else
            questInform = {
                english = "You found an explorer stone belonging to "..english..". You have found "..newQuestStatus.. " out of "..maxStones.." belonging to this zone so far.",
                german = ""..german}
        end

        user:inform(common.GetNLS(user, questInform.german, questInform.english))
    end
end

function M.LookAtItem(user, item)

    local stone = utility.getStoneByLocation(item.pos)

    if not stone then --Not a valid explorer stone
        return lookat.GenerateLookAt(user, item, lookat.NONE)
    end

    if not utility.CheckStone(user, stone.id) then
        lookat.SetSpecialDescription( item, "Ein Markierungsstein der Abenteurergilde.","A marker stone of the Explorers' Guild.");
    else
        lookat.SetSpecialDescription( item, stone.title.german.."\n\n"..stone.description.german,stone.title.english.."\n\n"..stone.description.english);
    end

    return lookat.GenerateLookAt(user, item, lookat.NONE)
end

return M

