 local GEN_KEY, CONN_KEY, THEME_KEY = "__FALLTP_GEN", "__FALLTP_CONNS", "__FALLTP_THEME"

if type(_G[CONN_KEY]) == "table" then
    for i = 1, #_G[CONN_KEY] do
        pcall(function() _G[CONN_KEY][i]:Disconnect() end)
    end
end
_G[CONN_KEY] = {}
local CONNS = _G[CONN_KEY]

local function bind(sig, fn)
    if not sig then return end
    local ok, c = pcall(function() return sig:Connect(fn) end)
    if ok and c then
        CONNS[#CONNS + 1] = c
        return c
    end
end

_G[GEN_KEY] = (tonumber(_G[GEN_KEY]) or 0) + 1
local GEN = _G[GEN_KEY]
local function alive() return _G[GEN_KEY] == GEN end

_G[THEME_KEY] = (type(_G[THEME_KEY]) == "table") and _G[THEME_KEY] or {}
local THEME = _G[THEME_KEY]
if type(THEME.hue) ~= "number" then THEME.hue = 195 end

pcall(function()
    if not isfolder("logs") then makefolder("logs") end
end)

-- ===== SERVICIOS =====
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
if not LP then
    repeat task.wait() until Players.LocalPlayer
    LP = Players.LocalPlayer
end
local pg = LP:FindFirstChild("PlayerGui")
if not pg then
    local ok, res = pcall(function() return LP:WaitForChild("PlayerGui", 10) end)
    pg = ok and res or nil
end
if not pg then
    warn("[FALL TP] Sin PlayerGui")
    return
end

-- ===== TEMA HSL / GLASS =====
local function hsl(h, s, l)
    h = (h % 360) / 360
    local v = l + s * math.min(l, 1 - l)
    local sv = (v == 0) and 0 or 2 * (1 - l / v)
    return Color3.fromHSV(h, sv, v)
end

local function computeColors(hue)
    hue = hue or 195
    return {
        void    = Color3.fromRGB(8, 10, 18),
        bg      = Color3.fromRGB(14, 18, 30),
        surface = Color3.fromRGB(22, 27, 44),
        raise   = Color3.fromRGB(31, 38, 60),
        track   = Color3.fromRGB(44, 52, 80),
        line    = Color3.fromRGB(70, 84, 122),
        text    = Color3.fromRGB(238, 243, 255),
        muted   = Color3.fromRGB(156, 168, 198),
        glass   = Color3.fromRGB(20, 26, 44),
        cyan    = hsl(hue, 1, 0.68),
        blue    = hsl(hue + 30, 1, 0.62),
        violet  = hsl(hue + 85, 1, 0.70),
        lime    = Color3.fromRGB(128, 255, 126),
        green   = Color3.fromRGB(0, 206, 132),
        amber   = Color3.fromRGB(255, 187, 56),
        orange  = Color3.fromRGB(255, 132, 40),
        red     = Color3.fromRGB(255, 76, 96),
    }
end

local C = computeColors(THEME.hue)
local ACCENT_ROLES = {cyan = true, blue = true, violet = true}
local ACCENT_ITEMS = {}
local ANIM_GRADIENTS = {}

local function registerAccent(obj, role)
    ACCENT_ITEMS[#ACCENT_ITEMS + 1] = {obj = obj, role = role}
end

local function refreshAccents()
    for _, item in ipairs(ACCENT_ITEMS) do
        local o, role = item.obj, item.role
        if o and o.Parent then
            local col = C[role]
            if o:IsA("UIStroke") then
                o.Color = col
            elseif o:IsA("TextLabel") or o:IsA("TextButton") then
                if o:GetAttribute("AccentBg") then
                    o.BackgroundColor3 = col
                    o:SetAttribute("Base", col)
                else
                    o.TextColor3 = col
                end
            else
                o.BackgroundColor3 = col
                if o:IsA("Frame") and o:GetAttribute("Base") then o:SetAttribute("Base", col) end
            end
        end
    end
end

-- ===== UTILIDADES =====
local function new(cls, props, parent)
    local o = Instance.new(cls)
    if props then for k, v in pairs(props) do o[k] = v end end
    if parent then o.Parent = parent end
    return o
end
local function corner(p, r)
    return new("UICorner", {CornerRadius = UDim.new(0, r or 8)}, p)
end
local function stroke(p, col, t, tr)
    return new("UIStroke", {Color = col or C.line, Thickness = t or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p)
end
local function grad(p, a, b, rot)
    return new("UIGradient", {Color = ColorSequence.new(a, b), Rotation = rot or 0}, p)
end
local function pad(p, l, r, t, b)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0),
        PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0),
    }, p)
end
local function lbl(parent, text, x, y, w, h, size, color, font, z, align)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
        Text = text, TextColor3 = color or C.text, TextSize = size or 12,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z or 5,
    }, parent)
end

-- ===== GLASS HELPERS =====
local function glassShadow(parent, w, h, offset)
    local sh = new("Frame", {
        Size = UDim2.fromOffset(w, h),
        Position = UDim2.fromOffset(offset or 4, offset or 5),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = (parent.ZIndex or 1) - 1,
    }, parent)
    corner(sh, 16)
    return sh
end

local function animatedGlassStroke(parent, thickness)
    local st = new("UIStroke", {
        Thickness = thickness or 1.5,
        Color = C.cyan,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
    local g = new("UIGradient", {
        Rotation = 0,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, C.cyan),
            ColorSequenceKeypoint.new(0.33, C.violet),
            ColorSequenceKeypoint.new(0.66, C.blue),
            ColorSequenceKeypoint.new(1.00, C.cyan),
        }),
    }, st)
    ANIM_GRADIENTS[#ANIM_GRADIENTS + 1] = g
    return st, g
end

local function updateGlassGradients()
    local seq = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, C.cyan),
        ColorSequenceKeypoint.new(0.33, C.violet),
        ColorSequenceKeypoint.new(0.66, C.blue),
        ColorSequenceKeypoint.new(1.00, C.cyan),
    })
    for _, g in ipairs(ANIM_GRADIENTS) do
        if g and g.Parent then
            pcall(function() g.Color = seq end)
        end
    end
end

local function addSheen(parent, w, h)
    local sheen = new("Frame", {
        Size = UDim2.fromOffset(w, math.clamp(h * 0.28, 12, 40)),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = (parent.ZIndex or 1) + 1,
    }, parent)
    local g = new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.72),
            NumberSequenceKeypoint.new(0.5, 0.90),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.7, 0.85, 1)),
    }, sheen)
    return sheen, g
end

local setStatus
local runTP
local showTab, syncAll, gui, hold
local refreshVic
local refreshPlaces
local refreshPlayers
local refreshCars
local refreshSteal
local busy, cancelSeq = false, false
local currentTab = "p"
local cScale

local function btn(parent, text, x, y, w, h, color, textColor, size, z, fn)
    local b = new("TextButton", {
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = color, Text = text, TextColor3 = textColor or C.text,
        TextSize = size or 12, Font = Enum.Font.GothamBold,
        AutoButtonColor = false, ZIndex = z or 6,
    }, parent)
    corner(b, 8)
    b:SetAttribute("Base", color)
    bind(b.MouseButton1Down, function()
        b.BackgroundColor3 = b:GetAttribute("Base"):Lerp(Color3.new(1, 1, 1), 0.25)
    end)
    local function restore() b.BackgroundColor3 = b:GetAttribute("Base") end
    bind(b.MouseButton1Up, restore)
    bind(b.MouseLeave, restore)
    if fn then
        bind(b.MouseButton1Click, function()
            task.spawn(function()
                local ok, err = pcall(fn)
                if not ok then
                    busy = false
                    cancelSeq = true
                    if setStatus then setStatus("Error: " .. tostring(err), "bad") end
                end
            end)
        end)
    end
    return b
end

local function recolor(b, col)
    b:SetAttribute("Base", col)
    b.BackgroundColor3 = col
end

