local FW = UniqueFW
local RES = GetCurrentResourceName()

local real
local QBCore

local function resolveGang(xp)
    if type(Config.ResolveGang) == 'function' then
        local ok, g = pcall(Config.ResolveGang, xp)
        if ok and type(g) == 'table' then return g end
    end
    local d = Config.ESX.DefaultGang
    return { name = d.name, grade = d.grade }
end

local function serial(prefix)
    local chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ0123456789'
    local out = {}
    for i = 1, 10 do
        local n = math.random(1, #chars)
        out[i] = chars:sub(n, n)
    end
    return (prefix and (prefix .. '-') or '') .. table.concat(out)
end

local function countWeapon(xp, name)
    local c = 0
    for _, w in ipairs(xp.loadout or {}) do
        if w.name == name then c = c + 1 end
    end
    return c
end

local function patchESXPlayer(xp)
    if not xp then return nil end
    if not xp.gang then xp.gang = resolveGang(xp) end
    if not xp.getUsedWeight then
        xp.getUsedWeight = xp.getWeight or function() return 0 end
    end
    if not xp.countWeapon then
        xp.countWeapon = function(name) return countWeapon(xp, name) end
    end
    if not xp.get then
        xp.get = function(key)
            if xp.getMeta then return xp.getMeta(key) end
            return nil
        end
    end
    return xp
end

local function buildESX()
    if not real then
        local ok, obj = pcall(function() return exports[Config.ESX.CoreResource]:getSharedObject() end)
        if not ok or not obj then return nil end
        real = obj
    end
    local esx = setmetatable({}, { __index = real })
    esx.GetPlayerFromId = function(id)
        return patchESXPlayer(real.GetPlayerFromId(id))
    end
    esx.GetPlayerFromIdentifier = function(id)
        return patchESXPlayer(real.GetPlayerFromIdentifier(id))
    end
    esx.GenerateWeaponSerial = esx.GenerateWeaponSerial or serial
    esx.SavePlayer = function(src)
        local xp = type(src) == 'table' and src or real.GetPlayerFromId(src)
        if xp and real.SavePlayer then real.SavePlayer(xp) end
    end
    esx.getItemWeight = function(name)
        local it = real.Items and real.Items[name]
        return it and tonumber(it.weight) or 0.5
    end
    esx.getWeaponWeight = function() return Config.QB.DefaultWeaponWeightKg end
    esx.getItem = function(name)
        local it = real.Items and real.Items[name]
        if not it then return nil end
        return { name = name, label = it.label, weight = it.weight, limit = it.limit or -1, canRemove = it.canRemove ~= false }
    end
    esx.getItems = function() return real.Items or {} end
    esx.CreatePickup = function(kind, name, count, label, src)
        if kind == 'item_weapon' then
            local ammo = type(count) == 'table' and (count.ammo or 0) or (tonumber(count) or 0)
            local comps = type(count) == 'table' and count.components or nil
            return real.CreatePickup(kind, name, ammo, label, src, comps)
        end
        return real.CreatePickup(kind, name, count, label, src)
    end
    return esx
end

local function qbCore()
    if QBCore then return QBCore end
    local ok, obj = pcall(function() return exports[Config.QB.CoreResource]:GetCoreObject() end)
    if ok and obj then QBCore = obj end
    return QBCore
end

local function qbItemDef(name)
    local core = qbCore()
    return core and core.Shared and core.Shared.Items and core.Shared.Items[name] or nil
end

local function qbWeightKg(name)
    local def = qbItemDef(name)
    return def and (tonumber(def.weight) or 0) / 1000.0 or 0.5
end

local function qbUsed(P)
    local total = 0.0
    for _, it in pairs(P.PlayerData.items or {}) do
        total = total + qbWeightKg(it.name) * (tonumber(it.amount) or 0)
    end
    return total
end

local function qbIsWeapon(it)
    local def = qbItemDef(it.name)
    return (it.type or (def and def.type)) == 'weapon'
end

local function qbBuildInventory(P)
    local sums, order = {}, {}
    for _, it in pairs(P.PlayerData.items or {}) do
        if not qbIsWeapon(it) then
            local row = sums[it.name]
            if not row then
                local def = qbItemDef(it.name) or {}
                row = { name = it.name, label = it.label or def.label or it.name, count = 0, weight = qbWeightKg(it.name), limit = -1, canRemove = true }
                sums[it.name] = row
                order[#order + 1] = row
            end
            row.count = row.count + (tonumber(it.amount) or 0)
        end
    end
    return order
end

local function qbBuildLoadout(P)
    local out = {}
    for slot, it in pairs(P.PlayerData.items or {}) do
        if qbIsWeapon(it) then
            local info = it.info or {}
            out[#out + 1] = {
                name = it.name,
                label = it.label,
                ammo = tonumber(info.ammo) or 0,
                serial = info.serie,
                components = info.components or {},
                metadata = { serial = info.serie },
                slot = slot,
            }
        end
    end
    return out
end

local function qbPlayer(src)
    local core = qbCore()
    if not core then return nil end
    local P = core.Functions.GetPlayer(src)
    if not P then return nil end

    local xp = { source = src }
    local dyn = {
        identifier = function() return P.PlayerData.citizenid end,
        name = function() return GetPlayerName(src) end,
        job = function()
            local j = P.PlayerData.job or {}
            local g = type(j.grade) == 'table' and j.grade or {}
            return { name = j.name, label = j.label, grade = g.level or 0, grade_name = g.name }
        end,
        gang = function()
            local gg = P.PlayerData.gang or {}
            local g = type(gg.grade) == 'table' and gg.grade or {}
            local name = gg.name
            if not name or name == 'none' then name = 'nogang' end
            return { name = name, grade = g.level or 0 }
        end,
        inventory = function() return qbBuildInventory(P) end,
        loadout = function() return qbBuildLoadout(P) end,
        money = function() return P.PlayerData.money and P.PlayerData.money.cash or 0 end,
    }
    xp.getMaxWeight = function() return Config.QB.MaxWeightKg end
    xp.getUsedWeight = function() return qbUsed(P) end
    xp.getWeight = xp.getUsedWeight
    xp.canCarryItem = function(name, count)
        return qbUsed(P) + qbWeightKg(name) * (tonumber(count) or 1) <= Config.QB.MaxWeightKg + 1e-6
    end
    xp.getInventoryItem = function(name)
        for _, row in ipairs(qbBuildInventory(P)) do
            if row.name == name then return row end
        end
        local def = qbItemDef(name) or {}
        return { name = name, label = def.label or name, count = 0, weight = qbWeightKg(name), limit = -1, canRemove = true }
    end
    xp.addInventoryItem = function(name, count)
        return P.Functions.AddItem(name, tonumber(count) or 1)
    end
    xp.removeInventoryItem = function(name, count)
        return P.Functions.RemoveItem(name, tonumber(count) or 1)
    end
    xp.addWeapon = function(name, ammo, ser)
        return P.Functions.AddItem(name, 1, false, { serie = ser or serial(), ammo = tonumber(ammo) or 0, quality = 100 })
    end
    xp.removeWeapon = function(name, _, ser)
        for slot, it in pairs(P.PlayerData.items or {}) do
            if it.name == name and (not ser or (it.info and it.info.serie == ser)) then
                return P.Functions.RemoveItem(name, 1, slot)
            end
        end
        return false
    end
    xp.countWeapon = function(name) return countWeapon(xp, name) end
    xp.hasWeapon = function(name) return countWeapon(xp, name) > 0 end
    xp.addWeaponComponent = function() end
    xp.addMoney = function(n) return P.Functions.AddMoney('cash', tonumber(n) or 0) end
    xp.removeMoney = function(n) return P.Functions.RemoveMoney('cash', tonumber(n) or 0) end
    xp.get = function(key)
        local meta = P.PlayerData.metadata or {}
        if key == 'Cuff' then return meta.ishandcuffed and 1 or 0 end
        return meta[key]
    end

    return setmetatable(xp, {
        __index = function(_, k)
            local f = dyn[k]
            if f then return f() end
            return nil
        end,
    })
end

local function buildQB()
    local core = qbCore()
    if not core then return nil end
    local esx = {}
    esx.GetPlayerFromId = qbPlayer
    esx.GenerateWeaponSerial = serial
    esx.SavePlayer = function(src)
        local P = core.Functions.GetPlayer(src)
        if P then P.Functions.Save() end
    end
    esx.SavePlayers = function()
        for _, sid in ipairs(GetPlayers()) do
            local P = core.Functions.GetPlayer(tonumber(sid))
            if P then P.Functions.Save() end
        end
    end
    esx.getItemWeight = qbWeightKg
    esx.getWeaponWeight = function() return Config.QB.DefaultWeaponWeightKg end
    esx.getItem = function(name)
        local def = qbItemDef(name)
        if not def then return nil end
        return { name = name, label = def.label, weight = qbWeightKg(name), limit = -1, canRemove = true }
    end
    esx.GetWeaponLabel = function(name)
        local def = qbItemDef(name)
        return def and def.label or name
    end
    esx.CreatePickup = function() end
    esx.Items = setmetatable({}, {
        __index = function(_, name)
            local def = qbItemDef(name)
            if not def then return nil end
            return { label = def.label, weight = qbWeightKg(name), limit = -1, canRemove = true }
        end,
        __pairs = function()
            local items = (qbCore().Shared and qbCore().Shared.Items) or {}
            return function(_, k)
                local nk, def = next(items, k)
                if nk == nil then return nil end
                return nk, { label = def.label, weight = (tonumber(def.weight) or 0) / 1000.0, limit = -1, canRemove = true }
            end, nil, nil
        end,
    })
    return esx
end

local compat

function UniqueFW.getESX()
    if compat then return compat end
    if FW.isLegacy then
        TriggerEvent('esx:getSharedObject', function(obj) compat = obj end)
    elseif FW.isESX then
        compat = buildESX()
    else
        compat = buildQB()
    end
    return compat
end

function UniqueFW.notify(src, msg)
    if FW.isQB then
        TriggerClientEvent('QBCore:Notify', src, tostring(msg))
    else
        TriggerClientEvent('esx:showNotification', src, tostring(msg))
    end
end

local LocalCallbacks, Registered = {}, {}

local function pushLegacy(name)
    local ok, res = pcall(function()
        return exports[Config.Legacy.CoreResource]:RegisterServerCallback(name)
    end)
    if ok and res == true then
        Registered[name] = true
        return true
    end
    return false
end

if FW.isLegacy then
    AddEventHandler('essentialmode:relayServerCallback:' .. RES, function(name, requestId, source, ...)
        local fn = LocalCallbacks[name]
        if not fn then
            return TriggerEvent('essentialmode:relayServerCallbackReply', requestId)
        end
        local replied = false
        local function reply(...)
            if replied then return end
            replied = true
            TriggerEvent('essentialmode:relayServerCallbackReply', requestId, ...)
        end
        local ok, err = pcall(fn, source, reply, ...)
        if not ok then
            print(('^1[%s]^0 error in callback "%s": %s'):format(RES, tostring(name), tostring(err)))
            reply(nil)
        end
    end)

    CreateThread(function()
        while true do
            Wait(5000)
            for name in pairs(LocalCallbacks) do
                if not Registered[name] then pushLegacy(name) end
            end
        end
    end)
end

function RegisterServerCallbackSafe(name, cb)
    if type(name) ~= 'string' or name == '' then
        return print(('^1[%s]^0 RegisterServerCallbackSafe: invalid name'):format(RES))
    end
    if type(cb) ~= 'function' then
        return print(('^1[%s]^0 RegisterServerCallbackSafe(%s): callback is not a function'):format(RES, name))
    end
    LocalCallbacks[name] = cb

    CreateThread(function()
        if FW.isLegacy then
            local waited = 0
            while GetResourceState(Config.Legacy.CoreResource) ~= 'started' and waited < 30000 do
                Wait(100)
                waited = waited + 100
            end
            if GetResourceState(Config.Legacy.CoreResource) == 'started' then pushLegacy(name) end
        elseif FW.isESX then
            local esx
            while not esx do
                esx = UniqueFW.getESX()
                if not esx then Wait(200) end
            end
            real.RegisterServerCallback(name, cb)
            Registered[name] = true
        else
            local core
            while not core do
                core = qbCore()
                if not core then Wait(200) end
            end
            core.Functions.CreateCallback(name, cb)
            Registered[name] = true
        end
    end)
end

function UniqueFW.registerItem(name, label, weight)
    if FW.isLegacy then
        return pcall(function()
            exports[Config.Legacy.CoreResource]:RegisterItem(name, label, weight)
        end)
    end
    return true
end

function UniqueFW.registerUsable(name, handler)
    if FW.isLegacy then
        AddEventHandler('essentialmode:relayUsableItem:' .. RES, function(n, src)
            if n == name then handler(src) end
        end)
        return pcall(function()
            exports[Config.Legacy.CoreResource]:RegisterUsableItemRelay(name)
        end)
    elseif FW.isESX then
        CreateThread(function()
            local esx
            while not esx do
                esx = UniqueFW.getESX()
                if not esx then Wait(200) end
            end
            real.RegisterUsableItem(name, function(src) handler(src) end)
        end)
        return true
    else
        CreateThread(function()
            local core
            while not core do
                core = qbCore()
                if not core then Wait(200) end
            end
            core.Functions.CreateUseableItem(name, function(src) handler(src) end)
        end)
        return true
    end
end

if FW.isQB then
    AddEventHandler('QBCore:Server:PlayerLoaded', function(Player)
        local src = Player and Player.PlayerData and Player.PlayerData.source
        if src then TriggerEvent('esx:playerLoaded', src) end
    end)

    RegisterNetEvent('esx:useItem', function(name)
        local src = source
        local core = qbCore()
        if not core or type(name) ~= 'string' then return end
        local P = core.Functions.GetPlayer(src)
        local item = P and P.Functions.GetItemByName(name)
        if item then
            core.Functions.UseItem(src, item)
        end
    end)
end

if FW.isESX then
    AddEventHandler('esx:playerLoaded', function() end)
end
