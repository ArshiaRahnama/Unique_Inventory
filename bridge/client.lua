local FW = UniqueFW
local QBCore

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

local function qbPlayerData()
    local core = qbCore()
    local pd = core and core.Functions.GetPlayerData() or {}
    local inventory, loadout = {}, {}
    local sums = {}
    for slot, it in pairs(pd.items or {}) do
        local def = qbItemDef(it.name) or {}
        if (it.type or def.type) == 'weapon' then
            local info = it.info or {}
            loadout[#loadout + 1] = {
                name = it.name, label = it.label or def.label, ammo = tonumber(info.ammo) or 0,
                serial = info.serie, components = info.components or {}, slot = slot,
            }
        else
            local row = sums[it.name]
            if not row then
                row = { name = it.name, label = it.label or def.label or it.name, count = 0,
                    weight = (tonumber(def.weight) or 500) / 1000.0, limit = -1, canRemove = true }
                sums[it.name] = row
                inventory[#inventory + 1] = row
            end
            row.count = row.count + (tonumber(it.amount) or 0)
        end
    end
    local job = pd.job or {}
    local jg = type(job.grade) == 'table' and job.grade or {}
    local gang = pd.gang or {}
    local gg = type(gang.grade) == 'table' and gang.grade or {}
    return {
        identifier = pd.citizenid,
        name = pd.charinfo and ((pd.charinfo.firstname or '') .. ' ' .. (pd.charinfo.lastname or '')) or nil,
        inventory = inventory,
        loadout = loadout,
        job = { name = job.name, label = job.label, grade = jg.level or 0, grade_name = jg.name },
        gang = { name = (gang.name and gang.name ~= 'none') and gang.name or 'nogang', grade = gg.level or 0 },
        money = pd.money and pd.money.cash or 0,
        IsDead = pd.metadata and pd.metadata.isdead or false,
        HandCuffed = (pd.metadata and pd.metadata.ishandcuffed) and 1 or 0,
    }
end

local function buildQB()
    local core = qbCore()
    if not core then return nil end
    local esx = {}
    esx.GetPlayerData = qbPlayerData
    esx.ShowNotification = function(msg) core.Functions.Notify(tostring(msg)) end
    esx.TriggerServerCallback = function(name, cb, ...) core.Functions.TriggerCallback(name, cb, ...) end
    esx.GetWeaponLabel = function(name)
        local def = qbItemDef(name)
        return def and def.label or name
    end
    esx.GetWeapon = function(name)
        return { name = name, label = esx.GetWeaponLabel(name), components = {} }
    end
    esx.Math = {
        Round = function(value, decimals)
            local m = 10 ^ (decimals or 0)
            return math.floor((tonumber(value) or 0) * m + 0.5) / m
        end,
    }
    esx.UI = { Menu = {
        CloseAll = function() if lib and lib.hideMenu then lib.hideMenu() end end,
        IsOpen = function() return false end,
        Open = function() end,
    } }
    esx.Game = {
        SpawnObject = function(model, coords, cb)
            local hash = type(model) == 'number' and model or joaat(model)
            lib.requestModel(hash)
            local obj = CreateObject(hash, coords.x, coords.y, coords.z, false, false, false)
            if cb then cb(obj) end
        end,
    }
    return esx
end

local compat

function UniqueFW.getESX()
    if compat then return compat end
    if FW.isLegacy then
        TriggerEvent('esx:getSharedObject', function(obj) compat = obj end)
    elseif FW.isESX then
        local ok, obj = pcall(function() return exports[Config.ESX.CoreResource]:getSharedObject() end)
        if ok and obj then
            compat = setmetatable({}, { __index = obj })
            local baseGet = obj.GetPlayerData
            compat.GetPlayerData = function()
                local d = baseGet() or {}
                d.gang = d.gang or { name = Config.ESX.DefaultGang.name, grade = Config.ESX.DefaultGang.grade }
                return d
            end
        end
    else
        compat = buildQB()
    end
    return compat
end

if FW.isQB then
    RegisterNetEvent('esx:showNotification', function(msg)
        local core = qbCore()
        if core then core.Functions.Notify(tostring(msg)) end
    end)

    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
        TriggerEvent('esx:playerLoaded')
    end)

    RegisterNetEvent('QBCore:Client:OnInventoryUpdate', function()
        TriggerEvent('esx:updateInventory')
    end)
end

if FW.isESX then
    RegisterNetEvent('esx:setInventory', function() TriggerEvent('esx:updateInventory') end)
end
