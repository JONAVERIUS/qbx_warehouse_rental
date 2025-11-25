local ox_inventory = exports.ox_inventory

CreateThread(function()
    for _, loc in ipairs(Config.Locations) do
    ox_inventory:RegisterStash(loc.id, 'Private Warehouse', Config.Stash.slots, Config.Stash.weight, true, nil, loc.coords)
    end
end)

lib.callback.register('gudang:checkRental', function(source, gudangId)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return nil end
    
    local citizenid = player.PlayerData.citizenid
    
    local timeCheck = MySQL.single.await('SELECT *, UNIX_TIMESTAMP(expires_at) as expires_unix FROM warehouse_rentals WHERE citizenid = ? AND warehouse_id = ?', {citizenid, gudangId})
    
    if timeCheck then
        local currentTime = os.time()
        local isExpired = currentTime > timeCheck.expires_unix
        local expiredDays = 0
        if isExpired then
            expiredDays = math.floor((currentTime - timeCheck.expires_unix) / 86400)
        end

        return {
            rented = true,
            expired = isExpired,
            expired_days = expiredDays,
            expires_at = timeCheck.expires_unix,
            expires_date = os.date('%d/%m/%Y %H:%M', timeCheck.expires_unix),
            stash_id = gudangId
        }
    end
    
    return { rented = false }
end)

RegisterNetEvent('gudang:rent', function(gudangId, days)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    if not days or days < 1 then return end
    local cost = days * Config.RentPrice

    local existing = MySQL.single.await('SELECT 1 FROM warehouse_rentals WHERE citizenid = ? AND warehouse_id = ?', {player.PlayerData.citizenid, gudangId})
    if existing then
    TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'You are already renting this warehouse'})
        return
    end
    
    local money = player.Functions.GetMoney('cash')
    if money >= cost then
    player.Functions.RemoveMoney('cash', cost, "Warehouse Rent")
        
        local citizenid = player.PlayerData.citizenid
        
        MySQL.insert('INSERT INTO warehouse_rentals (citizenid, warehouse_id, stash_id, expires_at) VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL ? DAY))', {
            citizenid, gudangId, gudangId, days
        }, function(id)
            if id then
                TriggerClientEvent('ox_lib:notify', src, {type = 'success', description = 'Successfully rented warehouse for ' .. days .. ' days'})
            end
        end)
    else
        TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Not enough money'})
    end
end)

RegisterNetEvent('gudang:extend', function(gudangId, days)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    if not days or days < 1 then return end
    local cost = days * Config.RentPrice
    
    local money = player.Functions.GetMoney('cash')
    if money >= cost then
    player.Functions.RemoveMoney('cash', cost, "Extend Warehouse Rental")
        
        local citizenid = player.PlayerData.citizenid
        
        MySQL.update('UPDATE warehouse_rentals SET expires_at = DATE_ADD(expires_at, INTERVAL ? DAY) WHERE citizenid = ? AND warehouse_id = ?', {
            days, citizenid, gudangId
        }, function(affected)
            if affected > 0 then
                TriggerClientEvent('ox_lib:notify', src, {type = 'success', description = 'Rental period extended ' .. days .. ' days'})
            end
        end)
    else
        TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Not enough money'})
    end
end)

RegisterNetEvent('gudang:stopRent', function(gudangId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenid = player.PlayerData.citizenid
    
        MySQL.update('DELETE FROM warehouse_rentals WHERE citizenid = ? AND warehouse_id = ?', {
        citizenid, gudangId
    }, function(affected)
        if affected > 0 then
            ox_inventory:ClearInventory({id = gudangId, owner = citizenid})
            
            TriggerClientEvent('ox_lib:notify', src, {type = 'success', description = 'You have canceled the rental. Items have been deleted.'})
        else
            TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Failed to cancel rental (Data not found)'})
        end
    end)
end)

RegisterNetEvent('gudang:openStash', function(gudangId, stashId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local result = MySQL.single.await('SELECT UNIX_TIMESTAMP(expires_at) as expires_unix FROM warehouse_rentals WHERE citizenid = ? AND warehouse_id = ?', {
        player.PlayerData.citizenid, gudangId
    })
    
    if result then
        if os.time() > result.expires_unix then
            TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Rental period has expired, please extend!'})
            return
        end
        TriggerClientEvent('gudang:client:openInventory', src, gudangId)
    else
        TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Access denied'})
    end
end)
