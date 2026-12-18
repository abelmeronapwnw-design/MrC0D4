 -- ============================================================================
--  CAOS FIX v7  ·  DELTA  ·  modulo aparte (no toca tu FALL TP v4)
--  fall-TP VERBATIM (Freefall + ventanas 1/2/4/6 y 3/5/8)
--  4 acciones con TODOS los metodos en orden + log de cual funciono
--  Interact real: (DriveSeat,"E") (PassengerSeat,"E") (seat,"F") (nil,"V")
-- ============================================================================
local GEN_KEY, CONN_KEY = "__CAOS7_GEN", "__CAOS7_CONNS"
_G[GEN_KEY] = (tonumber(_G[GEN_KEY]) or 0) + 1
local GEN = _G[GEN_KEY]
local function alive() return _G[GEN_KEY] == GEN end
if type(_G[CONN_KEY]) == "table" then
    for _, c in ipairs(_G[CONN_KEY]) do pcall(function() c:Disconnect() end) end
end
_G[CONN_KEY] = {}
local CONNS = _G[CONN_KEY]
local function bind(sig, fn)
    local ok, c = pcall(function() return sig:Connect(fn) end)
    if ok and c then table.insert(CONNS, c) return c end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local C = {
    bg = Color3.fromRGB(14,16,28), surface = Color3.fromRGB(22,26,42),
    track = Color3.fromRGB(44,51,76), line = Color3.fromRGB(58,67,99),
    cyan = Color3.fromRGB(0,209,255), violet = Color3.fromRGB(160,94,255),
    green = Color3.fromRGB(0,206,132), amber = Color3.fromRGB(255,187,56),
    orange = Color3.fromRGB(255,132,40), red = Color3.fromRGB(255,76,96),
    text = Color3.fromRGB(237,242,255), muted = Color3.fromRGB(154,165,194),
}
local function new(cl, p, par)
    local o = Instance.new(cl)
    for k, v in pairs(p) do o[k] = v end
    if par then o.Parent = par end
    return o
end
local function corner(p, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 10)}, p) end
local function stroke(p, c, t) return new("UIStroke", {Color = c or C.line, Thickness = t or 1}, p) end
local function setT(o, s) if o then o.Text = s end end

