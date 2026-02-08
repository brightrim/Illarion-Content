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
local lookat = require("base.lookat")
local money = require("base.money")

local M = {}

local lastShownPrices = {}

local possibleItems = { --random temp items for testing purposes
    {index = 1, id = Item.rasp, name = {english = "", german = ""}, price = 100 , dataTable = {}, quality = 999},
    {index = 2, id = Item.cookingSpoon, name = {english = "", german = ""}, price = 102 , dataTable = {}, quality = 999},
    {index = 3, id = Item.peel, name = {english = "", german = ""}, price = 104 , dataTable = {}, quality = 999},
    {index = 4, id = Item.fishingRod, name = {english = "", german = ""}, price = 300 , dataTable = {}, quality = 999},
    {index = 5, id = Item.pickaxe, name = {english = "", german = ""}, price = 130 , dataTable = {}, quality = 999},
    {index = 6, id = Item.serinjahSword, name = {english = "", german = ""}, price = 4500 , dataTable = {}, quality = 999},
    {index = 7, id = Item.plane, name = {english = "", german = ""}, price = 13300 , dataTable = {}, quality = 999}
}

local maxItemsAtOnce = 6

local ledgerId = 660 --lectern

local ledgerPosition = position(701, 323, 0)

local function spawnLedger()

    local nameEn = "Black Market Ledger"
    local nameDe = "GERMAN TRANSLATION"
    local descriptionEn = "The ledger used by the black market auction operatives to keep track of bids."
    local descriptionDe = "GERMAN TRANSLATION"

    local ledger = world:createItemFromId(ledgerId, 1, ledgerPosition, true, 333, {["nameEn"] = nameEn, ["nameDe"] = nameDe, ["descriptionEn"] = descriptionEn, ["descriptionDe"] = descriptionDe})
    ledger.wear = 255
    world:changeItem(ledger)

    if not world:isPersistentAt(ledgerPosition) then
        world:makePersistentAt(ledgerPosition)
    end

    return ledger
end

local function getLedgerItem()

    local ledger
    local field = world:getField(ledgerPosition)
    local itemCount = field:countItems()

    if itemCount > 0 then
        for i = 0, itemCount do
            local currentItem = field:getStackItem(i)
            if currentItem.id == ledgerId then
                ledger = currentItem
                break
            end
        end
    end


    if not ledger then
        return spawnLedger()
    end

    return ledger

end

local function getItemInfoFromIndex(index)
    local ledger = getLedgerItem()

    local retTable = {}

    retTable.index = tonumber(ledger:getData("listNumber"..index))

    retTable.price = tonumber(ledger:getData("price"..index))
    retTable.bidder = tonumber(ledger:getData("bidder"..index))
    retTable.bidEnds = tonumber(ledger:getData("bidEndTime"..index))


    for _, theItem in pairs(possibleItems) do
        if theItem.index == retTable.index then
            retTable.english = theItem.name.english
            retTable.german = theItem.name.german
            retTable.quality = theItem.quality
            retTable.data = theItem.dataTable
            retTable.id = theItem.id
            break
        end
    end

    return retTable
end

function M.checkForWonBids()

    local ledger = getLedgerItem()

    for i = 1, maxItemsAtOnce do
        local itemInfo = getItemInfoFromIndex(i)

        local currentTime = world:getTime("unix")

        if itemInfo.bidEnds and itemInfo.bidEnds <= currentTime then
            --Bid time is over so bid has been won!
            if itemInfo.bidder then
                --The item was bid on!
                local numberOfSoldItemsForBidder = tonumber(ledger:getData("soldItems"..itemInfo.bidder))
                local newNumberOfSoldItems = 1
                if numberOfSoldItemsForBidder then
                    newNumberOfSoldItems = numberOfSoldItemsForBidder+1
                end
                ledger:setData("soldItems"..itemInfo.bidder, newNumberOfSoldItems)
                ledger:setData("soldIndex"..newNumberOfSoldItems.."for"..itemInfo.bidder, itemInfo.index)
            end
            --remove the items info from the active auction list regardless of if anyone bid on it
            ledger:setData("bidder"..i, "")
            ledger:setData("price"..i, "")
            ledger:setData("bidEndTime"..i, "")
            ledger:setData("listNumber"..i, "")
            world:changeItem(ledger)
        end
    end
end

