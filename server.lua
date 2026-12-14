local RESOURCE = GetCurrentResourceName()
local VALID_CATEGORIES = {
    city = true,
    water = true,
    country = true,
    air = true
}
local sessionCounts = {}

local function notify(source, description, kind)
    if source == 0 then
        print(('[%s] %s'):format(RESOURCE, description))
        return
    end

    TriggerClientEvent('leonida_lokator:client:notify', source, {
        description = description,
        type = kind or 'inform'
    })
end

local function isFinite(value)
    return type(value) == 'number' and value == value and value > -math.huge and value < math.huge
end

local function usage(source)
    notify(source, 'Použití: /savecoord [city|water|country|air] [volitelná poznámka, např poznávací místo, ulice, ..]', 'error')
end

local function formatNumber(value)
    local formatted = string.format('%.2f', value)
    return (formatted:gsub(',', '.'))
end

RegisterCommand('savecoord', function(source, args)
    if source == 0 then
        notify(source, 'Tento příkaz lze použít pouze ve hře.', 'error')
        return
    end

    if not IsPlayerAceAllowed(source, 'command.savecoord') then
        notify(source, 'K použití tohoto příkazu nemáš oprávnění.', 'error')
        return
    end

    local category = type(args[1]) == 'string' and args[1]:lower() or nil
    if not category or not VALID_CATEGORIES[category] then
        usage(source)
        return
    end

    local note = #args > 1 and table.concat(args, ' ', 2) or ''
    if note:find('[%c]') then
        notify(source, 'Poznámka nesmí obsahovat tyto znaky.', 'error')
        return
    end
    note = note:gsub('%s+', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    local noteLength = #note
    local _, continuationBytes = note:gsub('[\128-\191]', '')
    noteLength = noteLength - continuationBytes
    if noteLength > 120 then
        notify(source, 'Poznámka může mít nejvýše 120 znaků.', 'error')
        return
    end

    local player = exports.qbx_core:GetPlayer(source)
    local ped = GetPlayerPed(source)
    if not player or ped == 0 or not DoesEntityExist(ped) then
        notify(source, 'Postava ještě není připravená - zkus to později.', 'error')
        return
    end

    local entity = ped
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle ~= 0 and DoesEntityExist(vehicle) then
        entity = vehicle
    end

    local coords = GetEntityCoords(entity)
    local x, y, z = coords.x, coords.y, coords.z
    local heading = GetEntityHeading(entity)

    if not isFinite(x) or not isFinite(y) or not isFinite(z) or not isFinite(heading)
        or math.abs(x) > 20000 or math.abs(y) > 20000
        or z < -1000 or z > 10000 or heading < -360 or heading > 720 then
        notify(source, 'Neplatná pozice; bod nebyl uložen.', 'error')
        return
    end

    if category ~= 'air' then
        z = z - 0.95
    end
    heading = heading % 360

    local timestamp = os.date('%H:%M')
    local coordinates = table.concat({
        formatNumber(x),
        formatNumber(y),
        formatNumber(z),
        formatNumber(heading)
    }, ', ')
    local suffix = note ~= '' and (' ' .. note) or ''
    local line = ('vector4(%s), -- [%s]%s (%s)'):format(coordinates, category, suffix, timestamp)

    local existing = LoadResourceFile(RESOURCE, 'saved_coords.txt')
    if existing == nil then
        existing = ''
    end

    local separator = #existing > 0 and not existing:match('[\r\n]$') and '\n' or ''
    local updated = existing .. separator .. line .. '\n'
    if not SaveResourceFile(RESOURCE, 'saved_coords.txt', updated, #updated) then
        notify(source, 'Souřadnice se nepodařilo zapsat do souboru.', 'error')
        return
    end

    sessionCounts[source] = (sessionCounts[source] or 0) + 1
    notify(source, ('Bod č. %d uložen do saved_coords.txt.'):format(sessionCounts[source]), 'success')
end, true)

AddEventHandler('playerDropped', function()
    sessionCounts[source] = nil
end)
