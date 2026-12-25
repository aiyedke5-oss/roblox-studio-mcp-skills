--!strict
-- Call with existing roots in ONE DataModel. No Source, attribute values or credential contents in the report.
type Expectation = { parent: Instance, name: string, className: string }
type Finding = { code: string, path: string, severity: string, reason: string, target: string, plan: string }
type Options = {
    expected: { Expectation }?,
    private: { [Instance]: boolean }?,
    persistent: { [Instance]: boolean }?,
    templates: { [Instance]: boolean }?,
    entry: { [Instance]: string }?,
    icons: { [Instance]: boolean }?,
    characters: { [Instance]: boolean }?,
    limit: number?,
    maxIssues: number?,
}
local privateNames = {
    apikey = true,
    apisecret = true,
    privatekey = true,
    adminsecret = true,
    access_token = true,
    webhookurl = true,
}
local serverNames = {
    DataService = true,
    InventoryService = true,
    AdminPermissions = true,
    RemoteValidation = true,
    EconomyService = true,
    PlayerData = true,
}
local function marked(n: Instance, set: { [Instance]: boolean }?): boolean
    while set and n do
        if set[n] then
            return true
        end
        local up = n.Parent
        if not up then
            break
        end
        n = up
    end
    return false
end

return function(roots: { Instance }, options: Options?)
    local opt: Options = options or {}
    local limit = opt.limit or 3000
    local cap = opt.maxIssues or 60
    assert(limit >= 1 and cap >= 1)
    local seen: { [Instance]: boolean } = {}
    local entries: { [string]: Instance } = {}
    local screens: { [Instance]: { [string]: Instance } } = {}
    local findings: { Finding } = {}
    local count, partial = 0, false
    local function flag(n: Instance, code: string, level: string, why: string, target: string)
        if #findings >= cap then
            partial = true
            return
        end
        table.insert(findings, {
            code = code,
            path = n:GetFullName(),
            severity = level,
            reason = why,
            target = target,
            plan = if code == "PRIVATE"
                then "Stop exposure. Restrict and rotate confirmed secrets before migrating consumers."
                else "Resolve identity and consumers first. Stage and rewire a copy, test both sides and respawn, then retire the old owner only if authorized.",
        })
    end
    local function inspect(n: Instance)
        local function under(cls: string): Instance?
            return n:FindFirstAncestorOfClass(cls)
        end
        local shared = under("ReplicatedStorage")
        local world = under("Workspace")
        local storage = under("ServerStorage")
        local server = under("ServerScriptService")
        local starter = under("StarterGui")
        local client = under("PlayerGui")
        local copied = starter
            or under("StarterPack")
            or under("StarterPlayerScripts")
            or under("StarterCharacterScripts")
        local template = marked(n, opt.templates)
        local tool = under("Tool")
        local replicated = shared or world or copied or under("ReplicatedFirst") or under("Players")
        if replicated then
            local sensitive = opt.private and opt.private[n]
            local suspect = privateNames[string.lower(n.Name)]
                or (n:IsA("ModuleScript") and serverNames[n.Name])
            if shared then
                for key in n:GetAttributes() do
                    if privateNames[string.lower(key)] then
                        suspect = true
                        break
                    end
                end
            end
            if sensitive or suspect then
                flag(
                    n,
                    "PRIVATE",
                    if sensitive then "high" else "review",
                    "Client-visible data or server-like name. Confirm scope without printing values.",
                    "ServerScriptService or a server-side secret store"
                )
            end
        end
        if
            opt.persistent
            and opt.persistent[n]
            and (
                client
                or under("PlayerScripts")
                or under("Backpack")
                or under("StarterGear")
                or under("Player")
            )
        then
            flag(
                n,
                "RUNTIME",
                "high",
                "This requested edit targets a player copy.",
                if client then "StarterGui in Edit" else "Edit template or lifecycle owner"
            )
        end
        if template then
            return
        end
        local entry = opt.entry and opt.entry[n]
        if entry and n:IsA("BaseScript") and n.Enabled then
            local first = entries[entry]
            if first and first ~= n then
                flag(
                    n,
                    "DUPLICATE_ENTRY",
                    "high",
                    "Another enabled entry for this execution scope is " .. first:GetFullName(),
                    "One bootstrap per side and lifetime"
                )
            end
            entries[entry] = n
        end
        if n:IsA("ScreenGui") then
            if world or server then
                flag(
                    n,
                    "SCREEN",
                    "review",
                    "No player display here. Confirm this is a live screen.",
                    "StarterGui, or SurfaceGui/BillboardGui for world art"
                )
            end
            if starter and n.Parent ~= starter and not n.ResetOnSpawn then
                flag(
                    n,
                    "RESET",
                    "warning",
                    "Nested screen will still be recopied on respawn.",
                    "Direct child of StarterGui for persistence"
                )
            end
            if starter or client then
                local owner = (starter or client) :: Instance
                local named = screens[owner] or {}
                screens[owner] = named
                if named[n.Name] then
                    flag(
                        n,
                        "DUPLICATE_GUI",
                        "review",
                        "Same screen name as " .. named[n.Name]:GetFullName(),
                        "One clearly named screen per intended mount"
                    )
                end
                named[n.Name] = n
                if n.Name == "ScreenGui" or not n.Name:match("%S") then
                    flag(
                        n,
                        "NAME",
                        "review",
                        "Screen has no descriptive name.",
                        "Name for its purpose after auditing lookups"
                    )
                end
            end
        elseif n:IsA("ImageLabel") or n:IsA("ImageButton") then
            if
                opt.icons
                and opt.icons[n]
                and (
                    n.ImageContent.SourceType.Name == "None"
                    or n.Image == "rbxassetid://0"
                    or n.Image == "rbxassetid://"
                )
            then
                flag(
                    n,
                    "IMAGE",
                    "warning",
                    "Required static image has no content.",
                    "Approved image in the project's icon registry"
                )
            end
        elseif n:IsA("RemoteEvent") or n:IsA("RemoteFunction") or n:IsA("UnreliableRemoteEvent") then
            if (server or storage or copied or under("PlayerScripts")) and not tool then
                flag(
                    n,
                    "REMOTE",
                    "review",
                    "Endpoints may not see the same replicated instance.",
                    "ReplicatedStorage.Remotes or a verified replicated owner"
                )
            end
        elseif n:IsA("BaseScript") and n.Enabled then
            local context = if n:IsA("LocalScript") then "Local" else n.RunContext.Name
            local character = marked(n, opt.characters)
            if storage and not tool then
                flag(
                    n,
                    "INERT",
                    "review",
                    "Stored scripts do not start here. Confirm whether cloning is intended.",
                    "ServerScriptService for an active server entry"
                )
            elseif
                context == "Local"
                and not tool
                and not character
                and (shared or server or world or under("Lighting"))
            then
                flag(
                    n,
                    "LOCAL",
                    "review",
                    "No known local execution container. Check character or template ownership.",
                    "StarterPlayerScripts or an appropriate client container"
                )
            elseif context == "Client" and (copied or server) then
                flag(
                    n,
                    "CONTEXT",
                    "warning",
                    "Client script may run twice in starter hierarchies or be invisible to clients.",
                    "One client Script in ReplicatedStorage or a copied LocalScript"
                )
            elseif (context == "Legacy" or context == "Server") and shared then
                flag(
                    n,
                    "CONTEXT",
                    "warning",
                    if context == "Legacy"
                        then "Legacy script cannot start here."
                        else "Server-context script in a replicated container.",
                    "ServerScriptService"
                )
            elseif
                context == "Legacy"
                and (starter or under("StarterPlayerScripts") or under("ReplicatedFirst") or under(
                    "PlayerScripts"
                ))
                and not tool
            then
                flag(
                    n,
                    "CONTEXT",
                    "review",
                    "No standard Legacy server startup here.",
                    "ServerScriptService or a LocalScript for copied client behavior"
                )
            elseif world and n.Parent == world and (serverNames[n.Name] or n.Name == "ServerBootstrap") then
                flag(
                    n,
                    "WORLD_SERVICE",
                    "review",
                    "Global manager appears detached from world behavior.",
                    "ServerScriptService.Services"
                )
            end
        end
    end
    local queue: { Instance } = {}
    local function enqueue(n: Instance)
        if seen[n] then
            return
        end
        if #queue >= limit then
            partial = true
            return
        end
        seen[n] = true
        table.insert(queue, n)
    end
    for _, root in roots do
        enqueue(root)
    end
    while count < #queue do
        count += 1
        local n = queue[count]
        if not pcall(inspect, n) then
            partial = true
            flag(n, "UNREADABLE", "review", "Could not inspect all properties.", "Recheck access in Edit")
        end
        for _, child in n:GetChildren() do
            enqueue(child)
            if #queue >= limit and partial then
                break
            end
        end
    end
    for _, need in opt.expected or {} do
        local hits, names = 0, 0
        for _, child in need.parent:GetChildren() do
            if child.Name == need.name then
                names += 1
                if child:IsA(need.className) then
                    hits += 1
                end
            end
        end
        if hits ~= 1 or names ~= 1 then
            flag(
                need.parent,
                "LINK",
                "warning",
                "Expected exactly one "
                    .. need.className
                    .. " named "
                    .. need.name
                    .. ", found "
                    .. hits
                    .. " in "
                    .. names
                    .. " namesakes",
                need.parent:GetFullName() .. "." .. need.name
            )
        end
    end
    return { scanned = count, partial = partial, findings = findings }
end