local logLines, logBox = {}, nil
local function addLog(s)
    logLines[#logLines + 1] = tostring(s)
    if #logLines > 300 then table.remove(logLines, 1) end
    if logBox then logBox.Text = table.concat(logLines, "\n") end
    print("[V7] " .. tostring(s))
end

local SAFE_POS = Vector3.new(1250, 42, 1712)
local CFG = {
    proxDistance = 40, mountDelay = 0.05,
    crashSpeed = 140, crashTime = 0.6, crashMaxCycles = 60,
    carMaxHP = 1800, firePercent = 15,
    launchSpeed = 300, liftHeight = 100,
    stealRadius = 250, escapeCarDist = 150, bombStepWait = 1.0,
}

-- ============================ PERSONAJE / CARROS ============================
local function getChar()
    local c = LP.Character
    return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
end
local function findSeat(car)
    local ds = car:FindFirstChild("DriveSeat")
    if ds then return ds end
    return car:FindFirstChildWhichIsA("VehicleSeat")
end
local function findPassSeat(car)
    local ps = car:FindFirstChild("PassengerSeat")
    if ps then return ps end
    local d = findSeat(car)
    for _, x in ipairs(car:GetDescendants()) do
        if x:IsA("VehicleSeat") and x ~= d then return x end
    end
    return nil
end
local function getCarRoot(car)
    return car.PrimaryPart or car:FindFirstChild("Chassis") or car:FindFirstChildWhichIsA("BasePart")
end
local function listCars()
    local cars, seen = {}, {}
    local vf = workspace:FindFirstChild("Vehicles")
    local pool = vf and vf:GetChildren() or workspace:GetDescendants()
    for _, o in ipairs(pool) do
        if o:IsA("Model") and findSeat(o) and not seen[o] then seen[o] = true cars[#cars+1] = o
        elseif o:IsA("VehicleSeat") then
            local m = o:FindFirstAncestorOfClass("Model")
            if m and not seen[m] then seen[m] = true cars[#cars+1] = m end
        end
    end
    return cars
end
local function nearestCarWithin(md)
    local _, _, hrp = getChar()
    if not hrp then return nil, -1 end
    local b, bd = nil, math.huge
    for _, c in ipairs(listCars()) do
        local r = getCarRoot(c)
        if r then
            local d = (r.Position - hrp.Position).Magnitude
            if d < bd then b, bd = c, d end
        end
    end
    if b and bd <= md then return b, bd end
    return nil, bd
end
local function isCarEmpty(car)
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("VehicleSeat") and d.Occupant then return false end
    end
    local drv = car:GetAttribute("Driver")
    if drv and drv ~= 0 then return false end
    return true
end

-- ============================ INTERACT + PROMPTS ============================
local Interact = nil
pcall(function() Interact = RS:WaitForChild("Events", 10):WaitForChild("Interact", 10) end)
local function interact(seat, key)
    if not Interact then addLog("!! Interact NO encontrado") return false end
    return pcall(function() Interact:FireServer(seat, key) end)
end
local function findPrompts(car)
    local pr = {}
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("ProximityPrompt") then pr[#pr+1] = d end
    end
    return pr
end
local function promptFor(car, seat)
    if not seat then return nil end
    for _, p in ipairs(findPrompts(car)) do
        if p:IsDescendantOf(seat) then return p end
    end
    return nil
end
local function triggerPrompt(p)
    if not p then return false end
    if not p.Enabled then addLog("  (prompt Enabled=false, intento igual)") end
    if fireproximityprompt then
        local ok = pcall(function() fireproximityprompt(p) end)
        if ok then return true end
    end
    pcall(function()
        p:InputHoldBegin()
        task.wait(math.max(0.05, p.HoldDuration))
        p:InputHoldEnd()
    end)
    return true
end
local function ensureNear(seat)
    local c, h, hrp = getChar()
    if not (hrp and seat) then return end
    if (seat.Position - hrp.Position).Magnitude > 7 then
        pcall(function() c:PivotTo(CFrame.new(seat.Position + Vector3.new(0, 2, 0))) end)
        task.wait(0.12)
    end
end
local function isSeated(h, seat)
    return h ~= nil and h.Sit == true and (seat == nil or h.SeatPart == seat)
end

-- Prueba metodos en orden y loguea cual funciono
local function tryMethods(label, methods)
    for _, m in ipairs(methods) do
        local ok, worked = pcall(m.fn)
        addLog(label .. " | " .. m.name .. " -> " .. tostring(ok and worked or ("ERR:" .. tostring(worked))))
        if ok and worked then return m.name end
    end
    return nil
end

-- ============================ FALL-TP VERBATIM ==============================
-- Identico al SPAM FALL-TP que SI funcionaba: Freefall + ventanas escaladas
local function spamFallTP(getPos, maxAttempts, height, keepFallVel)
    maxAttempts = maxAttempts or 40
    height = height or 80
    local success, lastDist = false, math.huge
    for attempt = 1, maxAttempts do
        if not alive() then break end
        local tpos = getPos()
        if not tpos then break end
        local c, h, hrp = getChar()
        if not (c and h and hrp) or h.Health <= 0 then break end
        local curDist = (hrp.Position - tpos).Magnitude
        if curDist < 30 then success, lastDist = true, curDist break end
        -- 1) Fall jump: subir + caer para entrar en Freefall
        local upPos = hrp.Position + Vector3.new(0, height, 0)
        pcall(function() c:PivotTo(CFrame.new(upPos)) end)
        hrp.AssemblyLinearVelocity = Vector3.new(0, -60, 0)
        local preWait = attempt <= 10 and 1 or (attempt <= 20 and 2 or (attempt <= 30 and 4 or 6))
        for _ = 1, preWait do RunService.Heartbeat:Wait() end
        -- 2) TP hacia destino (mientras Freefall)
        local dest = tpos + Vector3.new(0, 4, 0)
        local cf = CFrame.new(dest)
        pcall(function() c:PivotTo(cf) end)
        hrp.CFrame = cf
        if keepFallVel then
            hrp.AssemblyLinearVelocity = Vector3.new(0, -60, 0)
        else
            hrp.AssemblyLinearVelocity = Vector3.zero
        end
        hrp.AssemblyAngularVelocity = Vector3.zero
        -- 3) Esperar y verificar si se queda
        local postWait = attempt <= 15 and 3 or (attempt <= 30 and 5 or 8)
        for _ = 1, postWait do RunService.Heartbeat:Wait() end
        lastDist = (hrp.Position - dest).Magnitude
        if lastDist < 30 then success = true break end
    end
    return success, lastDist
end
local function fallVerified(dest, label)
    for r = 1, 3 do
        local ok = spamFallTP(function() return dest end, 40, 80, false)
        addLog("fallTP " .. label .. " intento " .. r .. " = " .. tostring(ok))
        if ok then task.wait(0.4) return true end
        task.wait(CFG.bombStepWait)
    end
    return false
end
local function rawTP(pos)
    local c, h, hrp = getChar()
    if not (c and hrp) then return false end
    local cf = CFrame.new(pos)
    pcall(function() c:PivotTo(cf) end)
    hrp.CFrame = cf
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    return true
end
local function detectCeiling()
    local c, h, hrp = getChar()
    if not hrp then return false, 999 end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {c}
    rp.RespectCanCollide = true
    local hit = workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, 100, 0), rp)
    if hit then return true, hit.Distance end
    return false, 100
