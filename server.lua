local function HasRequiredJob(Player)
    if not Config.JobRestriction then return true end
    
    local playerJob = Framework.GetJob(Player)
    for _, job in ipairs(Config.AllowedJobs) do
        if playerJob == job then
            return true
        end
    end
    return false
end

local function IsPlayerInWashZone(src, washIndex)
    local Player = Framework.GetPlayer(src)
    if not Player then return false end
    
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local wash = Config.CarWashes[washIndex]
    
    if not wash then return false end
    
    local distance = #(coords - wash.washZone.coords)
    return distance <= wash.washZone.radius
end

RegisterNetEvent('royal-car-wash:startWash')
AddEventHandler('royal-car-wash:startWash', function(washIndex, washTypeIndex)
    local src = source
    if not src or src <= 0 then return end
    
    local Player = Framework.GetPlayer(src)
    if not Player then return end
    
    if type(washIndex) ~= 'number' or type(washTypeIndex) ~= 'number' then return end
    
    local wash = Config.CarWashes[washIndex]
    local washType = Config.WashTypes[washTypeIndex]
    
    if not wash or not washType then
        Framework.NotifyPlayer(src, 'Invalid wash selection!', 'error')
        return
    end
    
    if not IsPlayerInWashZone(src, washIndex) then
        Framework.NotifyPlayer(src, 'You must be in the wash zone!', 'error')
        return
    end
    
    if Config.JobRestriction and not HasRequiredJob(Player) then
        Framework.NotifyPlayer(src, 'You do not have access to this service!', 'error')
        return
    end
    
    local playerMoney = Framework.GetMoney(Player, 'cash')
    if playerMoney < washType.price then
        Framework.NotifyPlayer(src, 'You do not have enough cash! Need $' .. washType.price, 'error')
        return
    end
    
    Framework.RemoveMoney(Player, 'cash', washType.price, 'car-wash-payment')
    
    Framework.NotifyPlayer(src, 'Payment of $' .. washType.price .. ' processed. Starting wash...', 'success')
    TriggerClientEvent('royal-car-wash:clientStartWash', src, washTypeIndex)
    
    local playerName = Framework.GetPlayerName(Player, src)
    print(('[royal-car-wash] %s (ID: %s) purchased %s for $%d'):format(playerName, src, washType.label, washType.price))
end)

Framework.CreateCallback('royal-car-wash:getPlayerMoney', function(source, cb)
    local Player = Framework.GetPlayer(source)
    if Player then
        cb(Framework.GetMoney(Player, 'cash'))
    else
        cb(0)
    end
end)

Framework.CreateCallback('royal-car-wash:canUseService', function(source, cb)
    local Player = Framework.GetPlayer(source)
    if not Player then
        cb(false)
        return
    end
    
    cb(HasRequiredJob(Player))
end)
