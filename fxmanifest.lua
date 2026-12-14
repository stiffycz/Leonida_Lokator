fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'leonida_lokator'
author 'Stiffy'
description 'Server-authoritative admin coordinate recorder'
version '1.0.0'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    '/onesync',
    'ox_lib',
    'qbx_core'
}
