--[[
	HYBRID TP | semifinal logic + qbg style
	- Intentos por TP
	- Rondas / TPs
	- Intentos infinitos
	- Rondas infinitas
	- UI glass estilo qbg
	- Refactorizado con App para no reventar el límite de locals
]]

local App = {}

--==============================================================
-- CORE / LIMPIEZA
--==============================================================
App.Core = (function()
	local M = {}

	local GEN_KEY = "__HYBRID_TP_GEN"
	local CONN_KEY = "__HYBRID_TP_CONNS"

	if type(_G[CONN_KEY]) == "table" then
		for _, c in ipairs(_G[CONN_KEY]) do
			pcall(function() c:Disconnect() end)
		end
	end

	_G[CONN_KEY] = {}
	M.CONNS = _G[CONN_KEY]

	_G[GEN_KEY] = (tonumber(_G[GEN_KEY]) or 0) + 1
	M.GEN = _G[GEN_KEY]

	function M.bind(sig, fn)
		if not sig then return nil end
		local ok, c = pcall(function() return sig:Connect(fn) end)
		if ok and c then
			table.insert(M.CONNS, c)
			return c
		end
		return nil
	end

	function M.alive()
		return _G[GEN_KEY] == M.GEN
	end

	return M
end)()

if not game:IsLoaded() then
	game.Loaded:Wait()
end

--==============================================================
-- SERVICIOS
--==============================================================
App.Services = (function()
	local M = {}

	M.Players = game:GetService("Players")
	M.RunService = game:GetService("RunService")
	M.UIS = game:GetService("UserInputService")
	M.TweenService = game:GetService("TweenService")

	M.LP = M.Players.LocalPlayer
	if not M.LP then
		repeat task.wait() until M.Players.LocalPlayer
		M.LP = M.Players.LocalPlayer
	end

	return M
end)()

--==============================================================
-- CONFIG
--==============================================================
App.Config = (function()
	local M = {}

	M.CFG = {
		-- Cantidad de intentos por cada TP
		attempts = 40,

		-- Cantidad de TPs completos / rondas
		runs = 1,

		-- Si está ON, ignora attempts y reintenta hasta lograrlo
		infiniteAttempts = true,

		-- Si está ON, repite TPs infinitamente hasta STOP
		infiniteRuns = false,

		-- Fall
		height = 80,
		fallVel = 60,
		speed = 1.0,
		preFrames = 2,
		postFrames = 4,
		delayMs = 80,
		offsetY = 4,
		successDist = 30,
		landVel = -60,
		burst = 2,
		fallsPerAttempt = 1,
		escalate = true,

		-- Debug
		debugFall = false,

		-- Tema
		hue = 195,
	}

	M.K = {
		pauseBetweenRuns = 0.75,
	}

	return M
end)()

--==============================================================
-- ESTADO GLOBAL
--==============================================================
App.State = {
	selected = nil,
	posCache = {},

	running = false,
	cancel = false,

	attempts = 0,
	currentRun = 0,
	successes = 0,

	setStatus = nil,
}

--==============================================================
-- TEMA
--==============================================================
App.Theme = (function()
	local M = {}

	function M.hsl(h, s, l)
		h = (h % 360) / 360
		local v = l + s * math.min(l, 1 - l)
		local sv = (v == 0) and 0 or 2 * (1 - l / v)
		return Color3.fromHSV(h, sv, v)
	end

	function M.make(hue)
		hue = hue or 195

		return {
			void = Color3.fromRGB(8, 10, 18),
			bg = Color3.fromRGB(14, 18, 30),
			surface = Color3.fromRGB(22, 27, 44),
			raise = Color3.fromRGB(31, 38, 60),
			track = Color3.fromRGB(44, 52, 80),
			line = Color3.fromRGB(70, 84, 122),
			text = Color3.fromRGB(238, 243, 255),
			muted = Color3.fromRGB(156, 168, 198),
			glass = Color3.fromRGB(20, 26, 44),

			cyan = M.hsl(hue, 1, 0.68),
			blue = M.hsl(hue + 30, 1, 0.62),
			violet = M.hsl(hue + 85, 1, 0.70),

			green = Color3.fromRGB(0, 206, 132),
			red = Color3.fromRGB(255, 76, 96),
			amber = Color3.fromRGB(255, 187, 56),
		}
	end

	M.C = M.make(App.Config.CFG.hue)

	return M
end)()