end

-- ============================ ACCIONES (multi-metodo) =======================
local proxCar = nil
local function subirMethods(car)
    local seat = findSeat(car)
    if not seat then return nil end
    ensureNear(seat)
    local p = promptFor(car, seat)
    return tryMethods("SUBIR", {
        {name = "prompt", fn = function()
            if not p then return false end
            triggerPrompt(p) task.wait(0.4)
            local _, h = getChar() return isSeated(h, seat)
        end},
        {name = "interactE", fn = function()
            interact(seat, "E") task.wait(0.4)
            local _, h = getChar() return isSeated(h, seat)
        end},
        {name = "seatSit", fn = function()
            local _, h = getChar()
            pcall(function() seat:Sit(h) end) task.wait(0.3)
            return isSeated(h, seat)
        end},
    })
end
local function viajeroMethods(car)
    local ps = findPassSeat(car)
    if not ps then addLog("VIAJERO: sin PassengerSeat") return nil end
    ensureNear(ps)
    local p = promptFor(car, ps)
    return tryMethods("VIAJERO", {
        {name = "prompt", fn = function()
            if not p then return false end
            triggerPrompt(p) task.wait(0.4)
            local _, h = getChar() return isSeated(h, ps)
        end},
        {name = "interactE", fn = function()
            interact(ps, "E") task.wait(0.4)
            local _, h = getChar() return isSeated(h, ps)
        end},
        {name = "seatSit", fn = function()
            local _, h = getChar()
            pcall(function() ps:Sit(h) end) task.wait(0.3)
            return isSeated(h, ps)
        end},
    })
end
local function lockAction(car)
    local ps = findPassSeat(car) or findSeat(car)
    local before = car:GetAttribute("LockFlash")
    ensureNear(ps)
    local win = tryMethods("BLOQUEAR", {
        {name = "interactF", fn = function()
            interact(ps, "F") task.wait(0.5)
            return car:GetAttribute("LockFlash") ~= before
        end},
        {name = "promptLock", fn = function()
            for _, p in ipairs(findPrompts(car)) do
                local t = ((p.ActionText or "") .. (p.ObjectText or "")):lower()
                if t:find("lock", 1, true) or t:find("bloque", 1, true) then
                    triggerPrompt(p) task.wait(0.4)
                    return car:GetAttribute("LockFlash") ~= before
                end
            end
            return false
        end},
    })
    addLog("BLOQUEAR ganador=" .. tostring(win))
end
local function storeAction(car)
    local before = car.Parent ~= nil
    local win = tryMethods("TIENDA", {
        {name = "interactV_nil", fn = function()
            interact(nil, "V") task.wait(0.7)
            return (car.Parent == nil) and before
        end},
        {name = "interactV_seat", fn = function()
            interact(findSeat(car), "V") task.wait(0.7)
            return (car.Parent == nil) and before
        end},
    })
    addLog("TIENDA ganador=" .. tostring(win) .. " carroExiste=" .. tostring(car.Parent ~= nil))
end

