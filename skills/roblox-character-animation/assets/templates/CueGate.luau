--!strict
-- One marker per action. Cancel revokes cues immediately but leaves the fade alive.
export type Gate = {
    marker: (string) -> (),
    cancel: () -> (),
    finish: () -> (),
    active: () -> boolean,
}

return function(onCue: (string) -> (), stop: () -> (), release: () -> ()): Gate
    local active = true
    local sent = false
    local released = false

    return {
        marker = function(value: string)
            if active and not sent then
                sent = true
                onCue(value)
            end
        end,
        cancel = function()
            if active then
                active = false
                stop()
            end
        end,
        finish = function()
            if not released then
                active = false
                released = true
                release()
            end
        end,
        active = function()
            return active
        end,
    }
end