--==============================================================
-- UI KIT ESTILO QBG
--==============================================================
App.UIKit = (function()
	local S = App.Services
	local Core = App.Core
	local C = App.Theme.C

	local M = {}

	function M.guiParent()
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and h then return h end
		end

		local ok, cg = pcall(function()
			return game:GetService("CoreGui")
		end)

		if ok and cg then
			return cg
		end

		return S.LP:WaitForChild("PlayerGui")
	end

	function M.new(cls, props, parent)
		local o = Instance.new(cls)

		if props then
			for k, v in pairs(props) do
				o[k] = v
			end
		end

		if parent then
			o.Parent = parent
		end

		return o
	end

	function M.corner(p, r)
		return M.new("UICorner", {
			CornerRadius = UDim.new(0, r or 8),
		}, p)
	end

	function M.pad(p, l, t, r, b)
		return M.new("UIPadding", {
			PaddingLeft = UDim.new(0, l or 0),
			PaddingTop = UDim.new(0, t or 0),
			PaddingRight = UDim.new(0, r or l or 0),
			PaddingBottom = UDim.new(0, b or t or 0),
		}, p)
	end

	function M.label(parent, text, props)
		props = props or {}

		return M.new("TextLabel", {
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = props.color or C.text,
			TextSize = props.size or 12,
			Font = props.font or Enum.Font.Gotham,
			TextXAlignment = props.align or Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = props.wrapped == nil and true or props.wrapped,
			TextTruncate = props.truncate or Enum.TextTruncate.AtEnd,
			Size = props.size2 or UDim2.new(1, 0, 0, 18),
			Position = props.pos,
			AnchorPoint = props.anchor,
			LayoutOrder = props.order,
			ZIndex = props.z,
		}, parent)
	end

	function M.button(parent, text, props, onClick)
		props = props or {}

		local b = M.new("TextButton", {
			AutoButtonColor = false,
			Text = text,
			TextColor3 = props.textColor or C.void,
			TextSize = props.textSize or 12,
			Font = props.font or Enum.Font.GothamBold,
			BackgroundColor3 = props.color or C.cyan,
			BackgroundTransparency = props.transparency or 0,
			Size = props.size or UDim2.new(1, 0, 0, 30),
			Position = props.pos,
			AnchorPoint = props.anchor,
			LayoutOrder = props.order,
			ZIndex = props.z or 5,
		}, parent)

		M.corner(b, props.radius or 8)

		if onClick then
			Core.bind(b.MouseButton1Click, function()
				task.spawn(function()
					local ok, err = pcall(onClick)
					if not ok and App.State.setStatus then
						App.State.setStatus("Error: " .. tostring(err), "bad")
					end
				end)
			end)
		end

		return b
	end

	function M.card(parent, title)
		local n = (parent:GetAttribute("CardN") or 0) + 1
		parent:SetAttribute("CardN", n)

		local c = M.new("Frame", {
			BackgroundColor3 = C.surface,
			BackgroundTransparency = 0.16,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = n,
		}, parent)

		M.corner(c, 10)
		M.pad(c, 10, 8, 10, 8)

		M.new("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, c)

		if title then
			M.label(c, title, {
				size = 10,
				font = Enum.Font.GothamBold,
				color = C.muted,
			})
		end

		return c
	end

	function M.toggle(parent, text, get, set)
		local row = M.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 26),
		}, parent)

		M.label(row, text, {
			size2 = UDim2.new(1, -56, 1, 0),
		})

		local pill = M.new("TextButton", {
			AutoButtonColor = false,
			Text = "",
			Size = UDim2.fromOffset(46, 22),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			BackgroundColor3 = C.track,
		}, row)

		M.corner(pill, 11)

		local dot = M.new("Frame", {
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.fromOffset(3, 3),
			BackgroundColor3 = C.muted,
		}, pill)

		M.corner(dot, 8)

		local function render()
			local on = get()
			pill.BackgroundColor3 = on and C.green or C.track
			dot.Position = UDim2.fromOffset(on and 27 or 3, 3)
			dot.BackgroundColor3 = on and C.void or C.muted
		end

		Core.bind(pill.MouseButton1Click, function()
			set(not get())
			render()
		end)

		render()

		return row
	end

	function M.stepper(parent, text, get, set, min, max, step, fmt)
		local row = M.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 30),
		}, parent)

		M.label(row, text, {
			size2 = UDim2.new(1, -128, 1, 0),
		})

		local val = M.label(row, "", {
			size2 = UDim2.fromOffset(48, 30),
			anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -80, 0.5, 0),
			align = Enum.TextXAlignment.Right,
			font = Enum.Font.Code,
			color = C.cyan,
		})

		local function render()
			val.Text = string.format(fmt or "%d", get())
		end

		local function bump(dir)
			local v = get() + dir * step
			v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
			set(v)
			render()
		end

		M.button(row, "-", {
			size = UDim2.fromOffset(24, 24),
			anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -48, 0.5, 0),
			color = C.track,
			textColor = C.text,
			radius = 6,
		}, function()
			bump(-1)
		end)

		M.button(row, "+", {
			size = UDim2.fromOffset(24, 24),
			anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -16, 0.5, 0),
			color = C.track,
			textColor = C.text,
			radius = 6,
		}, function()
			bump(1)
		end)

		render()

		return row
	end

	function M.animatedStroke(parent, thickness)
		local st = M.new("UIStroke", {
			Thickness = thickness or 1.6,
			Color = C.cyan,
			Transparency = 0.15,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, parent)

		local g = M.new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, C.cyan),
				ColorSequenceKeypoint.new(0.33, C.violet),
				ColorSequenceKeypoint.new(0.66, C.blue),
				ColorSequenceKeypoint.new(1.00, C.cyan),
			}),
		}, st)

		Core.bind(S.RunService.Heartbeat, function()
			if Core.alive() and st and st.Parent then
				g.Rotation = (os.clock() * 45) % 360
			end
		end)

		return st, g
	end

	return M
