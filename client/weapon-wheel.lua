local ammoCache = {}
local lastKey = nil

local function enabled() return GetConvarInt('unique_inv_wheel_sync', GetConvarInt('sun_inv_wheel_sync', 1)) == 1 end

local function managedWeapons()
    local set = {}
    for _, w in ipairs(ESX.GetPlayerData().loadout or {}) do
        if w.name then
            local n = tostring(w.name):upper()

            if not set[n] then set[n] = w end
        end
    end
    return set
end

local function slottedNames()
    local slots = exports[GetCurrentResourceName()]:getWeaponSlot() or {}
    local keys = {}
    for k in pairs(slots) do keys[#keys + 1] = tonumber(k) end
    table.sort(keys)
    local list, want = {}, {}
    for _, k in ipairs(keys) do
        local v = slots[k] or slots[tostring(k)]
        if type(v) == 'table' and v.name then
            local n = tostring(v.name):upper()
            if not want[n] then
                want[n] = true
                list[#list + 1] = n
            end
        end
    end
    return list, want
end

local function takeOff(ped, name)
    local hash = GetHashKey(name)
    if HasPedGotWeapon(ped, hash, false) then
        ammoCache[name] = GetAmmoInPedWeapon(ped, hash)
        RemoveWeaponFromPed(ped, hash)
    end
end

local function giveTo(ped, name, w)
    local hash = GetHashKey(name)
    local ammo = ammoCache[name]
    if ammo == nil then ammo = tonumber(w.ammo) or 0 end
    if ammo < 0 then ammo = 0 end
    GiveWeaponToPed(ped, hash, ammo, false, false)
    SetPedWeaponTintIndex(ped, hash, tonumber(w.tintIndex) or 0)
    for _, comp in ipairs(w.components or {}) do
        local c = ESX.GetWeaponComponent(name, comp)
        if c and c.hash then GiveWeaponComponentToPed(ped, hash, c.hash) end
    end
end

function UniqueSyncWeaponWheel(force)
    if not enabled() or not ESX then return end
    local managed = managedWeapons()
    local list, want = slottedNames()

    local parts = {}
    for _, n in ipairs(list) do parts[#parts + 1] = n end
    local key = table.concat(parts, ',')
    if not force and key == lastKey then return end
    lastKey = key

    local ped = PlayerPedId()
    local _, selected = GetCurrentPedWeapon(ped, true)

    for name in pairs(managed) do
        if not want[name] then takeOff(ped, name) end
    end

    for _, name in ipairs(list) do
        local w = managed[name]
        if w then
            takeOff(ped, name)
            giveTo(ped, name, w)
        end
    end

    if selected and selected ~= 0 and HasPedGotWeapon(ped, selected, false) then
        SetCurrentPedWeapon(ped, selected, true)
    end
end

AddEventHandler('core:client:giveWeapon', function() UniqueSyncWeaponWheel() end)
AddEventHandler('core:client:removeWeapon', function() UniqueSyncWeaponWheel() end)

RegisterNetEvent('esx:addWeapon', function()
    SetTimeout(600, function() UniqueSyncWeaponWheel(true) end)
end)
RegisterNetEvent('esx:removeWeapon', function()
    SetTimeout(600, function() UniqueSyncWeaponWheel(true) end)
end)

local function initialSync()
    CreateThread(function()
        Wait(4000)
        lastKey = nil
        UniqueSyncWeaponWheel(true)
    end)
end
RegisterNetEvent('esx:playerLoaded', initialSync)
AddEventHandler('playerSpawned', initialSync)
CreateThread(function()
    Wait(6000)
    lastKey = nil
    UniqueSyncWeaponWheel(true)
end)

RegisterCommand('uniquewheel', function()
    lastKey = nil
    UniqueSyncWeaponWheel(true)
    local list = slottedNames()
    print(('[%s] weapon wheel synced: %s'):format(GetCurrentResourceName(), #list > 0 and table.concat(list, ', ') or '(no weapon in any slot)'))
end, false)
