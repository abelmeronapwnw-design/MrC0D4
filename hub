-- ============================================================================
--  CAOS v4  ·  CAR COMBAT  ·  DELTA
--  AGARRAR: TP crudo al DriveSeat + Interact E + regreso por anti-cheat
--  BOMBA: Stats.Health.Value -= X (metodo REAL) + AGARRAR sobre victima
--  LANZAR: proyectil con velocidad ajustable
-- ============================================================================

local GEN_KEY, CONN_KEY = "__CAOS_GEN", "__CAOS_CONNS"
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
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local C = {
    bg = Color3.fromRGB(14, 16, 28), surface = Color3.fromRGB(22, 26, 42),
    raise = Color3.fromRGB(32, 37, 58), track = Color3.fromRGB(44, 51, 76),
    line = Color3.fromRGB(58, 67, 99), cyan = Color3.fromRGB(0, 209, 255),
    violet = Color3.fromRGB(160, 94, 255), lime = Color3.fromRGB(128, 255, 126),
    green = Color3.fromRGB(0, 206, 132), amber = Color3.fromRGB(255, 187, 56),
    orange = Color3.fromRGB(255, 132, 40), red = Color3.fromRGB(255, 76, 96),
    text = Color3.fromRGB(237, 242, 255), muted = Color3.fromRGB(154, 165, 194),
}
local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(p, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 10)}, p) end
local function stroke(p, col, t) return new("UIStroke", {Color = col or C.line, Thickness = t or 1}, p) end
local function grad(p, a, b, rot) return new("UIGradient", {Color = ColorSequence.new(a, b), Rotation = rot or 0}, p) end
local function pad(p, l) return new("UIPadding", {PaddingLeft = UDim.new(0, l or 8), PaddingRight = UDim.new(0, l or 8)}, p) end
local function lbl(parent, text, x, y, w, h, size, color, font, z, align)
    return new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h), Text = text, TextColor3 = color or C.text,
        TextSize = size or 12, Font = font or Enum.Font.Gotham,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z or 5,
    }, parent)
end
local function setT(o, s) if o then o.Text = s end end

