local function loadESX()
    ESX = UniqueFW.getESX()
end
loadESX()
CreateThread(function()
    while ESX == nil do
        Wait(200)
        loadESX()
    end
end)

local function waitESX() while ESX == nil do Wait(50) end end

local realExports = exports
local stubs = {
    Unique_Clothe = {
        getUsedType = function() return {} end,
        getClotheData = function() return nil end,
        getUsed = function() return {} end,
        getOwnedClotheByType = function() return {} end,
        getOwnedPack = function() return {} end,
        toggleClothe = function() return false end,
        unUseByType = function() end,
    },
    Unique_utils = {
        GetServerOSTime = function() return GetCloudTimeAsInt() end,
        checkncz = function() return false end,
        canAccessToVehicle = function() return true end,
        deactiveArmoredHelmet = function() end,
        checkArmoredHelmetActive = function() return false end,
        getHandupState = function() return false end,
        tradeUICallback = function() end,
        startTrade = function() end,
        me = function() end,
    },
    ['Unique_jobs'] = { notBlackListCoords = function() return true end },
    ['Unique_robbery'] = { doesInRob = function() return false end },
    ['Unique_animmenu'] = { PlayEmote = function() end },
    gangs = { isInGangWorld = function() return false end },
    esx_vehiclecontrol = {
        IsGOV = function() return false end,
        HaveAccess = function() return true end,
    },
}

local originalNames = {
    Unique_Clothe = 'sunset_clothe', Unique_utils = 'sunset_utils', Unique_jobs = 'sun-jobs',
    Unique_robbery = 'sun-robbery', Unique_animmenu = 'sun-animmenu',
}

local resolved = {}
function UniqueFindResource(wanted)
    if GetResourceState(wanted) == 'started' then return wanted end
    local cached = resolved[wanted]
    if cached and GetResourceState(cached) == 'started' then return cached end
    local lowered = wanted:lower()
    for i = 0, GetNumResources() - 1 do
        local res = GetResourceByFindIndex(i)
        if res and res:lower() == lowered and GetResourceState(res) == 'started' then
            resolved[wanted] = res
            print(('^3[%s]^0 "%s" is running as "%s" (different letter case) - using it'):format(GetCurrentResourceName(), wanted, res))
            return res
        end
    end
    return nil
end

exports = setmetatable({}, {
    __call = function(_, ...) return realExports(...) end,
    __index = function(_, res)
        local stub = stubs[res]
        if stub then
            local real = UniqueFindResource(res)
            if real then return realExports[real] end
            local original = originalNames[res]
            if original and GetResourceState(original) == 'started' then
                return realExports[original]
            end
            return setmetatable({}, {
                __index = function(_, fn)
                    local f = stub[fn]
                    return function(_, ...)
                        if f then return f(...) end
                    end
                end,
            })
        end
        return realExports[res]
    end,
})

local UNIQUE_DEBUG = false
if GetResourceState('Unique_utils') ~= 'started' and GetResourceState('sunset_utils') ~= 'started' then
    local controls = {
        f2 = 289, lmenu = 19,
        ['1'] = 157, ['2'] = 158, ['3'] = 160, ['4'] = 164, ['5'] = 165,
        ['6'] = 159, ['7'] = 161, ['8'] = 162, ['9'] = 163,
    }
    CreateThread(function()
        while true do
            Wait(0)
            for name, ctrl in pairs(controls) do

                if IsControlJustPressed(0, ctrl) or IsDisabledControlJustPressed(0, ctrl) then
                    if UNIQUE_DEBUG then print(('[Unique_inventory] KeyDown:%s'):format(name)) end
                    TriggerEvent('KeyDown:' .. name)
                elseif IsControlJustReleased(0, ctrl) or IsDisabledControlJustReleased(0, ctrl) then
                    TriggerEvent('KeyUp:' .. name)

                    TriggerEvent('KeyUP:' .. name)
                end
            end
        end
    end)
end

