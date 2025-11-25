fx_version 'cerulean'
game 'gta5'

author 'JONAVERIUS'
description 'Warehouse rental resource (translated to English)'
version '1.0.0'

lua54 'yes'

dependency 'qbx_core'
dependency 'ox_inventory'
dependency 'ox_target'
dependency 'ox_lib'
dependency 'oxmysql'

server_script '@oxmysql/lib/MySQL.lua'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}