local logLines = {}
local logBox = nil
local stateLbl, carStatLbl, victimLbl, selectedCarLbl
local function addLog(s)
    logLines[#logLines + 1] = tostring(s)
    if #logLines > 300 then table.remove(logLines, 1) end
    if logBox then
        local st = math.max(1, #logLines - 60)
        local d = {}
        for i = st, #logLines do d[#d + 1] = logLines[i] end
        logBox.Text = table.concat(d, "\n")
    end
    print("[CAOS] " .. tostring(s))
end
local function setStatus(txt, kind)
    if not stateLbl then return end
    stateLbl.Text = txt
    stateLbl.TextColor3 = (kind == "ok" and C.lime) or (kind == "bad" and C.red)
        or (kind == "run" and C.amber) or C.cyan
end

local CFG = {
    mountDelay = 0.05,
    bombDamage = 1800,
    bombWait = 3.0,
    launchSpeed = 300,
    liftHeight = 100,
    fallAttempts = 30,
    mountBeforeLaunch = true,
    useVictimDir = true,
    carScanRadius = 300,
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
local function getCarRoot(car)
    return car.PrimaryPart or car:FindFirstChild("Chassis") or car:FindFirstChildWhichIsA("BasePart")
end
local function listCars()
    local cars, seen = {}, {}
    local vf = workspace:FindFirstChild("Vehicles")
    local pool = vf and vf:GetChildren() or workspace:GetDescendants()
    for _, obj in ipairs(pool) do
        if obj:IsA("Model") and findSeat(obj) and not seen[obj] then
            seen[obj] = true cars[#cars + 1] = obj
        elseif obj:IsA("VehicleSeat") then
            local m = obj:FindFirstAncestorOfClass("Model")
            if m and not seen[m] then seen[m] = true cars[#cars + 1] = m end
        end
    end
    return cars
end
local function nearestCarWithin(maxDist)
    local _, _, hrp = getChar()
    if not hrp then return nil, -1 end
    local best, bd = nil, math.huge
    for _, c in ipairs(listCars()) do
        local r = getCarRoot(c)
        if r then
            local d = (r.Position - hrp.Position).Magnitude
            if d < bd then best, bd = c, d end
        end
    end
    if best and bd <= maxDist then return best, bd end
    return nil, bd
end

-- ============================ INTERACT REAL =================================
local Interact = nil
pcall(function()
    Interact = RS:WaitForChild("Events", 10):WaitForChild("Interact", 10)
end)
local function interact(seat, key)
    if not Interact then addLog("Interact no encontrado") return false end
    return pcall(function() Interact:FireServer(seat, key) end)
end

-- ============================ PROMPTS =======================================
local function findProximityPrompts(car)
    local prompts = {}
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("ProximityPrompt") then prompts[#prompts + 1] = d end
    end
    return prompts
end
local function safeGet(fn)
    local ok, v = pcall(fn)
    return ok and tostring(v) or "?"
end
local function promptInfo(p)
    return string.format("Action='%s' Obj='%s' Name='%s' Dist=%s Hold=%s Key=%s En=%s Path=%s",
        safeGet(function() return p.ActionText end),
        safeGet(function() return p.ObjectText end),
        p.Name,
        safeGet(function() return p.MaxActivationDistance end),
        safeGet(function() return p.HoldDuration end),
        safeGet(function() return p.KeyboardKeyCode end),
        safeGet(function() return p.Enabled end),
        p:GetFullName())
end
local function activatePrompt(prompt)
    if not prompt or not prompt.Enabled then return false end
    if fireproximityprompt then
        local ok = pcall(function() fireproximityprompt(prompt) end)
        if ok then return true end
    end
    pcall(function()
        prompt:InputHoldBegin()
        task.delay(prompt.HoldDuration + 0.05, function()
            pcall(function() prompt:InputHoldEnd() end)
        end)
    end)
    return true
end

-- ============================ DAÑO REAL (Stats.Health) ======================
local function readHealth(car)
    local stats = car:FindFirstChild("Stats")
    if not stats then return nil, "sin Stats" end
    local h = stats:FindFirstChild("Health")
    if h and (h:IsA("IntValue") or h:IsA("NumberValue")) then
        return h.Value, "Stats.Health"
    end
    return nil, "Stats sin Health"
end

local function damageCar(car, amount)
    if not car or not car.Parent then addLog("sin carro") return false end
    local stats = car:FindFirstChild("Stats")
    if not stats then addLog(car.Name .. " sin Stats") return false end
    local health = stats:FindFirstChild("Health")
    if not (health and (health:IsA("IntValue") or health:IsA("NumberValue"))) then
        addLog("Stats.Health no encontrado")
        return false
    end
    local antes = health.Value
    local nuevo = math.max(0, antes - amount)
    health.Value = nuevo
    addLog(string.format("DANO %s: %s -> %s (delta=%.0f)", car.Name, tostring(antes), tostring(nuevo), antes - nuevo))
    return true
end

local function setHealth(car, val)
    local stats = car:FindFirstChild("Stats")
    local health = stats and stats:FindFirstChild("Health")
    if not health then return false end
    local antes = health.Value
    health.Value = val
    addLog(string.format("SET %s: %s -> %s", car.Name, tostring(antes), tostring(val)))
    return true
end

-- ============================ FALL TP =======================================
local function fallTPTo(dest, attempts)
    attempts = attempts or CFG.fallAttempts
    for i = 1, attempts do
        if not alive() then return false end
        local c, h, hrp = getChar()
        if not (c and h and hrp) or h.Health <= 0 then return false end
        if (hrp.Position - dest).Magnitude < 30 then return true end
        c:PivotTo(CFrame.new(hrp.Position + Vector3.new(0, 80, 0)))
        hrp.AssemblyLinearVelocity = Vector3.new(0, -60, 0)
        for _ = 1, 2 do RunService.Heartbeat:Wait() end
        local cf = CFrame.new(dest + Vector3.new(0, 4, 0))
        c:PivotTo(cf); hrp.CFrame = cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        for _ = 1, 4 do RunService.Heartbeat:Wait() end
    end
    local _, _, hrp = getChar()
    return hrp and (hrp.Position - dest).Magnitude < 30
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

-- ============================ ACCIONES ======================================
local selectedCar = nil
local selectedVictim = nil

local function actionSubir(car)
    local c, h, hrp = getChar()
    if not (h and hrp) then return end
    local seat = findSeat(car)
    if not seat then addLog("sin DriveSeat") return end
    if (seat.Position - hrp.Position).Magnitude > 12 then
        pcall(function() c:PivotTo(CFrame.new(seat.Position + Vector3.new(0, 2, 0))) end)
        task.wait(0.1)
    end
    -- Método 1: Interact E al DriveSeat (REMOTE REAL)
    interact(seat, "E")
    task.wait(0.2)
    -- Método 2: también activar ProximityPrompts del carro por si alguno es el de subir
    local prompts = findProximityPrompts(car)
    local fired = 0
    for _, p in ipairs(prompts) do
        if p.Enabled then
            activatePrompt(p)
            fired = fired + 1
        end
    end
    task.wait(0.4)
    addLog(string.format("SUBIR Interact E + %d prompts | Sit=%s", fired, tostring(h.Sit)))
end

-- AGARRAR: TP crudo + montar + regreso forzado por anti-cheat
local function actionAgarrar(car)
    local c, h, hrp = getChar()
    if not (h and hrp) then return end
    if not car or not car.Parent then addLog("sin carro") return end
    local seat = findSeat(car)
    if not seat then addLog("sin DriveSeat") return end

    local puntoA = hrp.Position
    addLog(string.format("AGARRAR puntoA=%.0f,%.0f,%.0f", puntoA.X, puntoA.Y, puntoA.Z))

    setStatus("TP crudo al DriveSeat...", "run")
    rawTP(seat.Position + Vector3.new(0, 2, 0))
    task.wait(math.max(0.02, CFG.mountDelay))

    setStatus("Montando (Interact E)...", "run")
    interact(seat, "E")
    task.wait(0.3)

    setStatus("Esperando regreso del anti-cheat...", "run")
    local returned, distFinal = false, -1
    local t0 = os.clock()
    while os.clock() - t0 < 2.8 do
        task.wait(0.15)
        local _, _, hrp2 = getChar()
        if not hrp2 then break end
        local distA = (hrp2.Position - puntoA).Magnitude
        local distSeat = (hrp2.Position - seat.Position).Magnitude
        if distA < 15 and distSeat > 30 then
            returned = true
            addLog(string.format("REGRESO detectado distA=%.1f distSeat=%.1f", distA, distSeat))
            break
        end
    end

    local r = getCarRoot(car)
    distFinal = (r and hrp) and (r.Position - hrp.Position).Magnitude or -1
    local success = distFinal >= 0 and distFinal < 25

    if success then
        setStatus(string.format("CARRO AGARRADO (%.0f studs)", distFinal), "ok")
        addLog(string.format("AGARRAR EXITO carro a %.0f studs", distFinal))
    else
        setStatus(string.format("NO regreso (%.0f)", distFinal), "bad")
        addLog(string.format("AGARRAR fallo carro a %.0f", distFinal))
    end
end

local function actionBloquear(car)
    local seat = findSeat(car)
    local before = car:GetAttribute("LockFlash")
    interact(seat, "F")
    task.wait(0.5)
    local after = car:GetAttribute("LockFlash")
    addLog(string.format("LOCK Interact F | LockFlash %s -> %s", tostring(before), tostring(after)))
end

local function actionTienda(car)
    local seat = findSeat(car)
    local antes = car.Parent ~= nil
    interact(nil, "V")
    task.wait(0.6)
    local despues = car.Parent ~= nil
    if antes and despues then
        interact(seat, "V")
        task.wait(0.6)
        despues = car.Parent ~= nil
    end
    addLog(string.format("TIENDA Interact V | existia antes=%s ahora=%s", tostring(antes), tostring(despues)))
end

local function actionVerPrompts(car)
    local prompts = findProximityPrompts(car)
    addLog(string.format("=== PROMPTS de %s (%d) ===", car.Name, #prompts))
    for i, p in ipairs(prompts) do
        addLog(string.format("  [%d] %s", i, promptInfo(p)))
    end
    if #prompts == 0 then addLog("  (ninguno)") end
end

local function actionDano(car)
    if not car then addLog("sin carro") return end
    damageCar(car, CFG.bombDamage)
end

local function actionSetHealth(car, v)
    if not car then addLog("sin carro") return end
    setHealth(car, v)
end

-- BOMBA COMPLETA: dañar -> fall TP a victima -> AGARRAR carro en llamas
local function actionBomba(car, victim)
    if not car or not car.Parent then addLog("sin carro") return end
    if not victim or not victim.Character then addLog("sin victima") return end
    local vr = victim.Character:FindFirstChild("HumanoidRootPart")
    if not vr then addLog("sin HRP de la victima") return end

    setStatus("BOMBA: dañando carro...", "run")
    local h0 = readHealth(car)
    addLog("vida antes: " .. tostring(h0))
    damageCar(car, CFG.bombDamage)
    task.wait(math.max(0.3, CFG.bombWait))

    setStatus("BOMBA: fall TP a " .. victim.Name .. "...", "run")
    local ok = fallTPTo(vr.Position, CFG.fallAttempts)
    if not ok then
        setStatus("no llegue a la victima", "bad")
        return
    end
    task.wait(0.4)

    setStatus("BOMBA: AGARRANDO carro en llamas...", "run")
    actionAgarrar(car)
end

-- LANZAR
local function actionLanzar(car, targetPos)
    local c, h, hrp = getChar()
    if not (h and hrp) then return "sin personaje" end
    if not car or not car.Parent then return "sin carro" end
    local seat = findSeat(car)
    local root = getCarRoot(car)
    if not (seat and root) then return "carro incompleto" end

    if CFG.mountBeforeLaunch then
        setStatus("Montando para lanzar...", "run")
        interact(seat, "E")
        task.wait(0.4)
        if not h.Sit then pcall(function() seat:Sit(h) end) end
        task.wait(0.25)
    end

    setStatus("Subiendo " .. CFG.liftHeight .. " studs...", "run")
    local start = root.Position
    car:PivotTo(CFrame.new(start + Vector3.new(0, CFG.liftHeight, 0)))
    root = getCarRoot(car)
    task.wait(0.15)

    local dir
    if targetPos then
        dir = targetPos - root.Position
        dir = Vector3.new(dir.X, dir.Y + 10, dir.Z).Unit
    else
        dir = root.CFrame.LookVector
    end

    setStatus("Lanzando a " .. CFG.launchSpeed .. " s/s...", "run")
    root.AssemblyLinearVelocity = dir * CFG.launchSpeed
    root.AssemblyAngularVelocity = Vector3.zero
    task.wait(0.3)

    pcall(function() h.Sit = false end)
    setStatus("LANZADO " .. car.Name, "ok")
    return "ok"
end

local function nearestOtherPlayer()
    local _, _, hrp = getChar()
    if not hrp then return nil end
    local best, bd = nil, math.huge
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local r = pl.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bd then best, bd = pl, d end
            end
        end
    end
    return best
end

-- ============================ POINTER / DRAG ================================
local pointer = nil
local function v2(p) return Vector2.new(p.X, p.Y) end
local function releasePointer(inp, cancelled)
    if pointer and pointer.input == inp then
        local p = pointer pointer = nil
        if p.onEnd then pcall(p.onEnd, p, cancelled) end
    end
end
local function claim(inp, payload)
    if pointer then return false end
    payload.input = inp payload.t0 = os.clock()
    payload.moved = false payload.start = v2(inp.Position)
    pointer = payload
    bind(inp.Changed, function()
        if inp.UserInputState == Enum.UserInputState.End
            or inp.UserInputState == Enum.UserInputState.Cancel then
            releasePointer(inp, inp.UserInputState == Enum.UserInputState.Cancel)
        end
    end)
    return true
end
local function isActive(inp)
    return inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch
end
bind(UIS.InputChanged, function(inp)
    if not pointer or inp ~= pointer.input then return end
    local d = v2(inp.Position) - pointer.start
    if math.abs(d.X) + math.abs(d.Y) > 6 then pointer.moved = true end
    if pointer.onMove then pcall(pointer.onMove, pointer, inp, d) end
end)
bind(UIS.InputEnded, function(inp) releasePointer(inp, false) end)
bind(UIS.WindowFocusReleased, function()
    if pointer then local p = pointer pointer = nil if p.onEnd then pcall(p.onEnd, p, true) end end
end)
local function viewport()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end
local function attachDrag(handle, target, opts)
    opts = opts or {}
    bind(handle.InputBegan, function(inp)
        if not isActive(inp) then return end
        local abs = Vector2.new(target.AbsolutePosition.X, target.AbsolutePosition.Y)
        claim(inp, {
            kind = opts.kind or "drag", grab = v2(inp.Position) - abs,
            onMove = function(p, input)
                if not p.moved then return end
                local want = v2(input.Position) - p.grab
                local cx, cy = want.X, want.Y
                if opts.clampFn then cx, cy = opts.clampFn(cx, cy) end
                target.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
            end,
            onEnd = function(p)
                if not p.moved and opts.onTap then opts.onTap() end
            end,
        })
    end)
end

-- ============================ UI ============================================
local PW, PH = 310, 520
local old = LP.PlayerGui:FindFirstChild("CaosGUI")
if old then old:Destroy() end
local gui = new("ScreenGui", {
    Name = "CaosGUI", ResetOnSpawn = false, DisplayOrder = 999998,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LP:WaitForChild("PlayerGui"))

local orb = new("TextButton", {
    Size = UDim2.fromOffset(46, 46), Position = UDim2.new(1, -54, 0.44, 0),
    BackgroundColor3 = C.orange, Text = "CX", AutoButtonColor = false, ZIndex = 40,
}, gui)
orb.TextColor3 = Color3.fromRGB(10, 12, 20)
corner(orb, 23)
stroke(orb, C.red, 2)

local root = new("Frame", {
    Size = UDim2.fromOffset(PW, PH), Position = UDim2.fromOffset(14, 55),
    BackgroundTransparency = 1, ZIndex = 2,
}, gui)
local panel = new("Frame", {
    Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = C.bg,
    BackgroundTransparency = 0.03, Active = true, ZIndex = 3,
}, root)
corner(panel, 14) stroke(panel, C.orange, 1.5)

local header = new("Frame", {
    Size = UDim2.fromOffset(PW, 34), BackgroundColor3 = C.raise, Active = true, ZIndex = 6,
}, panel)
corner(header, 14) grad(header, C.raise, C.surface, 0)
lbl(header, "CAOS", 12, 0, 90, 34, 15, C.orange, Enum.Font.GothamBold, 8)
local vchip = new("Frame", {
    Size = UDim2.fromOffset(26, 15), Position = UDim2.fromOffset(70, 10),
    BackgroundColor3 = C.red, BackgroundTransparency = 0.2, ZIndex = 8,
}, header)
corner(vchip, 5)
lbl(vchip, "v4", 0, 0, 26, 15, 9, C.text, Enum.Font.GothamBold, 9, Enum.TextXAlignment.Center)
btnClose = new("TextButton", {
    Size = UDim2.fromOffset(26, 22), Position = UDim2.fromOffset(PW - 32, 6),
    BackgroundColor3 = C.track, Text = "X", TextColor3 = C.muted,
    TextSize = 12, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 8,
}, header)
corner(btnClose, 6)
bind(btnClose.MouseButton1Click, function() root.Visible = false end)

-- Card carro
local carCard = new("Frame", {
    Size = UDim2.fromOffset(294, 64), Position = UDim2.fromOffset(8, 40),
    BackgroundColor3 = C.surface, ZIndex = 4,
}, panel)
corner(carCard, 10) stroke(carCard, C.line, 1)
carStatLbl = lbl(carCard, "sin carro elegido", 10, 3, 274, 16, 11, C.amber, Enum.Font.GothamBold, 5)
selectedCarLbl = lbl(carCard, "seleccionado: (ninguno)", 10, 20, 274, 13, 10, C.cyan, Enum.Font.Code, 5)
victimLbl = lbl(carCard, "victima: (ninguna)", 10, 35, 274, 13, 10, C.violet, Enum.Font.Code, 5)
local nearBtn = new("TextButton", {
    Size = UDim2.fromOffset(110, 16), Position = UDim2.fromOffset(10, 50),
    BackgroundColor3 = C.orange, Text = "CARRO CERCANO", TextColor3 = Color3.fromRGB(10,12,20),
    TextSize = 9, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6,
}, carCard)
corner(nearBtn, 5)
bind(nearBtn.MouseButton1Click, function()
    local car, d = nearestCarWithin(CFG.carScanRadius)
    if car then
        selectedCar = car
        setStatus("carro: " .. car.Name .. " (" .. string.format("%.0f", d) .. ")", "ok")
        refreshCarList()
    else setStatus("no hay carros en " .. CFG.carScanRadius .. " studs", "bad") end
end)
local scanBtn = new("TextButton", {
    Size = UDim2.fromOffset(80, 16), Position = UDim2.fromOffset(126, 50),
    BackgroundColor3 = C.violet, Text = "ESCANEAR", TextColor3 = C.text,
    TextSize = 9, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6,
}, carCard)
corner(scanBtn, 5)
bind(scanBtn.MouseButton1Click, function()
    if not selectedCar then setStatus("elige un carro primero", "bad") return end
    local hv, src = readHealth(selectedCar)
    addLog(string.format("SCAN %s: vida=%s fuente=%s", selectedCar.Name, tostring(hv), tostring(src)))
    actionVerPrompts(selectedCar)
end)
local vicBtn = new("TextButton", {
    Size = UDim2.fromOffset(86, 16), Position = UDim2.fromOffset(212, 50),
    BackgroundColor3 = C.red, Text = "JUGADOR CERCANO", TextColor3 = C.text,
    TextSize = 9, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6,
}, carCard)
corner(vicBtn, 5)
bind(vicBtn.MouseButton1Click, function()
    local pl = nearestOtherPlayer()
    if pl then
        selectedVictim = pl
        setStatus("victima: " .. pl.Name, "ok")
    else setStatus("sin jugadores cercanos", "bad") end
end)

stateLbl = lbl(panel, "listo", 8, 108, 294, 16, 11, C.cyan, Enum.Font.GothamBold, 5)

-- Tabs
local tabGrab, tabBomb, tabLaunch
local bGrab, bBomb, bLaunch
local function showTab(w)
    tabGrab.Visible = w == "g" tabBomb.Visible = w == "b" tabLaunch.Visible = w == "l"
    bGrab.BackgroundColor3 = w == "g" and C.cyan or C.track
    bBomb.BackgroundColor3 = w == "b" and C.red or C.track
    bLaunch.BackgroundColor3 = w == "l" and C.violet or C.track
    bGrab.TextColor3 = w == "g" and Color3.fromRGB(10,12,20) or C.muted
    bBomb.TextColor3 = w == "b" and C.text or C.muted
    bLaunch.TextColor3 = w == "l" and C.text or C.muted
end
bGrab = new("TextButton", {Size = UDim2.fromOffset(94, 26), Position = UDim2.fromOffset(8, 128),
    BackgroundColor3 = C.cyan, Text = "AGARRAR", TextColor3 = Color3.fromRGB(10,12,20),
    TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6}, panel)
corner(bGrab, 8)
bBomb = new("TextButton", {Size = UDim2.fromOffset(94, 26), Position = UDim2.fromOffset(108, 128),
    BackgroundColor3 = C.track, Text = "BOMBA", TextColor3 = C.muted,
    TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6}, panel)
corner(bBomb, 8)
bLaunch = new("TextButton", {Size = UDim2.fromOffset(94, 26), Position = UDim2.fromOffset(208, 128),
    BackgroundColor3 = C.track, Text = "LANZAR", TextColor3 = C.muted,
    TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6}, panel)
corner(bLaunch, 8)
bind(bGrab.MouseButton1Click, function() showTab("g") end)
bind(bBomb.MouseButton1Click, function() showTab("b") end)
bind(bLaunch.MouseButton1Click, function() showTab("l") end)

local function mkBtn(parent, text, x, y, w, h, color, tcol, size, fn)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
        BackgroundColor3 = color, Text = text, TextColor3 = tcol or C.text,
        TextSize = size or 11, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6,
    }, parent)
    corner(b, 8)
    bind(b.MouseButton1Click, function()
        task.spawn(function()
            local ok, err = pcall(fn)
            if not ok then setStatus("ERR: " .. tostring(err), "bad") end
        end)
    end)
    return b
end

local function mkSlider(parent, y, labelText, key, min, max, step, fmt)
    local row = new("Frame", {
        Size = UDim2.fromOffset(294, 40), Position = UDim2.fromOffset(0, y),
        BackgroundColor3 = C.surface, ZIndex = 6,
    }, parent)
    corner(row, 8)
    lbl(row, labelText, 10, 3, 180, 14, 10, C.text, Enum.Font.GothamBold, 7)
    local val = lbl(row, "", 196, 3, 88, 14, 10, C.amber, Enum.Font.Code, 7, Enum.TextXAlignment.Right)
    local track = new("Frame", {
        Size = UDim2.fromOffset(274, 6), Position = UDim2.fromOffset(10, 25),
        BackgroundColor3 = C.track, ZIndex = 7,
    }, row)
    corner(track, 3)
    local fill = new("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.amber, ZIndex = 8}, track)
    corner(fill, 3) grad(fill, C.amber, C.orange, 0)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.text, ZIndex = 9,
    }, track)
    corner(knob, 8) stroke(knob, C.orange, 1.5)
    local hit = new("TextButton", {
        Size = UDim2.fromOffset(294, 24), Position = UDim2.fromOffset(0, 15),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = 10,
    }, row)
    local function show()
        val.Text = string.format(fmt, CFG[key])
        local f = math.clamp((CFG[key] - min) / (max - min), 0, 1)
        fill.Size = UDim2.new(f, 0, 1, 0)
        knob.Position = UDim2.new(f, 0, 0.5, 0)
    end
    local function setFromX(px)
        local f = math.clamp((px - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        local v = math.clamp(math.floor((min + f * (max - min)) / step + 0.5) * step, min, max)
        v = math.floor(v * 1000 + 0.5) / 1000
        if CFG[key] ~= v then CFG[key] = v show() end
    end
    bind(hit.InputBegan, function(inp)
        if not isActive(inp) then return end
        if claim(inp, {kind = "slider", onMove = function(p, i) setFromX(i.Position.X) end}) then
            setFromX(inp.Position.X)
        end
    end)
    show()
    return row
end

-- ===== TAB AGARRAR =====
tabGrab = new("Frame", {Size = UDim2.fromOffset(310, 220), Position = UDim2.fromOffset(0, 158),
    BackgroundTransparency = 1, ZIndex = 4}, panel)
local carList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(294, 80), Position = UDim2.fromOffset(8, 0),
    BackgroundColor3 = C.surface, BorderSizePixel = 0, ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.cyan, ScrollBarImageTransparency = 0.25,
    ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
    AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 5,
}, tabGrab)
corner(carList, 8) stroke(carList, C.line, 1)
function refreshCarList()
    for _, ch in ipairs(carList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local cars = listCars()
    local _, _, hrp = getChar()
    table.sort(cars, function(a, b)
        local ra, rb = getCarRoot(a), getCarRoot(b)
        local da = (ra and hrp) and (ra.Position - hrp.Position).Magnitude or 9999
        local db = (rb and hrp) and (rb.Position - hrp.Position).Magnitude or 9999
        return da < db
    end)
    local y = 3
    for _, car in ipairs(cars) do
        local r = getCarRoot(car)
        local d = (r and hrp) and (r.Position - hrp.Position).Magnitude or -1
        local isSel = selectedCar == car
        local b = new("TextButton", {
            Size = UDim2.fromOffset(280, 22), Position = UDim2.fromOffset(4, y),
            BackgroundColor3 = isSel and C.cyan or C.raise,
            Text = car.Name .. "  (" .. string.format("%.0f", d) .. ")",
            TextColor3 = isSel and Color3.fromRGB(10,12,20) or C.text,
            TextSize = 10, Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 6,
        }, carList)
        corner(b, 5) pad(b, 8)
        bind(b.MouseButton1Click, function()
            selectedCar = car
            refreshCarList()
            setStatus("carro: " .. car.Name, "idle")
        end)
        y = y + 25
    end
    carList.CanvasSize = UDim2.fromOffset(0, math.max(y + 4, 10))
end
mkSlider(tabGrab, 84, "Delay antes de montar (seg)", "mountDelay", 0, 0.3, 0.01, "%.2f s")
mkBtn(tabGrab, "TP AL CARRO", 8, 128, 100, 34, C.track, C.text, 10, function()
    if not selectedCar then setStatus("elige un carro", "bad") return end
    local seat = findSeat(selectedCar)
    if seat then rawTP(seat.Position + Vector3.new(0, 2, 0)) setStatus("TP al carro", "ok") end
end)
mkBtn(tabGrab, "SUBIR", 112, 128, 80, 34, C.green, Color3.fromRGB(10,12,20), 11, function()
    if not selectedCar then setStatus("elige un carro", "bad") return end
    actionSubir(selectedCar)
end)
local agBtn = mkBtn(tabGrab, "AGARRAR (TP+montar+regreso)", 196, 128, 98, 34, C.cyan, Color3.fromRGB(10,12,20), 10, function()
    if not selectedCar then setStatus("elige un carro", "bad") return end
    actionAgarrar(selectedCar)
end)
grad(agBtn, C.cyan, C.blue or C.cyan, 0)
mkBtn(tabGrab, "BLOQUEAR", 8, 166, 96, 30, C.amber, Color3.fromRGB(10,12,20), 10, function()
    if not selectedCar then return end actionBloquear(selectedCar)
end)
mkBtn(tabGrab, "TIENDA (guardar)", 108, 166, 90, 30, C.violet, C.text, 10, function()
    if not selectedCar then return end actionTienda(selectedCar)
end)
mkBtn(tabGrab, "VER PROMPTS", 202, 166, 92, 30, C.track, C.muted, 9, function()
    if not selectedCar then return end actionVerPrompts(selectedCar)
end)

-- ===== TAB BOMBA =====
tabBomb = new("Frame", {Size = UDim2.fromOffset(310, 220), Position = UDim2.fromOffset(0, 158),
    BackgroundTransparency = 1, Visible = false, ZIndex = 4}, panel)
local vicList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(294, 70), Position = UDim2.fromOffset(8, 0),
    BackgroundColor3 = C.surface, BorderSizePixel = 0, ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.red, ScrollBarImageTransparency = 0.25,
    ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
    AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 5,
}, tabBomb)
corner(vicList, 8) stroke(vicList, C.line, 1)
local function refreshVicList()
    for _, ch in ipairs(vicList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local y = 3
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then
            local isSel = selectedVictim == pl
            local b = new("TextButton", {
                Size = UDim2.fromOffset(280, 20), Position = UDim2.fromOffset(4, y),
                BackgroundColor3 = isSel and C.red or C.raise,
                Text = pl.DisplayName .. "  @" .. pl.Name,
                TextColor3 = C.text, TextSize = 10,
                Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 6,
            }, vicList)
            corner(b, 5) pad(b, 8)
            bind(b.MouseButton1Click, function()
                selectedVictim = pl
                refreshVicList()
                setStatus("victima: " .. pl.Name, "idle")
            end)
            y = y + 23
        end
    end
    vicList.CanvasSize = UDim2.fromOffset(0, math.max(y + 4, 10))
end
mkSlider(tabBomb, 74, "Daño al carro (vida a quitar)", "bombDamage", 100, 9999, 100, "%.0f")
mkSlider(tabBomb, 118, "Espera antes de TP a victima", "bombWait", 0.5, 10, 0.5, "%.1f s")
mkBtn(tabBomb, "SOLO DAÑAR", 8, 162, 140, 24, C.track, C.amber, 9, function()
    if not selectedCar then setStatus("elige carro", "bad") return end
    actionDano(selectedCar)
end)
mkBtn(tabBomb, "CURAR (SET 9999)", 154, 162, 140, 24, C.track, C.lime, 9, function()
    if not selectedCar then setStatus("elige carro", "bad") return end
    actionSetHealth(selectedCar, 9999)
end)
local bombBtn = mkBtn(tabBomb, "BOMBA COMPLETA (dañar + TP + AGARRAR)", 8, 190, 286, 28, C.red, C.text, 12, function()
    if not selectedCar then setStatus("elige carro", "bad") return end
    if not selectedVictim then setStatus("elige victima", "bad") return end
    actionBomba(selectedCar, selectedVictim)
end)
grad(bombBtn, C.red, C.orange, 0)

-- ===== TAB LANZAR =====
tabLaunch = new("Frame", {Size = UDim2.fromOffset(310, 220), Position = UDim2.fromOffset(0, 158),
    BackgroundTransparency = 1, Visible = false, ZIndex = 4}, panel)
mkSlider(tabLaunch, 0, "Altura de elevacion", "liftHeight", 20, 300, 10, "%.0f")
mkSlider(tabLaunch, 44, "Velocidad de lanzamiento", "launchSpeed", 50, 800, 10, "%.0f")
local mountToggle = mkBtn(tabLaunch, "MONTAR ANTES: ON", 8, 88, 140, 24, C.track, C.text, 9, function()
    CFG.mountBeforeLaunch = not CFG.mountBeforeLaunch
    mountToggle.Text = "MONTAR ANTES: " .. (CFG.mountBeforeLaunch and "ON" or "OFF")
end)
local dirToggle = mkBtn(tabLaunch, "DIR: JUGADOR", 154, 88, 140, 24, C.track, C.text, 9, nil)
bind(dirToggle.MouseButton1Click, function()
    CFG.useVictimDir = not CFG.useVictimDir
    dirToggle.Text = "DIR: " .. (CFG.useVictimDir and "JUGADOR" or "ADELANTE")
end)
local launchBtn = mkBtn(tabLaunch, "LANZAR CARRO", 8, 116, 286, 44, C.violet, C.text, 13, function()
    if not selectedCar then setStatus("elige carro", "bad") return end
    local tpos = nil
    if CFG.useVictimDir and selectedVictim and selectedVictim.Character then
        local r = selectedVictim.Character:FindFirstChild("HumanoidRootPart")
        if r then tpos = r.Position end
    end
    actionLanzar(selectedCar, tpos)
end)
grad(launchBtn, C.violet, C.red, 0)
mkBtn(tabLaunch, "TP AL CARRO + MONTAR", 8, 164, 140, 26, C.track, C.text, 9, function()
    if not selectedCar then return end
    local seat = findSeat(selectedCar)
    if seat then
        rawTP(seat.Position + Vector3.new(0, 2, 0))
        task.wait(0.15)
        actionSubir(selectedCar)
    end
end)
mkBtn(tabLaunch, "SALIR DEL CARRO", 154, 164, 140, 26, C.track, C.amber, 9, function()
    local c, h = getChar()
    if h then pcall(function() h.Sit = false end) end
end)

-- Log
logBox = new("TextBox", {
    Size = UDim2.fromOffset(294, 100), Position = UDim2.fromOffset(8, 384),
    BackgroundColor3 = C.surface, TextColor3 = C.text, TextSize = 9, Font = Enum.Font.Code,
    TextWrapped = true, MultiLine = true, TextEditable = false, ClearTextOnFocus = false,
    Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5,
}, panel)
corner(logBox, 8) pad(logBox, 6)

attachDrag(header, root, {kind = "panel",
    clampFn = function(x, y)
        local vp = viewport()
        return math.clamp(x, -(root.AbsoluteSize.X - 42), vp.X - 42), math.clamp(y, 2, vp.Y - 42)
    end})
attachDrag(orb, orb, {kind = "orb",
    clampFn = function(x, y)
        local vp = viewport()
        return math.clamp(x, 4, vp.X - 50), math.clamp(y, 4, vp.Y - 50)
    end,
    onTap = function() root.Visible = not root.Visible end})

-- Loop status
task.spawn(function()
    while alive() do
        task.wait(0.5)
        pcall(function()
            if root.Visible then
                if selectedCar and selectedCar.Parent then
                    local r = getCarRoot(selectedCar)
                    local _, _, hrp = getChar()
                    local d = (r and hrp) and (r.Position - hrp.Position).Magnitude or -1
                    local hv = readHealth(selectedCar)
                    carStatLbl.Text = string.format("%s | %.0f studs | vida: %s",
                        selectedCar.Name, d, tostring(hv))
                    selectedCarLbl.Text = "seleccionado: " .. selectedCar.Name
                else
                    carStatLbl.Text = "sin carro elegido"
                    selectedCarLbl.Text = "seleccionado: (ninguno)"
                    if selectedCar and not selectedCar.Parent then selectedCar = nil end
                end
                if selectedVictim then
                    victimLbl.Text = "victima: " .. selectedVictim.Name
                else
                    victimLbl.Text = "victima: (ninguna)"
                end
            end
        end)
    end
end)

showTab("g")
refreshCarList()
refreshVicList()
addLog("CAOS v4 listo.")
addLog("DANO via Stats.Health.Value (metodo real)")
addLog("AGARRAR: TP crudo + Interact E + regreso forzado")
addLog("BOMBA: dañar + fall TP victima + AGARRAR carro en llamas")
print("[CAOS v4] cargado · orb CX")
