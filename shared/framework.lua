UniqueFW = UniqueFW or {}

local function started(res)
    local s = GetResourceState(res)
    return s == 'started' or s == 'starting'
end

local function exists(res)
    local s = GetResourceState(res)
    return s ~= 'missing' and s ~= 'unknown'
end

local function detect()
    local want = tostring(Config.Framework or 'auto'):lower()
    if want == 'qb' or want == 'qbcore' or want == 'qb-core' then return 'qb' end
    if want == 'esx' or want == 'es_extended' then return 'esx' end
    if want == 'legacy' or want == 'essentialmode' then return 'legacy' end
    if started(Config.QB.CoreResource) then return 'qb' end
    if started(Config.ESX.CoreResource) then return 'esx' end
    if started(Config.Legacy.CoreResource) then return 'legacy' end
    if exists(Config.QB.CoreResource) then return 'qb' end
    if exists(Config.ESX.CoreResource) then return 'esx' end
    return 'legacy'
end

UniqueFW.name = detect()
UniqueFW.isQB = UniqueFW.name == 'qb'
UniqueFW.isESX = UniqueFW.name == 'esx'
UniqueFW.isLegacy = UniqueFW.name == 'legacy'

function UniqueFW.coreResource()
    if UniqueFW.isQB then return Config.QB.CoreResource end
    if UniqueFW.isESX then return Config.ESX.CoreResource end
    return Config.Legacy.CoreResource
end