RegisterCommand('uniqueinv', function() TriggerEvent('KeyDown:f2') end, false)
RegisterCommand('uniqueinv_debug', function()
    UNIQUE_DEBUG = not UNIQUE_DEBUG
    local items = ESX and ESX.getItems and ESX.getItems() or nil
    local function n(t) local c = 0 for _ in pairs(t or {}) do c = c + 1 end return c end
    print('^3[Unique_inventory] debug ' .. (UNIQUE_DEBUG and 'ON' or 'OFF') .. '^7')
    print(('  ESX: %s | items loaded: %s (%d) | isOpen: %s | state.nui: %s | HandCuffed: %s'):format(
        tostring(ESX ~= nil), tostring(items ~= nil), n(items), tostring(isOpen),
        tostring(LocalPlayer.state.nui), tostring(ESX and ESX.GetPlayerData().HandCuffed)))
    print(('  ox_target: %s | ox_lib: %s | essentialmode: %s'):format(
        GetResourceState('ox_target'), GetResourceState('ox_lib'), GetResourceState('essentialmode')))

    local pd = ESX and ESX.GetPlayerData() or {}
    local withCount = 0
    for _, it in ipairs(pd.inventory or {}) do if (it.count or 0) > 0 then withCount = withCount + 1 end end
    print(('  client sees: %d inventory rows (%d with count>0), %d weapons'):format(#(pd.inventory or {}), withCount, #(pd.loadout or {})))

    if ESX then
        ESX.TriggerServerCallback('inventory:getSlots', function(r)
            if not r then print('  ^1server answered NOTHING for inventory:getSlots^7 (check the server console for a red [Unique_inventory] line)') return end
            print(('  server getSlots: maxWeight=%s | weapons=%d'):format(tostring(r.maxWeight), #(r.loadout or {})))
        end)
    end

    local sample = {}
    for _, it in ipairs(pd.inventory or {}) do
        if (it.count or 0) > 0 and #sample < 8 then sample[#sample + 1] = ('%s x%d'):format(it.name, it.count) end
    end
    print('  first client rows: ' .. (#sample > 0 and table.concat(sample, ', ') or '(none)'))
    local clotheRes = UniqueFindResource('Unique_Clothe')
    print(('  Unique_Clothe: %s | job: %s | gang: %s'):format(
        clotheRes and ('started as "' .. clotheRes .. '"') or GetResourceState('Unique_Clothe'), tostring(pd.job and pd.job.name), tostring(pd.gang and pd.gang.name)))
    local like = {}
    for i = 0, GetNumResources() - 1 do
        local res = GetResourceByFindIndex(i)
        if res and res:lower():find('cloth') then like[#like + 1] = res .. '=' .. GetResourceState(res) end
    end
    print('  resources with "cloth" in the name: ' .. (#like > 0 and table.concat(like, ', ') or '(none at all - the folder is not in your resources)'))
    if clotheRes then
        local ok, used = pcall(function() return exports['Unique_Clothe']:getUsed() end)
        local n = 0
        if ok and type(used) == 'table' then for _ in pairs(used) do n = n + 1 end end
        print(('  Unique_Clothe:getUsed() -> %s (%d used pieces)'):format(ok and type(used) or ('ERROR ' .. tostring(used)), n))

        local worn = {}
        if ok and type(used) == 'table' then for name in pairs(used) do worn[#worn + 1] = name end end
        print('  tracked as worn:   ' .. (#worn > 0 and table.concat(worn, ', ') or '(nothing)'))
        local ownedTypes = {}
        for _, t in ipairs({ 'torso', 'tshirt', 'pants', 'shoes', 'helmet', 'mask', 'glasses', 'bag', 'bproof', 'chain', 'watches', 'bracelets', 'ears', 'arms', 'decals' }) do
            local okOwned, list = pcall(function() return exports['Unique_Clothe']:getOwnedClotheByType(t, false) end)
            if okOwned and type(list) == 'table' and #list > 0 then
                local names = {}
                for _, v in ipairs(list) do names[#names + 1] = v.name .. (v.used and '*' or '') end
                ownedTypes[#ownedTypes + 1] = t .. '=' .. table.concat(names, '/')
            end
        end
        print('  owned clothing items (* = worn): ' .. (#ownedTypes > 0 and table.concat(ownedTypes, ' | ') or '(none)'))
        TriggerEvent('skinchanger:getSkin', function(skin)
            if type(skin) ~= 'table' then print('  skin: (skinchanger gave no skin)') return end
            print(('  skin shows: sex=%s torso=%s/%s tshirt=%s/%s pants=%s/%s shoes=%s/%s'):format(
                tostring(skin.sex), tostring(skin.torso_1), tostring(skin.torso_2), tostring(skin.tshirt_1), tostring(skin.tshirt_2),
                tostring(skin.pants_1), tostring(skin.pants_2), tostring(skin.shoes_1), tostring(skin.shoes_2)))
        end)
    end
    print('  Press F2 now - a "KeyDown:f2" line should appear here.')
end, false)
UNIQUE_VERSION = 'stage2-v27'
print(('^2[%s] client compat loaded (%s) - F2 or /uniqueinv to open, /uniqueinv_debug to diagnose^7'):format(GetCurrentResourceName(), UNIQUE_VERSION))

function openTrunk() return false end
function setBag() end
function getRandomRecycle() return nil end
deleteCoords = deleteCoords or {}

local function installHelpers()
    local baseGetPlayerData = ESX.GetPlayerData
    ESX.src = GetPlayerServerId(PlayerId())

    ESX.TriggerServerEvent = function(name, ...) TriggerServerEvent(name, ...) end

    local itemsCache, fetching = nil, false
    ESX.getItems = function()
        if itemsCache then return itemsCache end
        if not fetching then
            fetching = true
            ESX.TriggerServerCallback('Unique_inventory:getItems', function(res)
                itemsCache = res or {}
            end)
        end
        return nil
    end
    ESX.getItem = function(name)
        local it = itemsCache and itemsCache[name]
        if it then return it end
        return { name = name, label = name, weight = 0.5, limit = -1, canRemove = true }
    end
    ESX.getItemWeight = function(name) return ESX.getItem(name).weight or 0.5 end
    ESX.fetchListedItems = function() end

    ESX.GetPlayerState = function(src, key)
        local v = Player(src).state[key]
        if v == nil and key == 'canGive' then return true end
        return v
    end
    ESX.SetPlayerState = function(key, val) LocalPlayer.state:set(key, val, true) end

    local function notify(msg)
        if ESX.ShowNotification then ESX.ShowNotification(tostring(msg)) end
    end
    ESX.Alert = function(_, msg) notify(msg) end
    ESX.notification = function(_, msg) notify(msg) end
    ESX.chatMessage = function(msg) notify(msg) end

    ESX.isDead = function(src)
        if src then
            return ESX.GetPlayerState(src, 'isInjure') or ESX.GetPlayerState(src, 'isDead')
        end
        local pd = baseGetPlayerData and baseGetPlayerData() or {}
        return pd.IsInjure or pd.IsDead or IsEntityDead(PlayerPedId())
    end
    ESX.GetDistance = function(a, b) if a and b then return #(a - b) end end

    ESX.Game = ESX.Game or {}
    ESX.Game.GetPlayersToSend = function(dist)
        local out, me = {}, GetEntityCoords(PlayerPedId())
        for _, p in ipairs(GetActivePlayers()) do
            local ped = GetPlayerPed(p)
            if #(GetEntityCoords(ped) - me) <= (dist or 50.0) then
                out[#out + 1] = GetPlayerServerId(p)
            end
        end
        return out
    end
    ESX.Game.doesPlayerExist = function(id)
        for _, p in ipairs(GetActivePlayers()) do
            if GetPlayerServerId(p) == tonumber(id) then return true end
        end
        return false
    end

    ESX.blockedItems = {
        customtoken = true,
        zombie_head = true,
        decals_m_174_0 = true,
        decals_f_178_0 = true,
        decals_m_181_0 = true,
        decals_m_183_0 = true,

        WEAPON_LUCILLE = true,
        WEAPON_KATANA = true,
        WEAPON_KATANA2 = true,

        persuit_1 = true,
        darktape = true,

        speaker = true,
        tvpub = true,

        sim_912 = true,
        sim_913 = true,
        sim_915 = true,
        sim_917 = true,
        sim_910 = true,
        sim_930 = true,

        chests_1 = true,
        chests_2 = true,
        chests_3 = true,
        chests_4 = true,
    }

    ESX.blockedItemsJob = {

    }

    ESX.blockedItemButCanGive = {
        persuit_1 = true,

        chests_1 = true,
        chests_2 = true,
        chests_3 = true,
        chests_4 = true,
    }

    ESX.blackListSearch = {
        kit50 = true,
        kit100 = true,
        kittire = true,
        cleaner = true,
        adrenaline = true,
        medikit = true,
        bandage = true,
        jack = true,
        compass = true,

        sim_912 = true,
        sim_913 = true,
        sim_915 = true,
        sim_917 = true,
        sim_910 = true,
        sim_930 = true,
        sim_982 = true,
    }

    ESX.militaryJobs = {
        police = true,
        sheriff = true,
        mt = true,
        detective = true,
        fbi = true,
        justice = true,
        offpolice = true,
        offsheriff = true,
        offmt = true,
        offdetective = true,
        offfbi = true,
        offjustice = true,
    }

    ESX.militaryJobs2 = {
        police = true,
        sheriff = true,
        mt = true,
        detective = true,
        fbi = true,
        justice = true,
    }

    ESX.doesBlockedItem = function(name)
        return ESX.blockedItems[name] or ESX.blockedItems[name:lower()]
    end
    ESX.doesBlockedItemJob = function(name, jobName)
        local config = ESX.blockedItemsJob[name] or ESX.blockedItemsJob[name:lower()]
        if not config or not jobName then return false end
        local job = jobName:gsub('off', '')
        for _, j in ipairs(config) do if j == job then return true end end
        return false
    end
    ESX.doesBlockedItemButCanGive = function(name)
        return ESX.blockedItemButCanGive[name] or ESX.blockedItemButCanGive[name:lower()]
    end

    local baseGetWeapon = ESX.GetWeapon
    if baseGetWeapon then
        ESX.GetWeapon = function(name)
            local a, b = baseGetWeapon(name)
            local w = type(a) == 'table' and a or b or {}
            if not w.maxShots and WeaponLife then w.maxShots = WeaponLife.MaxShots(name) end
            return w
        end
    end

    ESX.getCoords = function() return GetEntityCoords(PlayerPedId()) end
    ESX.SetPedArmour = function(ped, armour) SetPedArmour(ped, armour) end
    ESX.isDeadOrCuff = function()
        return ESX.isDead() or (ESX.GetPlayerData().HandCuffed == 1)
    end
    ESX.canInteract = function()
        local ped = PlayerPedId()
        if ESX.isDeadOrCuff() then return false end
        if IsPedFalling(ped) or IsPedRagdoll(ped) or IsPedBeingStunned(ped) then return false end
        return true
    end
    ESX.displayTime = function(time)
        local days = (((time) / 60) / 60) / 24
        local d = math.floor(days)
        local h = math.floor((days - d) * 24)
        local m = math.floor(((days - d) * 24 - h) * 60)
        return string.format('%sD : %sH : %sM', d, h, m)
    end

    local exitGen = 0
    ESX.cancelExitPoint = function() exitGen = exitGen + 1 end
    ESX.registerExitPoint = function(radius, cb)
        exitGen = exitGen + 1
        local gen = exitGen
        CreateThread(function()
            local coords = GetEntityCoords(PlayerPedId())
            while gen == exitGen do
                Wait(100)
                if #(coords - GetEntityCoords(PlayerPedId())) > radius then
                    if cb then
                        cb()
                    else
                        if ESX.UI and ESX.UI.Menu and ESX.UI.Menu.CloseAll then ESX.UI.Menu.CloseAll() end
                        if lib and lib.hideMenu then lib.hideMenu() end
                    end
                    break
                end
            end
        end)
    end

    ESX.Game = ESX.Game or {}
    local baseSpawnObject = ESX.Game.SpawnObject
    if baseSpawnObject then
        ESX.Game.SpawnObject = function(model, coords, cb, await)
            if not await then return baseSpawnObject(model, coords, cb) end
            local p = promise.new()
            baseSpawnObject(model, coords, function(obj)
                if cb then cb(obj) end
                p:resolve(obj)
            end)
            return Citizen.Await(p)
        end
    end
    ESX.Game = ESX.Game or {}
    ESX.Game.DeleteEntity = function(entity)
        if entity and DoesEntityExist(entity) then
            SetEntityAsMissionEntity(entity, false, true)
            DeleteEntity(entity)
        end
    end

    ESX.getWeaponWeight = function(name) return 2.0 end
    ESX.progressCircle = function(ms, canCancel)
        if lib and lib.progressCircle then
            return lib.progressCircle({ duration = ms, position = 'bottom', canCancel = canCancel ~= false,
                disable = { move = true, car = true, combat = true } }) and true or false
        end
        Wait(ms)
        return true
    end

    if ESX.Math and ESX.Math.Round then
        local baseRound = ESX.Math.Round
        ESX.Math.Round = function(value, decimals, floor)
            if floor then
                local m = 10 ^ (decimals or 0)
                return math.floor((tonumber(value) or 0) * m) / m
            end
            return baseRound(value, decimals)
        end
    end

    ESX.DoesHaveItem2 = function(name, count)
        for _, it in ipairs(ESX.GetPlayerData().inventory or {}) do
            if it.name == name then return (it.count or 0) >= (count or 1) end
        end
        return false
    end

    local serverLoadout = nil

    local baseTSC = ESX.TriggerServerCallback
    ESX.TriggerServerCallback = function(name, cb, ...)
        if name == 'inventory:getSlots' then
            return baseTSC(name, function(res)
                if type(res) == 'table' and type(res.loadout) == 'table' then
                    serverLoadout = res.loadout
                end
                cb(res)
            end, ...)
        end
        return baseTSC(name, cb, ...)
    end

    AddEventHandler('Unique_inventory:setLoadout', function(loadout)
        if type(loadout) == 'table' then serverLoadout = loadout end
    end)

    ESX.GetPlayerData = function()
        local d = baseGetPlayerData() or {}
        local src = serverLoadout or d.loadout or {}
        local loadout = {}
        for _, w in ipairs(src) do
            local e = {}
            for k, v in pairs(w) do e[k] = v end
            e.serial = e.serial or ('NOSERIAL-' .. tostring(e.name))
            e.metadata = e.metadata or {}
            e.metadata.serial = e.metadata.serial or e.serial
            e.metadata.shots = e.metadata.shots or 0
            loadout[#loadout + 1] = e
        end
        d.loadout = loadout

        local inv = {}
        for _, it in ipairs(d.inventory or {}) do
            if type(it) == 'table' and type(it.name) == 'string' and it.name ~= '' then
                it.count = tonumber(it.count) or 0
                inv[#inv + 1] = it
            end
        end
        d.inventory = inv
        d.World = d.World or 0
        d.name2 = d.name2 or d.name or GetPlayerName(PlayerId())
        return d
    end
end

if ESX ~= nil then
    installHelpers()
else
    CreateThread(function() waitESX() installHelpers() end)
end

RegisterNetEvent('esx:updateLoadout', function(loadout)
    TriggerEvent('Unique_inventory:setLoadout', loadout)
end)

CreateThread(function()
    while type(loadPlayerInventory) ~= 'function' do Wait(100) end
    local original = loadPlayerInventory
    loadPlayerInventory = function(...)
        local ok, res = xpcall(original, debug.traceback, ...)
        if not ok then
            print(('^1[%s] loadPlayerInventory FAILED:\n%s^7'):format(GetCurrentResourceName(), tostring(res)))
            if ESX and ESX.ShowNotification then ESX.ShowNotification('Failed to load the inventory - check F8') end
            return nil
        end
        return res
    end
end)

CreateThread(function()
    while type(openui) ~= 'function' do Wait(100) end
    local originalOpenui = openui
    openui = function(...)
        local ok, res = xpcall(originalOpenui, debug.traceback, ...)
        if not ok then
            print(('^1[%s] openui FAILED:\n%s^7'):format(GetCurrentResourceName(), tostring(res)))
            SetNuiFocus(false, false)
            SetNuiFocusKeepInput(false)
            SendNUIMessage({ action = 'hideInventory' })
            pcall(originalOpenui, false)
            return nil
        end
        return res
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    LocalPlayer.state:set('nui', nil, false)
    if deletePedScreen then pcall(deletePedScreen) end
    ClearPedTasks(PlayerPedId())
end)

CreateThread(function()
    Wait(8000)
    local me, dups = GetCurrentResourceName(), {}
    for i = 0, GetNumResources() - 1 do
        local res = GetResourceByFindIndex(i)
        if res and res ~= me and GetResourceState(res) == 'started'
            and LoadResourceFile(res, 'client/weapon-slots.lua') and LoadResourceFile(res, 'ui/index.html') then
            dups[#dups + 1] = res
        end
    end
    if #dups > 0 then
        print(('^1[%s] ANOTHER COPY OF THIS INVENTORY IS RUNNING: %s - stop/delete it, two copies fight over F2 and the UI^7'):format(me, table.concat(dups, ', ')))
    end
end)