local function returnMoney(user, ledger)

    local amountOfMoneyToReturn = tonumber(ledger:getData("moneyToReturn"..user.id))

    if not amountOfMoneyToReturn then
        return false
    end

    ledger:setData("moneyToReturn"..user.id, "")
    world:changeItem(ledger)

    if money.GiveMoneyToChar(user, amountOfMoneyToReturn) == false then
        money.GiveMoneyToPosition(user.pos, amountOfMoneyToReturn)
    end

    return true

end

local function deliverItem(user, ledger)

    local numberOfItemsToReturn = tonumber(ledger:getData("soldItems"..user.id))

    if not numberOfItemsToReturn then
        return false
    end

    for i = 1, numberOfItemsToReturn do
        local theIndex = tonumber(ledger:getData("soldIndex"..i.."for"..user.id))
        local id, quality, data

        for _, theItem in pairs(possibleItems) do
            if theItem.index == theIndex then
                id = theItem.id
                quality = theItem.quality
                data = theItem.data
            end
        end

        ledger:setData("soldIndex"..i.."for"..user.id, "")
        local itemNotCreated = user:createItem(id, 1, quality, data)

        if itemNotCreated > 0 then  --If an item could not be created in the characters backpack, EG if it is full, spawn it on the ground instead
            local createdItem = world:createItemFromId(id, 1, user.pos, true, quality, data)
            createdItem.wear = 254  --make sure it isn't static when created
            world:changeItem(createdItem)
        end
    end

    ledger:setData("soldItems"..user.id, "")

    world:changeItem(ledger)

    return true

end

function M.retrieveWonItemOrMoney(user, npcChar)

    local ledger = getLedgerItem()

    local itemsDelivered = deliverItem(user, ledger)

    local moneyReturned = returnMoney(user, ledger)

    local text = {}

    if moneyReturned and itemsDelivered then
        text.english = "Looks like you have won a bid and lost another, here's the money you bid and the item you won!"
        text.german = "GERMAN TRANSLATION"
    elseif moneyReturned then
        text.english = "Ach, what a shame. You lost a bid. Here's the money back, unless... you want to place another bid?"
        text.german = "GERMAN TRANSLATION"
    elseif itemsDelivered then
        text.english = "You won the bid, congratulations! Here is what you won!"
        text.german = "GERMAN TRANSLATION"
    else
        text.english = "You came here to pick up what? There's nothing for you here."
        text.german = "GERMAN TRANSLATION"
    end

    npcChar:talk(Character.say, common.GetNLS(user, text.german, text.english))

end

local function getTimeLeftText(user, itemInfo)

    local currentTime = world:getTime("unix")

    local bidEnds = itemInfo.bidEnds

    local timeRemaining = bidEnds - currentTime

    local timerTexts = {
        {value = 0, text = common.GetNLS(user, "GERMAN TRANSLATION", "Already sold")},
        {value = 3600, text = common.GetNLS(user, "GERMAN TRANSLATION", "Short")},
        {value = 10800, text = common.GetNLS(user, "GERMAN TRANSLATION", "Medium")},
        {value = 43200, text = common.GetNLS(user, "GERMAN TRANSLATION", "Long")}
    }

    local text = common.GetNLS(user, "GERMAN TRANSLATION", "Very long")

    for _, duration in ipairs(timerTexts) do
        if timeRemaining <= duration.value then
            text = duration.text
            break
        end
    end

    return text
end

local function addItemsToDialog(user, dialog)

    for index = 1, maxItemsAtOnce do
        local itemInfo = getItemInfoFromIndex(index)

        local nameEn = itemInfo.nameEn
        local nameDe = itemInfo.nameDe

        if common.IsNilOrEmpty(nameEn) or common.IsNilOrEmpty(nameDe) then
            local commonItem = world:getItemStatsFromId(itemInfo.id)
            nameEn = commonItem.English
            nameDe = commonItem.German
        end

        local timeLeft = getTimeLeftText(user, itemInfo)

        local durationText = common.GetNLS(user, "GERMAN TRANSLATION", " [Time left: ")

        local price = itemInfo.price

        if not lastShownPrices[user.id] then
            lastShownPrices[user.id] = {}
        end

        lastShownPrices[user.id][index] = price

        dialog:addOffer(itemInfo.id, common.GetNLS(user, nameDe, nameEn)..durationText..timeLeft.."]", price)
    end
end


local function getLookAt(user, index)
    local theItemInfo = getItemInfoFromIndex(index)
    local itemId = theItemInfo.id
    local itemData = theItemInfo.data

    return lookat.GenerateItemLookAtFromId(user, itemId, 1, itemData)
end

