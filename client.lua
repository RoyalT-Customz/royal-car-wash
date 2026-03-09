local PlayerData = {}
local isWashing = false
local washPeds = {}
local washBlips = {}
local currentWashZone = nil

-- Ensure Framework.Notify exists (use rt-notify when bridge didn't set it)
if not Framework then Framework = {} end
if type(Framework.Notify) ~= 'function' then
    Framework.Notify = function(message, ntype, duration)
        local notifType = ntype == 'primary' and 'info' or (ntype or 'info')
        if GetResourceState('rt-notify') == 'started' then
            pcall(function() exports['rt-notify']:Notify(message, notifType, duration or 5000) end)
        elseif lib and lib.notify then
            lib.notify({ title = message, type = notifType, duration = duration or 5000 })
        else
            BeginTextCommandThefeedPostMessagetext('STRING', 0)
            AddTextComponentSubstringPlayerName(message or '')
            EndTextCommandThefeedPostTicker(false, true)
        end
    end
end

local function CreateWashBlips()
    for i, wash in ipairs(Config.CarWashes) do
        local blip = AddBlipForCoord(wash.coords.x, wash.coords.y, wash.coords.z)
        SetBlipSprite(blip, wash.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, wash.blip.scale)
        SetBlipColour(blip, wash.blip.colour)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(wash.blip.label)
        EndTextCommandSetBlipName(blip)
        washBlips[i] = blip
    end
end

local function CreateWashPeds()
    for i, wash in ipairs(Config.CarWashes) do
        RequestModel(wash.ped.model)
        while not HasModelLoaded(wash.ped.model) do
            Wait(1)
        end
        
        local ped = CreatePed(4, wash.ped.model, wash.ped.coords.x, wash.ped.coords.y, wash.ped.coords.z - 1.0, wash.ped.coords.w, false, true)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)
        washPeds[i] = ped
        
        SetModelAsNoLongerNeeded(wash.ped.model)
    end
end

local function ShowWashMenu(washIndex)
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    if vehicle == 0 then
        Framework.Notify('You need to be in a vehicle to use the car wash!', 'error')
        return
    end
    
    if GetPedInVehicleSeat(vehicle, -1) ~= PlayerPedId() then
        Framework.Notify('You need to be the driver to wash the vehicle!', 'error')
        return
    end
    
    local options = {}
    for i, washType in ipairs(Config.WashTypes) do
        options[#options + 1] = {
            title = washType.label,
            description = washType.description .. ' - $' .. washType.price,
            icon = 'fas fa-car',
            onSelect = function()
                TriggerServerEvent('royal-car-wash:startWash', washIndex, i)
            end
        }
    end
    
    lib.registerContext({
        id = 'royal-car-wash-menu',
        title = 'Royal Car Wash Services',
        options = options
    })
    
    lib.showContext('royal-car-wash-menu')
end

local function StartWashAnimation(washType)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if not vehicle or vehicle == 0 then return end
    
    isWashing = true
    
    RequestAnimDict(Config.Animations.washDict)
    while not HasAnimDictLoaded(Config.Animations.washDict) do
        Wait(1)
    end
    
    TaskPlayAnim(ped, Config.Animations.washDict, Config.Animations.washAnim, 8.0, -8.0, washType.duration, Config.Animations.washFlags, 0, false, false, false)
    
    RequestNamedPtfxAsset(Config.Effects.particleDict)
    while not HasNamedPtfxAssetLoaded(Config.Effects.particleDict) do
        Wait(1)
    end
    
    UseParticleFxAsset(Config.Effects.particleDict)
    local particleHandle = StartParticleFxLoopedOnEntity(Config.Effects.particleName, vehicle, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, Config.Effects.particleScale, false, false, false)
    
    local sprayHandle = nil
    if Config.Effects.sprayName and Config.Effects.sprayDict then
        RequestNamedPtfxAsset(Config.Effects.sprayDict)
        while not HasNamedPtfxAssetLoaded(Config.Effects.sprayDict) do
            Wait(1)
        end
        UseParticleFxAsset(Config.Effects.sprayDict)
        sprayHandle = StartParticleFxLoopedOnEntity(Config.Effects.sprayName, vehicle, 0.0, 0.0, 0.3, 0.0, 0.0, 0.0, Config.Effects.sprayScale or 2.5, false, false, false)
    end
    
    if lib.progressBar({
        duration = washType.duration,
        label = 'Washing vehicle...',
        useWhileDead = false,
        canCancel = false,
        disable = {
            car = true,
            move = true,
            combat = true
        }
    }) then
        StopParticleFxLooped(particleHandle, 0)
        if sprayHandle then StopParticleFxLooped(sprayHandle, 0) end
        ClearPedTasks(ped)
        
        SetVehicleDirtLevel(vehicle, (1.0 - washType.dirtRemoval) * 15.0)
        
        if washType.repairDamage then
            SetVehicleFixed(vehicle)
            SetVehicleDeformationFixed(vehicle)
        end
        
        Framework.Notify('Vehicle washed successfully!', 'success')
    else
        StopParticleFxLooped(particleHandle, 0)
        if sprayHandle then StopParticleFxLooped(sprayHandle, 0) end
        ClearPedTasks(ped)
        Framework.Notify('Wash cancelled!', 'error')
    end
    
    isWashing = false