end)()

--==============================================================
-- PERSONAJE / OBJETIVO
--==============================================================
App.Char = (function()
	local S = App.Services
	local Core = App.Core
	local State = App.State

	local M = {}

	function M.get()
		local c = S.LP.Character
		return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
	end

	function M.ready()
		local c, h, hrp = M.get()

		if not (c and h and hrp) then
			if State.setStatus then
				State.setStatus("Sin personaje vivo", "bad")
			end
			return false
		end

		if h.Health <= 0 then
			if State.setStatus then
				State.setStatus("Estas muerto", "bad")
			end
			return false
		end

		return true
	end

	function M.getTargetPos()
		local pl = State.selected

		if not pl or not pl.Parent then
			return nil
		end

		local c = pl.Character

		if c then
			local p = c:FindFirstChild("HumanoidRootPart")
				or c:FindFirstChild("UpperTorso")
				or c:FindFirstChild("Head")

			if p then
				return p.Position
			end
		end

		return State.posCache[pl.UserId]
	end

	-- Cache de posiciones de jugadores
	task.spawn(function()
		while Core.alive() do
			task.wait(0.25)

			for _, pl in ipairs(S.Players:GetPlayers()) do
				if pl ~= S.LP and pl.Character then
					local hrp = pl.Character:FindFirstChild("HumanoidRootPart")
					if hrp then
						State.posCache[pl.UserId] = hrp.Position
					end
				end
			end
		end
	end)

	-- Reset básico al reaparecer
	if S.LP.CharacterAdded then
		Core.bind(S.LP.CharacterAdded, function()
			State.cancel = true
			State.running = false
			State.attempts = 0
			State.currentRun = 0
			State.successes = 0
			State.posCache = {}

			if State.setStatus then
				State.setStatus("Reaparecido · listo", "idle")
			end
		end)
	end

	return M
end)()

