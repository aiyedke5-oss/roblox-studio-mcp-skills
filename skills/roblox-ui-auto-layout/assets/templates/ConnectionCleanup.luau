--!strict
-- Create one scope per mount. Custom disposers must be synchronous.
return function(owner: Instance)
    local stack: { () -> () } = {}
    local closed = false
    local function add(fn: () -> ())
        if closed then
            fn()
        else
            table.insert(stack, fn)
        end
    end
    local function watch(connection: RBXScriptConnection)
        add(function()
            connection:Disconnect()
        end)
    end
    local function dispose()
        if closed then
            return
        end
        closed = true
        for i = #stack, 1, -1 do
            local ok = pcall(stack[i])
            if not ok then
                warn("A UI disposer failed")
            end
        end
        table.clear(stack)
    end
    watch(owner.Destroying:Connect(dispose))
    return {
        add = add,
        watch = watch,
        dispose = dispose,
        alive = function()
            return not closed
        end,
    }
end
