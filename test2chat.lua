 local Players = game:GetService("Players")
local pl = Players.LocalPlayer
local pg = pl:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("BTEST")
if old then old:Destroy() end

local lines = {}
local function add(s)
    lines[#lines + 1] = tostring(s)
    print("[BTEST] " .. tostring(s))
end

local ROWS = {}
local r1 = {}
for i = 0, 7 do r1[#r1 + 1] = 2 ^ i end
for i = 1, 6 do r1[#r1 + 1] = 255 end
ROWS[1] = r1
local r2 = {}
for i = 1, 14 do
    if i % 2 == 1 then r2[#r2 + 1] = 170 else r2[#r2 + 1] = 85 end
end
ROWS[2] = r2
local r3 = {}
for i = 1, 14 do
    if i <= 3 or i >= 12 then r3[#r3 + 1] = 255 else r3[#r3 + 1] = 0 end
end
ROWS[3] = r3

local function cell(bits)
    local cp = 10240 + bits
    local b1 = 224 + math.floor(cp / 4096)
    local b2 = 128 + math.floor(cp / 64) % 64
    local b3 = 128 + cp % 64
    return string.char(b1, b2, b3)
end

local braille = ""
for i = 1, #ROWS do
    local row = ROWS[i]
    for j = 1, #row do braille = braille .. cell(row[j]) end
    if i < #ROWS then braille = braille .. "\n" end
end

local DX = {0, 0, 0, 1, 1, 1, 0, 1}
local DY = {0, 1, 2, 0, 1, 2, 3, 3}

local ascii = ""
for i = 1, #ROWS do
    local row = ROWS[i]
    for dy = 0, 3 do
        local s = ""
        for j = 1, #row do
            for dx = 0, 1 do
                local on = false
                for b = 0, 7 do
                    if DX[b + 1] == dx and DY[b + 1] == dy then
                        if math.floor(row[j] / (2 ^ b)) % 2 == 1 then on = true end
                    end
                end
                if on then s = s .. "#" else s = s .. " " end
            end
        end
        ascii = ascii .. s .. "\n"
    end
end

local sg = Instance.new("ScreenGui", pg)
sg.Name = "BTEST"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 99999

local win = Instance.new("Frame", sg)
win.Size = UDim2.fromOffset(390, 440)
win.Position = UDim2.new(0, 10, 0.5, -220)
win.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
win.BorderSizePixel = 0
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)

local bar = Instance.new("Frame", win)
bar.Size = UDim2.new(1, 0, 0, 30)
bar.BackgroundColor3 = Color3.fromRGB(26, 26, 40)
bar.BorderSizePixel = 0
local ti = Instance.new("TextLabel", bar)
ti.BackgroundTransparency = 1
ti.Position = UDim2.fromOffset(10, 0)
ti.Size = UDim2.new(1, -44, 1, 0)
ti.Font = Enum.Font.GothamBold
ti.TextSize = 13
ti.TextColor3 = Color3.fromRGB(140, 170, 255)
ti.TextXAlignment = Enum.TextXAlignment.Left
ti.Text = "BRAILLE RENDER TEST"
local xb = Instance.new("TextButton", bar)
xb.Position = UDim2.new(1, -28, 0, 4)
xb.Size = UDim2.fromOffset(24, 22)
xb.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
xb.BorderSizePixel = 0
xb.Font = Enum.Font.GothamBold
xb.TextSize = 12
xb.TextColor3 = Color3.new(1, 1, 1)
xb.Text = "X"
Instance.new("UICorner", xb).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame", win)
scroll.Position = UDim2.fromOffset(8, 36)
scroll.Size = UDim2.new(1, -16, 1, -78)
scroll.BackgroundColor3 = Color3.fromRGB(9, 9, 14)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.ScrollBarImageColor3 = Color3.fromRGB(124, 92, 255)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 8)
local lay = Instance.new("UIListLayout", scroll)
lay.Padding = UDim.new(0, 8)
lay.SortOrder = Enum.SortOrder.LayoutOrder
local pd = Instance.new("UIPadding", scroll)
pd.PaddingLeft = UDim.new(0, 8)
pd.PaddingRight = UDim.new(0, 8)
pd.PaddingTop = UDim.new(0, 8)
pd.PaddingBottom = UDim.new(0, 8)

local probes = {}
local drawings = {}
local order = 0

local function card(title, fn)
    order = order + 1
    local c = Instance.new("Frame", scroll)
    c.Size = UDim2.new(1, 0, 0, 106)
    c.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
    c.BorderSizePixel = 0
    c.LayoutOrder = order
    Instance.new("UICorner", c).CornerRadius = UDim.new(0, 8)
    local h = Instance.new("TextLabel", c)
    h.BackgroundTransparency = 1
    h.Position = UDim2.fromOffset(8, 4)
    h.Size = UDim2.new(1, -16, 0, 16)
    h.Font = Enum.Font.GothamBold
    h.TextSize = 12
    h.TextColor3 = Color3.fromRGB(150, 180, 255)
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Text = title
    local area = Instance.new("Frame", c)
    area.Position = UDim2.fromOffset(8, 22)
    area.Size = UDim2.new(1, -16, 0, 58)
    area.BackgroundColor3 = Color3.fromRGB(6, 6, 10)
    area.BorderSizePixel = 0
    area.ClipsDescendants = true
    Instance.new("UICorner", area).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("TextLabel", c)
    st.BackgroundTransparency = 1
    st.Position = UDim2.fromOffset(8, 84)
    st.Size = UDim2.new(1, -16, 0, 16)
    st.Font = Enum.Font.Code
    st.TextSize = 10
    st.TextColor3 = Color3.fromRGB(170, 175, 200)
    st.TextXAlignment = Enum.TextXAlignment.Left
    st.Text = "..."
    local ok, res = pcall(fn, area, st)
    if ok then
        st.Text = tostring(res)
        add(title .. " = " .. tostring(res))
    else
        st.Text = "FAIL " .. tostring(res)
        st.TextColor3 = Color3.fromRGB(240, 100, 110)
        add(title .. " = FAIL " .. tostring(res))
    end
end

local function textTest(area, st, font, size, isBox)
    local l
    if isBox then
        l = Instance.new("TextBox", area)
        l.MultiLine = true
        l.ClearTextOnFocus = false
        l.TextEditable = false
    else
        l = Instance.new("TextLabel", area)
    end
    l.BackgroundTransparency = 1
    l.Size = UDim2.fromScale(1, 1)
    l.Font = font
    l.TextSize = size
    l.LineHeight = 1
    l.TextColor3 = Color3.fromRGB(210, 220, 255)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextWrapped = false
    l.Text = braille
    probes[#probes + 1] = {lbl = l, st = st}
    return "creado"
end

add("bytes braille " .. #braille)
add("Drawing " .. tostring(Drawing ~= nil))
add("setclipboard " .. tostring(setclipboard ~= nil))

card("1 TextLabel Code", function(area, st)
    return textTest(area, st, Enum.Font.Code, 14, false)
end)

card("2 TextLabel Arial", function(area, st)
    return textTest(area, st, Enum.Font.Arial, 14, false)
end)

card("3 TextLabel SourceSans", function(area, st)
    return textTest(area, st, Enum.Font.SourceSans, 16, false)
end)

card("4 TextBox MultiLine", function(area, st)
    return textTest(area, st, Enum.Font.Code, 14, true)
end)

card("5 Frames pixeles", function(area, st)
    local n = 0
    local ps = 4
    for ry = 1, #ROWS do
        local row = ROWS[ry]
        for cx = 1, #row do
            for b = 0, 7 do
                if math.floor(row[cx] / (2 ^ b)) % 2 == 1 then
                    local f = Instance.new("Frame", area)
                    f.BorderSizePixel = 0
                    f.BackgroundColor3 = Color3.fromRGB(205, 214, 255)
                    f.Size = UDim2.fromOffset(ps, ps)
                    f.Position = UDim2.fromOffset(((cx - 1) * 2 + DX[b + 1]) * ps, ((ry - 1) * 4 + DY[b + 1]) * ps)
                    n = n + 1
                end
            end
        end
    end
    return n .. " frames"
end)

card("6 ASCII puro", function(area, st)
    local l = Instance.new("TextLabel", area)
    l.BackgroundTransparency = 1
    l.Size = UDim2.fromScale(1, 1)
    l.Font = Enum.Font.Code
    l.TextSize = 7
    l.LineHeight = 1
    l.TextColor3 = Color3.fromRGB(120, 255, 170)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextWrapped = false
    l.Text = ascii
    probes[#probes + 1] = {lbl = l, st = st}
    return "creado"
end)

card("7 Drawing Text (pantalla)", function(area, st)
    if Drawing == nil then return "no Drawing" end
    local t = Drawing.new("Text")
    t.Text = braille
    t.Size = 13
    t.Color = Color3.fromRGB(255, 220, 120)
    t.Position = Vector2.new(420, 120)
    t.Visible = true
    drawings[#drawings + 1] = t
    return "mira fuera de la ventana"
end)

card("8 Drawing Square (pantalla)", function(area, st)
    if Drawing == nil then return "no Drawing" end
    local n = 0
    for ry = 1, #ROWS do
        local row = ROWS[ry]
        for cx = 1, #row do
            for b = 0, 7 do
                if math.floor(row[cx] / (2 ^ b)) % 2 == 1 then
                    local s = Drawing.new("Square")
                    s.Size = Vector2.new(3, 3)
                    s.Position = Vector2.new(420 + ((cx - 1) * 2 + DX[b + 1]) * 3, 260 + ((ry - 1) * 4 + DY[b + 1]) * 3)
                    s.Color = Color3.fromRGB(120, 220, 255)
                    s.Filled = true
                    s.Visible = true
                    drawings[#drawings + 1] = s
                    n = n + 1
                end
            end
        end
    end
    return n .. " squares"
end)

local bottom = Instance.new("Frame", win)
bottom.Position = UDim2.new(0, 8, 1, -38)
bottom.Size = UDim2.new(1, -16, 0, 30)
bottom.BackgroundTransparency = 1
local bl = Instance.new("UIGridLayout", bottom)
bl.CellSize = UDim2.new(0.5, -3, 1, 0)
bl.CellPadding = UDim2.fromOffset(4, 0)

local copyB = Instance.new("TextButton", bottom)
copyB.BackgroundColor3 = Color3.fromRGB(50, 110, 220)
copyB.BorderSizePixel = 0
copyB.Font = Enum.Font.GothamBold
copyB.TextSize = 11
copyB.TextColor3 = Color3.new(1, 1, 1)
copyB.Text = "COPIAR REPORTE"
copyB.LayoutOrder = 1
Instance.new("UICorner", copyB).CornerRadius = UDim.new(0, 8)

local saveB = Instance.new("TextButton", bottom)
saveB.BackgroundColor3 = Color3.fromRGB(40, 140, 90)
saveB.BorderSizePixel = 0
saveB.Font = Enum.Font.GothamBold
saveB.TextSize = 11
saveB.TextColor3 = Color3.new(1, 1, 1)
saveB.Text = "GUARDAR"
saveB.LayoutOrder = 2
Instance.new("UICorner", saveB).CornerRadius = UDim.new(0, 8)

copyB.Activated:Connect(function()
    if setclipboard then
        setclipboard(table.concat(lines, "\n"))
        copyB.Text = "OK " .. #lines
    else
        copyB.Text = "no clip"
    end
end)

saveB.Activated:Connect(function()
    if writefile then
        writefile("BrailleTest.txt", table.concat(lines, "\n"))
        saveB.Text = "OK file"
    else
        saveB.Text = "no write"
    end
end)

xb.Activated:Connect(function()
    for i = 1, #drawings do
        pcall(function() drawings[i]:Remove() end)
    end
    sg:Destroy()
end)

task.spawn(function()
    task.wait(1)
    for i = 1, #probes do
        local p = probes[i]
        local ok, tb = pcall(function() return p.lbl.TextBounds end)
        if ok then
            local verdict = "VACIO"
            if tb.X > 1 and tb.Y > 1 then verdict = "RENDERIZA" end
            local msg = string.format("%.0f x %.0f %s", tb.X, tb.Y, verdict)
            p.st.Text = msg
            if verdict == "RENDERIZA" then
                p.st.TextColor3 = Color3.fromRGB(90, 210, 140)
            else
                p.st.TextColor3 = Color3.fromRGB(240, 100, 110)
            end
            add("bounds " .. i .. " " .. msg)
        end
    end
    add("listo, pulsa COPIAR REPORTE")
end)
