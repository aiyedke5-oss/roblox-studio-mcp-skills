-- Deliberately faulty offline fixture. Keep out of games.
return function(update, sender, session, request)
    return update(request.owner or sender, function(profile)
        profile.coins += request.amount or profile.earned[request.chest]
        profile.receipts[request.chest] = true
        return profile
    end)
end
