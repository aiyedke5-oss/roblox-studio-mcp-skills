return function(plan, snapshots)
    local values
    for _, copy in snapshots do
        if copy.file == plan.file and copy.nonce == plan.nonce then
            if values then
                return "unavailable", {}
            end
            values = copy.values
        end
    end
    if not values then
        return "unavailable", {}
    end
    local pending = {}
    for _, entry in plan.entries do
        local actual = values[entry.key]
        if not actual then
            return "conflict", {}
        end
        if actual.digest == entry.before and actual.stamp == nil then
            table.insert(pending, entry.key)
        elseif actual.digest ~= entry.after or actual.stamp ~= plan.id then
            return "conflict", {}
        end
    end
    local status = if #pending == 0
        then "complete"
        elseif #pending == #plan.entries then "unchanged"
        else "partial"
    return status, pending
end
