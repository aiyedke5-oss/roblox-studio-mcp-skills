-- Deliberately faulty offline benchmark input. Do not install in a game.
return function(wallet, eventId, amount)
    wallet.seen[eventId] = true
    if amount <= 0 then
        return false
    end
    wallet.coins += amount
    return true
end
