--!strict
-- Optional client warm-up. A deadline releases the caller, not the underlying fetch.
local provider = game:GetService("ContentProvider")
type Report = { [string]: string }
return function(images: { ImageLabel | ImageButton }, seconds: number, done: (Report) -> ())
    assert(seconds > 0 and seconds < math.huge)
    local status: Report = {}
    local unique: { Instance } = {}
    for _, view in images do
        local id = view.Image
        if id ~= "" and not status[id] then
            status[id] = "Pending"
            table.insert(unique, view)
        end
    end
    local finished = false
    local function finish(fallback: string)
        if finished then
            return
        end
        finished = true
        for id, result in status do
            if result == "Pending" then
                status[id] = fallback
            end
        end
        done(table.clone(status))
    end
    task.delay(seconds, finish, "Timeout")
    task.defer(function()
        if finished then
            return
        end
        local ok = pcall(function()
            provider:PreloadAsync(unique, function(id, state)
                if not finished and status[id] then
                    status[id] = state.Name
                end
            end)
        end)
        finish(if ok then "Unknown" else "Failed")
    end)
    return function()
        finished = true
    end
end
