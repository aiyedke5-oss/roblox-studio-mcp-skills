return function(update, sender, session, request)
    if type(request) ~= "table" then
        return false
    end
    for key in request do
        if key ~= "chest" then
            return false
        end
    end
    local chest = request.chest
    if type(chest) ~= "string" or #chest < 1 or #chest > 32 then
        return false
    end
    local ok, accepted = pcall(update, sender, function(old)
        if not old or old.session ~= session or old.receipts[chest] or not old.earned[chest] then
            return nil
        end
        local profile = table.clone(old)
        profile.receipts = table.clone(old.receipts)
        profile.receipts[chest] = true
        profile.coins += old.earned[chest]
        return profile
    end)
    return ok and accepted == true
end
