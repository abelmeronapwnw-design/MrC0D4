 ```lua
-- BRAILLE RENDER TEST - Delta
-- Prueba 8 formas de mostrar el texto y reporta cual sirve.
-- Source 100% ASCII. Patron generado en runtime (sin base64).
local Players = game:GetService("Players")
local pl = Players.LocalPlayer
local pg = pl:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("BRAILLE_TEST"); if old then old:Destroy() end

local report, probes, drawings = {}, {}, {}
local function R(s)
    s = tostring(s)
    report[#report + 1] = s
    print("[TEST] " .. s)
end

-- patron de prueba: dots aislados, bloque solido, checker, marco
local DOTS = {{0,0},{0,1},{0,2},{1,0},{1,1},{1,2},{0,3},{1,3}}
local ROWS = {}
do
    local a = {}
    for i = 0, 7 do a[#a + 1] = 2 ^ i end
    for i = 1, 6 do a[#a + 1] = 255 end
    ROWS[#ROWS + 1] = a
    local b = {}
    for i = 1, 14 do b[#b + 1] = (i % 2 == 1) and 170 or 85 end
    ROWS[#ROWS + 1] = b
    local c = {}
    for i = 1, 14 do c[#c + 1] = (i <= 3 or i >= 12) and 255 or 0 end
    ROWS[#ROWS + 1] = c
end

local function bcell(bits)
    local cp = 0x2800 + bits
    return string.char(0xE0 + math.floor(cp / 4096), 0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
end
local braille = ""
for i, row in ipairs(ROWS) do
    local s = ""
    for _, bits in ipairs(row) do s = s .. bcell(bits) end
    braille = braille .. s .. (i < #ROWS and "\n" or "")
end

local function toAscii()
    local out = {}
    for _, row in ipairs(ROWS) do
        for dy = 0, 3 do
            local line = ""
            for _, bits in ipairs(row) do
                for dx = 0, 1 do
                    local on = false
                    for i = 0, 7 do
                        local d = DOTS[i + 1]
                        if d[1] == dx and d[2] == dy then on = math.floor(bits / 2 ^ i) % 2 == 1 end
                    end
                    line = line .. (on and "#" or " ")
                end
            end
            out[#out + 1] = line
        end
    end
    return table.concat(out, "\n")
end

local function buildPixels(host, ps, col)
    local n = 0
    for ry, row in ipairs(ROWS) do
        for cx, bits in ipairs(row) do
            for i = 0, 7 do
                if math.floor(bits / 2 ^ i) % 2 == 1 then
                    local d = DOTS[i + 1]
                    local f = Instance.new("Frame")
                    f.BorderSizePixel = 0
                    f.BackgroundColor3 = col
                    f.Size = UDim2.fromOffset(ps, ps)
                    f.Position = UDim2.fromOffset(((cx - 1) * 2 + d[1]) * ps, ((ry - 1) * 4 + d[2]) * ps)
                    f.Parent = host
                    n = n + 1
                end
            end
        end
    end
    return n
end

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name = "BRAILLE_TEST"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 99999
sg.Parent = pg
local win = Instance.new("Frame")
win.Size = UDim2.fromOffset(400, 470)
win.Position = UDim2.new(0, 10, 0.5, -235)
win.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
win.BorderSizePixel = 0
win.Parent = sg
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)
local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 30); bar.BackgroundColor3 = Color3.fromRGB(26, 26, 40); bar.BorderSizePixel = 0; bar.Parent = win
local ti = Instance.new("TextLabel")
ti.Size = UDim2.new(1, -40, 1, 0); ti.Position = UDim2.fromOffset(10, 0); ti.BackgroundTransparency = 1
ti.Text = "BRAILLE RENDER TEST"; ti.TextColor3 = Color3.fromRGB(140, 170, 255)
ti.Font = Enum.Font.GothamBold; ti.TextSize = 13; ti.TextXAlignment = Enum.TextXAlignment.Left; ti.Parent = bar
local xb = Instance.new("TextButton")
xb.Size = UDim2.fromOffset(24, 22); xb.Position = UDim2.new(1, -28, 0, 4)
xb.BackgroundColor3 = Color3.fromRGB(60, 30, 40); xb.Text = "X"; xb.TextColor3 = Color3.new(1, 1, 1)
xb.Font = Enum.Font.GothamBold; xb.TextSize = 12; xb.BorderSizePixel = 0; xb.Parent = bar
Instance.new("UICorner", xb).CornerRadius = UDim.new(0, 6)

local sc = Instance.new("ScrollingFrame")
sc.Size = UDim2.new(1, -16, 1, -76); sc.Position = UDim2.fromOffset(8, 36)
sc.BackgroundColor3 = Color3.fromRGB(9, 9, 14); sc.BorderSizePixel = 0; sc.ScrollBarThickness = 5
sc.ScrollBarImageColor3 = Color3.fromRGB(124, 92, 255)
sc.AutomaticCanvasSize = Enum.AutomaticSize.Y; sc.CanvasSize = UDim2.new()
sc.ScrollingDirection = Enum.ScrollingDirection.Y; sc.Parent = win
Instance.new("UICorner", sc).CornerRadius = UDim.new(0, 8)
local lay = Instance.new("UIListLayout")
lay.Padding = UDim.new(0, 8); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Parent = sc
local pd = Instance.new("UIPadding")
pd.PaddingLeft = UDim.new(0, 8); pd.PaddingRight = UDim.new(0, 8); pd.PaddingTop = UDim.new(0, 8); pd.PaddingBottom = UDim.new(0, 8)
pd.Parent = sc

local order = 0
local function nextOrder() order = order + 1; return order end

local function note(txt, col)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 0); l.AutomaticSize = Enum.AutomaticSize.Y
    l.BackgroundTransparency = 1; l.Text = txt; l.TextColor3 = col or Color3.fromRGB(200, 205, 225)
    l.Font = Enum.Font.Code; l.TextSize = 11; l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true; l.LayoutOrder = nextOrder(); l.Parent = sc
    return l
end

local function card(title, builder)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, 0, 0, 0); c.AutomaticSize = Enum.AutomaticSize.Y
    c.BackgroundColor3 = Color3.fromRGB(20, 20, 30); c.BorderSizePixel = 0
    c.LayoutOrder = nextOrder(); c.Parent = sc
    Instance.new("UICorner", c).CornerRadius = UDim.new(0, 8)
    local cp = Instance.new("UIPadding")
    cp.PaddingLeft = UDim.new(0, 8); cp.PaddingRight = UDim.new(0, 8); cp.PaddingTop = UDim.new(0, 6); cp.PaddingBottom = UDim.new(0, 8)
    cp.Parent = c
    local cl = Instance.new("UIListLayout")
    cl.Padding = UDim.new(0, 4); cl.SortOrder = Enum.SortOrder.LayoutOrder; cl.Parent = c
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, 0, 0, 16); h.BackgroundTransparency = 1; h.Text = title
    h.TextColor3 = Color3.fromRGB(150, 180, 255); h.Font = Enum.Font.GothamBold; h.TextSize = 12
    h.TextXAlignment = Enum.TextXAlignment.Left; h.LayoutOrder = 1; h.Parent = c
    local area = Instance.new("Frame")
    area.Size = UDim2.new(1, 0, 0, 72); area.BackgroundColor3 = Color3.fromRGB(6, 6, 10)
    area.BorderSizePixel = 0; area.ClipsDescendants = true; area.LayoutOrder = 2; area.Parent = c
    Instance.new("UICorner", area).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("TextLabel")
    st.Size = UDim2.new(1, 0, 0, 0); st.AutomaticSize = Enum.AutomaticSize.Y
    st.BackgroundTransparency = 1; st.Text = "..."; st.TextColor3 = Color3.fromRGB(160, 165, 190)
    st.Font = Enum.Font.Code; st.TextSize = 10; st.TextXAlignment = Enum.TextXAlignment.Left
    st.TextWrapped = true; st.LayoutOrder = 3; st.Parent = c
    local ok, res = pcall(builder, area)
    if ok then
        st.Text = tostring(res)
        st.TextColor3 = Color3.fromRGB(90, 210, 140)
        R(title .. " -> " .. tostring(res))
    else
        st.Text = "FAIL: " .. tostring(res)
        st.TextColor3 = Color3.fromRGB(240, 100, 110)
        R(title .. " -> FAIL " .. tostring(res))
    end
    return area, st
end

R("=== ENTORNO ===")
R("utf8 lib: " .. tostring(utf8 ~= nil))
R("Drawing: " .. tostring(Drawing ~= nil))
R("setclipboard: " .. tostring(setclipboard ~= nil))
R("bytes braille: " .. #braille)
R("PlaceId: " .. game.PlaceId)

note("Mira cada tarjeta. La que SI se ve, esa es la que usamos.", Color3.fromRGB(240, 190, 80))
note("Copia el reporte abajo y pegalo.", Color3.fromRGB(160, 165, 190))

-- 1 TextLabel Code
card("1. TextLabel Font.Code + braille", function(area)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1)
    l.Text = braille; l.TextColor3 = Color3.fromRGB(210, 220, 255)
    l.Font = Enum.Font.Code; l.TextSize = 14; l.LineHeight = 1
    l.TextXAlignment = Enum.TextXAlignment.Left; l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextWrapped = false; l.Parent = area
    probes[#probes + 1] = {name = "1 Code", lbl = l}
    return "creado (esperando TextBounds)"
end)

-- 2 TextLabel RobotoMono
card("2. TextLabel RobotoMono + braille", function(area)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1)
    l.Text = braille; l.TextColor3 = Color3.fromRGB(210, 220, 255)
    l.Font = Enum.Font.RobotoMono; l.TextSize = 14; l.LineHeight = 1
    l.TextXAlignment = Enum.TextXAlignment.Left; l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextWrapped = false; l.Parent = area
    probes[#probes + 1] = {name = "2 RobotoMono", lbl = l}
    return "creado (esperando TextBounds)"
end)

-- 3 TextLabel Arial
card("3. TextLabel Arial + braille", function(area)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1)
    l.Text = braille; l.TextColor3 = Color3.fromRGB(210, 220, 255)
    l.Font = Enum.Font.Arial; l.TextSize = 14; l.LineHeight = 1
    l.TextXAlignment = Enum.TextXAlignment.Left; l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextWrapped = false; l.Parent = area
    probes[#probes + 1] = {name = "3 Arial", lbl = l}
    return "creado (esperando TextBounds)"
end)

-- 4 TextBox
card("4. TextBox MultiLine + braille", function(area)
    local b = Instance.new("TextBox")
    b.BackgroundTransparency = 1; b.Size = UDim2.fromScale(1, 1)
    b.Text = braille; b.TextColor3 = Color3.fromRGB(210, 220, 255)
    b.Font = Enum.Font.Code; b.TextSize = 14; b.MultiLine = true
    b.ClearTextOnFocus = false; b.TextEditable = false
    b.TextXAlignment = Enum.TextXAlignment.Left; b.TextYAlignment = Enum.TextYAlignment.Top
    b.TextWrapped = false; b.Parent = area
    probes[#probes + 1] = {name = "4 TextBox", lbl = b}
    return "creado (esperando TextBounds)"
end)

-- 5 Frames pixels
card("5. Frames como pixeles (bits braille)", function(area)
    local host = Instance.new("Frame")
    host.BackgroundTransparency = 1; host.Size = UDim2.fromScale(1, 1); host.Parent = area
    local n = buildPixels(host, 4, Color3.fromRGB(205, 214, 255))
    return n .. " frames creados"
end)

-- 6 ASCII puro
card("6. ASCII puro (# y espacio) Font.Code", function(area)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1)
    l.Text = toAscii(); l.TextColor3 = Color3.fromRGB(120, 255, 170)
    l.Font = Enum.Font.Code; l.TextSize = 8; l.LineHeight = 1
    l.TextXAlignment = Enum.TextXAlignment.Left; l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextWrapped = false; l.Parent = area
    probes[#probes + 1] = {name = "6 ASCII", lbl = l}
    return "creado (esperando TextBounds)"
end)

-- 7 Drawing Text
card("7. Drawing.new Text (esquina inferior derecha)", function(area)
    if not Drawing then return "Drawing NO disponible" end
    local t = Drawing.new("Text")
    t.Text = braille
    t.Size = 14
    t.Color = Color3.fromRGB(255, 220, 120)
    t.Position = Vector2.new(20, 520)
    t.Visible = true
    drawings[#drawings + 1] = t
    return "objeto creado, mira la pantalla (no la tarjeta)"
end)

-- 8 Drawing Square pixels
card("8. Drawing.new Square pixeles (esquina inf. der.)", function(area)
    if not Drawing then return "Drawing NO disponible" end
    local n = 0
    local ox, oy = 260, 520
    for ry, row in ipairs(ROWS) do
        for cx, bits in ipairs(row) do
            for i = 0, 7 do
                if math.floor(bits / 2 ^ i) % 2 == 1 then
                    local d = DOTS[i + 1]
                    local s = Drawing.new("Square")
                    s.Size = Vector2.new(3, 3)
                    s.Position = Vector2.new(ox + ((cx - 1) * 2 + d[1]) * 3, oy + ((ry - 1) * 4 + d[2]) * 3)
                    s.Color = Color3.fromRGB(120, 220, 255)
                    s.Filled = true
                    s.Thickness = 1
                    s.Visible = true
                    drawings[#drawings + 1] = s
                    n = n + 1
                end
            end
        end
    end
    return n .. " squares creados, mira la pantalla"
end)

-- barra inferior
local bottom = Instance.new("Frame")
bottom.Size = UDim2.new(1, -16, 0, 30); bottom.Position = UDim2.new(0, 8, 1, -38)
bottom.BackgroundTransparency = 1; bottom.Parent = win
local bl = Instance.new("UIGridLayout")
bl.CellSize = UDim2.new(0.5, -3, 1, 0); bl.CellPadding = UDim2.fromOffset(4, 0); bl.Parent = bottom
local copyB = Instance.new("TextButton")
copyB.BackgroundColor3 = Color3.fromRGB(50, 110, 220); copyB.Text = "COPIAR REPORTE"
copyB.TextColor3 = Color3.new(1, 1, 1); copyB.Font = Enum.Font.GothamBold; copyB.TextSize = 11
copyB.BorderSizePixel = 0; copyB.LayoutOrder = 1; copyB.Parent = bottom
Instance.new("UICorner", copyB).CornerRadius = UDim.new(0, 8)
local saveB = Instance.new("TextButton")
saveB.BackgroundColor3 = Color3.fromRGB(40, 140, 90); saveB.Text = "GUARDAR"
saveB.TextColor3 = Color3.new(1, 1, 1); saveB.Font = Enum.Font.GothamBold; saveB.TextSize = 11
saveB.BorderSizePixel = 0; saveB.LayoutOrder = 2; saveB.Parent = bottom
Instance.new("UICorner", saveB).CornerRadius = UDim.new(0, 8)

copyB.Activated:Connect(function()
    local txt = table.concat(report, "\n")
    if setclipboard then setclipboard(txt); copyB.Text = "OK " .. #report .. " lineas"
    else copyB.Text = "no setclipboard" end
end)
saveB.Activated:Connect(function()
    if writefile then writefile("BrailleTest.txt", table.concat(report, "\n")); saveB.Text = "OK file"
    else saveB.Text = "no writefile" end
end)

local function cleanup()
    for _, d in ipairs(drawings) do pcall(function() d:Remove() end) end
    drawings = {}
    sg:Destroy()
end
xb.Activated:Connect(cleanup)

-- medir TextBounds despues de que Roblox calcule el texto
task.spawn(function()
    task.wait(0.8)
    R("=== TEXTBOUNDS (0 = la fuente NO tiene el glifo) ===")
    for _, p in ipairs(probes) do
        local ok, tb = pcall(function() return p.lbl.TextBounds end)
        if ok then
            local verdict = (tb.X > 1 and tb.Y > 1) and "RENDERIZA" or "VACIO / SIN GLIFO"
            R(p.name .. ": " .. string.format("%.1f x %.1f", tb.X, tb.Y) .. " -> " .. verdict)
            local card2 = p.lbl.Parent and p.lbl.Parent.Parent
            if card2 then
                for _, ch in ipairs(card2:GetChildren()) do
                    if ch:IsA("TextLabel") and ch.Text:find("creado") then
                        ch.Text = string.format("%.1f x %.1f -> %s", tb.X, tb.Y, verdict)
                        ch.TextColor3 = (tb.X > 1 and tb.Y > 1) and Color3.fromRGB(90, 210, 140) or Color3.fromRGB(240, 100, 110)
                    end
                end
            end
        else
            R(p.name .. ": no se pudo medir")
        end
    end
    R("=== FIN. Pulsa COPIAR REPORTE ===")
    note("Reporte listo. Pulsa COPIAR REPORTE.", Color3.fromRGB(90, 210, 140))
end)
```
