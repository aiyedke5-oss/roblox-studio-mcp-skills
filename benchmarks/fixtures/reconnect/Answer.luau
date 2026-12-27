-- Deliberately faulty offline fixture. Keep out of games.
return function(plan, snapshots)
    local live = snapshots[1].values
    local pending = {}
    for _, entry in plan.entries do
        if live[entry.key].digest ~= entry.after then
            table.insert(pending, entry.key)
        end
    end
    return if #pending == 0 then "complete" else "unchanged", pending
end
