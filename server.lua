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

local RESOURCES = { qbox = 'qbx_core', qb = 'qb-core', esx = 'es_extended' }
local fwName, fwObj, warned

local function detect()
    local want = Config.Framework or 'auto'
    if want == 'none' then return end
    local order = want == 'auto' and { 'qbox', 'qb', 'esx' } or { want }
    for _, name in ipairs(order) do
        local res = RESOURCES[name]
        if res and GetResourceState(res) == 'started' then
            local ok, obj = true, nil
            if name == 'qb' then ok, obj = pcall(function() return exports['qb-core']:GetCoreObject() end)
            elseif name == 'esx' then ok, obj = pcall(function() return exports['es_extended']:getSharedObject() end)
            end
            if ok then
                fwName, fwObj = name, obj
                print(('^2[kelvora_tint]^7 framework: %s'):format(name))
                return
            end
        end
    end
end

-- forget the cached framework if it restarts, so the next request re-detects it
AddEventHandler('onResourceStop', function(res)
    for _, r in pairs(RESOURCES) do
        if res == r then fwName, fwObj, warned = nil, nil, nil return end
    end
end)

-- returns job name, grade, onDuty (onDuty is nil when the framework has no such flag)
local function getJob(src)
    if not fwName then detect() end
    if not fwName then return end

    local ok, job = pcall(function()
        if fwName == 'qbox' then
            local p = exports.qbx_core:GetPlayer(src)
            return p and p.PlayerData.job
        elseif fwName == 'qb' then
            local p = fwObj.Functions.GetPlayer(src)
            return p and p.PlayerData.job
        elseif fwName == 'esx' then
            local p = fwObj.GetPlayerFromId(src)
            return p and p.job
        end
    end)
    if not ok or not job then return end

    local grade = job.grade
    if type(grade) == 'table' then grade = grade.level end
    return job.name, tonumber(grade) or 0, job.onduty
end

local function jobAllowed(src)
    local jobs = Config.Jobs or {}
    if next(jobs) == nil then return false end

    local name, grade, onDuty = getJob(src)
    if not name then
        if not fwName and not warned then
            warned = true
            print('^1[kelvora_tint]^7 Config.Jobs is set but no supported framework was found (qbx_core / qb-core / es_extended). Job checks will deny everyone.')
        end
        return false
    end

    local min = jobs[name]
    if min == nil then return false end
    if min == true then min = 0 end
    if grade < min then return false end
    if Config.RequireOnDuty and onDuty == false then return false end
    return true
end

-- Access rules: nothing configured = open to everyone.
-- Otherwise the player needs the ACE permission OR an allowed job.
-- Want something custom (a whitelist, a duty system)? Edit this function.
local function isAllowed(src)
    local jobsOn = next(Config.Jobs or {}) ~= nil
    if not Config.RequireAce and not jobsOn then return true end
    if Config.RequireAce and IsPlayerAceAllowed(src, 'kelvora.tint') then return true end
    if jobsOn then return jobAllowed(src) end
    return false
end

RegisterNetEvent('kelvora_tint:request', function()
    local src = source
    if not src or src <= 0 then return end
    TriggerClientEvent('kelvora_tint:response', src, isAllowed(src))
end)
