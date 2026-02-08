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

local M = {}

local title, description, questTarget, final_quest_status = utility.getQuestInfo(4101)

function M.QuestTitle(user)
    return common.GetNLS(user, title[Player.german], title[Player.english])
end

function M.QuestDescription(user, status)
	local german = description[Player.german][status] or ""
	local english = description[Player.english][status] or ""

    return common.GetNLS(user, german, english)
end

function M.QuestStart()
    return {}
end

function M.QuestTargets(user, status)
    return questTarget[status]
end

function M.QuestFinalStatus()
    return final_quest_status
end

return M
