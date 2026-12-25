--!strict
-- One-time unlocks only. All inputs except the item identifier come from the server.
return function(
    catalog: { [string]: number },
    id: string,
    coins: number,
    owned: { [string]: boolean }
): number?
    local price = catalog[id]
    if type(price) ~= "number" or not (price > 0 and price <= 1000000 and price % 1 == 0) then
        return nil
    end
    if type(coins) ~= "number" or not (coins >= price and coins <= 1000000 and coins % 1 == 0) then
        return nil
    end
    if owned[id] ~= nil then
        return nil
    end
    return price
end
