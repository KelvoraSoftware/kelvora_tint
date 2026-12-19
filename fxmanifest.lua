-- kelvora_tint - Police window tint meter for FiveM
-- Copyright (C) 2026 Kelvora Software
--
-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.
--
-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
-- GNU General Public License for more details.
--
-- You should have received a copy of the GNU General Public License
-- along with this program. If not, see <https://www.gnu.org/licenses/>.

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kelvora_tint'
author 'Kelvora Software'
description 'Handheld police window tint meter with a realistic NUI readout. Standalone, with optional QBox / QBCore / ESX job support.'
version '1.2.0'
license 'GPL-3.0-or-later'

shared_script 'config.lua'
client_script 'client.lua'
server_script 'server.lua'

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/Oswald-Bold.woff2',
}
