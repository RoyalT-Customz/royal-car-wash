-- Framework Bridge System
-- Automatically detects QBCore or ESX and provides unified interface

Framework = {}
Framework.Type = nil
Framework.Object = nil

-- Detect which framework is running
local function DetectFramework()
    local qbSuccess, qbCore = pcall(function() return exports['qb-core']:GetCoreObject() end)
    if qbSuccess and qbCore then
        Framework.Type = 'QBCore'
        Framework.Object = qbCore
        return
    end
    
    local esxSuccess, esx = pcall(function() return exports['es_extended']:getSharedObject() end)
    if esxSuccess and esx then
        Framework.Type = 'ESX'
        Framework.Object = esx
        return
    end
    
    print('^1[royal-car-wash] ERROR: No compatible framework detected! Install QBCore or ESX.^0')
end

DetectFramework()

-- Client-side functions
if IsDuplicityVersion() == 0 then
    -- Notification: rt-notify (primary), fallback so it's never nil
    function Framework.Notify(message, ntype, duration)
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
    
    -- Get player data
    function Framework.GetPlayerData()
        if Framework.Type == 'QBCore' then
            return Framework.Object.Functions.GetPlayerData()
        elseif Framework.Type == 'ESX' then
            return Framework.Object.GetPlayerData()
        end
        return {}
    end
    
    -- Trigger callback
    function Framework.TriggerCallback(name, cb, ...)
        if Framework.Type == 'QBCore' then
            Framework.Object.Functions.TriggerCallback(name, cb, ...)
        elseif Framework.Type == 'ESX' then
            Framework.Object.TriggerServerCallback(name, cb, ...)
        end
    end
    
    -- Register player load events
    if Framework.Type == 'QBCore' then
        RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
            TriggerEvent('royal-car-wash:playerLoaded')
        end)
        
        RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
            TriggerEvent('royal-car-wash:playerUnloaded')
        end)
        
        RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
            TriggerEvent('royal-car-wash:jobUpdated', JobInfo)
        end)
    elseif Framework.Type == 'ESX' then
        RegisterNetEvent('esx:playerLoaded', function(xPlayer)
            TriggerEvent('royal-car-wash:playerLoaded')
        end)
        
        RegisterNetEvent('esx:onPlayerLogout', function()
            TriggerEvent('royal-car-wash:playerUnloaded')
        end)
        
        RegisterNetEvent('esx:setJob', function(job)
            TriggerEvent('royal-car-wash:jobUpdated', job)
        end)
    end
end

-- Server-side functions
if IsDuplicityVersion() == 1 then
    -- Get player from source
    function Framework.GetPlayer(source)
        if Framework.Type == 'QBCore' then
            return Framework.Object.Functions.GetPlayer(source)
        elseif Framework.Type == 'ESX' then
            return Framework.Object.GetPlayerFromId(source)
        end
        return nil
    end
    
    -- Get player money
    function Framework.GetMoney(Player, moneyType)
        if Framework.Type == 'QBCore' then
            moneyType = moneyType or 'cash'
            return Player.PlayerData.money[moneyType] or 0
        elseif Framework.Type == 'ESX' then
            if moneyType == 'cash' or moneyType == 'money' then
                return Player.getMoney()
            elseif moneyType == 'bank' then
                return Player.getAccount('bank').money
            end
        end
        return 0
    end
    
    -- Remove money from player
    function Framework.RemoveMoney(Player, moneyType, amount, reason)
        if Framework.Type == 'QBCore' then
            moneyType = moneyType or 'cash'
            return Player.Functions.RemoveMoney(moneyType, amount, reason or 'car-wash')
        elseif Framework.Type == 'ESX' then
            if moneyType == 'cash' or moneyType == 'money' then
                Player.removeMoney(amount)
            elseif moneyType == 'bank' then
                Player.removeAccountMoney('bank', amount)
            end
            return true
        end
        return false
    end
    
    -- Add money to player
    function Framework.AddMoney(Player, moneyType, amount, reason)
        if Framework.Type == 'QBCore' then
            moneyType = moneyType or 'cash'
            return Player.Functions.AddMoney(moneyType, amount, reason or 'car-wash')
        elseif Framework.Type == 'ESX' then
            if moneyType == 'cash' or moneyType == 'money' then
                Player.addMoney(amount)
            elseif moneyType == 'bank' then
                Player.addAccountMoney('bank', amount)
            end
            return true
        end
        return false
    end
    
    -- Get player job
    function Framework.GetJob(Player)
        if Framework.Type == 'QBCore' then
            return Player.PlayerData.job.name
        elseif Framework.Type == 'ESX' then
            return Player.getJob().name
        end
        return nil
    end
    
    -- Get player name
    function Framework.GetPlayerName(Player, source)
        if Framework.Type == 'QBCore' then
            local charinfo = Player.PlayerData.charinfo
            return charinfo.firstname .. ' ' .. charinfo.lastname
        elseif Framework.Type == 'ESX' then
            return Player.getName()
        end
        return 'Unknown'
    end
    
    -- Notify player (rt-notify)
    function Framework.NotifyPlayer(source, message, ntype, duration)
        local notifType = ntype == 'primary' and 'info' or (ntype or 'info')
        if GetResourceState('rt-notify') == 'started' then
            pcall(function() exports['rt-notify']:Notify(source, message, notifType, duration or 5000) end)
        elseif Framework.Type == 'QBCore' then
            TriggerClientEvent('QBCore:Notify', source, message, ntype)
        elseif Framework.Type == 'ESX' then
            TriggerClientEvent('esx:showNotification', source, message)
        end
    end
    
    -- Create callback
    function Framework.CreateCallback(name, cb)
        if Framework.Type == 'QBCore' then
            Framework.Object.Functions.CreateCallback(name, cb)
        elseif Framework.Type == 'ESX' then
            Framework.Object.RegisterServerCallback(name, cb)
        end
    end
end