local function tween(o, t, props, style)
    pcall(function()
        TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

-- ===== CONFIGURACIÓN =====
local DEFAULTS = {
    attempts = 40, height = 80, fallVel = 60, speed = 1.0,
    preFrames = 1, postFrames = 3, delayMs = 0, offsetY = 4,
    successDist = 30, landVel = 0, burst = 1, fallsPerAttempt = 1,
    escalate = true, telemetry = true, snap = true, uiScale = 1.0,
    hue = 195,
}
local CFG = {}
for k, v in pairs(DEFAULTS) do CFG[k] = v end
CFG.hue = THEME.hue

local K = {
    scanRange      = 1e6,
    proxDistance   = 45,
    proxActionDist = 45,
    proxRefresh    = 0.15,
    carPickRefresh = 1.2,
    stealRadius    = 900,
    escapeCarDist  = 150,
    crashSpeedMin  = 60,
    crashStep      = 15,
    crashSpeedMax  = 300,
    crashTime      = 0.6,
    crashPause     = 0.15,
    crashMaxCycles = 90,
    driftLimit     = 500,
    straightLen    = 120,
    straightMin    = 30,
    afterAnchorWait = 2.2,
    afterVictimWait = 1.5,
    carMaxHP       = 1800,
    firePercent    = 15,
    liftHeight     = 100,
    launchSpeed    = 300,
    bombWait       = 0.5,
    sitTries       = 4,
}
local SAFE_POS = Vector3.new(1250, 42, 1712)

local PRESETS = {
    ORIGINAL = {attempts = 40, height = 80, fallVel = 60, speed = 1.0, preFrames = 1, postFrames = 3,
        delayMs = 0, offsetY = 4, successDist = 30, landVel = 0, burst = 1, fallsPerAttempt = 1, escalate = true},
    RAPIDO = {attempts = 30, height = 60, fallVel = 85, speed = 2.0, preFrames = 1, postFrames = 2,
        delayMs = 0, offsetY = 4, successDist = 30, landVel = -60, burst = 2, fallsPerAttempt = 1, escalate = false},
    TURBO = {attempts = 60, height = 42, fallVel = 120, speed = 3.5, preFrames = 1, postFrames = 1,
        delayMs = 0, offsetY = 3, successDist = 36, landVel = -60, burst = 3, fallsPerAttempt = 1, escalate = false},
    PRECISO = {attempts = 90, height = 130, fallVel = 48, speed = 0.75, preFrames = 3, postFrames = 8,
        delayMs = 60, offsetY = 4, successDist = 18, landVel = 0, burst = 1, fallsPerAttempt = 2, escalate = true},
}

local selected = nil
local posCache = {}
local places = {}
local placeRows = {}
local running, cancel = false, false
local tele = {}
local bestDist, lastDist, runT0, runAttempt = math.huge, math.huge, 0, 0
local placeSort = "name"
local undoBuf, undoUntil = nil, 0
local docked = nil
local SAVE_FILE = "fall_tp_v3.json"

local PW, PH = 300, 440
local root, panel, uiScale, header, peekBtn, orb, orbLbl, orbRing, orbDot
local stateLbl, timeLbl, metaLbl, progFill, teleFrame, teleBars = nil, nil, nil, nil, nil, {}
local tabP, tabL, tabA, btnTabP, btnTabL, btnTabA
local targetLbl, searchBox, playerList, primaryBtn, velChip
local nameBox, placeList, placeInfo, sortBtn, nearBtn
local cfgScroll, quick = {}, {}
local stopBtn, streaks = nil, {}
local sliderSync = {}
local glassDrops = {}

-- ===== PERSISTENCIA =====
local saveQueued = false
local function doSave()
    pcall(function()
        if not writefile then return end
        local pl = {}
        for _, e in ipairs(places) do
            pl[#pl + 1] = {n = e.name, x = e.pos.X, y = e.pos.Y, z = e.pos.Z}
        end
        local ui = {}
        if root and orb then
            ui = {
                px = root.Position.X.Offset, py = root.Position.Y.Offset,
                ox = orb.Position.X.Offset, oy = orb.Position.Y.Offset,
                s = CFG.uiScale, tab = currentTab, dock = docked, hue = CFG.hue,
            }
        end
        writefile(SAVE_FILE, HttpService:JSONEncode({cfg = CFG, places = pl, ui = ui}))
        _G[THEME_KEY] = {hue = CFG.hue}
    end)
end
local function queueSave()
    if saveQueued then return end
    saveQueued = true
    task.delay(0.6, function()
        saveQueued = false
        if alive() then doSave() end
    end)
end
local function loadSave()
    pcall(function()
        if not (isfile and readfile and isfile(SAVE_FILE)) then return end
        local d = HttpService:JSONDecode(readfile(SAVE_FILE))
        if type(d) ~= "table" then return end
        if type(d.cfg) == "table" then
            for k, v in pairs(DEFAULTS) do
                local got = d.cfg[k]
                if got ~= nil and type(got) == type(v) then CFG[k] = got end
            end
        end
        if type(d.places) == "table" then
            for _, e in ipairs(d.places) do
                if type(e) == "table" and e.n and e.x and e.y and e.z then
                    places[#places + 1] = {name = tostring(e.n), pos = Vector3.new(e.x, e.y, e.z)}
                end
            end
        end
        if type(d.ui) == "table" then
            _G.__FALLTP_UI = d.ui
            if type(d.ui.hue) == "number" then
                CFG.hue = d.ui.hue
                THEME.hue = d.ui.hue
            end
        end
    end)
end
loadSave()
C = computeColors(CFG.hue)

-- ===== PERSONAJE =====
local function getChar()
    local c = LP.Character
    return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
end
local function ready()
    local c, h, hrp = getChar()
    if not (c and h and hrp) then
        if setStatus then setStatus("Sin personaje vivo", "bad") end
        return false
    end
    if h.Health <= 0 then
        if setStatus then setStatus("Estas muerto", "bad") end
        return false
    end
    return true
end
local function getTargetPos()
    if not selected or not selected.Parent then return nil end
    local c = selected.Character
    if c then
        local h = c:FindFirstChild("HumanoidRootPart")
            or c:FindFirstChild("UpperTorso")
            or c:FindFirstChild("Head")
        if h then return h.Position end
    end
    return posCache[selected.UserId]
end
local function playerGetter()
    if not selected or not selected.Parent then return nil end
    return getTargetPos()
end

task.spawn(function()
    while alive() do
        task.wait(0.25)
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP and pl.Character then
                local hrp = pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp then posCache[pl.UserId] = hrp.Position end
            end
        end
    end
end)

local stateKind = "idle"
setStatus = function(txt, kind)
    stateKind = kind or "idle"
    if not stateLbl then return end
    stateLbl.Text = txt
    local col = C.cyan
    if kind == "ok" then col = C.lime
    elseif kind == "bad" then col = C.red
    elseif kind == "run" then col = C.amber end
    stateLbl.TextColor3 = col
    if orbRing then orbRing.Color = col end
end

local function fmtDist(d)
    if d == math.huge then return "--" end
    return string.format("%.0f", d)
end

local function pushTele(d)
    tele[#tele + 1] = d
    while #tele > 28 do table.remove(tele, 1) end
end

local function drawTele()
    if not teleFrame then return end
    teleFrame.Visible = CFG.telemetry
    local sd = math.max(5, CFG.successDist)
    for i = 1, 28 do
        local bar = teleBars[i]
        if bar then
            local d = tele[i - (28 - #tele)]
            if d then
                local f = math.clamp(d / (sd * 4), 0, 1)
                local h = 3 + math.floor(f * 19 + 0.5)
                bar.Size = UDim2.fromOffset(8, h)
                bar.Position = UDim2.fromOffset(3 + (i - 1) * 10, 23 - h)
                bar.BackgroundColor3 = (d <= sd) and C.lime
                    or (d <= sd * 2) and C.cyan
                    or (d <= sd * 4) and C.amber or C.red
                bar.BackgroundTransparency = 0.15
            else
                bar.Size = UDim2.fromOffset(8, 2)
                bar.Position = UDim2.fromOffset(3 + (i - 1) * 10, 21)
                bar.BackgroundColor3 = C.track
                bar.BackgroundTransparency = 0.35
            end
        end
    end
end

-- ===== POINTER / DRAG =====
local pointer = nil
local function v2(p) return Vector2.new(p.X, p.Y) end
local function releasePointer(inp, cancelled)
    if pointer and pointer.input == inp then
        local p = pointer
        pointer = nil
        if p.onEnd then pcall(p.onEnd, p, cancelled) end
    end
end
local function claim(inp, payload)
    if pointer then return false end
    payload.input = inp
    payload.t0 = os.clock()
    payload.moved = false
    payload.start = v2(inp.Position)
    pointer = payload
    bind(inp.Changed, function()
        if inp.UserInputState == Enum.UserInputState.End
            or inp.UserInputState == Enum.UserInputState.Cancel then
            releasePointer(inp, inp.UserInputState == Enum.UserInputState.Cancel)
        end
    end)
    return true
end
local function isInputActive(inp)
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
    if pointer then
        local p = pointer
        pointer = nil
        if p.onEnd then pcall(p.onEnd, p, true) end
    end
end)

local function viewport()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end
local function applyScale(s)
    CFG.uiScale = math.clamp(math.floor(s * 20 + 0.5) / 20, 0.6, 1.4)
    if uiScale then uiScale.Scale = CFG.uiScale end
    if cScale then cScale.Scale = CFG.uiScale end
    if root then root.Size = UDim2.fromOffset(PW * CFG.uiScale, PH * CFG.uiScale) end
end
local function clampPanel(x, y)
    local vp = viewport()
    local w, h = root.AbsoluteSize.X, root.AbsoluteSize.Y
    local keep = 42
    return math.clamp(x, -(w - keep), vp.X - keep), math.clamp(y, 2, vp.Y - keep)
end
local function setPanelPos(x, y)
    root.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
end
local function updatePeek()
    if not peekBtn then return end
    local vp = viewport()
    local w, h = root.AbsoluteSize.X, root.AbsoluteSize.Y
    local x = root.AbsolutePosition.X
    if x < -w * 0.4 then
        docked = "left"
    elseif x > vp.X - w * 0.4 then
        docked = "right"
    else
        docked = nil
    end
    peekBtn.Visible = docked ~= nil
    if docked == "left" then
        peekBtn.Position = UDim2.fromOffset(PW - 34, 0)
        peekBtn.Text = "<"
    elseif docked == "right" then
        peekBtn.Position = UDim2.fromOffset(0, 0)
        peekBtn.Text = ">"
    end
    peekBtn.Size = UDim2.fromOffset(34, PH)
end
local function snapPanel()
    updatePeek()
    if not CFG.snap or not docked then return end
    local vp = viewport()
    local w = root.AbsoluteSize.X
    local y = root.AbsolutePosition.Y
    local target = (docked == "left") and -(w - 34) or (vp.X - 34)
    tween(root, 0.16, {Position = UDim2.fromOffset(target, y)})
    task.delay(0.18, function() if alive() then updatePeek() queueSave() end end)
end
local function undock()
    local vp = viewport()
    local w = root.AbsoluteSize.X
    local y = root.AbsolutePosition.Y
    local x = (docked == "left") and 10 or (vp.X - w - 10)
    x, y = clampPanel(x, y)
    tween(root, 0.2, {Position = UDim2.fromOffset(x, y)})
    docked = nil
    if peekBtn then peekBtn.Visible = false end
    task.delay(0.22, function() if alive() then updatePeek() queueSave() end end)
end
local function dockNearest()
    local vp = viewport()
    local w = root.AbsoluteSize.X
    local x, y = root.AbsolutePosition.X, root.AbsolutePosition.Y
    local side = (x + w / 2 < vp.X / 2) and "left" or "right"
    local target = (side == "left") and -(w - 34) or (vp.X - 34)
    tween(root, 0.2, {Position = UDim2.fromOffset(target, y)})
    docked = side
    task.delay(0.22, function() if alive() then updatePeek() queueSave() end end)
end
local function clampOrb()
    local vp = viewport()
    local x, y = orb.AbsolutePosition.X, orb.AbsolutePosition.Y
    orb.Position = UDim2.fromOffset(math.clamp(x, 4, vp.X - 50), math.clamp(y, 4, vp.Y - 50))
end
local function snapOrb()
    if not CFG.snap then return end
    local vp = viewport()
    local x, y = orb.AbsolutePosition.X, orb.AbsolutePosition.Y
    local target = (x + 23 < vp.X / 2) and 6 or (vp.X - 52)
    tween(orb, 0.18, {Position = UDim2.fromOffset(target, math.clamp(y, 6, vp.Y - 52))})
    task.delay(0.2, function() if alive() then queueSave() end end)
end

local function attachDrag(handle, target, opts)
    opts = opts or {}
    bind(handle.InputBegan, function(inp)
        if not isInputActive(inp) then return end
        local abs = Vector2.new(target.AbsolutePosition.X, target.AbsolutePosition.Y)
        claim(inp, {
            kind = opts.kind or "drag",
            grab = v2(inp.Position) - abs,
            onMove = function(p, input)
                if not p.moved then return end
                local want = v2(input.Position) - p.grab
                if opts.clampFn then
                    local cx, cy = opts.clampFn(want.X, want.Y)
                    target.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
                else
                    target.Position = UDim2.fromOffset(math.floor(want.X + 0.5), math.floor(want.Y + 0.5))
                end
                if opts.onMove then opts.onMove() end
            end,
            onEnd = function(p, cancelled)
                if not p.moved and opts.onTap then
                    opts.onTap()
                elseif p.moved then
                    if opts.onDrop then opts.onDrop() end
                    queueSave()
                end
            end,
        })
    end)
end

local function frames(base)
    return math.max(1, math.floor(base / math.max(0.1, CFG.speed) + 0.5))
end

runTP = function(getPos, label)
    if running then setStatus("Ya hay un TP en curso", "run") return false end
    if not getPos() then setStatus("Destino no disponible", "bad") return false end
    running, cancel = true, false
    bestDist, lastDist, runAttempt = math.huge, math.huge, 0
    runT0 = os.clock()
    tele = {}
    drawTele()
    if stopBtn then stopBtn.Visible = true end
    setStatus("TP -> " .. tostring(label), "run")

    local success = false
    local attempt = 0
    local dest = nil

    while alive() and attempt < CFG.attempts do
        attempt += 1
        runAttempt = attempt
        if cancel then break end

        local tpos = getPos()
        if not tpos then break end
        local c, h, hrp = getChar()
        if not (c and h and hrp) or h.Health <= 0 then break end

        local curDist = (hrp.Position - tpos).Magnitude
        if curDist < CFG.successDist then
            success, lastDist, bestDist = true, curDist, curDist
            pushTele(curDist) drawTele()
            break
        end

        for f = 1, math.max(1, CFG.fallsPerAttempt) do
            local upPos = hrp.Position + Vector3.new(0, CFG.height, 0)
            pcall(function() c:PivotTo(CFrame.new(upPos)) end)
            hrp.AssemblyLinearVelocity = Vector3.new(0, -CFG.fallVel, 0)
            if f < CFG.fallsPerAttempt then
                for _ = 1, frames(CFG.preFrames) do RunService.Heartbeat:Wait() end
            end
        end

        local preMul = 1
        if CFG.escalate then
            preMul = (attempt <= 10 and 1 or attempt <= 20 and 2 or attempt <= 30 and 4 or 6)
        end
        for _ = 1, frames(CFG.preFrames * preMul) do RunService.Heartbeat:Wait() end

        dest = tpos + Vector3.new(0, CFG.offsetY, 0)
        local cf = CFrame.new(dest)
        for b = 1, math.max(1, CFG.burst) do
            pcall(function() c:PivotTo(cf) end)
            hrp.CFrame = cf
            hrp.AssemblyLinearVelocity = Vector3.new(0, CFG.landVel, 0)
            hrp.AssemblyAngularVelocity = Vector3.zero
            if b < CFG.burst then RunService.Heartbeat:Wait() end
        end

        local postMul = 1
        if CFG.escalate then
            postMul = (attempt <= 15 and 1 or attempt <= 30 and (5 / 3) or (8 / 3))
        end
        for _ = 1, frames(CFG.postFrames * postMul) do RunService.Heartbeat:Wait() end

        lastDist = (hrp.Position - dest).Magnitude
        if lastDist < bestDist then bestDist = lastDist end
        pushTele(lastDist)
        drawTele()
        setStatus(string.format("Intento %d/%d | dist %s", attempt, CFG.attempts, fmtDist(lastDist)), "run")

        if lastDist < CFG.successDist then success = true break end

        if CFG.delayMs > 0 then
            task.wait((CFG.delayMs / 1000) / math.max(0.1, CFG.speed))
        end
    end

    local elapsed = os.clock() - runT0
    if cancel then
        setStatus("TP cancelado · " .. runAttempt .. " intentos", "bad")
    elseif success then
        setStatus(string.format("TP EXITOSO (dist %s)", fmtDist(lastDist)), "ok")
    else
        setStatus(string.format("TP FALLIDO (mejor %s)", fmtDist(bestDist)), "bad")
    end
    if metaLbl then
        metaLbl.Text = string.format("int %d/%d  ·  ult %s  ·  mejor %s  ·  %.1fs",
            runAttempt, CFG.attempts, fmtDist(lastDist), fmtDist(bestDist), elapsed)
    end
    if progFill then
        tween(progFill, 0.2, {Size = UDim2.new(success and 1 or math.clamp(runAttempt / math.max(1, CFG.attempts), 0, 1), 0, 1, 0)})
    end
    running = false
    if stopBtn then stopBtn.Visible = false end
    if orbLbl then orbLbl.Text = "TP" end
    return success
end

-- ============================================================
-- ====================== UI PRINCIPAL GLASS ==================
-- ============================================================
do
local old = pg:FindFirstChild("FallTPGUI")
if old then old:Destroy() end

gui = new("ScreenGui", {
    Name = "FallTPGUI", ResetOnSpawn = false, DisplayOrder = 999999,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, pg)

-- Orbe flotante con anillo animado
orb = new("TextButton", {
    Size = UDim2.fromOffset(48, 48), Position = UDim2.new(1, -56, 0.32, 0),
    BackgroundColor3 = C.glass, BackgroundTransparency = 0.15,
    Text = "", AutoButtonColor = false, ZIndex = 40,
}, gui)
corner(orb, 24)
orbRing = new("UIStroke", {
    Thickness = 2, Color = C.cyan, Transparency = 0.1,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, orb)
registerAccent(orbRing, "cyan")
grad(orb, C.raise, C.bg, 90)
orbLbl = lbl(orb, "TP", 0, 0, 48, 48, 15, C.text, Enum.Font.GothamBold, 41, Enum.TextXAlignment.Center)
orbDot = new("Frame", {
    Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(21, 38),
    BackgroundColor3 = C.cyan, ZIndex = 41,
}, orb)
corner(orbDot, 3)
registerAccent(orbDot, "cyan")

root = new("Frame", {
    Size = UDim2.fromOffset(PW, PH), Position = UDim2.fromOffset(12, 60),
    BackgroundTransparency = 1, ZIndex = 2, Active = false,
}, gui)

glassShadow(root, PW, PH, 4)

panel = new("Frame", {
    Size = UDim2.fromOffset(PW, PH), Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = C.glass, BackgroundTransparency = 0.12,
    Active = true, ZIndex = 3,
}, root)
corner(panel, 16)
animatedGlassStroke(panel, 1.6)
addSheen(panel, PW, PH)
uiScale = new("UIScale", {Scale = CFG.uiScale}, panel)

-- Cristal: gotas/lluvia sutil animada en el panel
for i = 1, 10 do
    local d = new("Frame", {
        Size = UDim2.fromOffset(2, 10 + math.random(0, 14)),
        Position = UDim2.fromOffset(math.random(8, PW - 12), math.random(0, PH)),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.82,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, panel)
    corner(d, 2)
    glassDrops[i] = {f = d, y = d.Position.Y.Offset, sp = 14 + math.random(0, 20), x = d.Position.X.Offset}
end

header = new("Frame", {
    Size = UDim2.fromOffset(PW, 34), BackgroundColor3 = C.raise,
    BackgroundTransparency = 0.08, Active = true, ZIndex = 6,
}, panel)
corner(header, 14)
grad(header, C.raise, C.surface, 0)
local headerMask = new("Frame", {
    Size = UDim2.fromOffset(PW, 14), Position = UDim2.fromOffset(0, 20),
    BackgroundColor3 = C.raise, BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 6,
}, header)
grad(headerMask, C.raise, C.surface, 0)

for i = 1, 7 do
    local s = new("Frame", {
        Size = UDim2.fromOffset(1, 8 + (i % 3) * 5),
        Position = UDim2.fromOffset(14 + i * 15, -12),
        BackgroundColor3 = C.cyan, BackgroundTransparency = 0.72,
        BorderSizePixel = 0, ZIndex = 7,
    }, header)
    streaks[i] = {f = s, y = -12 - i * 4, sp = 26 + i * 9, x = 14 + i * 15}
end

lbl(header, "FALL TP", 12, 0, 74, 34, 14, C.text, Enum.Font.GothamBold, 8)
local vchip = new("Frame", {
    Size = UDim2.fromOffset(28, 15), Position = UDim2.fromOffset(86, 10),
    BackgroundColor3 = C.violet, BackgroundTransparency = 0.25, ZIndex = 8,
}, header)
corner(vchip, 5)
lbl(vchip, "GL", 0, 0, 28, 15, 9, C.text, Enum.Font.GothamBold, 9, Enum.TextXAlignment.Center)

stopBtn = btn(header, "PARAR", 126, 6, 56, 22, C.red, C.text, 10, 9, function()
    cancel = true
    cancelSeq = true
    setStatus("Cancelando...", "bad")
end)
stopBtn.Visible = false

btn(header, "-", 240, 6, 26, 22, C.track, C.muted, 14, 9, function() dockNearest() end)
btn(header, "X", 270, 6, 26, 22, C.track, C.muted, 11, 9, function()
    panel.Visible = false
    root.Visible = false
    queueSave()
end)

peekBtn = new("TextButton", {
    Size = UDim2.fromOffset(34, PH), Position = UDim2.fromOffset(PW - 34, 0),
    BackgroundColor3 = C.raise, Text = "<", TextColor3 = C.cyan,
    TextSize = 16, Font = Enum.Font.GothamBold, AutoButtonColor = false,
    Visible = false, ZIndex = 25,
}, panel)
corner(peekBtn, 12)
stroke(peekBtn, C.cyan, 1.5, 0.35)
lbl(peekBtn, "T\nP", 0, PH / 2 - 20, 34, 40, 11, C.muted, Enum.Font.GothamBold, 26, Enum.TextXAlignment.Center)

-- Tarjeta de estado
local card = new("Frame", {
    Size = UDim2.fromOffset(284, 48), Position = UDim2.fromOffset(8, 40),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.18, ZIndex = 4,
}, panel)
corner(card, 10)
stroke(card, C.line, 1, 0.5)
stateLbl = lbl(card, "Listo", 10, 4, 190, 16, 12, C.cyan, Enum.Font.GothamBold, 5)
timeLbl = lbl(card, "0.0s", 200, 4, 74, 16, 11, C.muted, Enum.Font.Code, 5, Enum.TextXAlignment.Right)
metaLbl = lbl(card, "int 0/40  ·  ult --  ·  mejor --", 10, 20, 264, 13, 10, C.muted, Enum.Font.Code, 5)
local progTrack = new("Frame", {
    Size = UDim2.fromOffset(264, 5), Position = UDim2.fromOffset(10, 37),
    BackgroundColor3 = C.track, ZIndex = 5,
}, card)
corner(progTrack, 3)
progFill = new("Frame", {
    Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.cyan, ZIndex = 6,
}, progTrack)
corner(progFill, 3)
grad(progFill, C.cyan, C.violet, 0)

-- Telemetría
teleFrame = new("Frame", {
    Size = UDim2.fromOffset(284, 26), Position = UDim2.fromOffset(8, 92),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.45, ZIndex = 4,
}, panel)
corner(teleFrame, 8)
for i = 1, 28 do
    teleBars[i] = new("Frame", {
        Size = UDim2.fromOffset(8, 2), Position = UDim2.fromOffset(3 + (i - 1) * 10, 21),
        BackgroundColor3 = C.track, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 5,
    }, teleFrame)
    corner(teleBars[i], 2)
end

-- Steppers
local strip = new("Frame", {
    Size = UDim2.fromOffset(284, 40), Position = UDim2.fromOffset(8, 122),
    BackgroundTransparency = 1, ZIndex = 5,
}, panel)

hold = nil
local function stepper(parent, x, labelText, key, min, max, step, fmt)
    local g = new("Frame", {
        Size = UDim2.fromOffset(92, 40), Position = UDim2.fromOffset(x, 0),
        BackgroundColor3 = C.surface, BackgroundTransparency = 0.18, ZIndex = 6,
    }, parent)
    corner(g, 8)
    lbl(g, labelText, 0, 2, 92, 10, 9, C.muted, Enum.Font.GothamBold, 7, Enum.TextXAlignment.Center)
    local val = lbl(g, "", 24, 13, 44, 24, 12, C.cyan, Enum.Font.Code, 8, Enum.TextXAlignment.Center)
    local function show() val.Text = string.format(fmt, CFG[key]) end
    local function bump(dir)
        local v = CFG[key] + dir * step
        v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
        CFG[key] = v
        show()
        if sliderSync[key] then sliderSync[key]() end
        queueSave()
    end
    local minus = btn(g, "-", 2, 13, 22, 24, C.track, C.text, 14, 8)
    local plus = btn(g, "+", 68, 13, 22, 24, C.track, C.text, 14, 8)
    local function hook(b, dir)
        bind(b.MouseButton1Down, function()
            bump(dir)
            hold = {fn = function() bump(dir) end, next = os.clock() + 0.35, iv = 0.07}
        end)
        bind(b.MouseButton1Up, function() hold = nil end)
        bind(b.MouseLeave, function() hold = nil end)
    end
    hook(minus, -1)
    hook(plus, 1)
    show()
    quick[key] = show
    return g
end
stepper(strip, 0, "INTENTOS", "attempts", 1, 150, 5, "%d")
stepper(strip, 96, "VELOCIDAD", "speed", 0.25, 4, 0.25, "%.2fx")
stepper(strip, 192, "ALTURA", "height", 10, 300, 10, "%d")

-- Pestañas
showTab = function(which)
    currentTab = which
    tabP.Visible = which == "p"
    tabL.Visible = which == "l"
    tabA.Visible = which == "a"
    recolor(btnTabP, which == "p" and C.cyan or C.track)
    recolor(btnTabL, which == "l" and C.violet or C.track)
    recolor(btnTabA, which == "a" and C.blue or C.track)
    btnTabP.TextColor3 = which == "p" and C.void or C.muted
    btnTabL.TextColor3 = which == "l" and C.text or C.muted
    btnTabA.TextColor3 = which == "a" and C.text or C.muted
    queueSave()
end
btnTabP = btn(panel, "JUGADOR", 8, 166, 92, 26, C.cyan, C.void, 11, 6, function() showTab("p") end)
btnTabL = btn(panel, "LUGARES", 104, 166, 92, 26, C.track, C.muted, 11, 6, function() showTab("l") end)
btnTabA = btn(panel, "AJUSTES", 200, 166, 92, 26, C.track, C.muted, 11, 6, function() showTab("a") end)

-- ====================== TAB JUGADOR =========================
tabP = new("Frame", {
    Size = UDim2.fromOffset(PW, 240), Position = UDim2.fromOffset(0, 196),
    BackgroundTransparency = 1, ZIndex = 4,
}, panel)

local tchip = new("Frame", {
    Size = UDim2.fromOffset(284, 22), Position = UDim2.fromOffset(8, 0),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.2, ZIndex = 5,
}, tabP)
corner(tchip, 7)
targetLbl = lbl(tchip, "Objetivo: ninguno", 10, 0, 236, 22, 11, C.amber, Enum.Font.GothamBold, 6)
btn(tchip, "x", 256, 2, 24, 18, C.track, C.muted, 10, 7, function()
    selected = nil
    targetLbl.Text = "Objetivo: ninguno"
    refreshPlayers()
    if refreshVic then refreshVic() end
    setStatus("Objetivo limpiado", "idle")
end)

searchBox = new("TextBox", {
    Size = UDim2.fromOffset(284, 26), Position = UDim2.fromOffset(8, 26),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.15,
    TextColor3 = C.text, Text = "",
    PlaceholderText = "Buscar jugador...", PlaceholderColor3 = C.muted,
    TextSize = 12, Font = Enum.Font.Gotham, ClearTextOnFocus = false, ZIndex = 5,
}, tabP)
corner(searchBox, 8)
stroke(searchBox, C.line, 1, 0.6)
pad(searchBox, 10, 10, 0, 0)

playerList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(284, 112), Position = UDim2.fromOffset(8, 56),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.15, BorderSizePixel = 0,
    ScrollBarThickness = 4, ScrollBarImageColor3 = C.cyan, ScrollBarImageTransparency = 0.25,
    ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
    AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
}, tabP)
corner(playerList, 8)
stroke(playerList, C.line, 1, 0.6)

primaryBtn = btn(tabP, "INICIAR TP SPAM FALL", 8, 172, 284, 32, C.green, C.void, 13, 6, function()
    if not ready() then return end
    if not selected then setStatus("Elige un jugador primero", "bad") return end
    runTP(playerGetter, selected.Name)
end)
grad(primaryBtn, C.green, C.cyan, 0)

btn(tabP, "FALL MANUAL", 8, 208, 138, 26, C.violet, C.text, 11, 6, function()
    local c, h, hrp = getChar()
    if not (c and hrp) then setStatus("Sin personaje", "bad") return end
    c:PivotTo(CFrame.new(hrp.Position + Vector3.new(0, CFG.height, 0)))
    hrp.AssemblyLinearVelocity = Vector3.new(0, -CFG.fallVel, 0)
    setStatus("Fall manual aplicado", "ok")
end)
velChip = btn(tabP, "VEL LLEGADA: 0", 154, 208, 138, 26, C.track, C.text, 11, 6, function()
    CFG.landVel = (CFG.landVel == 0) and -60 or 0
    velChip.Text = "VEL LLEGADA: " .. string.format("%.0f", CFG.landVel)
    if sliderSync.landVel then sliderSync.landVel() end
    queueSave()
end)

-- ====================== TAB LUGARES =========================
tabL = new("Frame", {
    Size = UDim2.fromOffset(PW, 240), Position = UDim2.fromOffset(0, 196),
    BackgroundTransparency = 1, Visible = false, ZIndex = 4,
}, panel)

nameBox = new("TextBox", {
    Size = UDim2.fromOffset(190, 26), Position = UDim2.fromOffset(8, 0),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.15,
    TextColor3 = C.text, Text = "",
    PlaceholderText = "Nombre del lugar...", PlaceholderColor3 = C.muted,
    TextSize = 12, Font = Enum.Font.Gotham, ClearTextOnFocus = false, ZIndex = 5,
}, tabL)
corner(nameBox, 8)
stroke(nameBox, C.line, 1, 0.6)
pad(nameBox, 10, 10, 0, 0)

btn(tabL, "+ GUARDAR", 202, 0, 90, 26, C.green, C.void, 11, 6, function()
    local c, h, hrp = getChar()
    if not hrp then setStatus("Sin personaje para guardar", "bad") return end
    local nm = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if nm == "" then nm = string.format("Lugar %d", #places + 1) end
    local found
    for _, e in ipairs(places) do
        if e.name:lower() == nm:lower() then found = e break end
    end
    if found then
        found.pos = hrp.Position
        setStatus("Actualizado: " .. found.name, "ok")
    else
        places[#places + 1] = {name = nm, pos = hrp.Position}
        setStatus("Guardado: " .. nm, "ok")
    end
    nameBox.Text = ""
    queueSave()
    refreshPlaces()
end)

placeInfo = lbl(tabL, "0 lugares guardados", 8, 30, 196, 18, 10, C.muted, Enum.Font.Gotham, 5)
btn(tabL, "LIMPIAR", 212, 28, 80, 20, C.track, C.red, 10, 6, function()
    if #places == 0 then return end
    undoBuf = {}
    for i, e in ipairs(places) do undoBuf[i] = {name = e.name, pos = e.pos} end
    undoUntil = os.clock() + 8
    places = {}
    queueSave()
    refreshPlaces()
    setStatus("Lista borrada · DESHACER disponible", "bad")
end)

placeList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(284, 150), Position = UDim2.fromOffset(8, 52),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.15, BorderSizePixel = 0,
    ScrollBarThickness = 4, ScrollBarImageColor3 = C.violet, ScrollBarImageTransparency = 0.25,
    ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
    AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
}, tabL)
corner(placeList, 8)
stroke(placeList, C.line, 1, 0.6)

sortBtn = btn(tabL, "ORDEN: NOMBRE", 8, 206, 138, 26, C.track, C.text, 10, 6, function()
    placeSort = (placeSort == "name") and "dist" or "name"
    sortBtn.Text = "ORDEN: " .. (placeSort == "name" and "NOMBRE" or "DISTANCIA")
    refreshPlaces()
end)
nearBtn = btn(tabL, "IR AL MAS CERCANO", 154, 206, 138, 26, C.blue, C.text, 10, 6, function()
    if undoBuf and os.clock() < undoUntil then
        places = undoBuf
        undoBuf, undoUntil = nil, 0
        recolor(nearBtn, C.blue)
        nearBtn.Text = "IR AL MAS CERCANO"
        queueSave()
        refreshPlaces()
        setStatus("Lista restaurada", "ok")
        return
    end
    local c, h, hrp = getChar()
    if not hrp or #places == 0 then setStatus("No hay lugares guardados", "bad") return end
    local best, bestD = nil, math.huge
    for _, e in ipairs(places) do
        local d = (hrp.Position - e.pos).Magnitude
        if d < bestD then best, bestD = e, d end
    end
    if best then
        local pos = best.pos
        runTP(function() return pos end, best.name)
    end
end)

-- ====================== TAB AJUSTES =========================
tabA = new("Frame", {
    Size = UDim2.fromOffset(PW, 240), Position = UDim2.fromOffset(0, 196),
    BackgroundTransparency = 1, Visible = false, ZIndex = 4,
}, panel)

cfgScroll = new("ScrollingFrame", {
    Size = UDim2.fromOffset(284, 236), Position = UDim2.fromOffset(8, 0),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.35, BorderSizePixel = 0,
    ScrollBarThickness = 5, ScrollBarImageColor3 = C.blue, ScrollBarImageTransparency = 0.15,
    ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
    AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
}, tabA)
corner(cfgScroll, 10)
stroke(cfgScroll, C.line, 1, 0.55)

syncAll = function()
    for _, fn in pairs(sliderSync) do pcall(fn) end
    for _, fn in pairs(quick) do pcall(fn) end
    if velChip then velChip.Text = "VEL LLEGADA: " .. string.format("%.0f", CFG.landVel) end
    drawTele()
end

local cy = 6
local presetRow = new("Frame", {
    Size = UDim2.fromOffset(272, 26), Position = UDim2.fromOffset(6, cy),
    BackgroundTransparency = 1, ZIndex = 6,
}, cfgScroll)
local presetNames = {"ORIGINAL", "RAPIDO", "TURBO", "PRECISO"}
local presetCols = {C.cyan, C.green, C.amber, C.violet}
for i, nm in ipairs(presetNames) do
    btn(presetRow, nm, (i - 1) * 69, 0, 66, 26, C.track, presetCols[i], 9, 7, function()
        for k, v in pairs(PRESETS[nm]) do CFG[k] = v end
        syncAll()
        queueSave()
        setStatus("Preset " .. nm .. " aplicado", "ok")
    end)
end
cy = cy + 32

local function slider(labelText, key, min, max, step, fmt, onChange)
    local row = new("Frame", {
        Size = UDim2.fromOffset(272, 42), Position = UDim2.fromOffset(6, cy),
        BackgroundColor3 = C.surface, BackgroundTransparency = 0.15, ZIndex = 6,
    }, cfgScroll)
    corner(row, 8)
    lbl(row, labelText, 10, 3, 170, 15, 11, C.text, Enum.Font.GothamBold, 7)
    local val = lbl(row, "", 176, 3, 86, 15, 11, C.cyan, Enum.Font.Code, 7, Enum.TextXAlignment.Right)

    local track = new("Frame", {
        Size = UDim2.fromOffset(252, 6), Position = UDim2.fromOffset(10, 27),
        BackgroundColor3 = C.track, ZIndex = 7,
    }, row)
    corner(track, 3)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.cyan, ZIndex = 8,
    }, track)
    corner(fill, 3)
    grad(fill, C.cyan, C.violet, 0)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.text, ZIndex = 9,
    }, track)
    corner(knob, 8)
    stroke(knob, C.violet, 1.5)

    local hit = new("TextButton", {
        Size = UDim2.fromOffset(272, 26), Position = UDim2.fromOffset(0, 16),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = 10,
    }, row)

    local function show()
        local v = CFG[key]
        val.Text = string.format(fmt, v)
        local f = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.new(f, 0, 1, 0)
        knob.Position = UDim2.new(f, 0, 0.5, 0)
    end
    local function setFromX(px)
        local ax = track.AbsolutePosition.X
        local aw = math.max(1, track.AbsoluteSize.X)
        local f = math.clamp((px - ax) / aw, 0, 1)
        local v = min + f * (max - min)
        v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
        v = math.floor(v * 1000 + 0.5) / 1000
        if CFG[key] ~= v then
            CFG[key] = v
            show()
            if quick[key] then quick[key]() end
            if onChange then onChange(v) end
            if key == "successDist" or key == "telemetry" then drawTele() end
            if key == "landVel" and velChip then
                velChip.Text = "VEL LLEGADA: " .. string.format("%.0f", CFG.landVel)
            end
            queueSave()
        end
    end
    bind(hit.InputBegan, function(inp)
        if not isInputActive(inp) then return end
        if claim(inp, {
            kind = "slider",
            onMove = function(p, input) setFromX(input.Position.X) end,
            onEnd = function() end,
        }) then
            setFromX(inp.Position.X)
            knob.BackgroundColor3 = C.cyan
        end
    end)
    bind(UIS.InputEnded, function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            knob.BackgroundColor3 = C.text
        end
    end)

    sliderSync[key] = show
    show()
    cy = cy + 46
    return row
end

slider("Intentos totales", "attempts", 1, 150, 1, "%d")
slider("Altura del fall", "height", 10, 300, 5, "%.0f")
slider("Velocidad de caida", "fallVel", 0, 200, 5, "%.0f")
slider("Rapidez del TP", "speed", 0.25, 4, 0.05, "%.2fx")
slider("Frames antes del TP", "preFrames", 1, 12, 1, "%d")
slider("Frames despues del TP", "postFrames", 1, 20, 1, "%d")
slider("Espera extra entre intentos", "delayMs", 0, 400, 10, "%.0f ms")
slider("Offset Y del destino", "offsetY", 0, 20, 1, "%.0f")
slider("Distancia de exito", "successDist", 5, 120, 1, "%.0f")
slider("Velocidad al llegar", "landVel", -200, 0, 5, "%.0f")
slider("Rafaga de TP por intento", "burst", 1, 6, 1, "%d")
slider("Falls por intento", "fallsPerAttempt", 1, 4, 1, "%d")
slider("Escala de la interfaz", "uiScale", 0.6, 1.4, 0.05, "%.2fx", function(v)
    applyScale(v)
    local x, y = clampPanel(root.AbsolutePosition.X, root.AbsolutePosition.Y)
    setPanelPos(x, y)
    updatePeek()
end)
slider("Tema (tono HSL)", "hue", 0, 360, 5, "%.0f", function(v)
    CFG.hue = v
    THEME.hue = v
    _G[THEME_KEY] = {hue = v}
    C = computeColors(v)
    refreshAccents()
    updateGlassGradients()
end)

-- Switch estilo MenuUI (pill deslizante)
local function toggle(labelText, key, onChange)
    local row = new("Frame", {
        Size = UDim2.fromOffset(272, 32), Position = UDim2.fromOffset(6, cy),
        BackgroundColor3 = C.surface, BackgroundTransparency = 0.15, ZIndex = 6,
    }, cfgScroll)
    corner(row, 8)
    lbl(row, labelText, 10, 0, 196, 32, 11, C.text, Enum.Font.GothamBold, 7)
    local pill = new("TextButton", {
        Size = UDim2.fromOffset(46, 22), Position = UDim2.fromOffset(214, 5),
        BackgroundColor3 = C.track, Text = "", AutoButtonColor = false, ZIndex = 7,
    }, row)
    corner(pill, 11)
    local dot = new("Frame", {
        Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = C.muted, ZIndex = 8,
    }, pill)
    corner(dot, 8)
    local function show()
        local on = CFG[key]
        recolor(pill, on and C.green or C.track)
        tween(dot, 0.14, {Position = UDim2.fromOffset(on and 27 or 3, 3)})
        dot.BackgroundColor3 = on and C.void or C.muted
    end
    bind(pill.MouseButton1Click, function()
        CFG[key] = not CFG[key]
        show()
        if onChange then onChange(CFG[key]) end
        queueSave()
    end)
    sliderSync[key] = show
    show()
    cy = cy + 36
end

toggle("Escalado progresivo de ventanas", "escalate")
toggle("Mostrar telemetria de distancia", "telemetry", function() drawTele() end)
toggle("Iman a los bordes (dock)", "snap", function() updatePeek() end)

local actRow = new("Frame", {
    Size = UDim2.fromOffset(272, 30), Position = UDim2.fromOffset(6, cy),
    BackgroundTransparency = 1, ZIndex = 6,
}, cfgScroll)
btn(actRow, "RESET", 0, 0, 132, 30, C.track, C.amber, 11, 7, function()
    for k, v in pairs(DEFAULTS) do CFG[k] = v end
    applyScale(CFG.uiScale)
    syncAll()
    queueSave()
    setStatus("Ajustes restaurados", "ok")
end)
btn(actRow, "ALEATORIO", 140, 0, 132, 30, C.track, C.violet, 11, 7, function()
    local rng = Random.new()
    CFG.attempts = rng:NextInteger(15, 100)
    CFG.height = rng:NextInteger(20, 200)
    CFG.fallVel = rng:NextInteger(30, 160)
    CFG.speed = math.floor(rng:NextNumber(0.5, 3.5) * 20 + 0.5) / 20
    CFG.preFrames = rng:NextInteger(1, 6)
    CFG.postFrames = rng:NextInteger(1, 12)
    CFG.delayMs = rng:NextInteger(0, 12) * 10
    CFG.offsetY = rng:NextInteger(0, 10)
    CFG.successDist = rng:NextInteger(12, 60)
    CFG.landVel = -rng:NextInteger(0, 12) * 10
    CFG.burst = rng:NextInteger(1, 4)
    CFG.fallsPerAttempt = rng:NextInteger(1, 3)
    CFG.escalate = rng:NextNumber() > 0.5
    syncAll()
    queueSave()
    setStatus("Config aleatoria lista", "ok")
end)
cy = cy + 36

local actRow2 = new("Frame", {
    Size = UDim2.fromOffset(272, 30), Position = UDim2.fromOffset(6, cy),
    BackgroundTransparency = 1, ZIndex = 6,
}, cfgScroll)
btn(actRow2, "COPIAR CFG", 0, 0, 132, 30, C.blue, C.text, 11, 7, function()
    local txt = HttpService:JSONEncode(CFG)
    local ok = false
    if setclipboard then ok = pcall(function() setclipboard(txt) end) end
    setStatus(ok and "Config copiada al portapapeles" or "Portapapeles no disponible", ok and "ok" or "bad")
end)
btn(actRow2, "GUARDAR CFG", 140, 0, 132, 30, C.green, C.void, 11, 7, function()
    doSave()
    setStatus("Config guardada en archivo", "ok")
end)
cy = cy + 36

btn(cfgScroll, "RESTAURAR POSICION DE LA INTERFAZ", 6, cy, 272, 30, C.track, C.cyan, 10, 7, function()
    docked = nil
    peekBtn.Visible = false
    root.Visible = true
    panel.Visible = true
    applyScale(CFG.uiScale)
    local vp = viewport()
    setPanelPos(math.clamp(12, 0, math.max(0, vp.X - 60)), 60)
    orb.Position = UDim2.new(1, -54, 0.32, 0)
    clampOrb()
    queueSave()
    setStatus("Interfaz restaurada", "ok")
end)
cy = cy + 38
cfgScroll.CanvasSize = UDim2.fromOffset(0, cy + 6)

-- ====================== LISTAS ==============================
refreshPlayers = function()
    for _, ch in ipairs(playerList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local f = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
    local pls = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then pls[#pls + 1] = pl end
    end
    table.sort(pls, function(a, b) return a.Name:lower() < b.Name:lower() end)
    local y = 4
    local count = 0
    for _, pl in ipairs(pls) do
        if f == "" or pl.Name:lower():find(f, 1, true) or pl.DisplayName:lower():find(f, 1, true) then
            local isSel = selected == pl
            local b = new("TextButton", {
                Size = UDim2.fromOffset(268, 26), Position = UDim2.fromOffset(6, y),
                BackgroundColor3 = isSel and C.green or C.raise,
                BackgroundTransparency = isSel and 0.05 or 0.25,
                Text = pl.DisplayName .. "  @" .. pl.Name,
                TextColor3 = isSel and C.void or C.text,
                TextSize = 11, Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false, ZIndex = 6,
            }, playerList)
            corner(b, 6)
            pad(b, 8, 8, 0, 0)
            bind(b.MouseButton1Click, function()
                selected = pl
                targetLbl.Text = "Objetivo: " .. pl.Name
                setStatus("Objetivo fijado: " .. pl.Name, "idle")
                refreshPlayers()
                if refreshVic then refreshVic() end
            end)
            y = y + 30
            count = count + 1
        end
    end
    if count == 0 then
        local hint = lbl(playerList, "Sin jugadores que coincidan", 12, 12, 250, 20, 11, C.muted, Enum.Font.Gotham, 6)
        hint.Name = "Hint"
    end
    playerList.CanvasSize = UDim2.fromOffset(0, math.max(y + 4, 10))
end

refreshPlaces = function()
    for _, ch in ipairs(placeList:GetChildren()) do
        if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
    end
    placeRows = {}
    local order = {}
    for i, e in ipairs(places) do order[#order + 1] = e end
    local _, _, hrp = getChar()
    if placeSort == "dist" and hrp then
        table.sort(order, function(a, b)
            return (hrp.Position - a.pos).Magnitude < (hrp.Position - b.pos).Magnitude
        end)
    else
        table.sort(order, function(a, b) return a.name:lower() < b.name:lower() end)
    end

    if #order == 0 then
        local hint = lbl(placeList, "Ve a un sitio y toca + GUARDAR.\nLuego usa IR para volver con el mismo metodo.", 12, 14, 250, 44, 11, C.muted, Enum.Font.Gotham, 6)
        hint.TextWrapped = true
        hint.TextTruncate = Enum.TextTruncate.None
        hint.TextYAlignment = Enum.TextYAlignment.Top
    end

    local y = 4
    for _, entry in ipairs(order) do
        local row = new("Frame", {
            Size = UDim2.fromOffset(268, 46), Position = UDim2.fromOffset(6, y),
            BackgroundColor3 = C.raise, BackgroundTransparency = 0.18, ZIndex = 6,
        }, placeList)
        corner(row, 8)
        lbl(row, entry.name, 8, 4, 160, 16, 12, C.text, Enum.Font.GothamBold, 7)
        local info = lbl(row, "", 8, 22, 160, 14, 10, C.muted, Enum.Font.Code, 7)
        local d = hrp and (hrp.Position - entry.pos).Magnitude or 0
        info.Text = string.format("%.0f,%.0f,%.0f | %.0f", entry.pos.X, entry.pos.Y, entry.pos.Z, d)
        placeRows[#placeRows + 1] = {info = info, entry = entry}

        local go = btn(row, "IR", 176, 7, 52, 32, C.cyan, C.void, 12, 8, function()
            local pos = entry.pos
            runTP(function() return pos end, entry.name)
        end)
        grad(go, C.cyan, C.blue, 0)
        btn(row, "X", 234, 7, 26, 32, C.track, C.red, 12, 8, function()
            undoBuf = {{name = entry.name, pos = entry.pos}}
            undoUntil = os.clock() + 8
            for i, e in ipairs(places) do
                if e == entry then table.remove(places, i) break end
            end
            queueSave()
            refreshPlaces()
            setStatus("Eliminado: " .. entry.name .. " · DESHACER", "bad")
        end)
        y = y + 50
    end
    placeList.CanvasSize = UDim2.fromOffset(0, math.max(y + 4, 10))
    placeInfo.Text = string.format("%d lugares · orden %s", #places, placeSort == "name" and "nombre" or "distancia")
end

end -- Fin del bloque de construccion de la UI principal

-- ============================================================
-- ======================== CAOS KIT ==========================
-- ============================================================
local CAOS = (function()
local logLines, logBox = {}, nil
local function log(s)
    logLines[#logLines + 1] = tostring(s)
    if #logLines > 200 then table.remove(logLines, 1) end
    if logBox then logBox.Text = table.concat(logLines, "\n") end
    print("[CAOS] " .. tostring(s))
end

local Interact
do
    local ok, ev = pcall(function()
        return RS:WaitForChild("Events", 10):WaitForChild("Interact", 10)
    end)
    Interact = ok and ev or nil
end

local function interact(seat, key)
    if not Interact then return false end
    return pcall(function() Interact:FireServer(seat, key) end)
end
local function seated(h, seat)
    return h ~= nil and h.Sit == true and (seat == nil or h.SeatPart == seat)
end
local function findSeat(car)
    return car:FindFirstChild("DriveSeat") or car:FindFirstChildWhichIsA("VehicleSeat")
end
local function passSeats(car)
    local out = {}
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("Seat") and not d:IsA("VehicleSeat") then out[#out + 1] = d end
    end
    return out
end
local function carRoot(car)
    return car.PrimaryPart or car:FindFirstChild("Chassis") or car:FindFirstChildWhichIsA("BasePart")
end
local function listCars()
    local cars, seen = {}, {}
    local vf = workspace:FindFirstChild("Vehicles")
    for _, o in ipairs(vf and vf:GetChildren() or workspace:GetDescendants()) do
        if o:IsA("Model") and findSeat(o) and not seen[o] then
            seen[o] = true
            cars[#cars + 1] = o
        elseif o:IsA("VehicleSeat") then
            local m = o:FindFirstAncestorOfClass("Model")
            if m and not seen[m] then
                seen[m] = true
                cars[#cars + 1] = m
            end
        end
    end
    return cars
end
local function noDriver(car)
    local s = findSeat(car)
    if s and s.Occupant then return false end
    local drv = car:GetAttribute("Driver")
    return drv == nil or drv == 0
end
local function hasPassenger(car)
    for _, s in ipairs(passSeats(car)) do
        if s.Occupant then return true end
    end
    return false
end
local function nearestCar(md, needNoDriver)
    local _, _, hrp = getChar()
    if not hrp then return nil end
    local b, bd = nil, math.huge
    for _, c in ipairs(listCars()) do
        if not needNoDriver or noDriver(c) then
            local r = carRoot(c)
            if r then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bd then b, bd = c, d end
            end
        end
    end
    return (b and bd <= md) and b or nil
end
local function health(car)
    local st = car:FindFirstChild("Stats")
    local h = st and st:FindFirstChild("Health")
    return (h and (h:IsA("IntValue") or h:IsA("NumberValue"))) and h.Value or nil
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
local function victimPos() return playerGetter() end
local function carOfSeat()
    local _, h = getChar()
    local s = h and h.SeatPart
    if not s then return nil end
    return s:FindFirstAncestorOfClass("Model")
end

-- Sentarse
local function forceSit(seat)
    if not seat or not seat.Parent then return false end
    local c, h, hrp = getChar()
    if not (h and hrp) then return false end
    for intento = 1, K.sitTries do
        local _, hh = getChar()
        if seated(hh, seat) then return true end
        pcall(function() seat:Sit(hh) end)
        for _ = 1, 3 do
            RunService.Heartbeat:Wait()
            local _, h2 = getChar()
            if seated(h2, seat) then return true end
        end
        if intento >= 2 then interact(seat, "E") end
    end
    local _, h3 = getChar()
    return seated(h3, seat)
end
local function mountSeat(seat, label)
    if not seat or not seat.Parent then log(label .. ": silla invalida") return false end
    local c, h, hrp = getChar()
    if not hrp then return false end
    local d = (seat.Position - hrp.Position).Magnitude
    if d > K.proxActionDist then
        log(string.format("%s: estas a %.0f (max %.0f)", label, d, K.proxActionDist))
        return false
    end
    for i = 1, 3 do
        rawTP(seat.Position + Vector3.new(0, 2, 0))
        if forceSit(seat) then
            log(label .. " OK")
            return true
        end
        log(label .. " reintento " .. i)
        task.wait(0.12)
    end
    log(label .. " FALLO")
    return false
end
local function grabSeat(car)
    local seat = findSeat(car)
    if not seat then return false end
    rawTP(seat.Position + Vector3.new(0, 2, 0))
    return forceSit(seat)
end
local function bringToAnchor(car, anchor)
    if not grabSeat(car) then log("no se pudo montar") return false end
    local t0 = os.clock()
    while os.clock() - t0 < 4 do
        task.wait(0.1)
        local _, _, hrp = getChar()
        local r = carRoot(car)
        if hrp and r and (r.Position - hrp.Position).Magnitude < 30 then
            log(string.format("anclaje dist=%.0f", (hrp.Position - anchor).Magnitude))
            return true
        end
    end
    local _, _, hrp = getChar()
    local r = carRoot(car)
    return hrp ~= nil and r ~= nil and (r.Position - hrp.Position).Magnitude < 30
end
local function unsit()
    local _, h = getChar()
    if h then
        pcall(function() h.Sit = false end)
        pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
    for _ = 1, 25 do
        RunService.Heartbeat:Wait()
        local _, hh = getChar()
        if not (hh and hh.Sit) then return true end
        pcall(function() hh.Sit = false end)
    end
    return false
end

-- Eje recto
local function straightAxis(car)
    local r = carRoot(car)
    if not r then return nil end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {car, LP.Character}
    rp.RespectCanCollide = true
    local origin = r.Position + Vector3.new(0, 3, 0)
    local function clearOf(dir)
        local hit = workspace:Raycast(origin, dir * K.straightLen, rp)
        return hit and (hit.Position - origin).Magnitude or K.straightLen
    end
    local base = r.CFrame.LookVector
    base = Vector3.new(base.X, 0, base.Z)
    if base.Magnitude < 0.05 then base = Vector3.new(0, 0, 1) end
    base = base.Unit
    local bestDir, bestClear = nil, -1
    for i = 0, 3 do
        local d = CFrame.Angles(0, math.rad(90 * i), 0) * base
        d = Vector3.new(d.X, 0, d.Z).Unit
        local c = math.min(clearOf(d), clearOf(-d))
        if c > bestClear then bestDir, bestClear = d, c end
    end
    if not bestDir or bestClear < K.straightMin then return nil end
    local yaw = math.atan2(-bestDir.X, -bestDir.Z)
    pcall(function() car:PivotTo(CFrame.new(r.Position) * CFrame.Angles(0, yaw, 0)) end)
    local r2 = carRoot(car)
    if r2 then
        r2.AssemblyLinearVelocity = Vector3.zero
        r2.AssemblyAngularVelocity = Vector3.zero
    end
    return {dir = bestDir, clear = bestClear}
end

-- Daño adaptativo hasta fuego
local function crashToFire(car, anchor, axisDir)
    local _, h = getChar()
    if not seated(h, findSeat(car)) then
        if not grabSeat(car) then log("DANO: no soy conductor") return false end
    end
    local maxHP = math.max(K.carMaxHP, health(car) or 0)
    local target = maxHP * K.firePercent / 100
    local speed = K.crashSpeedMin
    local dir = axisDir
    log(string.format("DANO hasta <= %.0f (15%% de %.0f) · v %.0f", target, maxHP, speed))
    for cyc = 1, K.crashMaxCycles do
        if cancelSeq then log("DANO: cancelado") return false end
        local hpBefore = health(car)
        if hpBefore and hpBefore <= target then log("DANO: FUEGO hp=" .. hpBefore) return true end
        local r = carRoot(car)
        if not r or not car.Parent then break end
        local _, hh = getChar()
        if not seated(hh, findSeat(car)) then grabSeat(car) end
        if (r.Position - anchor).Magnitude > K.driftLimit then
            log("DANO: deriva " .. string.format("%.0f", (r.Position - anchor).Magnitude) .. " -> reanclar")
            if not bringToAnchor(car, anchor) then break end
            local ax = straightAxis(car)
            if ax then dir = ax.dir end
            r = carRoot(car)
            if not r then break end
        end
        if not dir then
            dir = r.CFrame.LookVector
            dir = Vector3.new(dir.X, 0, dir.Z)
            if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, 1) else dir = dir.Unit end
        end
        for _, sign in ipairs({1, -1}) do
            local v = dir * (speed * sign)
            for _ = 1, 3 do
                r.AssemblyLinearVelocity = v
                RunService.Heartbeat:Wait()
            end
            task.wait(K.crashTime)
            r.AssemblyLinearVelocity = Vector3.zero
            task.wait(K.crashPause)
            local hpNow = health(car)
            if hpNow and hpNow <= target then log("DANO: FUEGO hp=" .. hpNow) return true end
            if cancelSeq then return false end
        end
        local hpAfter = health(car)
        local drop = (hpBefore or 0) - (hpAfter or 0)
        if drop <= 0 then
            local old = speed
            speed = math.min(speed + K.crashStep, K.crashSpeedMax)
            if speed ~= old then log(string.format("DANO: sin perdida -> v %.0f", speed)) end
        elseif hpAfter and (hpAfter - target) < drop then
            local old = speed
            speed = math.max(speed * 0.5, K.crashSpeedMin)
            if speed ~= old then
                log(string.format("DANO: cerca del 15%% (hp %d, golpe %d) -> v %.0f", hpAfter, drop, speed))
            end
        end
        if cyc % 4 == 0 then
            log(string.format("DANO ciclo %d hp=%s v=%.0f", cyc, tostring(health(car)), speed))
        end
    end
    return false
end

-- TP verificado
local function mustFallTP(dest, tag, tries)
    for i = 1, tries or 3 do
        if runTP(function() return dest end, tag) then
            local _, _, hrp = getChar()
            if hrp and (hrp.Position - dest).Magnitude <= CFG.successDist * 1.5 then
                log("fallTP " .. tag .. " verificado")
                return true
            end
        end
        log("fallTP " .. tag .. " reintento " .. i)
        task.wait(K.bombWait)
    end
    return false
end
local function mustFallTPTo(getPos, tag, tries)
    for i = 1, tries or 3 do
        local p = getPos()
        if not p then log("fallTP " .. tag .. ": sin destino") return false end
        if runTP(getPos, tag) then
            local _, _, hrp = getChar()
            local p2 = getPos() or p
            if hrp and (hrp.Position - p2).Magnitude <= CFG.successDist * 1.5 then
                log("fallTP " .. tag .. " verificado")
                return true
            end
        end
        log("fallTP " .. tag .. " reintento " .. i)
        task.wait(K.bombWait)
    end
    return false
end

-- Bomba
local pickMode = "near"
local manualCar = nil

local function scanCars(range, needNoDriver)
    local out = {}
    local _, _, hrp = getChar()
    if not hrp then return out end
    for _, c in ipairs(listCars()) do
        local s = findSeat(c)
        local r = carRoot(c)
        if s and r and c.Parent and (not needNoDriver or noDriver(c)) then
            local d = (r.Position - hrp.Position).Magnitude
            if d <= range then
                out[#out + 1] = {car = c, seat = s, pos = s.Position, dist = d, noDriver = noDriver(c)}
            end
        end
    end
    table.sort(out, function(a, b)
        if a.noDriver ~= b.noDriver then return a.noDriver end
        return a.dist < b.dist
    end)
    return out
end

local function bomba()
    if busy then log("BOMBA: ya hay una secuencia") return end
    if not ready() then return end
    if not selected or not selected.Parent then log("BOMBA: elige victima") return end
    local vp0 = victimPos()
    if not vp0 then log("BOMBA: victima sin posicion") return end

    local forced = nil
    if pickMode == "sitting" then
        forced = carOfSeat()
        if not forced then log("BOMBA: no estas en un carro") return end
        log("modo SENTADO -> " .. forced.Name)
    elseif pickMode == "manual" then
        if manualCar and manualCar.Parent and findSeat(manualCar) then
            forced = manualCar
            log("modo ELEGIR -> " .. forced.Name)
        else
            log("modo ELEGIR sin carro valido -> cercano")
        end
    end

    busy, cancelSeq = true, false
    log("=== BOMBA: " .. selected.Name .. " ===")

    if not unsit() then log("BOMBA: no logre bajarme") busy = false return end
    log("1/9 fall TP zona segura")
    if not mustFallTP(SAFE_POS, "zona segura") then
        log("BOMBA: no logre el TP a zona segura")
        busy = false return
    end
    task.wait(K.bombWait)

    local tgt
    if forced then
        local r = carRoot(forced)
        local _, _, hrp = getChar()
        if not r or not hrp then log("BOMBA: carro sin raiz") busy = false return end
        tgt = {car = forced, seat = findSeat(forced), pos = r.Position,
            dist = (r.Position - hrp.Position).Magnitude, noDriver = noDriver(forced)}
        if not tgt.seat then log("BOMBA: carro sin asiento") busy = false return end
        log(string.format("2/9 objetivo fijado %s · %.0fm", forced.Name, tgt.dist))
    else
        local list = scanCars(K.scanRange, true)
        if #list == 0 then
            log("2/9 sin carros libres -> uso cualquiera")
            list = scanCars(K.scanRange, false)
        end
        log(string.format("2/9 carros detectados: %d", #list))
        if #list == 0 then log("BOMBA: no hay carros") busy = false return end
        tgt = list[1]
        log(string.format("objetivo %s · %.0fm · sin conductor=%s", tgt.car.Name, tgt.dist, tostring(tgt.noDriver)))
        log(string.format("coords anotadas %.0f,%.0f,%.0f", tgt.pos.X, tgt.pos.Y, tgt.pos.Z))
    end

    local _, _, hrpNow = getChar()
    if not hrpNow or (hrpNow.Position - SAFE_POS).Magnitude > CFG.successDist * 2 then
        log("3/9 anclaje perdido -> repito fall TP")
        if not mustFallTP(SAFE_POS, "zona segura") then
            log("BOMBA: anclaje imposible")
            busy = false return
        end
        task.wait(K.bombWait)
    else
        log("3/9 anclaje OK")
    end

    log("4/9 TP crudo al carro + Sit")
    if not bringToAnchor(tgt.car, SAFE_POS) then
        log("BOMBA: no agarre el carro")
        busy = false return
    end
    log(string.format("4/9 pausa %.1fs para que asiente", K.afterAnchorWait))
    task.wait(K.afterAnchorWait)

    log("5/9 enderezando")
    local axis = straightAxis(tgt.car)
    if axis then
        log(string.format("5/9 eje recto con %.0f studs de hueco", axis.clear))
    else
        log("5/9 sin eje claro, uso la orientacion actual")
    end
    task.wait(0.25)

    log("6/9 choque")
    if not crashToFire(tgt.car, SAFE_POS, axis and axis.dir or nil) then
        log("BOMBA: no llego al 15%")
        busy = false return
    end

    log("7/9 bajando")
    if not unsit() and not unsit() then
        log("BOMBA: sigo dentro, aborto")
        busy = false return
    end
    task.wait(0.35)

    log("8/9 fall TP victima")
    local vp = victimPos() or vp0
    if not mustFallTPTo(function() return victimPos() or vp end, "victima") then
        log("BOMBA: no llegue a la victima")
        busy = false return
    end
    log(string.format("8/9 pausa %.1fs antes de traer el carro", K.afterVictimWait))
    task.wait(K.afterVictimWait)

    log("9/9 TP crudo al carro + Sit")
    if not bringToAnchor(tgt.car, victimPos() or vp) then
        log("BOMBA: el carro no llego")
        busy = false return
    end

    task.wait(0.5)
    local _, hf, hrf = getChar()
    local rf = carRoot(tgt.car)
    local dFin = (hf and rf) and (hf.Position - rf.Position).Magnitude or math.huge
    local okSit = seated(hf, findSeat(tgt.car))
    log(string.format("fin sentado=%s dist=%.0f", tostring(okSit), dFin))
    if okSit and dFin < 40 then
        log("BOMBA ENTREGADA")
        setStatus("Bomba entregada", "ok")
    else
        log("BOMBA: entrega dudosa")
        setStatus("Bomba dudosa", "bad")
    end
    busy = false
end

-- Robar / guardar
local stealSel = nil
local function robCar(car)
    if busy then return end
    if not ready() then return end
    car = car or stealSel or nearestCar(K.stealRadius, true)
    if not car or not car.Parent then log("ROBAR: sin carro libre") return end
    if not noDriver(car) then log("ROBAR: " .. car.Name .. " tiene conductor") return end
    local _, _, hrp = getChar()
    if not hrp then return end
    busy = true
    local anchor = hrp.Position
    log("ROBAR " .. car.Name)
    local ok = bringToAnchor(car, anchor)
    log("ROBAR " .. car.Name .. " = " .. tostring(ok))
    busy = false
end
local function shopCar(car)
    if busy then return end
    if not ready() then return end
    car = car or carOfSeat() or nearestCar(60, false)
    if not car or not car.Parent then log("TIENDA: sin carro") return end
    busy = true
    log("TIENDA " .. car.Name .. " · montando primero")
    local seatedOk = seated(select(2, getChar()), findSeat(car)) or grabSeat(car)
    if not seatedOk then
        log("TIENDA: no logre montar")
        busy = false return
    end
    task.wait(0.45)
    for i = 1, 3 do
        interact(Instance.new("Seat"), "V")
        log("TIENDA: V enviado " .. i)
        task.wait(0.45)
    end
    task.wait(0.3)
    log("TIENDA: bajando")
    unsit()
    log("TIENDA " .. car.Name .. " terminado")
    busy = false
end

local function damageCar()
    if busy then return end
    if not ready() then return end
    local c = carOfSeat() or nearestCar(600, false)
    if not c then log("DANO: sin carro") return end
    local _, _, hrp = getChar()
    if not hrp then return end
    local axis = straightAxis(c)
    crashToFire(c, hrp.Position, axis and axis.dir or nil)
end
local function launch(car, targetPos)
    if busy or not car then return end
    if not ready() then return end
    local c, h = getChar()
    if not h then return end
    if not seated(h, findSeat(car)) and not grabSeat(car) then log("LANZAR: no monte") return end
    local r = carRoot(car)
    if not r then return end
    car:PivotTo(CFrame.new(r.Position + Vector3.new(0, K.liftHeight, 0)))
    r = carRoot(car)
    task.wait(0.15)
    local dir
    if targetPos then
        local v = targetPos - r.Position
        dir = Vector3.new(v.X, v.Y + 10, v.Z).Unit
    else
        dir = workspace.CurrentCamera.CFrame.LookVector
    end
    r.AssemblyLinearVelocity = dir * K.launchSpeed
    task.wait(0.12)
    pcall(function() h.Sit = false end)
    local _, _, hrp = getChar()
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    r.AssemblyLinearVelocity = dir * K.launchSpeed
    log("LANZADO " .. car.Name)
end
local function escape()
    if busy then return end
    if not ready() then return end
    local c, h, hrp = getChar()
    if not hrp then return end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {c}
    rp.RespectCanCollide = true
    local hit = workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, 100, 0), rp)
    if not hit then log("ESCAPE: no hay techo") return end
    local near = {}
    for _, car in ipairs(listCars()) do
        local r = carRoot(car)
        if r then
            local d = (r.Position - hrp.Position).Magnitude
            if d <= K.escapeCarDist then near[#near + 1] = {car = car, d = d} end
        end
    end
    table.sort(near, function(a, b) return a.d < b.d end)
    if #near == 0 then log("ESCAPE: sin carro cerca") return end
    busy = true
    for i = 1, math.min(3, #near) do
        local car = near[i].car
        local ps = passSeats(car)[1] or findSeat(car)
        if ps then
            rawTP(ps.Position + Vector3.new(0, 2, 0))
            if forceSit(ps) then
                log("ESCAPE sentado en " .. car.Name)
                task.wait(0.25)
                local _, h2 = getChar()
                if h2 then
                    pcall(function() h2.Sit = false end)
                    pcall(function() h2:ChangeState(Enum.HumanoidStateType.Jumping) end)
                end
                log("ESCAPE ok")
                busy = false
                return
            end
            log("ESCAPE fallo carro " .. i)
        end
    end
    log("ESCAPE: ningun carro acepto")
    busy = false
end

-- ====================== UI CAOS GLASS =======================
local CW, CH2 = 300, 418
local cRoot, cPanel, carList, stealList
local cxOrb = new("TextButton", {
    Size = UDim2.fromOffset(46, 46), Position = UDim2.new(1, -54, 0.32, 54),
    BackgroundColor3 = C.orange, BackgroundTransparency = 0.1,
    Text = "CX", TextColor3 = C.void,
    TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 40,
}, gui)
corner(cxOrb, 23)
stroke(cxOrb, C.void, 2, 0.3)

local function clampCaos(x, y)
    local vp = viewport()
    local w, h = cRoot.AbsoluteSize.X, cRoot.AbsoluteSize.Y
    return math.clamp(x, 2, math.max(2, vp.X - w - 2)), math.clamp(y, 2, math.max(2, vp.Y - h - 2))
end
local function clampCxOrb(x, y)
    local vp = viewport()
    return math.clamp(x, 4, vp.X - 50), math.clamp(y, 4, vp.Y - 50)
end

cRoot = new("Frame", {
    Size = UDim2.fromOffset(CW, CH2), Position = UDim2.fromOffset(12, 60),
    BackgroundTransparency = 1, Visible = false, ZIndex = 2,
}, gui)
glassShadow(cRoot, CW, CH2, 4)
cPanel = new("Frame", {
    Size = UDim2.fromOffset(CW, CH2), BackgroundColor3 = C.glass,
    BackgroundTransparency = 0.12, Active = true, ZIndex = 3,
}, cRoot)
corner(cPanel, 16)
animatedGlassStroke(cPanel, 1.5)
addSheen(cPanel, CW, CH2)
cScale = new("UIScale", {Scale = CFG.uiScale}, cPanel)

local cHead = new("Frame", {
    Size = UDim2.fromOffset(CW, 30), BackgroundColor3 = C.raise, BackgroundTransparency = 0.08,
    Active = true, ZIndex = 6,
}, cPanel)
corner(cHead, 14)
grad(cHead, C.raise, C.surface, 0)
lbl(cHead, "CAOS KIT", 10, 0, 120, 30, 13, C.orange, Enum.Font.GothamBold, 7)
btn(cHead, "STOP", 232, 4, 34, 22, C.track, C.red, 9, 8, function()
    cancelSeq = true
    cancel = true
    log("STOP solicitado")
end)
btn(cHead, "X", 270, 4, 24, 22, C.track, C.muted, 10, 8, function()
    cRoot.Visible = false
end)

local vChip = new("Frame", {
    Size = UDim2.fromOffset(284, 22), Position = UDim2.fromOffset(8, 34),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.18, ZIndex = 5,
}, cPanel)
corner(vChip, 7)
local vLbl = lbl(vChip, "victima: ninguna", 10, 0, 240, 22, 11, C.amber, Enum.Font.GothamBold, 6)
btn(vChip, "x", 256, 2, 24, 18, C.track, C.muted, 10, 7, function()
    selected = nil
    vLbl.Text = "victima: ninguna"
    targetLbl.Text = "Objetivo: ninguno"
    refreshPlayers()
end)

refreshVic = function()
    if selected and selected.Parent then
        vLbl.Text = "victima: " .. selected.Name
    else
        vLbl.Text = "victima: ninguna"
    end
end

local cPages, cTabBtns = {}, {}
local cTab = "rob"
local function showC(which)
    cTab = which
    for k, p in pairs(cPages) do p.Visible = (k == which) end
    for k, b in pairs(cTabBtns) do
        local on = (k == which)
        recolor(b, on and C.orange or C.track)
        b.TextColor3 = on and C.void or C.muted
    end
    if which == "rob" then refreshSteal() end
    if which == "bomba" then refreshCars() end
end
cTabBtns.rob = btn(cPanel, "ROBAR", 8, 60, 92, 24, C.orange, C.void, 11, 6, function() showC("rob") end)
cTabBtns.car = btn(cPanel, "CARRO", 104, 60, 92, 24, C.track, C.muted, 11, 6, function() showC("car") end)
cTabBtns.bomba = btn(cPanel, "BOMBA", 200, 60, 92, 24, C.track, C.muted, 11, 6, function() showC("bomba") end)

local function mkPage()
    return new("Frame", {
        Size = UDim2.fromOffset(284, 232), Position = UDim2.fromOffset(8, 88),
        BackgroundTransparency = 1, Visible = false, ZIndex = 5,
    }, cPanel)
end
cPages.rob = mkPage()
cPages.car = mkPage()
cPages.bomba = mkPage()

-- Página ROBAR
lbl(cPages.rob, "carros sin conductor", 0, 0, 284, 14, 9, C.muted, Enum.Font.GothamBold, 5)
stealList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(284, 148), Position = UDim2.fromOffset(0, 16),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.15, BorderSizePixel = 0, ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.orange, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
}, cPages.rob)
corner(stealList, 7)
btn(cPages.rob, "ROBAR EL ELEGIDO", 0, 168, 284, 32, C.orange, C.void, 12, 6, function()
    robCar(stealSel)
end)
lbl(cPages.rob, "filtra solo carros con la silla de manejo vacia", 0, 204, 284, 24, 9, C.muted, Enum.Font.Gotham, 5)

-- Página CARRO
btn(cPages.car, "DANO CHOQUE", 0, 0, 284, 30, C.amber, C.void, 11, 6, damageCar)
btn(cPages.car, "LANZAR (MIRA)", 0, 34, 138, 26, C.violet, C.text, 10, 6, function()
    launch(nearestCar(600, false), nil)
end)
btn(cPages.car, "LANZAR (VICTIMA)", 146, 34, 138, 26, C.violet, C.text, 10, 6, function()
    launch(nearestCar(600, false), victimPos())
end)
btn(cPages.car, "ESCAPE CERRADO", 0, 64, 138, 26, C.red, C.text, 10, 6, escape)
btn(cPages.car, "GUARDAR (V)", 146, 64, 138, 26, C.green, C.void, 10, 6, function()
    shopCar(carOfSeat() or nearestCar(60, false))
end)
btn(cPages.car, "CAR SPEED (HUB)", 0, 94, 284, 28, C.blue, C.text, 11, 6, function()
    log("cargando car hub...")
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Universal-car-hub-v610-238010"))()
    end)
    log(ok and "car hub cargado" or ("car hub fallo: " .. tostring(err)))
end)
lbl(cPages.car, "GUARDAR monta primero y luego manda V", 0, 126, 284, 14, 9, C.muted, Enum.Font.Gotham, 5)
lbl(cPages.car, "ESCAPE prueba los 3 carros mas cercanos", 0, 140, 284, 14, 9, C.muted, Enum.Font.Gotham, 5)
lbl(cPages.car, "DANO endereza el carro antes de golpear", 0, 154, 284, 14, 9, C.muted, Enum.Font.Gotham, 5)

-- Página BOMBA
local modeBtns = {}
local function setMode(m)
    pickMode = m
    for k, b in pairs(modeBtns) do
        local on = (k == m)
        recolor(b, on and C.orange or C.track)
        b.TextColor3 = on and C.void or C.muted
    end
    log("modo objetivo: " .. m)
end
modeBtns.near = btn(cPages.bomba, "CERCA", 0, 0, 90, 24, C.orange, C.void, 10, 6, function() setMode("near") end)
modeBtns.sitting = btn(cPages.bomba, "SENTADO", 97, 0, 90, 24, C.track, C.muted, 10, 6, function() setMode("sitting") end)
modeBtns.manual = btn(cPages.bomba, "ELEGIR", 194, 0, 90, 24, C.track, C.muted, 10, 6, function() setMode("manual") end)
carList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(284, 110), Position = UDim2.fromOffset(0, 28),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.15, BorderSizePixel = 0, ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.amber, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
}, cPages.bomba)
corner(carList, 7)
btn(cPages.bomba, "BOMBA COMPLETA", 0, 142, 284, 32, C.red, C.text, 12, 6, bomba)
lbl(cPages.bomba, "CERCA usa el carro libre mas proximo", 0, 178, 284, 14, 9, C.muted, Enum.Font.Gotham, 5)
lbl(cPages.bomba, "SENTADO usa el carro en el que estas", 0, 192, 284, 14, 9, C.muted, Enum.Font.Gotham, 5)
lbl(cPages.bomba, "ELEGIR usa el carro que marques abajo", 0, 206, 284, 14, 9, C.muted, Enum.Font.Gotham, 5)

refreshSteal = function()
    for _, ch in ipairs(stealList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local _, _, hrp = getChar()
    local rows = {}
    if hrp then
        for _, c in ipairs(listCars()) do
            local r = carRoot(c)
            if r and noDriver(c) then
                local d = (r.Position - hrp.Position).Magnitude
                if d <= K.stealRadius then rows[#rows + 1] = {car = c, d = d} end
            end
        end
        table.sort(rows, function(a, b) return a.d < b.d end)
    end
    if #rows == 0 then
        local hint = lbl(stealList, "Sin carros libres en " .. K.stealRadius .. " studs", 8, 14, 250, 20, 10, C.muted, Enum.Font.Gotham, 6)
        hint.Name = "Hint"
    end
    local y = 3
    for i = 1, math.min(#rows, 30) do
        local e = rows[i]
        local isSel = (stealSel == e.car)
        local tag = hasPassenger(e.car) and " · pas" or ""
        local b = new("TextButton", {
            Size = UDim2.fromOffset(272, 22), Position = UDim2.fromOffset(4, y),
            BackgroundColor3 = isSel and C.orange or C.raise,
            BackgroundTransparency = isSel and 0.05 or 0.25,
            Text = string.format("%s  ·  %.0f%s", e.car.Name, e.d, tag),
            TextColor3 = isSel and C.void or C.text,
            TextSize = 10, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false, ZIndex = 6,
        }, stealList)
        corner(b, 5)
        pad(b, 8, 8, 0, 0)
        bind(b.MouseButton1Click, function()
            stealSel = e.car
            refreshSteal()
            log("elegido " .. e.car.Name)
        end)
        y = y + 25
    end
    stealList.CanvasSize = UDim2.fromOffset(0, math.max(y + 4, 10))
end

refreshCars = function()
    for _, ch in ipairs(carList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local _, _, hrp = getChar()
    local rows = {}
    if hrp then
        for _, c in ipairs(listCars()) do
            local r = carRoot(c)
            if r then
                local d = (r.Position - hrp.Position).Magnitude
                if d <= 1200 then rows[#rows + 1] = {car = c, d = d} end
            end
        end
        table.sort(rows, function(a, b) return a.d < b.d end)
    end
    if #rows == 0 then
        local hint = lbl(carList, "Sin carros en 1200 studs", 8, 14, 250, 20, 10, C.muted, Enum.Font.Gotham, 6)
        hint.Name = "Hint"
    end
    local y = 3
    for i = 1, math.min(#rows, 24) do
        local e = rows[i]
        local isSel = (manualCar == e.car)
        local b = new("TextButton", {
            Size = UDim2.fromOffset(272, 21), Position = UDim2.fromOffset(4, y),
            BackgroundColor3 = isSel and C.amber or C.raise,
            BackgroundTransparency = isSel and 0.05 or 0.25,
            Text = string.format("%s  ·  %.0f%s", e.car.Name, e.d, noDriver(e.car) and " · libre" or ""),
            TextColor3 = isSel and C.void or C.text,
            TextSize = 10, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false, ZIndex = 6,
        }, carList)
        corner(b, 5)
        pad(b, 8, 8, 0, 0)
        bind(b.MouseButton1Click, function()
            manualCar = e.car
            setMode("manual")
            refreshCars()
        end)
        y = y + 24
    end
    carList.CanvasSize = UDim2.fromOffset(0, math.max(y + 3, 10))
end

logBox = new("TextBox", {
    Size = UDim2.fromOffset(284, 82), Position = UDim2.fromOffset(8, 326),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.15,
    TextColor3 = C.text, TextSize = 9, Font = Enum.Font.Code,
    TextWrapped = true, MultiLine = true, TextEditable = false, ClearTextOnFocus = false,
    Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5,
}, cPanel)
corner(logBox, 6)

-- Panel de proximidad (glass)
local prox = new("Frame", {
    Size = UDim2.fromOffset(240, 104), Position = UDim2.new(0.5, -120, 1, -116),
    BackgroundColor3 = C.glass, BackgroundTransparency = 0.12, Visible = false, ZIndex = 30,
}, gui)
corner(prox, 14)
animatedGlassStroke(prox, 1.4)
local proxName = lbl(prox, "", 10, 6, 220, 16, 12, C.text, Enum.Font.GothamBold, 31)

local proxCar, proxHL = nil, nil
local function setHighlight(car)
    if proxHL then proxHL:Destroy() proxHL = nil end
    if car then
        proxHL = Instance.new("Highlight")
        proxHL.Name = "CaosHighlight"
        proxHL.Adornee = car
        proxHL.FillColor = C.orange
        proxHL.FillTransparency = 0.62
        proxHL.OutlineColor = C.orange
        proxHL.OutlineTransparency = 0
        proxHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        proxHL.Parent = gui
    end
end

btn(prox, "SUBIR", 10, 34, 105, 26, C.green, C.void, 10, 31, function()
    if not proxCar then return end
    mountSeat(findSeat(proxCar), "SUBIR")
end)
btn(prox, "VIAJERO", 125, 34, 105, 26, C.cyan, C.void, 10, 31, function()
    if not proxCar then return end
    local ps = passSeats(proxCar)[1]
    if not ps then log("sin PassengerSeat") return end
    mountSeat(ps, "VIAJERO")
end)

local blockState = {}
local blockBtn
blockBtn = btn(prox, "BLOQUEAR", 10, 64, 105, 26, C.amber, C.void, 10, 31, function()
    if not proxCar then return end
    local ps = passSeats(proxCar)[1]
    if not ps then log("sin PassengerSeat") return end
    interact(ps, "F")
    blockState[proxCar] = not blockState[proxCar]
    blockBtn.Text = blockState[proxCar] and "DESBLOQ." or "BLOQUEAR"
    log("F -> " .. proxCar.Name .. " estado=" .. tostring(blockState[proxCar]))
end)
btn(prox, "GUARDAR", 125, 64, 105, 26, C.violet, C.text, 10, 31, function()
    if not proxCar then return end
    shopCar(proxCar)
end)

-- ===== RESET AL MORIR =====
local function resetState()
    running, cancel = false, false
    busy, cancelSeq = false, false
    pointer = nil
    hold = nil
    tele = {}
    proxCar = nil
    stealSel = nil
    if proxHL then proxHL:Destroy() proxHL = nil end
    if prox then prox.Visible = false end
    if stopBtn then stopBtn.Visible = false end
    if orbLbl then orbLbl.Text = "TP" end
    if progFill then progFill.Size = UDim2.new(0, 0, 1, 0) end
    if timeLbl then timeLbl.Text = "0.0s" end
    if metaLbl then metaLbl.Text = string.format("int 0/%d  ·  ult --  ·  mejor --", CFG.attempts) end
    setStatus("Reaparecido · listo", "idle")
    task.defer(function()
        if not alive() then return end
        refreshPlayers()
        if refreshVic then refreshVic() end
        refreshPlaces()
        refreshCars()
        refreshSteal()
    end)
end

-- Arrastres
attachDrag(cHead, cRoot, {kind = "caos", clampFn = clampCaos, onDrop = function() end})
attachDrag(cxOrb, cxOrb, {
    kind = "cxorb", clampFn = clampCxOrb,
    onTap = function() cRoot.Visible = not cRoot.Visible end,
})

-- ===== BUCLE CAOS =====
local accProx, accCars = 0, 0
bind(RunService.Heartbeat, function(dt)
    if not alive() then return end
    accProx += dt
    if accProx >= K.proxRefresh then
        accProx = 0
        local _, h, hrp = getChar()
        if not hrp then
            prox.Visible = false
            if proxCar then proxCar = nil setHighlight(nil) end
        else
            local car = nearestCar(K.proxDistance, false)
            if car ~= proxCar then
                proxCar = car
                setHighlight(car)
                if blockBtn then blockBtn.Text = (car and blockState[car]) and "DESBLOQ." or "BLOQUEAR" end
            end
            if not car then
                prox.Visible = false
            else
                local r = carRoot(car)
                proxName.Text = string.format("%s  ·  %.0fm", car.Name, r and (r.Position - hrp.Position).Magnitude or 0)
                local seat = h and h.SeatPart
                prox.Visible = not (h and h.Sit and seat and seat:IsDescendantOf(car))
            end
        end
    end
    if cRoot.Visible then
        accCars += dt
        if accCars >= K.carPickRefresh then
            accCars = 0
            if selected then vLbl.Text = "victima: " .. selected.Name else vLbl.Text = "victima: ninguna" end
            if cTab == "rob" then refreshSteal() elseif cTab == "bomba" then refreshCars() end
        end
    end
end)

-- ===== RESET AL MORIR (hook) =====
local function hookChar(char)
    local hum = char:WaitForChild("Humanoid", 8)
    if hum then
        bind(hum.Died, function()
            if not alive() then return end
            busy, cancelSeq = false, true
            cancel = true
            if prox then prox.Visible = false end
            if proxHL then proxHL:Destroy() proxHL = nil end
            proxCar = nil
            pointer = nil
            hold = nil
            setStatus("Moriste · esperando respawn", "bad")
        end)
    end
    task.wait(0.5)
    if alive() and resetState then resetState() end
end
bind(LP.CharacterAdded, hookChar)
if LP.Character then task.spawn(hookChar, LP.Character) end

return {
    log        = log,
    cRoot      = cRoot,
    vLbl       = vLbl,
    clampCaos  = clampCaos,
    CH2        = CH2,
}
end)()

-- Arrastres panel principal
attachDrag(header, root, {
    kind = "panel",
    clampFn = clampPanel,
    onMove = function() updatePeek() end,
    onDrop = function() snapPanel() end,
    onTap = function()
        if docked then undock() end
    end,
})
attachDrag(peekBtn, root, {
    kind = "peek",
    clampFn = clampPanel,
    onMove = function() updatePeek() end,
    onDrop = function() snapPanel() end,
    onTap = function() undock() end,
})
attachDrag(orb, orb, {
    kind = "orb",
    clampFn = function(x, y)
        local vp = viewport()
        return math.clamp(x, 4, vp.X - 50), math.clamp(y, 4, vp.Y - 50)
    end,
    onDrop = function() snapOrb() end,
    onTap = function()
        local vis = not root.Visible
        root.Visible = vis
        panel.Visible = vis
        if vis then
            updatePeek()
            if docked then undock() end
        end
        queueSave()
    end,
})

-- Eventos
bind(searchBox:GetPropertyChangedSignal("Text"), refreshPlayers)
bind(Players.PlayerAdded, function()
    task.wait(0.3)
    if alive() then refreshPlayers() if refreshVic then refreshVic() end end
end)
bind(Players.PlayerRemoving, function(pl)
    if selected == pl then
        selected = nil
        targetLbl.Text = "Objetivo: ninguno"
        CAOS.vLbl.Text = "victima: ninguna"
    end
    task.wait(0.3)
    if alive() then refreshPlayers() if refreshVic then refreshVic() end end
end)

local cam = workspace.CurrentCamera
if cam then
    bind(cam:GetPropertyChangedSignal("ViewportSize"), function()
        if not alive() then return end
        local x, y = clampPanel(root.AbsolutePosition.X, root.AbsolutePosition.Y)
        setPanelPos(x, y)
        clampOrb()
        updatePeek()
        local cx, cy = CAOS.clampCaos(CAOS.cRoot.AbsolutePosition.X, CAOS.cRoot.AbsolutePosition.Y)
        CAOS.cRoot.Position = UDim2.fromOffset(cx, cy)
    end)
end

-- ===== BUCLE PRINCIPAL (ANIMACIONES GLASS + UI) =====
THEME.accUI, THEME.accDist = 0, 0
bind(RunService.Heartbeat, function(dt)
    if not alive() then return end

    -- Anillo del orbe pulsante y gradientes de cristal rotando
    local t = os.clock()
    if orbRing then
        orbRing.Transparency = 0.18 + math.sin(t * 3) * 0.14
    end
    for _, g in ipairs(ANIM_GRADIENTS) do
        if g and g.Parent then
            g.Rotation = (t * 55) % 360
        end
    end

    -- Gotas de cristal cayendo
    if panel and panel.Visible then
        for _, d in ipairs(glassDrops) do
            if d.f and d.f.Parent then
                d.y += d.sp * dt
                if d.y > PH then d.y = -12 end
                d.f.Position = UDim2.fromOffset(d.x, math.floor(d.y))
            end
        end
    end

    if pointer and pointer.kind == "orb" and not pointer.moved and not pointer.lp then
        if os.clock() - pointer.t0 > 0.6 then
            pointer.lp = true
            docked = nil
            peekBtn.Visible = false
            root.Visible = true
            panel.Visible = true
            local vp = viewport()
            setPanelPos(12, math.clamp(60, 2, math.max(2, vp.Y - 60)))
            orb.Position = UDim2.new(1, -54, 0.32, 0)
            clampOrb()
            setStatus("Interfaz restaurada", "ok")
            queueSave()
        end
    end

    if hold and os.clock() >= hold.next then
        hold.next = os.clock() + hold.iv
        pcall(hold.fn)
    end
    if hold and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local touching = false
        for _, _ in ipairs(UIS:GetMouseButtonsPressed()) do touching = true end
        if not touching then hold = nil end
    end

    if root.Visible and panel.Visible then
        local boost = running and 2.6 or 1
        for _, s in ipairs(streaks) do
            s.y += s.sp * boost * dt
            if s.y > 36 then s.y = -14 end
            s.f.Position = UDim2.fromOffset(s.x, math.floor(s.y))
            s.f.BackgroundTransparency = running and 0.45 or 0.75
        end
    end

    THEME.accUI += dt
    if THEME.accUI >= 0.08 then
        THEME.accUI = 0
        if root.Visible then
            local el = running and (os.clock() - runT0) or 0
            timeLbl.Text = string.format("%.1fs", el)
            if running then
                metaLbl.Text = string.format("int %d/%d  ·  ult %s  ·  mejor %s",
                    runAttempt, CFG.attempts, fmtDist(lastDist), fmtDist(bestDist))
                progFill.Size = UDim2.new(math.clamp(runAttempt / math.max(1, CFG.attempts), 0, 1), 0, 1, 0)
                orbLbl.Text = tostring(runAttempt)
                orbDot.BackgroundColor3 = C.amber
            else
                orbLbl.Text = "TP"
                orbDot.BackgroundColor3 = (stateKind == "ok" and C.lime)
                    or (stateKind == "bad" and C.red) or C.cyan
            end
            if undoBuf and os.clock() < undoUntil then
                if nearBtn.Text ~= "DESHACER" then
                    nearBtn.Text = "DESHACER"
                    recolor(nearBtn, C.amber)
                    nearBtn.TextColor3 = C.void
                end
            elseif nearBtn.Text ~= "IR AL MAS CERCANO" then
                nearBtn.Text = "IR AL MAS CERCANO"
                recolor(nearBtn, C.blue)
                nearBtn.TextColor3 = C.text
                undoBuf = nil
            end
            if math.abs(root.AbsoluteSize.X - panel.AbsoluteSize.X) > 1 then
                root.Size = UDim2.fromOffset(panel.AbsoluteSize.X, panel.AbsoluteSize.Y)
            end
        end
    end

    THEME.accDist += dt
    if THEME.accDist >= 0.5 then
        THEME.accDist = 0
        if root.Visible and currentTab == "l" then
            local _, _, hrp = getChar()
            for _, r in ipairs(placeRows) do
                if r.info and r.info.Parent and r.entry then
                    local d = hrp and (hrp.Position - r.entry.pos).Magnitude or 0
                    r.info.Text = string.format("%.0f,%.0f,%.0f | %.0f",
                        r.entry.pos.X, r.entry.pos.Y, r.entry.pos.Z, d)
                end
            end
        end
        if selected and not selected.Parent then
            selected = nil
            targetLbl.Text = "Objetivo: ninguno"
            CAOS.vLbl.Text = "victima: ninguna"
            refreshPlayers()
            if refreshVic then refreshVic() end
        end
    end
end)

-- ===== INIT =====
local vp0 = viewport()
local fit = math.min((vp0.Y - 24) / PH, (vp0.X - 24) / PW)
if fit < 1 then
    CFG.uiScale = math.clamp(math.floor(fit * 20) / 20, 0.6, 1.4)
end
applyScale(CFG.uiScale)

local savedUI = _G.__FALLTP_UI
if type(savedUI) == "table" then
    if type(savedUI.tab) == "string" then currentTab = savedUI.tab end
    if tonumber(savedUI.px) and tonumber(savedUI.py) then
        setPanelPos(savedUI.px, savedUI.py)
    end
    if tonumber(savedUI.ox) and tonumber(savedUI.oy) then
        orb.Position = UDim2.fromOffset(savedUI.ox, savedUI.oy)
    end
end
CAOS.cRoot.Position = UDim2.fromOffset(12, math.max(60, vp0.Y - CAOS.CH2 - 20))
task.defer(function()
    task.wait(0.1)
    if not alive() then return end
    local x, y = clampPanel(root.AbsolutePosition.X, root.AbsolutePosition.Y)
    setPanelPos(x, y)
    clampOrb()
    updatePeek()
    local cx, cy = CAOS.clampCaos(CAOS.cRoot.AbsolutePosition.X, CAOS.cRoot.AbsolutePosition.Y)
    CAOS.cRoot.Position = UDim2.fromOffset(cx, cy)
end)

showTab(currentTab == "l" and "l" or currentTab == "a" and "a" or "p")
syncAll()
refreshPlayers()
refreshVic()
refreshPlaces()
refreshCars()
refreshSteal()
drawTele()
metaLbl.Text = string.format("int 0/%d  ·  ult --  ·  mejor --", CFG.attempts)
velChip.Text = "VEL LLEGADA: " .. string.format("%.0f", CFG.landVel)
CAOS.log("CAOS v5 · GLASS · reset al morir activo")
print("[FALL TP + CAOS v5 GLASS] listo")