local function bidOnItem(user, npcChar, index)

    local callback = function(dialog)
        if not dialog:getSuccess() then
            return
        end

        local newBid = dialog:getInput()

        local ledger = getLedgerItem()

        local currentPrice = tonumber(ledger:getData("price"..index))

        local lastShownPrice = lastShownPrices[user.id][index]

        local minimumBid = currentPrice*1.05

        if currentPrice ~= lastShownPrice then  --Someone else bid and the dialog has to be updated to reflect that
            npcChar:talk(Character.say, "GERMAN TRANSLATION", "I'm afraid that price is no longer valid, as someone else placed another bid in the meantime. Do you still want to bid on it?")
            M.showDialog(user, npcChar)
            return
        end

        if string.find(newBid,"(%d+)") == nil then
            user:inform("GERMAN TRANSLATION","Input must be a number.")
            M.showDialog(user, npcChar)
            return
        end

        local _, _, bid = string.find(newBid,"(%d+)")

        bid = tonumber(bid)

        if not money.CharHasMoney(user, bid) then
            npcChar:talk(Character.say, "GERMAN TRANSLATION", "I'm afraid that you can not afford to place that bid.")
            M.showDialog(user, npcChar)
            return
        end

        if bid < minimumBid then
            local priceStringGerman, priceStringEnglish = money.MoneyToString(minimumBid)
            npcChar:talk(Character.say, "GERMAN TRANSLATION"..priceStringGerman, "The minimum bid for this object is "..priceStringEnglish)
            M.showDialog(user, npcChar)
            return
        end

        local itemInfo = getItemInfoFromIndex(index)

        local bidder = itemInfo.bidder

        if bidder and bidder == user.id then
            npcChar:talk(Character.say, "GERMAN TRANSLATION", "You already hold the highest bid for that object.")
            return
        end

        local currentTime = world:getTime("unix")

        local bidEnds = itemInfo.bidEnds

        local timeRemaining = bidEnds - currentTime

        if timeRemaining <= 0 then
            npcChar:talk(Character.say, "GERMAN TRANSLATIONS", "Someone has already won the bid on that object. Better luck next time.")
            return
        end

        money.TakeMoneyFromChar(user, bid)

        if bidder then  --schedule return of money fro previous bidder
            local existingAmount = tonumber(ledger:getData("moneyToReturn"..bidder))

            if not existingAmount then
                existingAmount = 0
            end

            local newAmount = existingAmount + currentPrice

            ledger:setData("moneyToReturn"..bidder, newAmount)
        end

        ledger:setData("price"..index, tostring(bid))
        ledger:setData("bidder"..index, tostring(user.id))
        ledger:setData("bidEndTime"..index, tostring(bidEnds+300)) -- add five minute to timer to prevent people sniping an item last second

        world:changeItem(ledger)

        npcChar:talk(Character.say, "GERMAN TRANSLATION", "You now hold the highest bid for that object.")

        M.showDialog(user, npcChar)
        return
    end

    local dialog = InputDialog(common.GetNLS(user, "GERMAN TRANSLATION", "Place Bid"), common.GetNLS(user, "GERMAN TRANSLATION", "Enter the bid you would like to place on the item in number of copper coins."), false, 255, callback)

    user:requestInputDialog(dialog)

end

function M.showDialog(user, npcChar)

    local callback = function(dialog)
        local result = dialog:getResult()

        if result == MerchantDialog.playerBuys then
            bidOnItem(user, npcChar, dialog:getPurchaseIndex()+1)
        elseif result == MerchantDialog.playerLooksAt then
            return getLookAt(user, dialog:getPurchaseIndex()+1)
        elseif result == MerchantDialog.playerSells then
            return
        end
    end

    local dialog = MerchantDialog(common.GetNLS(user, "GERMAN TRANSLATION", "Black Market Auction"), callback)

    addItemsToDialog(user, dialog)

    user:requestMerchantDialog(dialog)
end

function M.generateBlackMarketItems()

    local ledger = getLedgerItem()

    for i = 1, maxItemsAtOnce do

        if ledger:getData("listNumber"..i) == "" then


            local selectedItem = math.random(1, #possibleItems)

            selectedItem = possibleItems[selectedItem]

            local currentTime = world:getTime("unix")

            local bidEnds = currentTime + math.random(300, 600) -- set low for testing, actual values 43200, 64800
            --Between 12 and 18 hours is the base time set for a bid to last, ensuring people of all time zones will get a fair chance at random

            ledger:setData("listNumber"..i, selectedItem.index)
            ledger:setData("price"..i, selectedItem.price)
            ledger:setData("bidEndTime"..i, bidEnds)
            world:changeItem(ledger)
        end
    end

end

return M
