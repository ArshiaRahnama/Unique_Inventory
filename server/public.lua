local UNIQUE = UNIQUE

local DEFAULT_RADIUS, RECYCLE_RADIUS, DEFAULT_MAX_KG = 6.0, 15.0, 200.0
local registry = {}

local function keyOf(name) return 'public-' .. tostring(name) end
local function nameOf(key) return type(key) == 'string' and key:match('^public%-(.+)$') or nil end
local function recycleId(name) return tonumber(tostring(name):match('^recycle:(%d+)$')) end

local function playerNear(src, c, radius)
    local ped = GetPlayerPed(src)
    if ped == 0 or not c then return false end
    local me = GetEntityCoords(ped)
    return #(vector3(c.x, c.y, c.z) - me) <= radius
end

local function stashCoords(r)
    if r.coords then return r.coords end
    if r.netId then
        local ent = NetworkGetEntityFromNetworkId(r.netId)
        if ent and ent ~= 0 and DoesEntityExist(ent) then return GetEntityCoords(ent) end
    end
    return nil
end

local function expired(r)
    return r.expiresAt and r.expiresAt <= os.time()
end

local function authorize(src, key)
    local name = nameOf(key)
    if not name or #name > 100 then return false end
    local rid = recycleId(name)
    if rid then
        local c = recycleCoords and recycleCoords[rid]
        return c ~= nil and playerNear(src, c, RECYCLE_RADIUS)
    end
    local r = registry[name]
    if not r or expired(r) then return false end
    if r.anywhere then return true end
    local c = stashCoords(r)
    return c ~= nil and playerNear(src, c, r.radius or DEFAULT_RADIUS)
end

UniqueStash.register('public-', { authorize = function(src, key) return authorize(src, key) end })

local function recycleDestroy(src, xp, data)
    if UNIQUE.isWeaponName(data.name) then
        UNIQUE.notify(src, 'Weapons cannot be recycled')
        return false
    end
    local item
    for _, row in ipairs(xp.inventory or {}) do
        if row.name == data.name and not row.info then item = row break end
    end
    if not item or item.canRemove == false then return false end
    for _, row in ipairs(xp.inventory or {}) do
        if row.name == data.name and row.info then
            UNIQUE.notify(src, 'This item (e.g. a car key) cannot be recycled')
            return false
        end
    end
    local count = UNIQUE.validCount(data.count, item.count)
    if not count then return false end
    xp.removeInventoryItem(data.name, count)
    print(('^3[Unique_inventory]^0 recycle: %s destroyed %s x%d'):format(tostring(xp.identifier), data.name, count))
    return true
end

RegisterNetEvent('inventory-public:put', function(name, data)
    local src = source
    if UNIQUE.limited(src, 'publicput', 300) then return end
    local key = keyOf(name)
    local xp = UNIQUE.player(src)
    if not xp or type(data) ~= 'table' or type(data.name) ~= 'string' or not authorize(src, key) then return end
    if IsMilitaryPlayer(xp) and not recycleId(name) then
        return UNIQUE.notify(src, 'Military members cannot put items into loot')
    end
    if recycleId(name) then
        if recycleDestroy(src, xp, data) then
            TriggerClientEvent('esx:updateInventory', src)
            UNIQUE.saveSoon(src)
        end
        return
    end
    UniqueStash.put(src, key, data, (registry[name] and registry[name].maxWeight) or DEFAULT_MAX_KG)
end)

RegisterNetEvent('inventory-public:get', function(name, data)
    local src = source
    if UNIQUE.limited(src, 'publicget', 300) then return end
    local key = keyOf(name)
    if recycleId(name) or not authorize(src, key) then return end
    UniqueStash.take(src, key, data)
end)

RegisterNetEvent('inventory-public:updateSlot', function(name, data)
    local src = source
    if UNIQUE.limited(src, 'publicslot', 150) then return end
    local key = keyOf(name)
    if recycleId(name) or not authorize(src, key) then return end
    UniqueStash.setSlot(src, key, data)
end)

RegisterServerCallbackSafe('inventory-public:getInventory', function(source, cb, name)
    local key = keyOf(name)
    if recycleId(name) or not authorize(source, key) then return cb({ items = {}, weapons = {}, slots = {} }) end
    local st = UniqueStash.load(key)
    local items, weapons = {}, {}
    for _, it in ipairs(st.items) do items[#items + 1] = { name = it.name, count = it.count } end
    for _, w in ipairs(st.weapons) do
        local m = UNIQUE.weaponMeta and UNIQUE.weaponMeta(w.serial, w.name)
        weapons[#weapons + 1] = { name = w.name, count = 1, ammo = w.ammo or 0, components = w.components or {},
            metadata = { serial = w.serial, shots = m and m.shots or 0, expireTS = m and m.expireTS or nil } }
    end
    cb({ items = items, weapons = weapons, slots = st.slots, weight = UniqueStash.weight(st) })
end)

local function fillStash(key, opts)
    local st = UniqueStash.load(key)
    for _, it in ipairs(opts.items or {}) do
        if type(it.name) == 'string' and (tonumber(it.count) or 0) > 0 then
            UniqueStash.addItem(st, it.name, math.floor(it.count))
        end
    end
    for _, w in ipairs(opts.weapons or {}) do
        if type(w) == 'table' and w.name and w.serial then
            st.weapons[#st.weapons + 1] = { name = w.name, ammo = tonumber(w.ammo) or 0, serial = w.serial,
                components = w.components or {}, tintIndex = w.tintIndex }
        end
    end
    UniqueStash.touch(key)
end

local function createPublic(name, opts)
    opts = type(opts) == 'table' and opts or {}
    if type(name) ~= 'string' or name == '' or #name > 100 or recycleId(name) then return false end
    registry[name] = {
        coords = opts.coords, netId = opts.netId, radius = tonumber(opts.radius) or DEFAULT_RADIUS,
        maxWeight = tonumber(opts.maxWeight) or DEFAULT_MAX_KG, anywhere = opts.anywhere == true,
        expiresAt = tonumber(opts.ttl) and (os.time() + math.floor(opts.ttl)) or nil,
    }
    fillStash(keyOf(name), opts)
    return true
end
exports('CreatePublicInventory', createPublic)

local function deletePublic(name)
    registry[name] = nil
    UniqueStash.delete(keyOf(name))
    return true
end
exports('DeletePublicInventory', deletePublic)

exports('AddToPublicInventory', function(name, opts)
    if not registry[name] then return false end
    fillStash(keyOf(name), type(opts) == 'table' and opts or {})
    return true
end)

exports('GetPublicInventory', function(name)
    if not registry[name] then return nil end
    local st = UniqueStash.load(keyOf(name))
    return { items = st.items, weapons = st.weapons }
end)

CreateThread(function()
    while true do
        Wait(60 * 1000)
        for name, r in pairs(registry) do
            if expired(r) then deletePublic(name) end
        end
    end
end)

CreateThread(function()
    Wait(15000)
    local ok, rows = pcall(function()
        return MySQL.Sync.fetchAll("SELECT skey FROM unique_stash WHERE skey LIKE 'public-%'", {})
    end)
    if not ok or type(rows) ~= 'table' then return end
    local removed = 0
    for _, r in ipairs(rows) do
        local name = nameOf(r.skey)
        if name and not registry[name] then
            UniqueStash.delete(r.skey)
            removed = removed + 1
        end
    end
    if removed > 0 then print(('^3[Unique_inventory]^0 removed %d orphaned public stash(es) from unique_stash'):format(removed)) end
end)