--==============================================================
-- TP LOGIC
--==============================================================
App.TP = (function()
	local S = App.Services
	local Core = App.Core
	local CFG = App.Config.CFG
	local K = App.Config.K
	local State = App.State
	local Char = App.Char

	local M = {}

	local function frames(base)
		return math.max(1, math.floor(base / math.max(0.1, CFG.speed) + 0.5))
	end

	local function setRunStatus(txt, kind)
		if State.setStatus then
			State.setStatus(txt, kind or "run")
		end
	end

	function M.run(getPos, label)
		if State.running then
			setRunStatus("Ya hay un TP en curso", "run")
			return false
		end

		local first = getPos()
		if not first then
			setRunStatus("Destino no disponible", "bad")
			return false
		end

		State.running = true
		State.cancel = false
		State.attempts = 0

		local success = false
		local attempt = 0
		local bestDist = math.huge
		local lastDist = math.huge

		local maxAttempts = CFG.infiniteAttempts and math.huge or math.max(1, CFG.attempts)

		while Core.alive() and not State.cancel and attempt < maxAttempts do
			attempt = attempt + 1
			State.attempts = attempt

			local dest = getPos()
			if not dest then
				break
			end

			local c, h, hrp = Char.get()
			if not (c and h and hrp) or h.Health <= 0 then
				break
			end

			local curDist = (hrp.Position - dest).Magnitude
			if curDist < CFG.successDist then
				success = true
				lastDist = curDist
				bestDist = math.min(bestDist, curDist)
				break
			end

			-- FALL: subir y tirar velocidad hacia abajo
			local fallOk = true

			for f = 1, math.max(1, CFG.fallsPerAttempt) do
				local cf, hf, hrpf = Char.get()

				if not (cf and hf and hrpf) then
					fallOk = false
					break
				end

				local upPos = hrpf.Position + Vector3.new(0, CFG.height, 0)

				if CFG.debugFall then
					print(string.format(
						"[FALL] %s | intento %d | subiendo %d studs | vel -%d",
						label,
						attempt,
						CFG.height,
						CFG.fallVel
					))
				end

				pcall(function()
					cf:PivotTo(CFrame.new(upPos))
				end)

				pcall(function()
					hrpf.AssemblyLinearVelocity = Vector3.new(0, -CFG.fallVel, 0)
				end)

				if f < CFG.fallsPerAttempt then
					for _ = 1, frames(CFG.preFrames) do
						S.RunService.Heartbeat:Wait()
					end
				end
			end

			if not fallOk then
				break
			end

			-- Espera previa al TP
			local preMul = 1

			if CFG.escalate then
				if attempt <= 10 then
					preMul = 1
				elseif attempt <= 20 then
					preMul = 2
				elseif attempt <= 30 then
					preMul = 4
				else
					preMul = 6
				end
			end

			for _ = 1, frames(CFG.preFrames * preMul) do
				S.RunService.Heartbeat:Wait()
			end

			-- TP burst
			local aim = dest + Vector3.new(0, CFG.offsetY, 0)
			local cf = CFrame.new(aim)

			local cb, hb, hrpb = Char.get()
			if not (cb and hb and hrpb) then
				break
			end

			for b = 1, math.max(1, CFG.burst) do
				pcall(function()
					cb:PivotTo(cf)
				end)

				pcall(function()
					hrpb.CFrame = cf
					hrpb.AssemblyLinearVelocity = Vector3.new(0, CFG.landVel, 0)
					hrpb.AssemblyAngularVelocity = Vector3.zero
				end)

				if b < CFG.burst then
					S.RunService.Heartbeat:Wait()
				end
			end

			-- Espera posterior al TP
			local postMul = 1

			if CFG.escalate then
				if attempt <= 15 then
					postMul = 1
				elseif attempt <= 30 then
					postMul = 5 / 3
				else
					postMul = 8 / 3
				end
			end

			for _ = 1, frames(CFG.postFrames * postMul) do
				S.RunService.Heartbeat:Wait()
			end

			-- Medir distancia real después del TP
			local _, _, hrpNow = Char.get()
			if not hrpNow then
				break
			end

			lastDist = (hrpNow.Position - aim).Magnitude
			bestDist = math.min(bestDist, lastDist)

			setRunStatus(string.format(
				"%s | intento %s | dist %.0f",
				label,
				CFG.infiniteAttempts
					and string.format("%d∞", attempt)
					or string.format("%d/%d", attempt, CFG.attempts),
				lastDist
			), "run")

			if lastDist < CFG.successDist then
				success = true
				break
			end

			if CFG.delayMs > 0 then
				task.wait((CFG.delayMs / 1000) / math.max(0.1, CFG.speed))
			end
		end

		State.running = false

		if State.cancel then
			setRunStatus(string.format("TP cancelado | intentos %d", attempt), "bad")
		elseif success then
			setRunStatus(string.format("TP EXITOSO | dist %.0f", lastDist), "ok")
		else
			setRunStatus(string.format("TP FALLIDO | mejor %.0f", bestDist), "bad")
		end

		return success
	end

	function M.runMany(getPos, label)
		local runCount = 0
		local maxRuns = CFG.infiniteRuns and math.huge or math.max(1, CFG.runs)

		State.cancel = false
		State.successes = 0

		while Core.alive() and not State.cancel and runCount < maxRuns do
			runCount = runCount + 1
			State.currentRun = runCount

			setRunStatus(string.format(
				"TP %s | %s",
				CFG.infiniteRuns
					and string.format("%d∞", runCount)
					or string.format("%d/%d", runCount, CFG.runs),
				label
			), "run")

			local ok = M.run(getPos, label)

			if not ok then
				break
			end

			State.successes = State.successes + 1

			if not State.cancel and runCount < maxRuns then
				task.wait(K.pauseBetweenRuns)
			end
		end

		if State.cancel then
			setRunStatus("Secuencia cancelada", "bad")
		elseif State.successes > 0 then
			setRunStatus(string.format("Terminado | %d TP exitosos", State.successes), "ok")
		end
	end

	return M
end)()