-- ============================ TRAER / DANO / BOMBA ==========================
local function bringCar(car)
    local c, h, hrp = getChar()
    if not (h and hrp) or not car or not car.Parent then return false end
    local seat = findSeat(car)
    if not seat then return false end
    rawTP(seat.Position + Vector3.new(0, 2, 0))
    task.wait(math.max(0.02, CFG.mountDelay))
    local win = subirMethods(car)
    addLog("TRAER: metodo=" .. tostring(win))
    local got = false
    local t0 = os.clock()
    while os.clock() - t0 < 3 do
        task.wait(0.15)
        local _, _, hrp2 = getChar()
        if not hrp2 then break end
        local r = getCarRoot(car)
        if r and (r.Position - hrp2.Position).Magnitude < 25 then got = true break end
    end
    addLog("TRAER: carroCerca=" .. tostring(got))
    return got
end
local function readHealth(car)
    local st = car:FindFirstChild("Stats")
    local h = st and st:FindFirstChild("Health")
    if h and (h:IsA("IntValue") or h:IsA("NumberValue")) then return h.Value end
    return nil
end
local function crashToFire(car)
    local win = subirMethods(car)
    if not win then addLog("DANO: no soy conductor") return false end
    local maxHP = CFG.carMaxHP
    local seen = readHealth(car)
    if seen and seen > maxHP then maxHP = seen end
    local target = maxHP * CFG.firePercent / 100
    addLog(string.format("DANO: objetivo <= %.0f (15%% de %.0f)", target, maxHP))
    local cycles = 0
    while alive() and cycles < CFG.crashMaxCycles do
        local hp = readHealth(car)
        if hp and hp <= target then addLog("DANO: FUEGO hp=" .. tostring(hp)) return true end
        local r = getCarRoot(car)
        if not r then break end
        local dir = r.CFrame.LookVector
        r.AssemblyLinearVelocity = dir * CFG.crashSpeed
        r.AssemblyAngularVelocity = Vector3.zero
        task.wait(CFG.crashTime)
        r.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.25)
        r.AssemblyLinearVelocity = -dir * CFG.crashSpeed
        task.wait(CFG.crashTime)
        r.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.25)
        cycles = cycles + 1
        if cycles % 4 == 0 then addLog("DANO ciclo " .. cycles .. " hp=" .. tostring(readHealth(car))) end
    end
    addLog("DANO fin hp=" .. tostring(readHealth(car)))
    return false
