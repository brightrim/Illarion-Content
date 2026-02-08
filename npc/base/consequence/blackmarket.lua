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
local class = require("base.class")
local consequence = require("npc.base.consequence.consequence")
local base_blackmarket = require("npc.base.blackMarket")

local _blackmarket_helper

local blackmarket = class(consequence,
function(self)
    consequence:init(self)
    self["perform"] = _blackmarket_helper
end)

function _blackmarket_helper(self, npcChar, player)
    base_blackmarket.showDialog(player, npcChar)
    base_blackmarket.retrieveWonItemOrMoney(player, npcChar)
end

return blackmarket