end

CreateThread(function()
    CreateWashBlips()
    CreateWashPeds()
    
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local inVehicle = IsPedInAnyVehicle(ped, false)
        
        for i, wash in ipairs(Config.CarWashes) do
            local distance = #(pos - wash.coords)
            
            if distance < Config.MaxDistance then
                sleep = 0
                
                if inVehicle then
                    local washZoneDistance = #(pos - wash.washZone.coords)
                    
                    if washZoneDistance <= wash.washZone.radius then
                        currentWashZone = i
                        DrawMarker(
                            wash.marker.type,
                            wash.washZone.coords.x,
                            wash.washZone.coords.y,
                            wash.washZone.coords.z - 1.0,
                            0.0, 0.0, 0.0,
                            0.0, 0.0, 0.0,
                            wash.marker.size.x,
                            wash.marker.size.y,
                            wash.marker.size.z,
                            wash.marker.color.r,
                            wash.marker.color.g,
                            wash.marker.color.b,
                            wash.marker.color.a,
                            false, true, 2, false, nil, nil, false
                        )
                        
                        if not isWashing then
                            lib.showTextUI('[E] - Open Car Wash Menu', {
                                position = 'top-center',
                                icon = 'fas fa-car-wash'
                            })
                            
                            if IsControlJustReleased(0, 38) then
                                lib.hideTextUI()
                                ShowWashMenu(i)
                            end
                        end
                    else
                        if currentWashZone == i then
                            currentWashZone = nil
                            lib.hideTextUI()
                        end
                    end
                else
                    local pedCoords = vector3(wash.ped.coords.x, wash.ped.coords.y, wash.ped.coords.z)
                    local pedDistance = #(pos - pedCoords)
                    if pedDistance <= Config.InteractionDistance then
                        DrawMarker(
                            2, wash.ped.coords.x, wash.ped.coords.y, wash.ped.coords.z + 1.0,
                            0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                            0.3, 0.3, 0.3,
                            255, 255, 255, 100,
                            false, true, 2, false, nil, nil, false
                        )
                        
                        lib.showTextUI('[E] - Talk to Attendant', {
                            position = 'top-center',
                            icon = 'fas fa-user'
                        })
                        
                        if IsControlJustReleased(0, 38) then
                            lib.hideTextUI()
                            Framework.Notify('Drive your vehicle into the wash zone to get started!', 'primary')
                        end
                    else
                        lib.hideTextUI()
                    end
                end
            end
        end
        
        Wait(sleep)
    end
end)

RegisterNetEvent('royal-car-wash:playerLoaded', function()
    PlayerData = Framework.GetPlayerData()
end)

RegisterNetEvent('royal-car-wash:playerUnloaded', function()
    PlayerData = {}
end)

RegisterNetEvent('royal-car-wash:jobUpdated', function(JobInfo)
    PlayerData.job = JobInfo
end)

RegisterNetEvent('royal-car-wash:clientStartWash', function(washTypeIndex)
    local washType = Config.WashTypes[washTypeIndex]
    if washType then
        StartWashAnimation(washType)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    for i = 1, #washBlips do
        if DoesBlipExist(washBlips[i]) then
            RemoveBlip(washBlips[i])
        end
    end
    
    for i = 1, #washPeds do
        if DoesEntityExist(washPeds[i]) then
            DeleteEntity(washPeds[i])
        end
    end
    
    lib.hideTextUI()
end)