--==============================================================
-- UI PRINCIPAL
--==============================================================
App.UI = (function()
	local S = App.Services
	local Core = App.Core
	local CFG = App.Config.CFG
	local State = App.State
	local Theme = App.Theme
	local Kit = App.UIKit
	local Char = App.Char
	local TP = App.TP
	local C = Theme.C

	local M = {}

	local parent = Kit.guiParent()

	local old = parent:FindFirstChild("HybridTPGUI")
	if old then
		old:Destroy()
	end

	local gui = Kit.new("ScreenGui", {
		Name = "HybridTPGUI",
		ResetOnSpawn = false,
		DisplayOrder = 999999,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parent)

	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, gui)
	end

	----------------------------------------------------------
	-- PANEL
	----------------------------------------------------------
	local panel = Kit.new("Frame", {
		Name = "Panel",
		Size = UDim2.fromOffset(320, 520),
		Position = UDim2.fromOffset(16, 60),
		BackgroundColor3 = C.glass,
		BackgroundTransparency = 0.10,
		Active = true,
	}, gui)

	Kit.corner(panel, 16)
	Kit.animatedStroke(panel, 1.6)

	local header = Kit.new("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = C.raise,
		BackgroundTransparency = 0.08,
		Active = true,
	}, panel)

	Kit.corner(header, 14)
	Kit.pad(header, 10, 0, 10, 0)

	Kit.label(header, "HYBRID TP | QBG", {
		size = 13,
		font = Enum.Font.GothamBold,
		size2 = UDim2.new(1, -80, 1, 0),
	})

	local openBtn = Kit.button(gui, "TP", {
		size = UDim2.fromOffset(46, 46),
		pos = UDim2.new(1, -56, 0.32, 0),
		color = C.glass,
		textColor = C.text,
		transparency = 0.12,
		radius = 23,
		z = 30,
	}, function()
		panel.Visible = true
		openBtn.Visible = false
	end)

	openBtn.Visible = false

	Kit.button(header, "X", {
		size = UDim2.fromOffset(24, 24),
		anchor = Vector2.new(1, 0.5),
		pos = UDim2.new(1, -8, 0.5, 0),
		color = C.track,
		textColor = C.muted,
		textSize = 11,
	}, function()
		panel.Visible = false
		openBtn.Visible = true
	end)

	local statusLbl = Kit.label(panel, "Listo", {
		size = 12,
		font = Enum.Font.GothamBold,
		color = C.cyan,
		size2 = UDim2.new(1, -20, 0, 20),
		pos = UDim2.fromOffset(10, 42),
		wrapped = false,
		truncate = Enum.TextTruncate.AtEnd,
	})

	function State.setStatus(txt, kind)
		if not statusLbl then
			return
		end

		statusLbl.Text = txt

		local col = C.cyan

		if kind == "ok" then
			col = C.green
		elseif kind == "bad" then
			col = C.red
		elseif kind == "run" then
			col = C.amber
		end

		statusLbl.TextColor3 = col
	end

	local scroll = Kit.new("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -76),
		Position = UDim2.fromOffset(8, 68),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.cyan,
		ScrollBarImageTransparency = 0.25,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, panel)

	Kit.new("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, scroll)

	local function addCard(title)
		return Kit.card(scroll, title)
	end

	----------------------------------------------------------
	-- OBJETIVO
	----------------------------------------------------------
	local targetCard = addCard("OBJETIVO")

	local targetLbl = Kit.label(targetCard, "Objetivo: ninguno", {
		size = 12,
		font = Enum.Font.GothamBold,
		color = C.amber,
		size2 = UDim2.new(1, 0, 0, 20),
	})

	Kit.button(targetCard, "LIMPIAR OBJETIVO", {
		size = UDim2.new(1, 0, 0, 26),
		color = C.track,
		textColor = C.muted,
		textSize = 11,
	}, function()
		State.selected = nil
		targetLbl.Text = "Objetivo: ninguno"
		State.setStatus("Objetivo limpiado", "idle")
	end)

	local search = Kit.new("TextBox", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = C.surface,
		BackgroundTransparency = 0.12,
		TextColor3 = C.text,
		Text = "",
		PlaceholderText = "Buscar jugador...",
		PlaceholderColor3 = C.muted,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		ClearTextOnFocus = false,
	}, targetCard)

	Kit.corner(search, 8)
	Kit.pad(search, 8, 0, 8, 0)

	local playerList = Kit.new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 130),
		BackgroundColor3 = C.bg,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.cyan,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(),
	}, targetCard)

	Kit.corner(playerList, 8)

	local playerListLayout = Kit.new("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, playerList)

	Kit.pad(playerList, 4, 4, 4, 4)

	local function refreshPlayers()
		for _, ch in ipairs(playerList:GetChildren()) do
			if ch:IsA("TextButton") then
				ch:Destroy()
			end
		end

		local filter = string.lower(search.Text or "")
		local order = 0

		for _, pl in ipairs(S.Players:GetPlayers()) do
			if pl ~= S.LP then
				local name = string.lower(pl.Name)
				local disp = string.lower(pl.DisplayName or pl.Name)

				if filter == ""
					or string.find(name, filter, 1, true)
					or string.find(disp, filter, 1, true) then

					order = order + 1
					local isSelected = State.selected == pl

					local b = Kit.button(playerList, pl.DisplayName .. " @" .. pl.Name, {
						size = UDim2.new(1, 0, 0, 24),
						color = isSelected and C.green or C.raise,
						textColor = isSelected and C.void or C.text,
						textSize = 11,
						font = isSelected and Enum.Font.GothamBold or Enum.Font.Gotham,
						order = order,
					}, function()
						State.selected = pl
						targetLbl.Text = "Objetivo: " .. pl.Name
						State.setStatus("Objetivo fijado: " .. pl.Name, "idle")
						refreshPlayers()
					end)

					b.TextXAlignment = Enum.TextXAlignment.Left
				end
			end
		end

		task.defer(function()
			playerList.CanvasSize = UDim2.fromOffset(0, playerListLayout.AbsoluteContentSize.Y)
		end)
	end

	Core.bind(search:GetPropertyChangedSignal("Text"), refreshPlayers)

	Core.bind(S.Players.PlayerAdded, function()
		task.wait(0.3)
		if Core.alive() then
			refreshPlayers()
		end
	end)

	Core.bind(S.Players.PlayerRemoving, function(pl)
		if State.selected == pl then
			State.selected = nil
			targetLbl.Text = "Objetivo: ninguno"
			State.setStatus("El jugador salio", "bad")
		end

		task.wait(0.3)

		if Core.alive() then
			refreshPlayers()
		end
	end)

	----------------------------------------------------------
	-- ACCIONES
	----------------------------------------------------------
	local actionCard = addCard("ACCIONES")

	Kit.button(actionCard, "INICIAR TP SPAM FALL", {
		size = UDim2.new(1, 0, 0, 34),
		color = C.green,
		textColor = C.void,
		textSize = 13,
	}, function()
		if not Char.ready() then
			return
		end

		if not State.selected then
			State.setStatus("Elige un jugador primero", "bad")
			return
		end

		State.cancel = false

		task.spawn(function()
			TP.runMany(function()
				return Char.getTargetPos()
			end, State.selected.Name)
		end)
	end)

	Kit.button(actionCard, "STOP / CANCELAR", {
		size = UDim2.new(1, 0, 0, 30),
		color = C.red,
		textColor = C.text,
	}, function()
		State.cancel = true
		State.setStatus("Cancelando...", "bad")
	end)

	Kit.button(actionCard, "FALL MANUAL", {
		size = UDim2.new(1, 0, 0, 28),
		color = C.violet,
		textColor = C.text,
		textSize = 11,
	}, function()
		local c, h, hrp = Char.get()

		if not (c and hrp) then
			State.setStatus("Sin personaje", "bad")
			return
		end

		c:PivotTo(CFrame.new(hrp.Position + Vector3.new(0, CFG.height, 0)))
		hrp.AssemblyLinearVelocity = Vector3.new(0, -CFG.fallVel, 0)

		State.setStatus("Fall manual aplicado", "ok")
	end)

	----------------------------------------------------------
	-- TP / INTENTOS / RONDAS
	----------------------------------------------------------
	local tpCard = addCard("TP / INTENTOS")

	Kit.label(tpCard, "Intentos infinitos: sube y reintenta hasta llegar. Solo se detiene con STOP o si no hay destino.", {
		size = 10,
		color = C.muted,
		size2 = UDim2.new(1, 0, 0, 26),
		wrapped = true,
	})

	Kit.toggle(tpCard, "Intentos infinitos", function()
		return CFG.infiniteAttempts
	end, function(v)
		CFG.infiniteAttempts = v
		State.setStatus("Intentos infinitos: " .. (v and "ON" or "OFF"), "idle")
	end)

	Kit.stepper(tpCard, "Intentos por TP", function()
		return CFG.attempts
	end, function(v)
		CFG.attempts = v
	end, 1, 999, 1, "%d")

	Kit.label(tpCard, "Rondas = cuantas veces hace el TP completo.", {
		size = 10,
		color = C.muted,
		size2 = UDim2.new(1, 0, 0, 18),
		wrapped = true,
	})

	Kit.toggle(tpCard, "Rondas infinitas", function()
		return CFG.infiniteRuns
	end, function(v)
		CFG.infiniteRuns = v
		State.setStatus("Rondas infinitas: " .. (v and "ON" or "OFF"), "idle")
	end)

	Kit.stepper(tpCard, "Rondas / TPs", function()
		return CFG.runs
	end, function(v)
		CFG.runs = v
	end, 1, 999, 1, "%d")

	----------------------------------------------------------
	-- FALL / AJUSTES
	----------------------------------------------------------
	local fallCard = addCard("FALL / AJUSTES")

	Kit.toggle(fallCard, "Escalado progresivo", function()
		return CFG.escalate
	end, function(v)
		CFG.escalate = v
	end)

	Kit.toggle(fallCard, "Debug fall en consola", function()
		return CFG.debugFall
	end, function(v)
		CFG.debugFall = v
	end)

	Kit.stepper(fallCard, "Altura", function()
		return CFG.height
	end, function(v)
		CFG.height = v
	end, 10, 400, 5, "%d")

	Kit.stepper(fallCard, "Velocidad caida", function()
		return CFG.fallVel
	end, function(v)
		CFG.fallVel = v
	end, 0, 220, 5, "%d")

	Kit.stepper(fallCard, "Rapidez", function()
		return CFG.speed
	end, function(v)
		CFG.speed = v
	end, 0.25, 4, 0.05, "%.2fx")

	Kit.stepper(fallCard, "Frames antes", function()
		return CFG.preFrames
	end, function(v)
		CFG.preFrames = v
	end, 1, 12, 1, "%d")

	Kit.stepper(fallCard, "Frames despues", function()
		return CFG.postFrames
	end, function(v)
		CFG.postFrames = v
	end, 1, 20, 1, "%d")

	Kit.stepper(fallCard, "Espera ms", function()
		return CFG.delayMs
	end, function(v)
		CFG.delayMs = v
	end, 0, 1000, 10, "%dms")

	Kit.stepper(fallCard, "Offset Y", function()
		return CFG.offsetY
	end, function(v)
		CFG.offsetY = v
	end, 0, 20, 1, "%d")

	Kit.stepper(fallCard, "Distancia exito", function()
		return CFG.successDist
	end, function(v)
		CFG.successDist = v
	end, 5, 120, 1, "%d")

	Kit.stepper(fallCard, "Rafaga", function()
		return CFG.burst
	end, function(v)
		CFG.burst = v
	end, 1, 6, 1, "%d")

	Kit.stepper(fallCard, "Vel llegada", function()
		return CFG.landVel
	end, function(v)
		CFG.landVel = v
	end, -200, 0, 5, "%d")

	----------------------------------------------------------
	-- DRAG PANEL
	----------------------------------------------------------
	local dragInput, dragStart, startPos

	Core.bind(header.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			dragInput = input
			dragStart = input.Position
			startPos = panel.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End
					or input.UserInputState == Enum.UserInputState.Cancel then
					dragInput = nil
				end
			end)
		end
	end)

	Core.bind(S.UIS.InputChanged, function(input)
		if dragInput and input == dragInput then
			local delta = input.Position - dragStart

			local x = startPos.X.Offset + delta.X
			local y = startPos.Y.Offset + delta.Y

			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

			x = math.clamp(x, -panel.AbsoluteSize.X + 50, vp.X - 50)
			y = math.clamp(y, 0, vp.Y - 50)

			panel.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
		end
	end)

	----------------------------------------------------------
	-- INIT
	----------------------------------------------------------
	refreshPlayers()
	State.setStatus("Listo", "idle")

	return M
end)()

print("[HYBRID TP] listo | Intentos infinitos y rondas agregados")
