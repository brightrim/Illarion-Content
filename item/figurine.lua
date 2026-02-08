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

local M = {}

local newDirection = {}

--Archmage figurine
newDirection[Item.elvaineSouth] = Item.elvaineWest
newDirection[Item.elvaineWest] = Item.elvaineNorth
newDirection[Item.elvaineNorth] = Item.elvaineEast
newDirection[Item.elvaineEast] = Item.elvaineSouth

--Queen figurine

newDirection[Item.rosalineSouth] = Item.rosalineWest
newDirection[Item.rosalineWest] = Item.rosalineNorth
newDirection[Item.rosalineNorth] = Item.rosalineEast
newDirection[Item.rosalineEast] = Item.rosalineSouth

--Don figurine

newDirection[Item.valerioSouth] = Item.valerioWest
newDirection[Item.valerioWest] = Item.valerioNorth
newDirection[Item.valerioNorth] = Item.valerioEast
newDirection[Item.valerioEast] = Item.valerioSouth

--Bryan figurine

newDirection[Item.bryanSouth] = Item.bryanWest
newDirection[Item.bryanWest] = Item.bryanNorth
newDirection[Item.bryanNorth] = Item.bryanEast
newDirection[Item.bryanEast] = Item.bryanSouth

function M.UseItem(user, sourceItem)

    sourceItem.id = newDirection[sourceItem.id]
    world:changeItem(sourceItem)

end

function M.LookAtItem(user, sourceItem)
    return lookat.GenerateLookAt(user, sourceItem, lookat.NONE)
end

return M
