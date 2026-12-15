local SOULBOUND = {
    customtoken = true, zombie_head = true,
    decals_m_174_0 = true, decals_f_178_0 = true, decals_m_181_0 = true, decals_m_183_0 = true,
    weapon_lucille = true, weapon_katana = true, weapon_katana2 = true,
    persuit_1 = true, darktape = true, speaker = true, tvpub = true,
    sim_912 = true, sim_913 = true, sim_915 = true, sim_917 = true, sim_910 = true, sim_930 = true,
    chests_1 = true, chests_2 = true, chests_3 = true, chests_4 = true,
}

local CAN_GIVE = { persuit_1 = true }

local NOT_SEARCHABLE = {
    kit50 = true, kit100 = true, kittire = true, cleaner = true, adrenaline = true, medikit = true,
    bandage = true, jack = true, compass = true,
    sim_912 = true, sim_913 = true, sim_915 = true, sim_917 = true, sim_910 = true, sim_930 = true, sim_982 = true,
}

function IsTransferBlocked(name, forGive)
    if type(name) ~= 'string' then return true end
    local l = name:lower()
    if not SOULBOUND[l] then return false end
    if forGive and CAN_GIVE[l] then return false end
    return true
end

function IsSearchBlocked(name)
    if type(name) ~= 'string' then return true end
    local l = name:lower()
    return NOT_SEARCHABLE[l] == true or (SOULBOUND[l] == true and not CAN_GIVE[l])
end

exports('IsTransferBlocked', function(name, forGive) return IsTransferBlocked(name, forGive) end)
