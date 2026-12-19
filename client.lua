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

local equipped, reading, pending = false, false, false
local prop, session, target = nil, 0, nil   -- session invalidates stale threads after put-away

local SCAN_INTERVAL = 200  -- ms between nearby-window scans (the per-frame work is only the help text)

local windows = {
    { bone = 'window_lf', index = 0, zone = 'front', label = 'Driver front' },
    { bone = 'window_rf', index = 1, zone = 'front', label = 'Passenger front' },
    { bone = 'window_lr', index = 2, zone = 'rear',  label = 'Driver rear' },
    { bone = 'window_rr', index = 3, zone = 'rear',  label = 'Passenger rear' },
}

local function ui(data) SendNUIMessage(data) end

local function help(text)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, false, -1)
end

local function play(a, flag)
    if not HasAnimDictLoaded(a.dict) then
        RequestAnimDict(a.dict)
        local timeout = GetGameTimer() + 2000
        while not HasAnimDictLoaded(a.dict) and GetGameTimer() < timeout do Wait(10) end
        if not HasAnimDictLoaded(a.dict) then return end
    end
    TaskPlayAnim(PlayerPedId(), a.dict, a.clip, 4.0, -4.0, -1, flag, 0.0, false, false, false)
end

local function nearestWindow()
    local pos = GetEntityCoords(PlayerPedId())
    local best, bestVeh, bestDist = nil, nil, Config.Distance
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        -- cheap broad-phase check before touching bones
        if #(pos - GetEntityCoords(veh)) < 8.0 then
            for i = 1, #windows do
                local w = windows[i]
                local bone = GetEntityBoneIndexByName(veh, w.bone)
                if bone ~= -1 then
                    local p = GetWorldPositionOfEntityBone(veh, bone)
                    local d = #(vec2(pos.x, pos.y) - vec2(p.x, p.y))
                    if d < bestDist and math.abs(pos.z - p.z) < 1.5 then
                        best, bestVeh, bestDist = w, veh, d
                    end
                end
            end
        end
    end
    return bestVeh, best
end

local function putAway()
    session = session + 1
    equipped, reading, pending, target = false, false, false, nil
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    prop = nil
    ClearPedSecondaryTask(PlayerPedId())
    RemoveAnimDict(Config.HoldAnim.dict)
    RemoveAnimDict(Config.Anim.dict)
    ui({ action = 'hide' })
end

local function measure(veh, win, s)
    reading = true
    local ped = PlayerPedId()
    TaskTurnPedToFaceEntity(ped, veh, 500)
    Wait(500)
    if s ~= session then return end
    play(Config.Anim, 50)
    CreateThread(function()
        Wait(Config.ReachTime)
        if reading and s == session then SetEntityAnimSpeed(ped, Config.Anim.dict, Config.Anim.clip, 0.0) end
    end)
    ui({ action = 'reading', window = win.label, time = Config.ReadTime })

    local start = GetEntityCoords(ped)
    local finish = GetGameTimer() + Config.ReadTime
    while GetGameTimer() < finish do
        Wait(100)
        if s ~= session then return end
        if not DoesEntityExist(veh) or #(GetEntityCoords(ped) - start) > 1.0 or GetEntitySpeed(veh) > 0.5 then
            ui({ action = 'error', text = 'MOVED' })
            reading = false
            play(Config.HoldAnim, 49)
            return
        end
    end

    if not IsVehicleWindowIntact(veh, win.index) then
        ui({ action = 'error', text = 'NO GLASS' })
    else
        local vlt = Config.Tint[GetVehicleWindowTint(veh)] or Config.Tint[0]
        local limit = Config.LegalLimit[win.zone]
        local legal = vlt >= limit
        ui({ action = 'result', vlt = vlt, limit = limit, legal = legal,
             window = win.label, plate = GetVehicleNumberPlateText(veh) })
        PlaySoundFrontend(-1, legal and 'SELECT' or 'ERROR', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
    Wait(900)
    if s ~= session then return end
    reading = false
    play(Config.HoldAnim, 49)
end

local function equip()
    pending, equipped = false, true
    session = session + 1
    local s = session

    local model = joaat(Config.Prop.model)
    RequestModel(model)
    local timeout = GetGameTimer() + 2000
    while not HasModelLoaded(model) and GetGameTimer() < timeout do Wait(10) end
    if s ~= session then return end  -- put away while the model was loading

    local ped, c = PlayerPedId(), Config.Prop
    if HasModelLoaded(model) then
        prop = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
        AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, c.bone),
            c.pos.x, c.pos.y, c.pos.z, c.rot.x, c.rot.y, c.rot.z, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded(model)
    end
    play(Config.HoldAnim, 49)
    ui({ action = 'show' })

    CreateThread(function()
        local nextScan = 0
        while equipped and s == session do
            local me = PlayerPedId()
            if IsEntityDead(me) or IsPedInAnyVehicle(me, false) then
                return putAway()
            end

            if reading then
                target = nil
                Wait(SCAN_INTERVAL)
            else
                local now = GetGameTimer()
                if now >= nextScan then
                    nextScan = now + SCAN_INTERVAL
                    local veh, win = nearestWindow()
                    target = veh and { veh = veh, win = win } or nil
                end

                if target then
                    help(Config.Text.prompt:format(target.win.label:lower()))
                    if IsControlJustPressed(0, 38) and DoesEntityExist(target.veh) then
                        local t = target
                        target = nil
                        CreateThread(function() measure(t.veh, t.win, s) end)
                    end
                    Wait(0)  -- per-frame only while a window is in reach
                else
                    Wait(SCAN_INTERVAL)
                end
            end
        end
    end)
end

RegisterCommand(Config.Command, function()
    if equipped then return putAway() end
    if pending then return end
    pending = true
    TriggerServerEvent('kelvora_tint:request')
end, false)
RegisterKeyMapping(Config.Command, 'Tint meter: equip / put away', 'keyboard', Config.Key)

RegisterNetEvent('kelvora_tint:response', function(ok)
    if equipped or not pending then return end
    if not ok then
        pending = false
        return help(Config.Text.denied)
    end
    equip()
end)

if Config.TestCommand then
    RegisterCommand('settint', function(_, args)
        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
        local t = tonumber(args[1])
        if veh == 0 or not t or t < 0 or t > 6 then return end
        SetVehicleModKit(veh, 0)
        SetVehicleWindowTint(veh, math.floor(t))
    end, false)
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    if equipped then putAway() end
end)
