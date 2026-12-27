--!strict
-- Read-only Studio probes for an existing, stationary Workspace subtree.
type Ground = { id: string, point: Vector3, support: Instance? }
type Route = { id: string, points: { Vector3 }, support: Instance? }
type Space = { id: string, frame: CFrame, size: Vector3 }
type Role = { part: BasePart, collide: boolean, query: boolean, anchored: boolean?, touch: boolean? }
type Options = {
    id: string,
    limit: number?,
    group: string?,
    budgets: { [string]: number }?,
    spacing: number?,
    tolerance: number?,
    step: number?,
    slope: number?,
    width: number?,
    height: number?,
    ground: { Ground }?,
    routes: { Route }?,
    clearance: { Space }?,
    roles: { Role }?,
}

local function checked(value: number, lo: number, hi: number): number
    assert(value >= lo and value <= hi, "invalid world probe bound")
    return value
end

local function checkName(id: string)
    assert(#id <= 60 and id:match("^[%w._-]+$"), "use short anonymous identifiers")
end

local function key(part: BasePart): string
    local s = part.Size
    -- Exact class and a quantized transform. This is a candidate, never an ownership test.
    local values = { s.X, s.Y, s.Z, part.CFrame:GetComponents() }
    local pieces = { part.ClassName }
    if part:IsA("Part") then
        table.insert(pieces, part.Shape.Name)
    end
    for i, v in values do
        table.insert(pieces, tostring(math.round(v * (if i <= 6 then 1000 else 10000))))
    end
    return table.concat(pieces, ":")
end

return function(root: Instance, options: Options)
    local run = game:GetService("RunService")
    assert(run:IsStudio() and (run:IsEdit() or run:IsServer()), "use Edit or Studio Server")
    assert(root:IsDescendantOf(workspace), "select one subtree in Workspace")
    checkName(options.id)
    local limit = checked(options.limit or 5000, 1, 16000)
    assert(limit % 1 == 0)
    local spacing = checked(options.spacing or 1.5, 0.1, 8)
    local tolerance = checked(options.tolerance or 0.75, 0.01, 32)
    local step = checked(options.step or 1, 0, 8)
    local slope = checked(options.slope or 35, 0, 89)
    local width = checked(options.width or 2, 0.1, 64)
    local height = checked(options.height or 5.5, step + 0.1, 64)
    local environment = {
        mode = "studio",
        side = if run:IsEdit() then "Edit" else "Server",
        studio = version(),
        group = options.group or "Default",
    }
    local metrics: { [string]: number } = {
        scanned = 0,
        parts = 0,
        solid = 0,
        query = 0,
        queryOnly = 0,
        touch = 0,
        unanchored = 0,
        invisibleSolid = 0,
        spawns = 0,
        enabledSpawns = 0,
        duplicates = 0,
        namesakes = 0,
        roles = 0,
        rays = 0,
        boxes = 0,
        sweeps = 0,
        samples = 0,
        routes = 0,
        ground = 0,
        clearance = 0,
        spacing = spacing,
        tolerance = tolerance,
        step = step,
        slope = slope,
        width = width,
        height = height,
    }
    local issues: { { code: string, path: string, actual: string } } = {}
    local checks: { { id: string, path: string, expected: string, actual: string?, attempts: number } } = {}
    local queue: { Instance } = {}
    local paths: { [Instance]: string } = {}
    local transforms: { [string]: string } = {}
    local partial = false
    local function flag(code: string, path: string, actual: string)
        if #issues < 48 then
            table.insert(issues, { code = code, path = path, actual = actual:sub(1, 200) })
        else
            partial = true
        end
    end
    local function add(node: Instance, parent: string)
        local name = node.Name:sub(1, 32):gsub("[^%w _%-]", "_")
        table.insert(queue, node)
        paths[node] = (parent .. "/" .. name):sub(-116) .. "#" .. #queue
    end
    local function inspect(node: Instance)
        if node:IsA("BasePart") and not node:IsA("Terrain") then
            metrics.parts += 1
            if node.CanCollide then
                metrics.solid += 1
                if node.Transparency == 1 then
                    metrics.invisibleSolid += 1
                end
            elseif node.CanQuery then
                metrics.queryOnly += 1
            end
            if node.CanQuery then
                metrics.query += 1
            end
            if node.CanTouch then
                metrics.touch += 1
            end
            if not node.Anchored then
                metrics.unanchored += 1
            end
            if node:IsA("SpawnLocation") then
                metrics.spawns += 1
                if node.Enabled then
                    metrics.enabledSpawns += 1
                end
            end
            local k = key(node)
            if transforms[k] then
                metrics.duplicates += 1
                flag("COINCIDENT", paths[node], "same bounds as " .. transforms[k])
            else
                transforms[k] = paths[node]
            end
        end
        local siblings: { [string]: boolean } = {}
        for _, child in node:GetChildren() do
            if #queue >= limit then
                partial = true
                break
            end
            add(child, paths[node])
            if child:IsA("Folder") or child:IsA("Model") then
                if siblings[child.Name] then
                    metrics.namesakes += 1
                    flag("NAMESAKE", paths[child], "another sibling group has this name")
                end
                siblings[child.Name] = true
            end
        end
    end
    add(root, "")
    while metrics.scanned < #queue do
        metrics.scanned += 1
        local node = queue[metrics.scanned]
        if not pcall(inspect, node) then
            partial = true
            flag("UNREADABLE", paths[node], "class or children inaccessible")
        end
    end
    local count = 0
    for name, maximum in options.budgets or {} do
        count += 1
        assert(count <= 32 and metrics[name] ~= nil and maximum >= 0 and maximum <= 1e9)
    end
    for _, role in options.roles or {} do
        metrics.roles += 1
        local part = role.part
        assert(metrics.roles <= 128 and part:IsA("BasePart") and (part == root or part:IsDescendantOf(root)))
        assert(type(role.collide) == "boolean" and type(role.query) == "boolean")
        if not paths[part] then
            flag("UNREADABLE", "role." .. metrics.roles, "outside scan")
        elseif
            part.CanCollide ~= role.collide
            or part.CanQuery ~= role.query
            or (role.anchored ~= nil and part.Anchored ~= role.anchored)
            or (role.touch ~= nil and part.CanTouch ~= role.touch)
        then
            flag(
                "ROLE",
                paths[part],
                string.format(
                    "collide %s query %s anchored %s touch %s",
                    tostring(part.CanCollide),
                    tostring(part.CanQuery),
                    tostring(part.Anchored),
                    tostring(part.CanTouch)
                )
            )
        end
    end

    local params = RaycastParams.new()
    params.IgnoreWater = true
    params.RespectCanCollide = true
    params.CollisionGroup = environment.group
    local overlaps = OverlapParams.new()
    overlaps.RespectCanCollide = true
    overlaps.CollisionGroup = environment.group
    overlaps.MaxParts = 8
    local up = Vector3.yAxis
    local offset = up * ((height + step) * 0.5)
    local body = Vector3.new(width, height - step, width)
    local minNormal = math.cos(math.rad(slope))
    local function hint(part: Instance): string
        return paths[part] or ("outside scan " .. part.ClassName)
    end
    local function floor(point: Vector3, support: Instance?): (Vector3?, string?)
        metrics.rays += 1
        local hit = workspace:Raycast(point + up * (tolerance + 0.01), -up * (2 * tolerance + 0.02), params)
        if not hit then
            return nil, "no solid floor within tolerance"
        end
        if support and hit.Instance ~= support and not hit.Instance:IsDescendantOf(support) then
            return nil, "wrong support " .. hint(hit.Instance)
        end
        if math.abs(point.Y - hit.Position.Y) > tolerance then
            return nil, "floor height outside tolerance"
        end
        if hit.Normal.Y < minNormal then
            return nil, "too steep " .. hint(hit.Instance)
        end
        return hit.Position, nil
    end
    local function obstruction(frame: CFrame, size: Vector3, id: string): string?
        metrics.boxes += 1
        local candidates = workspace:GetPartBoundsInBox(frame, size, overlaps)
        local review = nil :: string?
        for _, part in candidates do
            if part:IsA("Part") and part.Shape == Enum.PartType.Block then
                return "solid block " .. hint(part)
            end
            review = "bounding box " .. hint(part)
        end
        if review then
            flag("BOUNDS", id, review)
            return "unresolved"
        end
        return nil
    end
    local ids: { [string]: boolean } = {}
    local function test(kind: string, id: string, probe: () -> string?)
        checkName(id)
        assert(not ids[id] and #checks < 128, "duplicate probe id or too many probes")
        ids[id] = true
        metrics[kind] += 1
        local ok, reason = pcall(probe)
        if not ok then
            reason = "unresolved"
            flag("UNREADABLE", id, "probe failed or exceeded its query budget")
        end
        local actual = if reason == "unresolved" then nil else reason or "clear"
        table.insert(
            checks,
            { id = id, path = kind .. "/" .. id, attempts = 1, expected = "clear", actual = actual }
        )
    end
    for _, item in options.ground or {} do
        test("ground", item.id, function()
            local _, reason = floor(item.point, item.support)
            return reason
        end)
    end
    for _, space in options.clearance or {} do
        assert(math.min(space.size.X, space.size.Y, space.size.Z) > 0 and space.size.Magnitude <= 1024)
        test("clearance", space.id, function()
            return obstruction(space.frame, space.size, space.id)
        end)
    end
    for _, route in options.routes or {} do
        local points = route.points
        assert(#points >= 2 and #points <= 128)
        test("routes", route.id, function()
            local previous = nil :: Vector3?
            local sample = 0
            for i = 2, #points do
                local a, b = points[i - 1], points[i]
                local steps = math.ceil((b - a).Magnitude / spacing)
                assert(steps >= 1 and steps <= 512)
                for j = if i == 2 then 0 else 1, steps do
                    assert(metrics.samples < 512)
                    metrics.samples += 1
                    sample += 1
                    local prefix = "sample " .. sample .. " "
                    local pos, problem = floor(a:Lerp(b, j / steps), route.support)
                    if not pos then
                        return prefix .. (problem or "no floor")
                    end
                    if previous then
                        local delta = pos - previous
                        if math.abs(delta.Y) > step then
                            return prefix .. "rise or drop exceeds step"
                        end
                        if delta.Magnitude > 0.0001 then
                            metrics.sweeps += 1
                            local hit =
                                workspace:Blockcast(CFrame.new(previous + offset), body, delta, params)
                            if hit then
                                return prefix .. "sweep hit " .. hint(hit.Instance)
                            end
                        end
                    end
                    local above = obstruction(CFrame.new(pos + offset), body, route.id)
                    if above then
                        return if above == "unresolved" then above else prefix .. above
                    end
                    previous = pos
                end
            end
            return nil
        end)
    end
    return {
        schema = 1,
        id = options.id,
        environment = environment,
        budgets = options.budgets,
        assertions = checks,
        scan = { partial = partial, issues = issues, metrics = metrics },
    }
end
