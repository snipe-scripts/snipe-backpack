local QBCore = exports['qb-core']:GetCoreObject()

local function ShowNotification(source, msg, type)
    TriggerClientEvent('QBCore:Notify', source, msg, type)
end


CreateThread(function()
    for k, v in pairs(Config.BackPacks) do
        QBCore.Functions.CreateUseableItem(k, function(source, item)
            if item.info == nil or item.info.backpackid == nil then
                ShowNotification(source, "Invalid Item, Contact administrator", "error")
                return
            end
            TriggerClientEvent('snipe-backpack:client:openBackPack', source, item.info.backpackid, v.size, v.slots)
        end)
    end
end)

local MAX_BUY_DISTANCE = 10.0

-- Player positions are only known to the server when OneSync is on
local oneSyncEnabled = GetConvar("onesync", "off") ~= "off"

local function IsNearStore(source)
    if not oneSyncEnabled then
        return true
    end

    local pedCoords = GetEntityCoords(GetPlayerPed(source))
    local storeCoords = vector3(Config.BuyLocation.x, Config.BuyLocation.y, Config.BuyLocation.z)

    return #(pedCoords - storeCoords) <= MAX_BUY_DISTANCE
end

-- The client only says which backpack it wants. The price always comes from the config.
RegisterServerEvent('snipe-backpack:server:buyBag', function(data)
    local source = source
    local item = type(data) == "table" and data.item or nil
    local backpack = item and Config.BackPacks[item]

    if not backpack then
        return
    end

    local Player = QBCore.Functions.GetPlayer(source)

    if not Player then
        return
    end

    if not IsNearStore(source) then
        ShowNotification(source, "You are too far from the store", "error")
        return
    end

    local price = backpack.price
    local info = {}
    info.backpackid = item.."_"..tostring(QBCore.Shared.RandomInt(5) .. QBCore.Shared.RandomStr(2) .. QBCore.Shared.RandomInt(6))

    if Player.Functions.RemoveMoney("cash", price) then
        if Player.Functions.AddItem(item, 1, nil, info) then
            TriggerClientEvent("inventory:client:ItemBox", source, QBCore.Shared.Items[item], "add")
        else
            Player.Functions.AddMoney("cash", price)
            ShowNotification(source, "Inventory Full", "error")
        end
    else
        ShowNotification(source, "Not Enough money, required cash: "..price.."$" , "error")
    end
end)
