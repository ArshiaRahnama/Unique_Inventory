fx_version 'bodacious'
game 'gta5'
lua54 'yes'
description 'Unique_inventory - NUI inventory for FiveM / VMP (essentialmode, ESX, QBCore)'
author 'Unique'
version '2.0.0'
license 'AGPL-3.0-or-later'

dependency 'oxmysql'
dependency 'ox_lib'

provide 'sun-inventory-hud'
provide 'sunset_inventory'

ui_page 'ui/index.html'

shared_scripts {
    'config.lua',
    'shared/framework.lua',
    'shared/weapon-slots.lua',
    'shared/weapon-life.lua',
    'shared/crafting.lua',
    'modules/recycle/common/config.lua',
    'modules/trunk/common/config.lua',
}

client_scripts {
    '@ox_lib/init.lua',
    'bridge/client.lua',
    'client/00_compat.lua',
    'client/config.lua',
    'client/setting.lua',
    'client/weapon-slots.lua',
    'client/shortcuts.lua',
    'client/clothe.lua',
    'client/ui_bridge.lua',
    'client/handsup_state.lua',
    'client/main.lua',
    'client/weapon-life.lua',
    'client/crafting.lua',
    'client/jobs.lua',
    'modules/public-inventory/client/main.lua',
    'modules/recycle/client/main.lua',
    'client/weapon-wheel.lua',
    'client/extras.lua',

    'modules/trunk/client/main.lua',

}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'bridge/server.lua',
    'server/blocked.lua',
    'server/main.lua',
    'server/second.lua',
    'server/weapons.lua',
    'server/crafting.lua',
    'server/persist.lua',
    'server/config_joblock.lua',
    'server/job_gang_lock.lua',
    'server/gang_store.lua',
    'server/jobs.lua',
    'server/public.lua',
    'server/military.lua',
    'server/search.lua',
}

files {
    'ui/**',
    'html/**',
}
