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

M.regions = {"neutral", "runewick", "cadomyr", "galmair"}

M.zones = {
    {name = {english = "Troll's Haven", german = ""}, quest = 4100, region = "neutral"},
    {name = {english = "Runewick City", german = ""}, quest = 4101, region = "runewick"},
    {name = {english = "Cadomyr City", german = ""}, quest = 4102, region = "cadomyr"},
    {name = {english = "Galmair City", german = ""}, quest = 4103, region = "galmair"}
}

M.stones = {
    {id = 1, quest = 4101, description = { english = "The Archmage's name is Elvaine Morgan.", german = ""}, title = { english = "The Archmage", german = ""}, location = position(700, 314, 0)},
    {id = 2, quest = 4101, description = { english = "There's a tanora altar hidden in a cave underground in Runewick.", german = ""}, title = { english = "Tanora's altar", german = ""}, location = position(701, 314, 0)},
    {id = 3, quest = 4101, description = { english = "Runewick has the best resources for any aspiring brewers.", german = ""}, title = { english = "Brewers of Runewick", german = ""}, location = position(702, 314, 0)}
}

return M

