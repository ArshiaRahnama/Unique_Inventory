WeaponLife = {

    defaultDays = false,
    groupDays = {
        melee   = false,
        pistol  = false,
        smg     = false,
        rifle   = false,
        shotgun = false,
        sniper  = false,
        other   = false,
    },
    days = {

        WEAPON_PETROLCAN = false, WEAPON_FIREEXTINGUISHER = false, WEAPON_PARACHUTE = false,
        WEAPON_FLARE = false, WEAPON_FLASHLIGHT = false, WEAPON_BALL = false, WEAPON_SNOWBALL = false,
        WEAPON_UNARMED = false,
    },

    noExpirePrefixes = { 'DOJ-', 'GANG-' },

    tiers = {
        { id = 'permanent', days = nil, label = 'Permanent',   cost = 1.0 },
        { id = 'd7',        days = 7,   label = '7 days',  cost = 0.7 },
        { id = 'd3',        days = 3,   label = '3 days',  cost = 0.5 },
    },

    deleteExpired = true,

    maxShotsDefault = 500,
    maxShots = {

    },

    brokenBlocksFiring = true,

    cleaner = { item = 'gun_cleaner', label = 'Gun Cleaner', weight = 0.3, seconds = 8 },

    craftedAmmo = 250,

    sweepSeconds = 60,
}

function WeaponLife.MaxShots(name)
    return WeaponLife.maxShots[tostring(name or ''):upper()] or WeaponLife.maxShotsDefault
end

function WeaponLife.GroupOf(name)
    local n = tostring(name or ''):upper():gsub('^WEAPON_', '')
    local melee = { KNIFE=1, DAGGER=1, MACHETE=1, BAT=1, CROWBAR=1, HAMMER=1, KNUCKLE=1, NIGHTSTICK=1, GOLFCLUB=1,
        HATCHET=1, BATTLEAXE=1, POOLCUE=1, WRENCH=1, SWITCHBLADE=1, BOTTLE=1, FLASHLIGHT=1, STONE_HATCHET=1, CANDYCANE=1 }
    if melee[n] then return 'melee' end
    if n:find('SNIPER') or n:find('MARKSMAN') then return 'sniper' end
    if n:find('SHOTGUN') then return 'shotgun' end
    if n:find('PDW') or n:find('SMG') or n:find('MACHINEPISTOL') or n:find('GUSENBERG') then return 'smg' end
    if n:find('RIFLE') or n:find('CARBINE') or n:find('MUSKET') then return 'rifle' end
    if n:find('PISTOL') or n:find('REVOLVER') or n:find('DOUBLEACTION') or n:find('STUNGUN') then return 'pistol' end
    return 'other'
end

function WeaponLife.DaysFor(name)
    local key = tostring(name or ''):upper()
    local d = WeaponLife.days[key]
    if d == nil then d = WeaponLife.groupDays[WeaponLife.GroupOf(key)] end
    if d == nil then d = WeaponLife.defaultDays end
    if d == false or d == 0 then return nil end
    return d
end

function WeaponLife.TierById(id)
    for _, t in ipairs(WeaponLife.tiers) do
        if t.id == id then return t end
    end
end

function WeaponLife.NoExpire(serial)
    serial = tostring(serial or '')
    for _, prefix in ipairs(WeaponLife.noExpirePrefixes) do
        if serial:sub(1, #prefix) == prefix then return true end
    end
    return false
end
