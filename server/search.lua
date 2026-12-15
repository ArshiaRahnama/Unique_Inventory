local UNIQUE = UNIQUE

local SEARCH_JOBS = { police = true, fbi = true, sheriff = true, mt = true, justice = true, detective = true }
local SEARCH_DISTANCE = 6.0

local function isCuffed(xp)
    if not xp or not xp.get then return false end
    local v = xp.get('Cuff')
    return v == true or v == 1
end

local function isAdmin(src)
    local ok, res = pcall(function() return exports['Unique_AdminPanel']:IsOnDutyAdmin(src) end)
    return ok and res == true
end

local function inGang(xp)
    return xp and xp.gang and xp.gang.name and xp.gang.name ~= 'nogang'
end

local function mayReach(src, target, me, xt)
    if not me or not xt or src == target then return false, 'invalid' end
    local a, b = GetPlayerPed(src), GetPlayerPed(target)
    if a == 0 or b == 0 then return false, 'invalid' end
    if #(GetEntityCoords(a) - GetEntityCoords(b)) > SEARCH_DISTANCE then return false, 'far' end
    if GetPlayerRoutingBucket(src) ~= GetPlayerRoutingBucket(target) then return false, 'far' end
    if IsMilitaryPlayer(xt) and not IsMilitaryPlayer(me) then return false, 'military' end

    local job = me.job and me.job.name
    if job and SEARCH_JOBS[job] then
        if GetConvarInt('unique_inv_search_needs_cuff', 1) == 1 and not isCuffed(xt) then return false, 'notcuffed' end
        return true
    end
    if GetConvarInt('unique_inv_search_gang', 1) == 1 and inGang(me) then
        if isCuffed(xt) or Player(target).state.handsup == true then return true end
        return false, 'nothandsup'
    end
    return false, 'nojob'
end

local function adminOk(src, adminFlag)
    return adminFlag and isAdmin(src)
end

exports('CanSearchPlayer', function(src, target)
    src, target = tonumber(src), tonumber(target)
    if not src or not target then return false end
    if isAdmin(src) then return true end
    return (mayReach(src, target, UNIQUE.player(src), UNIQUE.player(target)))
end)

RegisterServerCallbackSafe('citizen:cuffstatus', function(source, cb, target)
    target = tonumber(target)
    local xt = target and UNIQUE.player(target)
    cb(isCuffed(xt), nil, false)
end)

RegisterServerCallbackSafe('Unique_inventory:getSearchData', function(source, cb, target, admin)
    target = tonumber(target)
    local me = UNIQUE.player(source)
    local xt = target and UNIQUE.player(target)
    local function nothing()
        return { identifier = xt and xt.identifier, job = xt and xt.job or { name = 'unemployed' },
            loadout = {}, inventory = {}, protectedItems = {}, permission_level = 0, scMilitary = false }
    end
    if not me or not xt then return cb(nothing()) end

    if not adminOk(source, admin) then
        local ok = mayReach(source, target, me, xt)
        if not ok then return cb(nothing()) end
        print(('^3[Unique_inventory]^0 search: %s (%s) searched %s'):format(tostring(me.identifier), tostring(me.job and me.job.name), tostring(xt.identifier)))
    end
    cb({
        identifier = xt.identifier, job = xt.job,
        loadout = UNIQUE.decorateLoadout(xt), inventory = xt.inventory or {},
        protectedItems = {}, permission_level = 0, scMilitary = false,
    })
end)

RegisterNetEvent('core:confiscatePlayerItem', function(target, itemType, name, count, serial, admin)
    local src = source
    if UNIQUE.limited(src, 'confiscate', 400) then return end
    target = tonumber(target)
    local me, xt = UNIQUE.player(src), target and UNIQUE.player(target)
    if not me or not xt or src == target or type(name) ~= 'string' then return end

    local adm = adminOk(src, admin)
    if not adm then
        local ok = mayReach(src, target, me, xt)
        if not ok then return UNIQUE.notify(src, 'You are not allowed to search this person') end
        if IsSearchBlocked(name) then return UNIQUE.notify(src, 'This item cannot be taken') end
    end

    if itemType == 'item_standard' then
        local item = xt.getInventoryItem(name)
        if not item or (item.count or 0) < 1 then return end
        if item.canRemove == false and not adm then return end
        local n = UNIQUE.validCount(count, item.count)
        if not n then return end
        if not me.canCarryItem(name, n) then return UNIQUE.notify(src, 'You cannot carry that much') end
        local limit = tonumber(ESX.Items and ESX.Items[name] and ESX.Items[name].limit)
        local mine = me.getInventoryItem(name)
        if limit and limit > 0 and mine and (mine.count or 0) + n > limit then
            return UNIQUE.notify(src, 'You cannot carry more than this')
        end
        xt.removeInventoryItem(name, n)
        me.addInventoryItem(name, n)
        print(('^3[Unique_inventory]^0 confiscate: %s took %s x%d from %s%s'):format(tostring(me.identifier), name, n, tostring(xt.identifier), adm and ' (admin)' or ''))
    elseif itemType == 'item_weapon' then
        local w = UNIQUE.findWeapon(xt, serial, name)
        if not w then return end
        if not adm and IsSearchBlocked(w.name) then return end
        if not me.canCarryItem(w.name, 1) then return UNIQUE.notify(src, 'You cannot carry that much') end
        local ammo, comps = tonumber(w.ammo) or 0, w.components or {}
        local hadBefore = me.countWeapon and me.countWeapon(w.name) or 0
        xt.removeWeapon(w.name, ammo, w.serial)
        TriggerClientEvent('core:removeWeapon', target, w.name, w.serial)
        UNIQUE.forgetSerial(UNIQUE.loadSlots(xt), w.serial)
        UNIQUE.markDirty(xt)
        me.addWeapon(w.name, ammo, w.serial)
        if hadBefore == 0 then
            for _, c in ipairs(comps) do me.addWeaponComponent(w.name, c) end
        end
        print(('^3[Unique_inventory]^0 confiscate: %s took weapon %s (%s) from %s%s'):format(tostring(me.identifier), w.name, tostring(w.serial), tostring(xt.identifier), adm and ' (admin)' or ''))
    else
        return
    end

    TriggerClientEvent('esx:updateInventory', src)
    TriggerClientEvent('esx:updateInventory', target)
    UNIQUE.saveSoon(src)
    UNIQUE.saveSoon(target)
end)
