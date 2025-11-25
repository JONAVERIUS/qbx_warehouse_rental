local ox_inventory = exports.ox_inventory

CreateThread(function()
    for _, loc in ipairs(Config.Locations) do
        -- Blip Setup
        if Config.Blip then
            local blip = AddBlipForCoord(loc.coords.x, loc.coords.y, loc.coords.z)
            SetBlipSprite(blip, Config.Blip.Sprite)
            SetBlipDisplay(blip, Config.Blip.Display)
            SetBlipScale(blip, Config.Blip.Scale)
            SetBlipColour(blip, Config.Blip.Color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(Config.Blip.labels)
            EndTextCommandSetBlipName(blip)
        end

        exports.ox_target:addBoxZone({
            coords = loc.coords,
            size = loc.size,
            rotation = loc.rotation or 0,
            debug = false,
            options = {
                {
                    name = 'gudang_' .. loc.id,
                    icon = 'fa-solid fa-warehouse',
                    label = 'Access Warehouse',
                    onSelect = function()
                        OpenGudangMenu(loc.id, loc.label)
                    end
                }
            }
        })
    end
end)

function OpenGudangMenu(gudangId, gudangLabel)
    local status = lib.callback.await('gudang:checkRental', false, gudangId)
    
    local options = {}
    
    if status.rented then
        local expireDate = status.expires_date
        
        table.insert(options, {
            title = 'Open Warehouse',
            description = status.expired and 'Rental period expired!' or 'Access your item storage',
            icon = 'box-open',
            disabled = status.expired,
            onSelect = function()
                TriggerServerEvent('gudang:openStash', gudangId, status.stash_id)
            end
        })
        
    local infoDesc = 'Expires on: ' .. expireDate
        if status.expired then
            local days = status.expired_days or 0
            if days == 0 then
                infoDesc = 'EXPIRED: Less than 1 day (' .. expireDate .. ')'
            else
                infoDesc = 'EXPIRED: ' .. days .. ' days ago (' .. expireDate .. ')'
            end
        end

        table.insert(options, {
            title = 'Rental Info',
            description = infoDesc,
            icon = 'clock',
            readOnly = true
        })
        
        table.insert(options, {
            title = 'Extend Rental',
            description = 'Cost: $' .. Config.RentPrice .. ' / day',
            icon = 'money-bill',
            onSelect = function()
                local input = lib.inputDialog('Extend Rental', {
                    {type = 'number', label = 'Number of Days', description = 'How many days to extend?', min = 1, max = 30, required = true}
                })
                
                if not input then return end
                local days = math.floor(input[1])
                local cost = days * Config.RentPrice
                
                local alert = lib.alertDialog({
                    header = 'Confirm Extension',
                    content = 'Extend ' .. days .. ' days for $' .. cost .. '?',
                    centered = true,
                    cancel = true
                })
                
                if alert == 'confirm' then
                    TriggerServerEvent('gudang:extend', gudangId, days)
                end
            end
        })

        table.insert(options, {
            title = 'Cancel Rental',
            description = 'Cancel the rental and destroy all items',
            icon = 'trash',
            onSelect = function()
                local alert = lib.alertDialog({
                    header = 'CANCEL RENTAL',
                    content = 'WARNING: This action will DELETE ALL ITEMS in the warehouse and cancel the remaining rental period. This action cannot be undone.\n\nAre you sure?',
                    centered = true,
                    cancel = true,
                    labels = {
                        confirm = 'Yes, Cancel Rental',
                        cancel = 'Cancel'
                    }
                })
                
                if alert == 'confirm' then
                    local input = lib.inputDialog('Final Confirmation', {
                        {
                            type = 'input',
                            label = 'Type "confirm" to continue',
                            description = 'ALL ITEMS WILL BE PERMANENTLY LOST!',
                            required = true
                        }
                    })

                    if input and input[1] == 'confirm' then
                        TriggerServerEvent('gudang:stopRent', gudangId)
                    else
                        lib.notify({type = 'error', description = 'Confirmation failed or canceled'})
                    end
                end
            end
        })
    else
        table.insert(options, {
            title = 'Rent Warehouse',
            description = 'Cost: $' .. Config.RentPrice .. ' / day',
            icon = 'key',
            onSelect = function()
                local input = lib.inputDialog('Rent Warehouse', {
                    {type = 'number', label = 'Number of Days', description = 'How many days to rent?', min = 1, max = 30, required = true}
                })
                
                if not input then return end
                local days = math.floor(input[1])
                local cost = days * Config.RentPrice

                local alert = lib.alertDialog({
                    header = 'Confirm Rental',
                    content = 'Rent ' .. days .. ' days for $' .. cost .. '?',
                    centered = true,
                    cancel = true
                })
                
                if alert == 'confirm' then
                    TriggerServerEvent('gudang:rent', gudangId, days)
                end
            end
        })
    end
    
    lib.registerContext({
        id = 'gudang_menu',
        title = gudangLabel,
        options = options
    })
    
    lib.showContext('gudang_menu')
end

RegisterNetEvent('gudang:client:openInventory', function(stashId)
    ox_inventory:openInventory('stash', stashId)
end)
