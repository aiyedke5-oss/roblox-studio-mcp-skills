-- CLI fake instance tree. Also run the same assertions on temporary Studio instances in Edit.
local live = game ~= nil
local audit = if live
    then require(game.ServerStorage.SunfinAudit)
    else require("../skills/roblox-ui-auto-layout/scripts/ExplorerAudit")

local function mock(cls, name, parent)
    local obj = {
        Name = name,
        Parent = parent,
        ClassName = cls,
        children = {},
        Enabled = true,
        ResetOnSpawn = true,
        ImageContent = { SourceType = { Name = "None" } },
        RunContext = { Name = "Legacy" },
    }
    if parent then
        table.insert(parent.children, obj)
    end
    function obj:IsA(class)
        return class == cls or (class == "BaseScript" and (cls == "Script" or cls == "LocalScript"))
    end
    function obj:FindFirstAncestorOfClass(class)
        local n = parent
        while n do
            if n:IsA(class) then
                return n
            end
            n = n.Parent
        end
    end
    function obj:GetFullName()
        return if parent then parent:GetFullName() .. "." .. name else name
    end
    function obj:GetChildren()
        return self.children
    end
    function obj:GetAttributes()
        return {}
    end
    return obj
end
local made = {}
local function node(cls, name, parent)
    if not live then
        return mock(cls, name, parent)
    end
    local n = Instance.new(cls)
    table.insert(made, n)
    n.Name = name
    n.Parent = parent
    return n
end
local function service(name)
    return if live then game:GetService(name) else mock(name, name)
end
local function test()
    local roots = {}
    local function group(cls)
        local host = service(cls)
        local group = node("Folder", "AuditSandbox", host)
        table.insert(roots, group)
        return group
    end
    local rs, world, starter = group("ReplicatedStorage"), group("Workspace"), group("StarterGui")
    local store, ss = group("ServerStorage"), group("ServerScriptService")
    local wrong = node("ScreenGui", "Wrong", world)
    local legacy = node("Script", "BadBoot", rs)
    node("LocalScript", "Silent", rs)
    node("Script", "Inert", store)
    local double = node("Script", "Double", starter)
    double.RunContext = if live then Enum.RunContext.Client else { Name = "Client" }
    local secret = node("ModuleScript", "Ledger", rs)
    node("StringValue", "ApiKey", rs)
    node("RemoteEvent", "Orphan", ss)
    local gui = node("ScreenGui", "ScreenGui", starter)
    gui.ResetOnSpawn = false
    node("ScreenGui", "ScreenGui", starter)
    local icon = node("ImageLabel", "Empty", gui)
    local one = node("Script", "One", ss)
    local two = node("Script", "Two", ss)
    local options = {
        private = { [secret] = true },
        icons = { [icon] = true },
        entry = { [one] = "server join", [two] = "server join" },
        expected = { { parent = rs, name = "MissingController", className = "ModuleScript" } },
    }
    local r = audit(roots, options)
    local counts = {}
    for _, f in r.findings do
        assert(f.path:find("AuditSandbox") and f.severity and f.reason and f.target and f.plan)
        counts[f.code] = (counts[f.code] or 0) + 1
    end
    local expected = {
        SCREEN = 1,
        CONTEXT = 2,
        LOCAL = 1,
        INERT = 1,
        PRIVATE = 2,
        REMOTE = 1,
        NAME = 2,
        RESET = 1,
        IMAGE = 1,
        DUPLICATE_GUI = 1,
        DUPLICATE_ENTRY = 1,
        LINK = 1,
    }
    assert(not r.partial and #r.findings == 15, "Unexpected finding count " .. #r.findings)
    for key, value in expected do
        assert(counts[key] == value, key)
    end
    assert(wrong.Parent == world and legacy.Parent == rs and not gui.ResetOnSpawn)
    assert(audit(roots, { limit = 2 }).partial and audit(roots, { maxIssues = 1 }).partial)
    local valid = {}
    local function control(cls, name, parent)
        local n = node(cls, name, parent)
        table.insert(valid, n)
        return n
    end
    local prop = control("Part", "Sign", world)
    node("SurfaceGui", "Board", prop)
    node("BillboardGui", "Title", prop)
    node("Script", "SignBehavior", prop)
    control("LocalScript", "GuiBinding", gui)
    control("RemoteEvent", "Intent", rs)
    control("ModuleScript", "SharedTheme", rs)
    local boot = control("Script", "ClientBoot", rs)
    boot.RunContext = double.RunContext
    local npc = control("Model", "SpawnLater", store)
    node("Script", "CloneBehavior", npc)
    local good = audit(valid, { templates = { [npc] = true } })
    assert(#good.findings == 0 and not good.partial)
    if not live then
        local player = mock("Player", "User", mock("Players", "Players"))
        local panel = mock("ScreenGui", "HUD", mock("PlayerGui", "PlayerGui", player))
        assert(#audit({ panel }).findings == 0)
        assert(audit({ panel }, { persistent = { [panel] = true } }).findings[1].code == "RUNTIME")
        mock("Script", "DataService", world.Parent)
        local hit = audit({ world.Parent })
        local found = false
        for _, item in hit.findings do
            if item.code == "WORLD_SERVICE" then
                found = true
            end
        end
        assert(found)
    end
    return "H PASS 15 expected findings, clean exceptions, bounded scan"
end
if live then
    assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
end
local ok, result = pcall(test)
for i = #made, 1, -1 do
    made[i]:Destroy()
end
assert(ok, tostring(result))
print(result)
return result
