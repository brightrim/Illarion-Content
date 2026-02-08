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
local gm_lectern = require("gm.gm_lectern")
local common = require("base.common")
local exploration = require("exploration.items.book")

local M = {}

function M.UseItem(user, sourceItem)

    if sourceItem.pos == gm_lectern.pos then
        gm_lectern.mainOverview(user, sourceItem)
        return
    end

    if sourceItem.pos == exploration.pos then
        exploration.explorerGuildBookUseItem(user, sourceItem)
    end

    if (user:getQuestProgress(539) == 5) and sourceItem.pos == position(613, 188, -3) then --OK, the player does the quest 3
        user:inform(
        "Das Rezept ist für Kaefitys absolute Lebensauslöschungsbombe, aber die meisten können den Kauderwelsch nicht entziffern. Die wenigen, die es lesen können, werden feststellen, dass an entscheidenden Stellen wichtige Zutaten fehlen. Berichte Pasinn was du gefunden hast.",
        "The recipe is for Kaefity's Total Life Annihilator Bomb, but most cannot read the gibberish. The few who can read it will find that there are important ingredients missing in key places. Please tell Pasinn of your finding.")
        user:setQuestProgress(539, 6)
        return
    elseif sourceItem.pos == position(613, 188, -3) then
        user:inform(
        "Das Rezept ist für Kaefitys absolute Lebensauslöschungsbombe, aber die meisten können den Kauderwelsch nicht entziffern. Die wenigen, die es lesen können, werden feststellen, dass an entscheidenden Stellen wichtige Zutaten fehlen.",
        "The recipe is for Kaefity's Total Life Annihilator Bomb, but most cannot read the gibberish. The few who can read it will find that there are important ingredients missing in key places.")
        return
    end
end

function M.LookAtItem(user, sourceItem)
    if sourceItem.pos == exploration.pos then
        lookat.name = common.GetNLS(user,"","Explorer's Guild Book")
	    lookat.description = common.GetNLS(user, "", "A large book containing the archived knowledge of the Explorer's Guild")
    end

    return lookat.GenerateLookAt(user, sourceItem, lookat.NONE)
end

return M

