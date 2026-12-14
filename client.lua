RegisterNetEvent('leonida_lokator:client:notify', function(data)
    if type(data) ~= 'table' or type(data.description) ~= 'string' then return end

    lib.notify({
        title = 'Lokátor',
        description = data.description,
        type = data.type or 'inform'
    })
end)
