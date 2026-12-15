local function getInventory(name)
    local inv
    TriggerEvent('esx_addoninventory:getSharedInventory', name, function(i) inv = i end)
    return inv
end

local function getStore(name)
    local st
    TriggerEvent('esx_datastore:getSharedDataStore', name, function(s) st = s end)
    return st
end

local creating = {}

function EnsureGangStores(gangName, storeName)
    if type(gangName) ~= 'string' or gangName == '' then return nil, nil end
    local name = (type(storeName) == 'string' and storeName ~= '') and string.lower(storeName) or ('gang_' .. string.lower(gangName))

    local waited = 0
    while creating[name] and waited < 5000 do Wait(25) waited = waited + 25 end
    creating[name] = true
    local ok, a, b = pcall(function() return EnsureGangStoresUnlocked(name) end)
    creating[name] = nil
    if not ok then error(a, 0) end
    return a, b
end

function EnsureGangStoresUnlocked(name)

    local inventory = getInventory(name)
    local store = getStore(name)

    if not inventory then
        MySQL.Sync.execute("INSERT IGNORE INTO addon_inventory (name, label, shared) VALUES (@n, 'gang', 1)", { ['@n'] = name })
        TriggerEvent('esx_addoninventory:addGang', name)
        inventory = getInventory(name)
        if inventory then

            local rows = MySQL.Sync.fetchAll('SELECT name, count FROM addon_inventory_items WHERE inventory_name = @n', { ['@n'] = name }) or {}
            for _, r in ipairs(rows) do
                inventory.items[#inventory.items + 1] = {
                    name = r.name,
                    count = tonumber(r.count) or 0,
                    label = GetCachedItemLabel and GetCachedItemLabel(r.name) or r.name,
                }
            end
        end
    end

    if not store then
        MySQL.Sync.execute("INSERT IGNORE INTO datastore (name, label, shared) VALUES (@n, 'gang', 1)", { ['@n'] = name })

        local existing = MySQL.Sync.fetchScalar('SELECT data FROM datastore_data WHERE name = @n AND owner IS NULL LIMIT 1', { ['@n'] = name })
        if existing == nil then
            MySQL.Sync.execute("INSERT INTO datastore_data (name, owner, data) VALUES (@n, NULL, '{}')", { ['@n'] = name })
        end
        TriggerEvent('esx_datastore:addGang', name)
        store = getStore(name)
        if store and type(existing) == 'string' and existing ~= '' then
            local ok, decoded = pcall(json.decode, existing)
            if ok and type(decoded) == 'table' then
                for k, v in pairs(decoded) do store.data[k] = v end
            end
        end
    end

    return inventory, store
end

exports('AddGangArmoryItem', function(gangName, itemName, count, storeName)
    count = math.floor(tonumber(count) or 0)
    if type(itemName) ~= 'string' or itemName == '' or count <= 0 then return false, 'bad item/count' end
    local ok, inventory = pcall(EnsureGangStores, gangName, storeName)
    if not ok or not inventory then return false, 'gang store unavailable' end
    inventory.addItem(itemName, count)
    return true
end)

exports('AddGangArmoryWeapon', function(gangName, weaponName, count, storeName)
    count = math.floor(tonumber(count) or 0)
    if type(weaponName) ~= 'string' or weaponName == '' or count <= 0 then return false, 'bad weapon/count' end
    local ok, _, store = pcall(EnsureGangStores, gangName, storeName)
    if not ok or not store then return false, 'gang store unavailable' end
    local upper = string.upper(weaponName)
    local weapons = store.get('weapons') or {}
    local found = false
    for i = 1, #weapons do
        if string.upper(weapons[i].name) == upper then
            weapons[i].count = (tonumber(weapons[i].count or weapons[i].ammo) or 0) + count
            weapons[i].ammo = nil
            found = true
            break
        end
    end
    if not found then table.insert(weapons, { name = upper, count = count }) end
    store.set('weapons', weapons)
    return true
end)

exports('GetGangArmoryItemCount', function(gangName, itemName, storeName)
    if type(itemName) ~= 'string' or itemName == '' then return 0 end
    local ok, inventory = pcall(EnsureGangStores, gangName, storeName)
    if not ok or not inventory then return 0 end
    local item = inventory.getItem(itemName)
    return item and tonumber(item.count) or 0
end)

exports('RemoveGangArmoryItem', function(gangName, itemName, count, storeName)
    count = math.floor(tonumber(count) or 0)
    if type(itemName) ~= 'string' or itemName == '' or count <= 0 then return false end
    local ok, inventory = pcall(EnsureGangStores, gangName, storeName)
    if not ok or not inventory then return false end
    local item = inventory.getItem(itemName)
    if not item or (tonumber(item.count) or 0) < count then return false end
    inventory.removeItem(itemName, count)
    return true
end)

exports('RemoveGangArmoryWeapon', function(gangName, weaponName, count, storeName)
    count = math.floor(tonumber(count) or 0)
    if type(weaponName) ~= 'string' or weaponName == '' or count <= 0 then return false end
    local ok, _, store = pcall(EnsureGangStores, gangName, storeName)
    if not ok or not store then return false end
    local upper = string.upper(weaponName)
    local weapons = store.get('weapons') or {}
    for i = 1, #weapons do
        if string.upper(weapons[i].name) == upper then
            local have = tonumber(weapons[i].count or weapons[i].ammo) or 0
            if have < count then return false end
            weapons[i].count = have - count
            weapons[i].ammo = nil
            if weapons[i].count <= 0 then table.remove(weapons, i) end
            store.set('weapons', weapons)
            return true
        end
    end
    return false
end)

exports('GetGangArmoryContents', function(gangName, storeName)
    local out = { items = {}, weapons = {} }
    local ok, inventory, store = pcall(EnsureGangStores, gangName, storeName)
    if not ok or not inventory then return out end
    for _, it in ipairs(inventory.items or {}) do
        if (tonumber(it.count) or 0) > 0 then out.items[#out.items + 1] = { name = it.name, count = tonumber(it.count) } end
    end
    local weapons = (store and store.get('weapons')) or {}
    for _, w in ipairs(weapons) do
        local n = tonumber(w.count or w.ammo) or 0
        if n > 0 then out.weapons[#out.weapons + 1] = { name = string.upper(w.name), count = n } end
    end
    return out
end)
