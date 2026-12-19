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

Config = {}

Config.Command = 'tintmeter'   -- equip / put away
Config.Key = ''                -- default key, e.g. 'F10'. Blank = players bind it in Settings > Key Bindings > FiveM

-- Minimum legal visible light transmission (%). Below this is a violation.
Config.LegalLimit = { front = 50, rear = 35 }

-- GTA tint index -> visible light transmitted (%)
Config.Tint = {
    [-1] = 88, [0] = 88,  -- no tint
    [4] = 72,             -- stock
    [6] = 62,             -- green
    [3] = 45,             -- light smoke
    [2] = 20,             -- dark smoke
    [5] = 12,             -- limo
    [1] = 5,              -- pure black
}

Config.ReadTime = 2000         -- ms the meter takes to read a window
Config.Distance = 1.3          -- how close you must stand to the window (metres)

-- ACCESS CONTROL
-- Leave everything below at its default and anyone can use the meter (standalone).
-- If you turn on ACE and/or Jobs, a player needs to satisfy AT LEAST ONE of them.

-- Framework used for job checks: 'auto' (detect), 'qbox', 'qb', 'esx' or 'none'.
-- 'auto' picks the first one running: qbx_core > qb-core > es_extended.
Config.Framework = 'auto'

-- Jobs allowed to use the meter, as [job name] = minimum grade (0 = any grade).
-- Empty table = no job restriction.  Example:
--   Config.Jobs = { police = 0, sheriff = 0, bcso = 2 }
Config.Jobs = {}

-- QBCore / QBox only: also require the player to be on duty.
-- (ESX has no standard duty flag, so this is ignored there.)
Config.RequireOnDuty = false

-- true = players with the ace permission "kelvora.tint" can use it.
-- Example (server.cfg):  add_ace group.police kelvora.tint allow
Config.RequireAce = false

Config.Prop = { model = 'prop_cs_hand_radio', bone = 57005,
    pos = vec3(0.13, 0.04, -0.02), rot = vec3(-90.0, 0.0, 0.0) }
Config.HoldAnim = { dict = 'cellphone@', clip = 'cellphone_text_read_base' }  -- while carrying
Config.Anim = { dict = 'mp_common', clip = 'givetake1_a' }                   -- reach to the glass
Config.ReachTime = 600         -- ms before the arm freezes extended

-- Debug helper: /settint 0-6 sets the tint of the vehicle you are sitting in.
-- Leave this OFF on a live server.
Config.TestCommand = false

-- Messages shown in-game (GTA help text)
Config.Text = {
    prompt   = 'Press ~INPUT_CONTEXT~ to test the %s window',
    denied   = 'You are not authorised to use the tint meter',
}
