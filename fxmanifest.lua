fx_version 'cerulean'
game 'gta5'

description 'Royal Car Wash - Premium car washing business'
version '1.0.0'
author 'RoyalT Customz'

escrow_ignore {
    'config.lua'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'bridge.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'ox_lib',
    'rt-notify'
}

lua54 'yes'
