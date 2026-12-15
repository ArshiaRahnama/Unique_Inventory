function DLog(fmt, ...)
    if Config and Config.DebugLock then
        local ok, msg = pcall(string.format, fmt, ...)
        print('^5[LOCKDBG]^0 ' .. (ok and msg or tostring(fmt)))
    end
end

function IsGangItemLocked(xPlayer, itemName, armoryKey)
    if not xPlayer or not xPlayer.gang or not itemName then return false end

    local locked = false
    local answered = false
    TriggerEvent('Unique_ALLGangs:checkItemAccess', xPlayer.source, xPlayer.gang.name, itemName, function(allowed)
        answered = true
        locked = not (allowed and true or false)
    end, armoryKey)

    DLog('GANG item=%s gang=%s grade=%s answered=%s locked=%s', tostring(itemName), tostring(xPlayer.gang.name), tostring(xPlayer.gang.grade), tostring(answered), tostring(locked))
    if not answered then return false end
    return locked
end

function GetJobGradePerm(job, grade, column)
    if column ~= 'weapons' and column ~= 'items' then return {}, false end
    local row = MySQL.Sync.fetchAll('SELECT `' .. column .. '` AS v FROM job_grades WHERE job_name = @j AND grade = @g LIMIT 1',
        { ['@j'] = job, ['@g'] = tonumber(grade) or 0 })
    if not row or not row[1] then
        DLog('JOBPERM %s job=%s grade=%s -> NO job_grades ROW (fail-open)', column, tostring(job), tostring(grade))
        return {}, false
    end
    local list = {}
    local raw = row[1].v
    DLog('JOBPERM %s job=%s grade=%s raw=%s', column, tostring(job), tostring(grade), tostring(raw))
    if raw and raw ~= '' then
        local ok, dec = pcall(json.decode, raw)
        if ok and type(dec) == 'table' then list = dec end
    end
    return list, true
end

function IsJobItemLocked(xPlayer, itemName)
    if not xPlayer or not xPlayer.job or not itemName then return false end
    local lname = string.lower(itemName)

    local jobTable = Config.JobStockMinGrade and Config.JobStockMinGrade[xPlayer.job.name]
    if jobTable then
        local minGrade = jobTable[lname]
        if minGrade ~= nil and (tonumber(xPlayer.job.grade) or 0) < minGrade then DLog('JOBITEM %s LOCKED by Config.JobStockMinGrade (need grade %s, have %s)', lname, tostring(minGrade), tostring(xPlayer.job.grade)) return true end
    end

    local list, found = GetJobGradePerm(xPlayer.job.name, xPlayer.job.grade, 'items')
    if not found then return false end
    for _, row in ipairs(list) do
        if row.name and string.lower(row.name) == lname then
            DLog('JOBITEM %s job=%s grade=%s status=%s -> locked=%s', lname, xPlayer.job.name, tostring(xPlayer.job.grade), tostring(row.status), tostring(row.status ~= true))
            return row.status ~= true
        end
    end
    DLog('JOBITEM %s job=%s grade=%s NOT in rank list -> locked=true', lname, xPlayer.job.name, tostring(xPlayer.job.grade))
    return true
end

function ResolveGangStoreName(xPlayer, armoryKey)
    if not xPlayer or not xPlayer.gang then return nil end
    local answered, name = false, nil
    TriggerEvent('Unique_ALLGangs:getArmoryStore', xPlayer.source, xPlayer.gang.name, armoryKey, function(n) answered = true name = n end)
    DLog('RESOLVE gang store src=%s gang=%s key=%s answered=%s -> %s', tostring(xPlayer.source), tostring(xPlayer.gang.name), tostring(armoryKey), tostring(answered), tostring(name))
    if not answered then
        if armoryKey ~= nil then return nil end
        return 'gang_' .. string.lower(xPlayer.gang.name)
    end
    return name
end
