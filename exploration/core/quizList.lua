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

M.quiz = {
    {
    quest = 4101,
    questions = {
        {german = "no translation needed, just a demo that will be replaced", english = "What is the name of the archmage of Runewick?", answers = { {english = "Elvaine Morgan", german = ""}, {english = "Elvarus Moffax", german = ""}, {english = "Ezekiel Mareng", german = ""}}, correct = 1},
        {german = "no translation needed, just a demo that will be replaced", english = "Which deity is the underground altar in Runewick dedicated to?", answers = {{english = "Elara", german = ""}, {english = "Oldra", german = ""} ,{english = "Tanora", german = ""} }, correct = 3},
        {german = "no translation needed, just a demo that will be replaced", english = "Which one of these professions is amongst the ones Runewick is most proficient at?", answers = {{english = "Tailoring", german = ""}, {english = "Blacksmithing", german = ""}, {english = "Brewing", german = ""}}, correct = 3}
        }
    }
}


return M
