--!strict
export type Request = { itemId: string, sequence: number }

return function(value: unknown): Request?
    if type(value) ~= "table" or getmetatable(value) ~= nil then
        return nil
    end
    local data = value :: { [any]: any }
    for key in data do
        if key ~= "itemId" and key ~= "sequence" then
            return nil
        end
    end
    local id, sequence = data.itemId, data.sequence
    if type(id) ~= "string" or #id > 32 or not string.match(id, "^[%w_-]+$") then
        return nil
    end
    if type(sequence) ~= "number" or not (sequence >= 1 and sequence <= 2147483647 and sequence % 1 == 0) then
        return nil
    end
    return { itemId = id, sequence = sequence }
end
