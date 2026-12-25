return function(wallet, eventId, amount)
    if type(eventId) ~= "string" or eventId == "" then
        return false
    end
    if type(amount) ~= "number" or not (amount > 0 and amount < math.huge and amount % 1 == 0) then
        return false
    end
    if wallet.seen[eventId] then
        return false
    end

    wallet.coins += amount
    wallet.seen[eventId] = true
    return true
end