end
local selectedVictim = nil
local function bombaFull(car, victim)
    if not car or not car.Parent then addLog("BOMBA: sin carro") return end
    if not victim or not victim.Character then addLog("BOMBA: sin victima") return end
    local vr = victim.Character:FindFirstChild("HumanoidRootPart")
    if not vr then addLog("BOMBA: sin HRP") return end
    local c, h = getChar()
    if h and h.Sit then pcall(function() h.Sit = false end) task.wait(0.3) end
    addLog("BOMBA 1/5 zona segura")
    if not fallVerified(SAFE_POS, "zona") then addLog("BOMBA aborta zona") return end
    task.wait(CFG.bombStepWait)
    addLog("BOMBA 2/5 traer carro")
    bringCar(car)
    task.wait(CFG.bombStepWait)
    addLog("BOMBA 3/5 dano choque")
    crashToFire(car)
    task.wait(0.5)
    addLog("BOMBA 4/5 a victima")
    local _, h2 = getChar()
    if h2 then pcall(function() h2.Sit = false end) pcall(function() h2:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    task.wait(0.4)
    if not fallVerified(vr.Position, "victima") then addLog("BOMBA aborta victima") return end
    task.wait(CFG.bombStepWait)
    addLog("BOMBA 5/5 llevar carro")
    bringCar(car)
    addLog("BOMBA ENTREGADA")
end
local function escapeFlow()
    local closed, cd = detectCeiling()
    addLog("ESCAPE techo=" .. tostring(closed) .. " " .. string.format("%.0f", cd))
    if not closed then return false end
    local car, d = nearestCarWithin(CFG.escapeCarDist)
    if not car then addLog("ESCAPE sin carro") return false end
    local seat = findSeat(car)
    rawTP(seat.Position + Vector3.new(0, 2, 0))
    task.wait(0.1)
    viajeroMethods(car)
    task.wait(0.3)
    local c, h = getChar()
    if h then pcall(function() h.Sit = false end) pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    task.wait(0.25)
    addLog("ESCAPE listo para fall-TP")
    return true
end
local function stealCar(car)
    local c, h = getChar()
    if not h then return end
    if not isCarEmpty(car) then addLog("ROBAR: no vacio") return end
    local seat = findSeat(car)
    rawTP(seat.Position + Vector3.new(0, 2, 0))
    task.wait(0.1)
    viajeroMethods(car)
    task.wait(0.3)
    pcall(function() h.Sit = false end)
    pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
    task.wait(0.3)
    local win = subirMethods(car)
    addLog("ROBAR metodo=" .. tostring(win))
end
local function launchCar(car, targetPos)
    local c, h = getChar()
    if not (h and car) then return end
    if not subirMethods(car) then addLog("LANZAR: no monte") return end
    local root = getCarRoot(car)
    car:PivotTo(CFrame.new(root.Position + Vector3.new(0, CFG.liftHeight, 0)))
    root = getCarRoot(car)
    task.wait(0.15)
    local dir
    if targetPos then
        local v = targetPos - root.Position
        dir = Vector3.new(v.X, v.Y + 10, v.Z).Unit
    else
        local cm = workspace.CurrentCamera
        dir = (cm and cm.CFrame.LookVector) or root.CFrame.LookVector
    end
    root.AssemblyLinearVelocity = dir * CFG.launchSpeed
    task.wait(0.12)
    pcall(function() h.Sit = false end)
    local _, _, hrp2 = getChar()
    if hrp2 then
        hrp2.AssemblyLinearVelocity = Vector3.zero
        hrp2.AssemblyAngularVelocity = Vector3.zero
    end
    root.AssemblyLinearVelocity = dir * CFG.launchSpeed
    addLog("LANZADO " .. car.Name)
end

-- ============================ UI ============================================
local gui = new("ScreenGui", {Name = "CaosFixGUI", ResetOnSpawn = false, DisplayOrder = 999997,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, LP:WaitForChild("PlayerGui"))

-- proximity flotante 4 botones
local proxPanel = new("Frame", {Size = UDim2.fromOffset(240, 108), Position = UDim2.new(0.5, -120, 1, -120),
    BackgroundColor3 = C.bg, BackgroundTransparency = 0.1, Visible = false, ZIndex = 30}, gui)
corner(proxPanel, 12) stroke(proxPanel, C.orange, 1.5)
local proxName = new("TextLabel", {Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(10, 4),
    BackgroundTransparency = 1, Text = "", TextColor3 = C.text, TextSize = 12, Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 31}, proxPanel)
local proxDist = new("TextLabel", {Size = UDim2.fromOffset(220, 12), Position = UDim2.fromOffset(10, 20),
    BackgroundTransparency = 1, Text = "", TextColor3 = C.muted, TextSize = 9, Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 31}, proxPanel)
local function mkBtn(par, t, x, y, w, h, col, tc, s, fn)
    local b = new("TextButton", {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
        BackgroundColor3 = col, Text = t, TextColor3 = tc or C.text, TextSize = s or 10,
        Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 32}, par)
    corner(b, 7)
    bind(b.MouseButton1Click, function()
        task.spawn(function()
            local ok, e = pcall(fn)
            if not ok then addLog("ERR " .. tostring(e)) end
        end)
    end)
    return b
end
mkBtn(proxPanel, "SUBIR", 10, 36, 105, 26, C.green, Color3.fromRGB(10,12,20), 10, function()
    if proxCar then addLog("SUBIR ganador=" .. tostring(subirMethods(proxCar))) end
end)
mkBtn(proxPanel, "VIAJERO", 125, 36, 105, 26, C.cyan, Color3.fromRGB(10,12,20), 9, function()
    if proxCar then addLog("VIAJERO ganador=" .. tostring(viajeroMethods(proxCar))) end
end)
mkBtn(proxPanel, "BLOQUEAR", 10, 66, 105, 26, C.amber, Color3.fromRGB(10,12,20), 9, function()
    if proxCar then lockAction(proxCar) end
end)
mkBtn(proxPanel, "TIENDA", 125, 66, 105, 26, C.violet, C.text, 9, function()
    if proxCar then storeAction(proxCar) end
end)

-- highlight
local hl, hlCar = nil, nil
local function setHighlight(car)
    if hlCar == car then return end
    if hl then pcall(function() hl:Destroy() end) hl = nil end
    hlCar = car
    if car and car.Parent then
        hl = new("Highlight", {FillColor = C.orange, OutlineColor = C.red,
            FillTransparency = 0.65, Adornee = car}, car)
    end
end

-- panel CAOS (orb)
local rootC = new("Frame", {Size = UDim2.fromOffset(300, 330), Position = UDim2.fromOffset(12, 60),
    BackgroundTransparency = 1, ZIndex = 2, Visible = false}, gui)
local cpanel = new("Frame", {Size = UDim2.fromOffset(300, 330), BackgroundColor3 = C.bg,
    BackgroundTransparency = 0.03, Active = true, ZIndex = 3}, rootC)
corner(cpanel, 12) stroke(cpanel, C.orange, 1.5)
local chead = new("Frame", {Size = UDim2.fromOffset(300, 30), BackgroundColor3 = C.surface, Active = true, ZIndex = 6}, cpanel)
corner(chead, 12)
new("TextLabel", {Size = UDim2.fromOffset(150, 30), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
    Text = "CAOS FIX v7", TextColor3 = C.orange, TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 7}, chead)
mkBtn(chead, "X", 270, 4, 24, 22, C.track, C.muted, 11, function() rootC.Visible = false end)
local orb = new("TextButton", {Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -52, 0.40, 0),
    BackgroundColor3 = C.orange, Text = "CX", TextColor3 = C.bg, TextSize = 12, Font = Enum.Font.GothamBold,
    AutoButtonColor = false, ZIndex = 40}, gui)
corner(orb, 22) stroke(orb, C.red, 2)
bind(orb.MouseButton1Click, function() rootC.Visible = not rootC.Visible end)

local vicList = new("ScrollingFrame", {Size = UDim2.fromOffset(284, 80), Position = UDim2.fromOffset(8, 36),
    BackgroundColor3 = C.surface, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = C.red,
    ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
    AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 5}, cpanel)
corner(vicList, 6)
local function refreshVic()
    for _, ch in ipairs(vicList:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
    local y = 3
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then
            local sel = selectedVictim == pl
            local b = new("TextButton", {Size = UDim2.fromOffset(272, 22), Position = UDim2.fromOffset(4, y),
                BackgroundColor3 = sel and C.red or C.track, Text = pl.DisplayName .. " @" .. pl.Name,
                TextColor3 = C.text, TextSize = 10, Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 6}, vicList)
            corner(b, 5)
            bind(b.MouseButton1Click, function() selectedVictim = pl refreshVic() addLog("victima=" .. pl.Name) end)
            y = y + 25
        end
    end
    vicList.CanvasSize = UDim2.fromOffset(0, math.max(y + 4, 10))
end
mkBtn(cpanel, "BOMBA COMPLETA", 8, 120, 284, 34, C.red, C.text, 12, function()
    local car = proxCar or nearestCarWithin(300)
    if not car then addLog("BOMBA: sin carro (acercate a uno)") return end
    if not selectedVictim then addLog("BOMBA: elige victima") return end
    bombaFull(car, selectedVictim)
end)
mkBtn(cpanel, "TRAER CARRO", 8, 158, 138, 28, C.cyan, Color3.fromRGB(10,12,20), 10, function()
    local car = proxCar or nearestCarWithin(300)
    if car then bringCar(car) else addLog("sin carro") end
end)
mkBtn(cpanel, "DANO CHOQUE", 154, 158, 138, 28, C.amber, Color3.fromRGB(10,12,20), 10, function()
    local car = proxCar or nearestCarWithin(300)
    if car then crashToFire(car) else addLog("sin carro") end
end)
mkBtn(cpanel, "ROBAR VACIO", 8, 190, 138, 28, C.green, Color3.fromRGB(10,12,20), 10, function()
    local best, bd = nil, math.huge
    for _, c in ipairs(listCars()) do
        if isCarEmpty(c) then
            local r = getCarRoot(c)
            local _, _, hrp = getChar()
            if r and hrp then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bd and d <= CFG.stealRadius then best, bd = c, d end
            end
        end
    end
    if best then stealCar(best) else addLog("sin vacios cerca") end
end)
mkBtn(cpanel, "LANZAR", 154, 190, 138, 28, C.violet, C.text, 10, function()
    local car = proxCar or nearestCarWithin(300)
    if not car then addLog("sin carro") return end
    local tp = nil
    if selectedVictim and selectedVictim.Character then
        local r = selectedVictim.Character:FindFirstChild("HumanoidRootPart")
        if r then tp = r.Position end
    end
    launchCar(car, tp)
end)
mkBtn(cpanel, "ESCAPE CERRADO", 8, 222, 138, 28, C.red, C.text, 10, escapeFlow)
mkBtn(cpanel, "TP ZONA SEGURA", 154, 222, 138, 28, C.track, C.text, 9, function()
    fallVerified(SAFE_POS, "zona manual")
end)

-- log
local logPanel = new("Frame", {Size = UDim2.fromOffset(330, 210), Position = UDim2.new(0.5, -165, 0.5, -105),
    BackgroundColor3 = C.bg, BackgroundTransparency = 0.06, Visible = false, ZIndex = 35}, gui)
corner(logPanel, 10) stroke(logPanel, C.violet, 1.5)
logBox = new("TextBox", {Size = UDim2.fromOffset(310, 176), Position = UDim2.fromOffset(10, 24),
    BackgroundColor3 = C.surface, TextColor3 = C.text, TextSize = 9, Font = Enum.Font.Code,
    TextWrapped = true, MultiLine = true, TextEditable = false, ClearTextOnFocus = false, Text = "",
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 36}, logPanel)
corner(logBox, 6)
new("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 6)}, logBox)
mkBtn(logPanel, "X", 302, 2, 24, 20, C.track, C.muted, 10, function() logPanel.Visible = false end)
local orbLog = new("TextButton", {Size = UDim2.fromOffset(40, 40), Position = UDim2.new(1, -48, 1, -170),
    BackgroundColor3 = C.violet, Text = "LOG", TextColor3 = C.text, TextSize = 10, Font = Enum.Font.GothamBold,
    AutoButtonColor = false, ZIndex = 40}, gui)
corner(orbLog, 20)
bind(orbLog.MouseButton1Click, function() logPanel.Visible = not logPanel.Visible end)

-- drag simple
local dragOn, dragStart, dragPos = false, nil, nil
local function makeDrag(handle, target)
    bind(handle.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragOn = true dragStart = i.Position dragPos = target.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragOn = false end end)
        end
    end)
    bind(UIS.InputChanged, function(i)
        if dragOn and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            target.Position = UDim2.new(dragPos.X.Scale, dragPos.X.Offset + d.X, dragPos.Y.Scale, dragPos.Y.Offset + d.Y)
        end
    end)
end
makeDrag(chead, rootC)

-- loop proximity
local proxOn = false
task.spawn(function()
    while alive() do
        task.wait(0.2)
        pcall(function()
            local car, dist = nearestCarWithin(CFG.proxDistance)
            if car then
                proxCar = car
                setT(proxName, car.Name)
                setT(proxDist, string.format("%.0f studs", dist))
                setHighlight(car)
                if not proxOn then
                    proxOn = true
                    proxPanel.Visible = true
                    proxPanel.BackgroundTransparency = 1
                    proxPanel.Position = UDim2.new(0.5, -120, 1, -90)
                    TweenService:Create(proxPanel, TweenInfo.new(0.18),
                        {BackgroundTransparency = 0.1, Position = UDim2.new(0.5, -120, 1, -120)}):Play()
                end
            else
                proxCar = nil
                setHighlight(nil)
                if proxOn then
                    proxOn = false
                    TweenService:Create(proxPanel, TweenInfo.new(0.14), {BackgroundTransparency = 1}):Play()
                    task.delay(0.15, function() if alive() and not proxOn then proxPanel.Visible = false end end)
                end
            end
        end)
    end
end)
bind(Players.PlayerRemoving, function(pl) if selectedVictim == pl then selectedVictim = nil end end)

refreshVic()
addLog("CAOS FIX v7 listo.")
addLog("Cada boton prueba: prompt -> interact -> sit y loguea el ganador.")
addLog("fall-TP = VERBATIM (Freefall + ventanas escaladas).")
print("[V7] cargado · orb CX / LOG")
