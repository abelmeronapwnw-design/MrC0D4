--[[
	HYBRID PRO | SEMIFINAL LOGIC + UIPROFESIONAL SHELL
	PARTE 1/4
	- Limpieza / generación
	- Servicios
	- Config
	- Estado
	- Tema
	- Utilidades UI

	NOTA:
	Esta parte no es el script completo. Es la base.
	Las otras partes se pegan debajo.
]]

--==============================================================
-- NÚCLEO / LIMPIEZA
--==============================================================
do
	local G = _G
	G.__FALLTP_APP = G.__FALLTP_APP or {}
	local App = G.__FALLTP_APP

	local GEN_KEY = "__FALLTP_PRO_GEN"
	local CONN_KEY = "__FALLTP_PRO_CONNS"

	if type(G[CONN_KEY]) == "table" then
		for i = 1, #G[CONN_KEY] do
			pcall(function()
				G[CONN_KEY][i]:Disconnect()
			end)
		end
	end

	G[CONN_KEY] = {}
	App.CONNS = G[CONN_KEY]

	G[GEN_KEY] = (tonumber(G[GEN_KEY]) or 0) + 1
	App.GEN = G[GEN_KEY]

	function App.bind(sig, fn)
		if not sig then
			return nil
		end

		local ok, conn = pcall(function()
			return sig:Connect(fn)
		end)

		if ok and conn then
			table.insert(App.CONNS, conn)
			return conn
		end

		return nil
	end

	function App.alive()
		return G[GEN_KEY] == App.GEN
	end

	function App.log(msg)
		print("[HYBRID PRO] " .. tostring(msg))

		if App.State and type(App.State.logLines) == "table" then
			table.insert(App.State.logLines, tostring(msg))

			if #App.State.logLines > 200 then
				table.remove(App.State.logLines, 1)
			end

			if App.State.logBox then
				App.State.logBox.Text = table.concat(App.State.logLines, "\n")
			end
		end
	end
end

--==============================================================
-- SERVICIOS
--==============================================================
do
	local App = _G.__FALLTP_APP

	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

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

	App.Services = {
		Players = Players,
		RunService = RunService,
		UIS = UIS,
		HttpService = HttpService,
		TweenService = TweenService,
		RS = RS,
		LP = LP,
	}
end

--==============================================================
-- CONFIG / ESTADO
--==============================================================
do
	local App = _G.__FALLTP_APP

	App.UIConfig = {
		OpenOnStart = true,
		ToggleKey = Enum.KeyCode.M,
		UseWorldBlur = true,
		MusicId = "",
	}

	App.S = {
		sfx = true,
		hover = false,
		vib = false,
		rain = true,
		sheen = true,
		anim = true,
		spin = true,
		music = false,
	}

	App.CFG = {
		-- TP
		attempts = 40,
		runs = 1,
		infiniteAttempts = true,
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

		-- UI / utilidad
		telemetry = true,
		snap = true,
		uiScale = 1.0,
		hue = 352,
		debugFall = false,

		-- Bomba / seguridad
		useCustomSafePos = false,
		customSafePos = Vector3.new(0, 0, 0),
	}

	App.DEFAULTS = {}
	for k, v in pairs(App.CFG) do
		App.DEFAULTS[k] = v
	end

	App.K = {
		scanRange = 1e6,
		proxDistance = 45,
		proxActionDist = 45,
		proxRefresh = 0.15,
		carPickRefresh = 1.2,
		stealRadius = 900,
		escapeCarDist = 150,

		crashSpeedMin = 60,
		crashStep = 15,
		crashSpeedMax = 300,
		crashTime = 0.6,
		crashPause = 0.15,
		crashMaxCycles = 90,

		driftLimit = 500,
		straightLen = 120,
		straightMin = 30,

		afterAnchorWait = 2.2,
		afterVictimWait = 1.5,

		carMaxHP = 1800,
		firePercent = 15,

		liftHeight = 100,
		launchSpeed = 300,

		bombWait = 0.75,
		sitTries = 4,

		-- Nuevo para TP más inteligente
		pauseAfterTP = 0.55,
		pauseBetweenTP = 0.75,
		pauseBetweenRuns = 0.75,
		verifyTries = 4,
		anchorMaxDist = 35,

		-- Tienda
		storeTries = 5,
		storeMountWait = 0.45,
		storeTryWait = 0.55,
	}

	App.PRESETS = {
		ORIGINAL = {
			attempts = 40,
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
		},

		RAPIDO = {
			attempts = 30,
			height = 60,
			fallVel = 85,
			speed = 2.0,
			preFrames = 1,
			postFrames = 2,
			delayMs = 0,
			offsetY = 4,
			successDist = 30,
			landVel = -60,
			burst = 2,
			fallsPerAttempt = 1,
			escalate = false,
		},

		TURBO = {
			attempts = 60,
			height = 42,
			fallVel = 120,
			speed = 3.5,
			preFrames = 1,
			postFrames = 1,
			delayMs = 0,
			offsetY = 3,
			successDist = 36,
			landVel = -60,
			burst = 3,
			fallsPerAttempt = 1,
			escalate = false,
		},

		PRECISO = {
			attempts = 90,
			height = 130,
			fallVel = 48,
			speed = 0.75,
			preFrames = 3,
			postFrames = 8,
			delayMs = 60,
			offsetY = 4,
			successDist = 18,
			landVel = 0,
			burst = 1,
			fallsPerAttempt = 2,
			escalate = true,
		},
	}

	App.SAFE_POS = Vector3.new(1250, 42, 1712)
	App.SAVE_FILE = "falltp_pro.json"

	App.State = {
		-- Objetivo
		selected = nil,
		posCache = {},

		-- Lugares
		places = {},
		placeRows = {},
		placeSort = "name",
		undoBuf = nil,
		undoUntil = 0,

		-- TP
		running = false,
		runningMany = false,
		cancel = false,
		attempts = 0,
		currentRun = 0,
		successes = 0,
		bestDist = math.huge,
		lastDist = math.huge,
		runT0 = 0,
		runAttempt = 0,
		tele = {},

		-- CAOS
		busy = false,
		cancelSeq = false,
		proxCar = nil,
		proxHL = nil,
		stealSel = nil,
		manualCar = nil,
		pickMode = "near",
		blockState = {},
		logLines = {},
		logBox = nil,

		-- UI
		currentTab = "tp",
		docked = nil,
		statusKind = "idle",
		statusText = "Listo",
		setStatusImpl = nil,
		saveQueued = false,

		-- Punteros / drag
		pointer = nil,
		hold = nil,

		-- UI profesional
		gui = nil,
		root = nil,
		content = nil,
		panel = nil,
		panelStroke = nil,
		body = nil,
		menuBtn = nil,
		toastLbl = nil,
		blur = nil,
		hueNV = nil,
		isOpen = false,
		mode = "pc",
		toastTok = 0,
		fpsAcc = 0,
		fpsN = 0,
		pages = {},
		tabs = {},
		refresh = {},
		themeFns = {},
		spinners = {},
		drops = {},
		glowRings = {},
		counters = {},
		bars = {},

		-- CAOS UI
		cRoot = nil,
		cPanel = nil,
		carList = nil,
		stealList = nil,
		cxOrb = nil,
		vLbl = nil,

		-- Timers
		accProx = 0,
		accCars = 0,
	}
end

--==============================================================
-- TEMA
--==============================================================
do
	local App = _G.__FALLTP_APP

	App.Theme = {}

	function App.Theme.hsl(h, s, l)
		h = (h % 360) / 360
		local v = l + s * math.min(l, 1 - l)
		local sv = (v == 0) and 0 or 2 * (1 - l / v)
		return Color3.fromHSV(h, sv, v)
	end

	function App.Theme.compute(hue)
		hue = hue or 352

		return {
			white = Color3.new(1, 1, 1),
			black = Color3.new(0, 0, 0),

			void = Color3.fromRGB(8, 10, 18),
			bg = Color3.fromRGB(14, 18, 30),
			surface = Color3.fromRGB(22, 27, 44),
			raise = Color3.fromRGB(31, 38, 60),
			track = Color3.fromRGB(44, 52, 80),
			line = Color3.fromRGB(70, 84, 122),
			text = Color3.fromRGB(238, 243, 255),
			muted = Color3.fromRGB(156, 168, 198),
			glass = Color3.fromRGB(20, 26, 44),

			cyan = App.Theme.hsl(hue, 1, 0.68),
			blue = App.Theme.hsl(hue + 30, 1, 0.62),
			violet = App.Theme.hsl(hue + 85, 1, 0.70),

			lime = Color3.fromRGB(128, 255, 126),
			green = Color3.fromRGB(0, 206, 132),
			amber = Color3.fromRGB(255, 187, 56),
			orange = Color3.fromRGB(255, 132, 40),
			red = Color3.fromRGB(255, 76, 96),
		}
	end

	App.C = App.Theme.compute(App.CFG.hue)

	function App.Theme.K(hue)
		hue = hue or App.CFG.hue
		return App.Theme.hsl(hue, 1, 0.68),
			App.Theme.hsl(hue + 45, 1, 0.62),
			App.Theme.hsl(hue + 190, 1, 0.68)
	end

	function App.Theme.P(hue)
		hue = hue or App.CFG.hue
		return App.Theme.hsl(hue, 1, 0.62),
			App.Theme.hsl(hue, 0.92, 0.38)
	end

	function App.Theme.apply(hue)
		App.CFG.hue = hue

		local cols = App.Theme.compute(hue)

		for k, v in pairs(cols) do
			App.C[k] = v
		end

		if App.State.hueNV then
			App.State.hueNV.Value = hue
		end

		if type(App.State.themeFns) == "table" then
			for _, fn in ipairs(App.State.themeFns) do
				pcall(fn)
			end
		end
	end
end

--==============================================================
-- UTILIDADES UI
--==============================================================
do
	local App = _G.__FALLTP_APP
	local TweenService = App.Services.TweenService

	function App.new(class, props, parent)
		local o = Instance.new(class)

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

	function App.corner(parent, px)
		return App.new("UICorner", {
			CornerRadius = px == "full" and UDim.new(1, 0) or UDim.new(0, px or 8),
		}, parent)
	end

	function App.pad(parent, l, t, r, b)
		return App.new("UIPadding", {
			PaddingLeft = UDim.new(0, l or 0),
			PaddingTop = UDim.new(0, t or 0),
			PaddingRight = UDim.new(0, r or l or 0),
			PaddingBottom = UDim.new(0, b or t or 0),
		}, parent)
	end

	function App.list(parent, props)
		local p = {
			SortOrder = Enum.SortOrder.LayoutOrder,
		}

		if props then
			for k, v in pairs(props) do
				p[k] = v
			end
		end

		return App.new("UIListLayout", p, parent)
	end

	function App.ord(parent)
		local n = (parent:GetAttribute("n") or 0) + 1
		parent:SetAttribute("n", n)
		return n
	end

	function App.commas(n)
		local s = tostring(math.floor(n + 0.5))
		local f

		repeat
			s, f = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		until f == 0

		return s
	end

	function App.tween(o, t, goal, style, dir)
		if not App.S.anim then
			for k, v in pairs(goal) do
				o[k] = v
			end
			return nil
		end

		local ok, tw = pcall(function()
			return TweenService:Create(
				o,
				TweenInfo.new(
					t,
					style or Enum.EasingStyle.Quint,
					dir or Enum.EasingDirection.Out
				),
				goal
			)
		end)

		if ok and tw then
			tw:Play()
			return tw
		end

		return nil
	end

	function App.label(parent, text, props)
		props = props or {}

		return App.new("TextLabel", {
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = props.color or App.C.text,
			TextTransparency = props.trans or 0,
			Font = props.font or Enum.Font.Gotham,
			TextSize = props.size or 12,
			TextXAlignment = props.align or Enum.TextXAlignment.Left,
			TextYAlignment = props.yalign or Enum.TextYAlignment.Center,
			TextWrapped = props.wrapped == nil and true or props.wrapped,
			TextTruncate = props.truncate or Enum.TextTruncate.AtEnd,
			Size = props.size2 or UDim2.new(1, 0, 0, 0),
			AutomaticSize = props.auto,
			Position = props.pos,
			AnchorPoint = props.anchor,
			LayoutOrder = props.order,
			ZIndex = props.z,
		}, parent)
	end

	function App.inline(parent, text, props)
		props = props or {}
		props.size2 = props.size2 or UDim2.new()
		props.auto = props.auto or Enum.AutomaticSize.XY
		props.wrapped = false

		return App.label(parent, text, props)
	end

	function App.guiParent()
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and h then
				return h
			end
		end

		local ok, cg = pcall(function()
			return game:GetService("CoreGui")
		end)

		if ok and cg then
			return cg
		end

		return App.Services.LP:WaitForChild("PlayerGui")
	end
end
    --[[
	HYBRID PRO | SEMIFINAL LOGIC + UIPROFESIONAL SHELL
	PARTE 2/4
	- Personaje
	- Objetivo
	- TP infinito
	- Rondas / TPs
	- Lugares
	- Persistencia
	- Reset al morir/reaparecer
]]

do
	local App = _G.__FALLTP_APP
	local S = App.Services
	local State = App.State
	local CFG = App.CFG
	local K = App.K

	--==========================================================
	-- PERSONAJE
	--==========================================================
	function App.getChar()
		local c = S.LP.Character
		return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
	end

	function App.ready()
		local c, h, hrp = App.getChar()

		if not (c and h and hrp) then
			App.setStatus("Sin personaje vivo", "bad")
			return false
		end

		if h.Health <= 0 then
			App.setStatus("Estas muerto", "bad")
			return false
		end

		return true
	end

	function App.getTargetPos()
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

	function App.playerGetter()
		if not State.selected or not State.selected.Parent then
			return nil
		end

		return App.getTargetPos()
	end

	function App.victimPos()
		return App.playerGetter()
	end

	function App.getSafePos()
		if CFG.useCustomSafePos then
			return CFG.customSafePos
		end

		return App.SAFE_POS
	end

	function App.frames(base)
		return math.max(1, math.floor(base / math.max(0.1, CFG.speed) + 0.5))
	end

	function App.setStatus(txt, kind)
		State.statusKind = kind or "idle"
		State.statusText = txt

		if type(State.setStatusImpl) == "function" then
			pcall(State.setStatusImpl, txt, kind)
		end
	end

	function App.pushTele(d)
		table.insert(State.tele, d)

		while #State.tele > 28 do
			table.remove(State.tele, 1)
		end
	end

	--==========================================================
	-- CACHE DE POSICIONES
	--==========================================================
	task.spawn(function()
		while App.alive() do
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

	--==========================================================
	-- TP BASE
	--==========================================================
	function App.runTP(getPos, label)
		if State.running then
			App.setStatus("Ya hay un TP en curso", "run")
			return false
		end

		if not getPos() then
			App.setStatus("Destino no disponible", "bad")
			return false
		end

		State.running = true
		State.cancel = false
		State.bestDist = math.huge
		State.lastDist = math.huge
		State.runAttempt = 0
		State.attempts = 0
		State.runT0 = os.clock()
		State.tele = {}

		if App.drawTele then
			pcall(App.drawTele)
		end

		if App.UI and App.UI.showStop then
			pcall(App.UI.showStop, true)
		end

		App.setStatus("TP -> " .. tostring(label), "run")

		local success = false
		local attempt = 0

		local maxAttempts = CFG.infiniteAttempts
			and math.huge
			or math.max(1, CFG.attempts)

		while App.alive() and not State.cancel and attempt < maxAttempts do
			attempt = attempt + 1
			State.runAttempt = attempt
			State.attempts = attempt

			local dest = getPos()
			if not dest then
				break
			end

			local c, h, hrp = App.getChar()
			if not (c and h and hrp) or h.Health <= 0 then
				break
			end

			local curDist = (hrp.Position - dest).Magnitude

			if curDist < CFG.successDist then
				success = true
				State.lastDist = curDist
				State.bestDist = math.min(State.bestDist, curDist)
				App.pushTele(curDist)

				if App.drawTele then
					pcall(App.drawTele)
				end

				break
			end

			-- FALL
			local fallOk = true

			for f = 1, math.max(1, CFG.fallsPerAttempt) do
				local cf, hf, hrpf = App.getChar()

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
					for _ = 1, App.frames(CFG.preFrames) do
						S.RunService.Heartbeat:Wait()
					end
				end
			end

			if not fallOk then
				break
			end

			-- PRE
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

			for _ = 1, App.frames(CFG.preFrames * preMul) do
				S.RunService.Heartbeat:Wait()
			end

			-- TP BURST
			local aim = dest + Vector3.new(0, CFG.offsetY, 0)
			local cf = CFrame.new(aim)

			local cb, hb, hrpb = App.getChar()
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

			-- POST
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

			for _ = 1, App.frames(CFG.postFrames * postMul) do
				S.RunService.Heartbeat:Wait()
			end

			local _, _, hrpNow = App.getChar()
			if not hrpNow then
				break
			end

			local last = (hrpNow.Position - aim).Magnitude

			State.lastDist = last
			State.bestDist = math.min(State.bestDist, last)

			App.pushTele(last)

			if App.drawTele then
				pcall(App.drawTele)
			end

			App.setStatus(string.format(
				"Intento %s | dist %.0f",
				CFG.infiniteAttempts
					and (tostring(attempt) .. "∞")
					or string.format("%d/%d", attempt, CFG.attempts),
				last
			), "run")

			if last < CFG.successDist then
				success = true
				break
			end

			if CFG.delayMs > 0 then
				task.wait((CFG.delayMs / 1000) / math.max(0.1, CFG.speed))
			end
		end

		local elapsed = os.clock() - State.runT0

		if State.cancel then
			App.setStatus(string.format("TP cancelado · %d intentos", attempt), "bad")
		elseif success then
			App.setStatus(string.format("TP EXITOSO (dist %.0f)", State.lastDist), "ok")
		else
			App.setStatus(string.format("TP FALLIDO (mejor %.0f)", State.bestDist), "bad")
		end

		if App.UI and App.UI.updateRunHud then
			pcall(App.UI.updateRunHud, attempt, success, elapsed)
		end

		State.running = false

		if App.UI and App.UI.showStop then
			pcall(App.UI.showStop, false)
		end

		return success
	end

	--==========================================================
	-- TP MULTIPLE / RONDAS
	--==========================================================
	function App.runTPMany(getPos, label)
		if State.runningMany then
			App.setStatus("Ya hay una secuencia de TPs en curso", "run")
			return false
		end

		if not getPos() then
			App.setStatus("Destino no disponible", "bad")
			return false
		end

		State.runningMany = true
		State.cancel = false
		State.successes = 0
		State.currentRun = 0

		local maxRuns = CFG.infiniteRuns
			and math.huge
			or math.max(1, CFG.runs)

		while App.alive() and not State.cancel and State.currentRun < maxRuns do
			State.currentRun = State.currentRun + 1

			local tag = string.format(
				"%s [%s]",
				label,
				CFG.infiniteRuns
					and (tostring(State.currentRun) .. "∞")
					or string.format("%d/%d", State.currentRun, CFG.runs)
			)

			if not App.runTP(getPos, tag) then
				break
			end

			State.successes = State.successes + 1

			if State.currentRun < maxRuns then
				task.wait(K.pauseBetweenRuns)
			end
		end

		if State.cancel then
			App.setStatus("Secuencia cancelada", "bad")
		elseif State.successes > 0 then
			App.setStatus(string.format("Terminado | %d TP exitosos", State.successes), "ok")
		end

		State.runningMany = false

		return State.successes > 0
	end

	--==========================================================
	-- PERSISTENCIA
	--==========================================================
	function App.doSave()
		pcall(function()
			if not writefile then
				return
			end

			local pl = {}

			for _, e in ipairs(State.places) do
				pl[#pl + 1] = {
					n = e.name,
					x = e.pos.X,
					y = e.pos.Y,
					z = e.pos.Z,
				}
			end

			local ui = {}

			if App.UI and App.UI.getSaveData then
				ui = App.UI.getSaveData()
			end

			writefile(App.SAVE_FILE, S.HttpService:JSONEncode({
				cfg = App.CFG,
				places = pl,
				ui = ui,
			}))
		end)
	end

	function App.queueSave()
		if State.saveQueued then
			return
		end

		State.saveQueued = true

		task.delay(0.6, function()
			State.saveQueued = false

			if App.alive() then
				App.doSave()
			end
		end)
	end

	function App.loadSave()
		pcall(function()
			if not (isfile and readfile and isfile(App.SAVE_FILE)) then
				return
			end

			local d = S.HttpService:JSONDecode(readfile(App.SAVE_FILE))

			if type(d) ~= "table" then
				return
			end

			if type(d.cfg) == "table" then
				for k, v in pairs(App.DEFAULTS) do
					local got = d.cfg[k]

					if got ~= nil and type(got) == type(v) then
						App.CFG[k] = got
					end
				end
			end

			if type(d.places) == "table" then
				State.places = {}

				for _, e in ipairs(d.places) do
					if type(e) == "table" and e.n and e.x and e.y and e.z then
						table.insert(State.places, {
							name = tostring(e.n),
							pos = Vector3.new(e.x, e.y, e.z),
						})
					end
				end
			end

			if type(d.ui) == "table" then
				App.__UISAVE = d.ui
			end
		end)
	end

	App.loadSave()
	App.Theme.apply(App.CFG.hue)

	--==========================================================
	-- RESET AL REAPARECER
	--==========================================================
	App.bind(S.LP.CharacterAdded, function()
		task.wait(0.2)

		if not App.alive() then
			return
		end

		State.cancel = true
		State.running = false
		State.runningMany = false
		State.busy = false
		State.cancelSeq = false
		State.proxCar = nil
		State.tele = {}
		State.attempts = 0
		State.currentRun = 0
		State.successes = 0

		App.setStatus("Reaparecido · listo", "idle")

		if App.UI and App.UI.onRespawn then
			pcall(App.UI.onRespawn)
		end
	end)
--[[
	HYBRID PRO | PARTE 3/4
	UI PROFESIONAL SHELL
]]

do
	local App = _G.__FALLTP_APP
	local S = App.Services
	local State = App.State
	local CFG = App.CFG

	local UI = {}
	App.UI = UI

	UI.pages = {}
	UI.tabs = {}
	UI.white = Color3.new(1, 1, 1)
	UI.black = Color3.new(0, 0, 0)
	UI.F = {
		reg = Enum.Font.GothamMedium,
		bold = Enum.Font.GothamBold,
		black = Enum.Font.GothamBlack,
	}

	function UI.fullCorner(o)
		return App.new("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}, o)
	end

	local parent = App.guiParent()
	local old = parent:FindFirstChild("FallTPProUI")
	if old then
		old:Destroy()
	end

	UI.gui = App.new("ScreenGui", {
		Name = "FallTPProUI",
		ResetOnSpawn = false,
		DisplayOrder = 999999,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parent)

	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, UI.gui)
	end

	UI.root = App.new("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, UI.gui)

	UI.uiScale = App.new("UIScale", nil, UI.root)

	--------------------------------------------------------------
	-- TOAST
	--------------------------------------------------------------
	UI.toastLbl = App.new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0.96, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.new(),
		BackgroundColor3 = Color3.fromRGB(10, 4, 6),
		BackgroundTransparency = 1,
		TextTransparency = 1,
		Font = UI.F.bold,
		TextSize = 13,
		TextColor3 = UI.white,
		Text = "",
		ZIndex = 20,
	}, UI.root)

	App.pad(UI.toastLbl, 14, 8)
	App.corner(UI.toastLbl, 8)

	UI.toastTok = 0

	function UI.toast(msg)
		UI.toastTok = UI.toastTok + 1
		local tok = UI.toastTok

		UI.toastLbl.Text = tostring(msg)

		App.tween(UI.toastLbl, 0.25, {
			BackgroundTransparency = 0.2,
			TextTransparency = 0,
		})

		task.delay(1.4, function()
			if tok == UI.toastTok then
				App.tween(UI.toastLbl, 0.3, {
					BackgroundTransparency = 1,
					TextTransparency = 1,
				})
			end
		end)
	end

	--------------------------------------------------------------
	-- TEMA
	--------------------------------------------------------------
	local hueNV = Instance.new("NumberValue")
	hueNV.Value = CFG.hue
	State.hueNV = hueNV

	local function K()
		local h = hueNV.Value
		return App.Theme.hsl(h, 1, 0.68),
			App.Theme.hsl(h + 45, 1, 0.62),
			App.Theme.hsl(h + 190, 1, 0.68)
	end

	local function P()
		local h = hueNV.Value
		return App.Theme.hsl(h, 1, 0.62),
			App.Theme.hsl(h, 0.92, 0.38)
	end

	local function seq2(a, b)
		return ColorSequence.new(a, b)
	end

	local function seq4(a, b, c)
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, a),
			ColorSequenceKeypoint.new(0.33, b),
			ColorSequenceKeypoint.new(0.66, c),
			ColorSequenceKeypoint.new(1, a),
		})
	end

	local function themed(fn)
		fn()
		table.insert(State.themeFns, fn)
	end

	UI.K = K
	UI.P = P
	UI.seq2 = seq2
	UI.seq4 = seq4
	UI.themed = themed

	local VARIANTS = {
		a = {1, 2, 1},
		b = {2, 1, 2},
		c = {3, 1, 3},
	}

	function UI.stroke(parentObj, variant, thick)
		local st = App.new("UIStroke", {
			Thickness = thick or 1.5,
			Color = UI.white,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, parentObj)

		local g = App.new("UIGradient", nil, st)
		local v = VARIANTS[variant or "a"]

		themed(function()
			local k0, k1, k2 = K()
			local ks = {k0, k1, k2}
			g.Color = seq4(ks[v[1]], ks[v[2]], ks[v[3]])
		end)

		table.insert(State.spinners, g)

		return st
	end

	--------------------------------------------------------------
	-- PANEL / CONTENT / GLASS
	--------------------------------------------------------------
	UI.panel = App.new("Frame", {
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.72, 0.82),
		BackgroundTransparency = 1,
		Visible = false,
	}, UI.root)

	App.corner(UI.panel, 10)

	UI.panelStroke = UI.stroke(UI.panel, "a", 2)
	UI.panelStroke.Transparency = 1

	UI.content = App.new("CanvasGroup", {
		Name = "Content",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
	}, UI.panel)

	App.corner(UI.content, 8)

	local scrim = App.new("Frame", {
		BackgroundColor3 = UI.black,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, UI.content)

	local tint = App.new("Frame", {
		BackgroundColor3 = UI.white,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, UI.content)

	local tintG = App.new("UIGradient", {
		Rotation = 45,
	}, tint)

	themed(function()
		local h = hueNV.Value
		tintG.Color = seq2(
			App.Theme.hsl(h, 1, 0.34),
			App.Theme.hsl(h, 0.9, 0.10)
		)
	end)

	local sheen = App.new("Frame", {
		BackgroundColor3 = UI.white,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, UI.content)

	App.new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.84),
			NumberSequenceKeypoint.new(0.34, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, sheen)

	function UI.setGlass(t)
		tint.BackgroundTransparency = t
		scrim.BackgroundTransparency = 1 - (0.06 + (1 - t) * 0.4)
	end

	UI.setGlass(0.6)

	--------------------------------------------------------------
	-- LLUVIA
	--------------------------------------------------------------
	local rainBox = App.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	}, UI.content)

	State.drops = {}

	for i = 1, 40 do
		local len = 6 + math.random() * 10

		local f = App.new("Frame", {
			BorderSizePixel = 0,
			BackgroundColor3 = UI.white,
			BackgroundTransparency = 0.75 + math.random() * 0.13,
			Size = UDim2.fromOffset(1, len),
			Rotation = 8,
			ZIndex = 1,
		}, rainBox)

		State.drops[i] = {
			f = f,
			l = len,
			v = 40 + math.random() * 70,
			x = math.random(),
			y = math.random() * 400,
		}
	end

	themed(function()
		local c = App.Theme.hsl(hueNV.Value, 1, 0.82)

		for _, d in ipairs(State.drops) do
			d.f.BackgroundColor3 = c
		end
	end)

	--------------------------------------------------------------
	-- GLOW
	--------------------------------------------------------------
	local glowBox = App.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	}, UI.content)

	State.glowRings = {}

	for _, r in ipairs({
		{170, 0.965},
		{120, 0.96},
		{78, 0.955},
		{40, 0.95},
	}) do
		local c = App.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(r[1], r[1]),
			BackgroundColor3 = UI.white,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, glowBox)

		UI.fullCorner(c)

		table.insert(State.glowRings, {
			f = c,
			t = r[2],
		})
	end

	local glowOn = false

	function UI.setGlow(v)
		if v == glowOn then
			return
		end

		glowOn = v

		for _, r in ipairs(State.glowRings) do
			App.tween(r.f, 0.3, {
				BackgroundTransparency = v and r.t or 1,
			})
		end
	end

	UI.setGlow(false)

	--------------------------------------------------------------
	-- HEADER
	--------------------------------------------------------------
	UI.header = App.new("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		ZIndex = 2,
	}, UI.content)

	App.new("Frame", {
		BackgroundColor3 = UI.white,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
	}, UI.header)

	local brand = App.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
	}, UI.header)

	App.list(brand, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
	})

	local logo = App.new("Frame", {
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = UI.white,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	}, brand)

	App.corner(logo, 8)

	local logoG = App.new("UIGradient", {
		Rotation = 45,
	}, logo)

	themed(function()
		local p1, p2 = P()
		logoG.Color = seq2(p1, p2)
	end)

	UI.stroke(logo, "a", 1.2)

	App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "!",
		Font = UI.F.black,
		TextSize = 16,
		TextColor3 = UI.white,
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, logo)

	UI.title = App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "HYBRID PRO",
		Font = UI.F.black,
		TextSize = 16,
		TextColor3 = UI.white,
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
		TextWrapped = false,
		LayoutOrder = 2,
	}, brand)

	UI.statusLbl = App.new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(200, 16),
		BackgroundTransparency = 1,
		Text = "Listo",
		Font = UI.F.bold,
		TextSize = 12,
		TextColor3 = UI.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextWrapped = false,
		ZIndex = 3,
	}, UI.header)

	local right = App.new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
	}, UI.header)

	App.list(right, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 8),
	})

	UI.closeBtn = App.new("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Color3.fromRGB(255, 107, 107),
		BorderSizePixel = 0,
		LayoutOrder = 1,
	}, right)

	App.corner(UI.closeBtn, 8)

	App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "X",
		Font = UI.F.bold,
		TextSize = 15,
		TextColor3 = UI.white,
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, UI.closeBtn)

	--------------------------------------------------------------
	-- NAV / BODY / FOOT
	--------------------------------------------------------------
	UI.nav = App.new("Frame", {
		Name = "Nav",
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, UI.content)

	App.pad(UI.nav, 8, 10)

	UI.navList = App.list(UI.nav, {
		Padding = UDim.new(0, 3),
	})

	UI.body = App.new("ScrollingFrame", {
		Name = "Body",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = UI.white,
		ScrollBarImageTransparency = 0.6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 2,
	}, UI.content)

	App.pad(UI.body, 14, 14, 18, 14)

	UI.foot = App.new("Frame", {
		Name = "Foot",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 26),
		ZIndex = 2,
	}, UI.content)

	App.new("Frame", {
		BackgroundColor3 = UI.white,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 1),
	}, UI.foot)

	local footLeft = App.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
	}, UI.foot)

	App.list(footLeft, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 12),
	})

	local onlineBox = App.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1,
	}, footLeft)

	App.list(onlineBox, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
	})

	local dot = App.new("Frame", {
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Color3.fromRGB(61, 220, 132),
		BorderSizePixel = 0,
		LayoutOrder = 1,
	}, onlineBox)

	UI.fullCorner(dot)

	App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "En línea",
		Font = UI.F.reg,
		TextSize = 11,
		TextColor3 = UI.white,
		TextTransparency = 0.15,
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
		TextWrapped = false,
		LayoutOrder = 2,
	}, onlineBox)

	App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "v3",
		Font = UI.F.reg,
		TextSize = 11,
		TextColor3 = UI.white,
		TextTransparency = 0.15,
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
		TextWrapped = false,
		LayoutOrder = 2,
	}, footLeft)

	UI.pingLbl = App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "-- ms",
		Font = UI.F.reg,
		TextSize = 11,
		TextColor3 = UI.white,
		TextTransparency = 0.15,
		Size = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.XY,
		TextWrapped = false,
		LayoutOrder = 3,
	}, footLeft)

	--------------------------------------------------------------
	-- BLUR
	--------------------------------------------------------------
	if App.UIConfig.UseWorldBlur then
		local Lighting = game:GetService("Lighting")

		UI.blur = Lighting:FindFirstChild("HybridProBlur") or App.new("BlurEffect", {
			Name = "HybridProBlur",
			Size = 0,
		}, Lighting)
	end

	--------------------------------------------------------------
	-- ABRIR / CERRAR
	--------------------------------------------------------------
	UI.isOpen = false

	function UI.open()
		if UI.isOpen then
			return
		end

		UI.isOpen = true
		State.isOpen = true
		UI.menuBtn.Visible = false
		UI.panel.Visible = true
		UI.panel.Position = UDim2.new(0.5, 0, 0.5, 24)

		App.tween(UI.panel, 0.35, {
			Position = UDim2.fromScale(0.5, 0.5),
		}, Enum.EasingStyle.Back)

		App.tween(UI.content, 0.25, {
			GroupTransparency = 0,
		})

		App.tween(UI.panelStroke, 0.25, {
			Transparency = 0,
		})

		if UI.blur then
			App.tween(UI.blur, 0.35, {
				Size = 14,
			})
		end

		if UI.selectTab then
			UI.selectTab(State.currentTab or "tp", true)
		end
	end

	function UI.close()
		if not UI.isOpen then
			return
		end

		UI.isOpen = false
		State.isOpen = false

		UI.setGlow(false)

		App.tween(UI.panel, 0.2, {
			Position = UDim2.new(0.5, 0, 0.5, 24),
		})

		App.tween(UI.content, 0.2, {
			GroupTransparency = 1,
		})

		App.tween(UI.panelStroke, 0.2, {
			Transparency = 1,
		})

		if UI.blur then
			App.tween(UI.blur, 0.25, {
				Size = 0,
			})
		end

		task.delay(0.22, function()
			if not UI.isOpen then
				UI.panel.Visible = false
				UI.menuBtn.Visible = true
			end
		end)
	end

	App.bind(UI.closeBtn.MouseButton1Click, function()
		UI.close()
	end)

	--------------------------------------------------------------
	-- MENU BUTTON
	--------------------------------------------------------------
	UI.menuBtn = App.new("TextButton", {
		Name = "MenuButton",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = UI.white,
		BorderSizePixel = 0,
		Visible = true,
		ZIndex = 5,
	}, UI.root)

	App.corner(UI.menuBtn, 10)

	local mbG = App.new("UIGradient", {
		Rotation = 45,
	}, UI.menuBtn)

	themed(function()
		local p1, p2 = P()
		mbG.Color = seq2(p1, p2)
	end)

	App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "=",
		Font = UI.F.black,
		TextSize = 24,
		TextColor3 = UI.white,
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, UI.menuBtn)

	App.bind(UI.menuBtn.MouseButton1Click, function()
		UI.open()
	end)

	--------------------------------------------------------------
	-- STATUS IMPL
	--------------------------------------------------------------
	State.setStatusImpl = function(txt, kind)
		if not UI.statusLbl then
			return
		end

		UI.statusLbl.Text = tostring(txt)

		local col = UI.white

		if kind == "ok" then
			col = Color3.fromRGB(61, 220, 132)
		elseif kind == "bad" then
			col = Color3.fromRGB(255, 107, 107)
		elseif kind == "run" then
			col = Color3.fromRGB(255, 187, 56)
		end

		UI.statusLbl.TextColor3 = col
	end

	--------------------------------------------------------------
	-- RESCALE / DEVICE / LAYOUT
	--------------------------------------------------------------
	function UI.rescale()
		local vp = UI.gui.AbsoluteSize

		if vp.X < 10 or vp.Y < 10 then
			return
		end

		local s = math.clamp(math.min(vp.X / 560, vp.Y / 400), 0.6, 2.2)
		UI.uiScale.Scale = s
		UI.root.Size = UDim2.fromScale(1 / s, 1 / s)
	end

	function UI.detectDevice()
		local vp = UI.gui.AbsoluteSize

		if S.UIS.GamepadEnabled and not S.UIS.TouchEnabled and not S.UIS.KeyboardEnabled then
			return "console"
		end

		if S.UIS.TouchEnabled and not S.UIS.KeyboardEnabled then
			return (math.min(vp.X, vp.Y) < 600) and "phone" or "tablet"
		end

		return "pc"
	end

	UI.LAYOUT = {
		phone = {w = 0.94, h = 0.92},
		tablet = {w = 0.88, h = 0.86},
		pc = {w = 0.72, h = 0.82},
		console = {w = 0.74, h = 0.80},
	}

	function UI.applyLayout()
		UI.rescale()

		UI.mode = UI.detectDevice()

		local cfg = UI.LAYOUT[UI.mode]
		local portrait = UI.gui.AbsoluteSize.Y > UI.gui.AbsoluteSize.X

		UI.panel.Size = UDim2.fromScale(
			cfg.w,
			(UI.mode == "phone" and portrait) and 0.7 or cfg.h
		)

		local phone = UI.mode == "phone"
		local footH = phone and 0 or 26

		UI.foot.Visible = not phone
		UI.title.Visible = not phone
		UI.statusLbl.Visible = not phone

		if phone then
			UI.nav.Position = UDim2.fromOffset(0, 52)
			UI.nav.Size = UDim2.new(1, 0, 0, 48)

			UI.navList.FillDirection = Enum.FillDirection.Horizontal
			UI.navList.HorizontalAlignment = Enum.HorizontalAlignment.Center
			UI.navList.VerticalAlignment = Enum.VerticalAlignment.Center

			UI.body.Position = UDim2.fromOffset(0, 100)
			UI.body.Size = UDim2.new(1, 0, 1, -100)
		else
			UI.nav.Position = UDim2.fromOffset(0, 52)
			UI.nav.Size = UDim2.new(0, 150, 1, -52 - footH)

			UI.navList.FillDirection = Enum.FillDirection.Vertical
			UI.navList.HorizontalAlignment = Enum.HorizontalAlignment.Left
			UI.navList.VerticalAlignment = Enum.VerticalAlignment.Top

			UI.body.Position = UDim2.fromOffset(150, 52)
			UI.body.Size = UDim2.new(1, -150, 1, -52 - footH)
		end

		if type(UI.tabs) == "table" then
			for _, t in pairs(UI.tabs) do
				if phone then
					t.btn.Size = UDim2.fromOffset(0, 36)
					t.btn.AutomaticSize = Enum.AutomaticSize.X
				else
					t.btn.AutomaticSize = Enum.AutomaticSize.None
					t.btn.Size = UDim2.new(1, 0, 0, 40)
				end
			end
		end

		if UI.selectTab then
			UI.selectTab(State.currentTab or "tp", true)
		end
	end

	App.bind(UI.gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		if App.alive() then
			UI.applyLayout()
		end
	end)

	UI.applyLayout()

	--------------------------------------------------------------
	-- TOGGLE KEY
	--------------------------------------------------------------
	App.bind(S.UIS.InputBegan, function(i, gp)
		if gp then
			return
		end

		if i.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end

		if i.KeyCode == App.UIConfig.ToggleKey then
			if S.UIS:GetFocusedTextBox() then
				return
			end

			if UI.isOpen then
				UI.close()
			else
				UI.open()
			end
		end
	end)

	--------------------------------------------------------------
	-- GLOW INPUT
	--------------------------------------------------------------
	local function insideContent(p)
		local a = UI.content.AbsolutePosition
		local sz = UI.content.AbsoluteSize

		return p.X >= a.X
			and p.X <= a.X + sz.X
			and p.Y >= a.Y
			and p.Y <= a.Y + sz.Y
	end

	App.bind(S.UIS.InputChanged, function(i)
		if not UI.isOpen or not App.S.sheen then
			return
		end

		if i.UserInputType ~= Enum.UserInputType.MouseMovement
			and i.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local p = Vector2.new(i.Position.X, i.Position.Y)

		if insideContent(p) then
			local a = UI.content.AbsolutePosition
			local sz = UI.content.AbsoluteSize

			local pos = UDim2.fromScale(
				(p.X - a.X) / sz.X,
				(p.Y - a.Y) / sz.Y
			)

			for _, r in ipairs(State.glowRings) do
				r.f.Position = pos
			end

			UI.setGlow(true)
		else
			UI.setGlow(false)
		end
	end)

	App.bind(S.UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.Touch then
			UI.setGlow(false)
		end
	end)

	--------------------------------------------------------------
	-- RENDER LOOP
	--------------------------------------------------------------
	App.bind(S.RunService.RenderStepped, function(dt)
		if not App.alive() then
			return
		end

		if UI.isOpen and App.S.spin and App.S.anim then
			local a = (os.clock() * 40) % 360

			for _, g in ipairs(State.spinners) do
				if g and g.Parent then
					g.Rotation = a
				end
			end
		end

		local showRain = UI.isOpen and App.S.rain and App.S.anim
		rainBox.Visible = showRain

		if showRain then
			local H = UI.content.AbsoluteSize.Y / math.max(0.01, UI.uiScale.Scale)

			for _, d in ipairs(State.drops) do
				d.y = d.y + d.v * dt

				if d.y > H + d.l then
					d.y = -d.l
					d.x = math.random()
				end

				d.f.Position = UDim2.new(d.x, 0, 0, d.y)
			end
		end
	end)

	--------------------------------------------------------------
	-- PING LOOP
	--------------------------------------------------------------
	task.spawn(function()
		local Stats = game:GetService("Stats")

		while App.alive() do
			local ok, v = pcall(function()
				return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			end)

			if UI.pingLbl then
				UI.pingLbl.Text = ok and (math.floor(v + 0.5) .. " ms") or "-- ms"
			end

			task.wait(2)
		end
	end)
end
--[[
	HYBRID PRO | PARTE 3/4
	WIDGETS UI
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local S = App.Services

	local W = {}
	App.Widgets = W

	W.F = UI.F

	local white = UI.white
	local black = UI.black

	function W.label(par, txt, size, font, trans, props)
		local l = App.new("TextLabel", {
			BackgroundTransparency = 1,
			Text = txt,
			TextColor3 = white,
			TextTransparency = trans or 0,
			Font = font or W.F.reg,
			TextSize = size or 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, par)

		if props then
			for k, v in pairs(props) do
				l[k] = v
			end
		end

		return l
	end

	function W.inline(par, txt, size, font, trans, order)
		return W.label(par, txt, size, font, trans, {
			Size = UDim2.new(),
			AutomaticSize = Enum.AutomaticSize.XY,
			TextWrapped = false,
			LayoutOrder = order or 0,
		})
	end

	function W.h4(par, txt)
		local l = W.label(par, txt, 12, W.F.bold, 0.2, {
			LayoutOrder = App.ord(par),
		})

		App.pad(l, 4, 4, 0, 0)

		return l
	end

	function W.rows(par)
		local r = App.new("Frame", {
			BackgroundColor3 = black,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = App.ord(par),
		}, par)

		App.corner(r, 8)
		App.list(r)

		return r
	end

	function W.makeRow(par, title, sub, ctrlW)
		local n = App.ord(par)

		if n > 1 then
			App.new("Frame", {
				BackgroundColor3 = white,
				BackgroundTransparency = 0.9,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 1),
				LayoutOrder = App.ord(par),
			}, par)
		end

		local row = App.new("Frame", {
			Name = title,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = App.ord(par),
		}, par)

		App.pad(row, 14, 10)

		local lblBox = App.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -((ctrlW or 50) + 12), 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, row)

		App.list(lblBox)

		W.label(lblBox, title, 14, W.F.bold, 0, {
			LayoutOrder = 1,
		})

		if sub then
			W.label(lblBox, sub, 11, W.F.reg, 0.28, {
				LayoutOrder = 2,
			})
		end

		local val = App.new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(ctrlW or 50, 32),
		}, row)

		return row, val
	end

	function W.Switch(par, init, name, cb)
		local on = init

		local b = App.new("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(46, 24),
			BackgroundColor3 = white,
			BackgroundTransparency = 0.78,
			BorderSizePixel = 0,
		}, par)

		UI.fullCorner(b)

		local g = App.new("UIGradient", nil, b)

		local knob = App.new("Frame", {
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.fromOffset(3, 3),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
		}, b)

		UI.fullCorner(knob)

		local function paint()
			if on then
				local p1 = UI.P()
				local _, k1 = UI.K()
				g.Color = UI.seq2(p1, k1)
			else
				g.Color = UI.seq2(white, white)
			end
		end

		UI.themed(paint)

		local function render(anim)
			local pos = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
			local bt = on and 0 or 0.78

			if anim then
				App.tween(knob, 0.25, {
					Position = pos,
				}, Enum.EasingStyle.Back)

				App.tween(b, 0.2, {
					BackgroundTransparency = bt,
				})
			else
				knob.Position = pos
				b.BackgroundTransparency = bt
			end

			paint()
		end

		render(false)

		App.bind(b.Activated, function()
			on = not on
			render(true)

			UI.toast(name .. ": " .. (on and "ON" or "OFF"))

			if cb then
				cb(on)
			end
		end)

		return {
			btn = b,
			set = function(v)
				on = v
				render(true)
			end,
		}
	end

	function W.switchRow(par, title, sub, init, cb)
		local row, val = W.makeRow(par, title, sub, 50)

		local sw = W.Switch(val, init, title, cb)

		sw.btn.AnchorPoint = Vector2.new(1, 0.5)
		sw.btn.Position = UDim2.fromScale(1, 0.5)

		return sw, row
	end

	function W.Slider(par, min, max, step, init, fmt, cb, onEnd)
		local box = App.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, par)

		local out = W.label(box, fmt(init), 13, W.F.bold, 0, {
			Size = UDim2.new(0, 44, 1, 0),
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.None,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = false,
		})

		local area = App.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -52, 1, 0),
		}, box)

		local track = App.new("Frame", {
			BackgroundColor3 = black,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 6),
		}, area)

		UI.fullCorner(track)

		local fill = App.new("Frame", {
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0, 1),
		}, track)

		UI.fullCorner(fill)

		local fg = App.new("UIGradient", nil, fill)

		UI.themed(function()
			local p1 = UI.P()
			local _, k1 = UI.K()
			fg.Color = UI.seq2(p1, k1)
		end)

		local knob = App.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, track)

		UI.fullCorner(knob)

		local hit = App.new("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 3,
		}, area)

		local value = init
		local dragging = false

		local function render(v)
			local t = (v - min) / (max - min)

			fill.Size = UDim2.fromScale(t, 1)
			knob.Position = UDim2.fromScale(t, 0.5)
			out.Text = fmt(v)
		end

		local function fromX(x)
			local w = track.AbsoluteSize.X

			if w <= 0 then
				return
			end

			local t = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
			local n = math.floor(t * (max - min) / step + 0.5)
			local v = min + n * step

			if v ~= value then
				value = v
				render(v)

				if cb then
					cb(v)
				end
			end
		end

		App.bind(hit.InputBegan, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1
				or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				UI.body.ScrollingEnabled = false
				fromX(i.Position.X)
			end
		end)

		App.bind(S.UIS.InputChanged, function(i)
			if dragging and (
				i.UserInputType == Enum.UserInputType.MouseMovement
				or i.UserInputType == Enum.UserInputType.Touch
			) then
				fromX(i.Position.X)
			end
		end)

		App.bind(S.UIS.InputEnded, function(i)
			if dragging and (
				i.UserInputType == Enum.UserInputType.MouseButton1
				or i.UserInputType == Enum.UserInputType.Touch
			) then
				dragging = false
				UI.body.ScrollingEnabled = true

				if onEnd then
					onEnd(value)
				end
			end
		end)

		render(init)
	end

	function W.Button(par, txt, o, onClick)
		o = o or {}

		local b = App.new("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			BackgroundTransparency = o.prim and 0 or 0.9,
			Size = o.size or UDim2.fromOffset(96, 34),
			LayoutOrder = o.order,
		}, par)

		App.corner(b, 8)

		local g = App.new("UIGradient", {
			Rotation = 45,
		}, b)

		UI.themed(function()
			if o.prim then
				local p1, p2 = UI.P()
				g.Color = UI.seq2(p1, p2)
			else
				g.Color = UI.seq2(white, white)
			end
		end)

		W.label(b, txt, 13, W.F.bold, 0, {
			Size = UDim2.fromScale(1, 1),
			AutomaticSize = Enum.AutomaticSize.None,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = false,
			ZIndex = 3,
		})

		App.bind(b.Activated, function()
			if onClick then
				onClick()
			end
		end)

		return b
	end

	function W.newPage(id)
		local p = App.new("CanvasGroup", {
			Name = id,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			GroupTransparency = 1,
		}, UI.body)

		App.list(p, {
			Padding = UDim.new(0, 10),
		})

		App.pad(p, 3, 3)

		UI.pages[id] = p

		return p
	end
end
--[[
	HYBRID PRO | PARTE 3/4
	TABS / PÁGINAS
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local State = App.State

	local pages = {
		tp = W.newPage("tp"),
		places = W.newPage("places"),
		set = W.newPage("set"),
		theme = W.newPage("theme"),
		arte = W.newPage("arte"),
	}

	State.pages = pages

	local TAB_DEFS = {
		{"tp", "TP", "TP"},
		{"places", "Lugares", "LG"},
		{"set", "Ajustes", "AJ"},
		{"theme", "Tema", "TM"},
		{"arte", "Arte", "AR"},
	}

	local function selectTab(id, keep)
		State.currentTab = id

		for tid, t in pairs(UI.tabs) do
			local on = tid == id
			t.on = on

			App.tween(t.btn, 0.2, {
				BackgroundTransparency = on and 0 or 1,
			})

			App.tween(t.lbl, 0.2, {
				TextTransparency = on and 0 or 0.28,
			})

			t.lbl.Visible = (UI.mode ~= "phone") or on
			t.st.Enabled = on
		end

		for pid, pg in pairs(UI.pages) do
			if pid == id then
				local wasHidden = not pg.Visible
				pg.Visible = true

				if not keep or wasHidden then
					pg.GroupTransparency = 1

					App.tween(pg, 0.25, {
						GroupTransparency = 0,
					})

					UI.body.CanvasPosition = Vector2.new(0, 0)
				end
			else
				pg.Visible = false
			end
		end
	end

	UI.selectTab = selectTab

	for i, def in ipairs(TAB_DEFS) do
		local b = App.new("TextButton", {
			Name = def[1],
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = UI.white,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 40),
			LayoutOrder = i,
		}, UI.nav)

		App.corner(b, 8)

		local g = App.new("UIGradient", {
			Rotation = 45,
		}, b)

		UI.themed(function()
			local p1, p2 = UI.P()
			g.Color = UI.seq2(p1, p2)
		end)

		local ring = UI.stroke(b, "a", 1.2)
		ring.Enabled = false

		local row = App.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
		}, b)

		App.pad(row, 12, 0)

		App.list(row, {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
		})

		App.new("TextLabel", {
			BackgroundTransparency = 1,
			Text = def[3],
			Font = W.F.black,
			TextSize = 14,
			TextColor3 = UI.white,
			Size = UDim2.fromOffset(22, 22),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			LayoutOrder = 1,
		}, row)

		local lbl = App.new("TextLabel", {
			BackgroundTransparency = 1,
			Text = def[2],
			Font = W.F.bold,
			TextSize = 14,
			TextColor3 = UI.white,
			TextTransparency = 0.28,
			Size = UDim2.new(),
			AutomaticSize = Enum.AutomaticSize.XY,
			TextWrapped = false,
			LayoutOrder = 2,
		}, row)

		UI.tabs[def[1]] = {
			btn = b,
			lbl = lbl,
			st = ring,
			on = false,
		}

		App.bind(b.MouseButton1Click, function()
			selectTab(def[1])
		end)
	end

	function UI.cycleTab(d)
		local idx = 1

		for i, def in ipairs(TAB_DEFS) do
			if def[1] == State.currentTab then
				idx = i
			end
		end

		idx = (idx - 1 + d) % #TAB_DEFS + 1

		selectTab(TAB_DEFS[idx][1])
	end

	UI.applyLayout()
	selectTab("tp", true)
end
--[[
	HYBRID PRO | PARTE 3/4
	PÁGINA TP
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local State = App.State
	local CFG = App.CFG
	local S = App.Services

	local p = State.pages.tp

	State.refresh = State.refresh or {}

	W.h4(p, "Teleport")

	--------------------------------------------------------------
	-- OBJETIVO
	--------------------------------------------------------------
	local obj = W.rows(p)

	local _, targetVal = W.makeRow(obj, "Objetivo", "Jugador seleccionado", 140)

	local targetLbl = W.label(targetVal, "ninguno", 13, W.F.bold, 0, {
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
	})

	local clearBtn = W.Button(obj, "LIMPIAR OBJETIVO", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(obj),
	}, function()
		State.selected = nil
		targetLbl.Text = "ninguno"
		UI.toast("Objetivo limpiado")

		if State.refresh.players then
			State.refresh.players()
		end
	end)

	local search = App.new("TextBox", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.65,
		TextColor3 = UI.white,
		Text = "",
		PlaceholderText = "Buscar jugador...",
		PlaceholderColor3 = Color3.fromRGB(150, 150, 160),
		TextSize = 12,
		Font = W.F.reg,
		ClearTextOnFocus = false,
		LayoutOrder = App.ord(obj),
	}, obj)

	App.corner(search, 8)
	App.pad(search, 10, 0, 10, 0)

	local playerList = App.new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 150),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = UI.white,
		ScrollBarImageTransparency = 0.35,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(),
		LayoutOrder = App.ord(obj),
	}, obj)

	App.corner(playerList, 8)

	local playerListLayout = App.list(playerList, {
		Padding = UDim.new(0, 4),
	})

	App.pad(playerList, 4, 4, 4, 4)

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

					local isSel = State.selected == pl

					local b = App.new("TextButton", {
						Text = pl.DisplayName .. " @" .. pl.Name,
						TextColor3 = isSel and UI.black or UI.white,
						BackgroundColor3 = isSel
							and Color3.fromRGB(61, 220, 132)
							or Color3.fromRGB(28, 32, 48),
						BackgroundTransparency = isSel and 0 or 0.2,
						Size = UDim2.new(1, 0, 0, 24),
						LayoutOrder = order,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						Font = isSel and W.F.bold or W.F.reg,
						TextSize = 11,
						TextTruncate = Enum.TextTruncate.AtEnd,
						AutoButtonColor = false,
					}, playerList)

					App.corner(b, 6)
					App.pad(b, 8, 0, 8, 0)

					App.bind(b.MouseButton1Click, function()
						State.selected = pl
						targetLbl.Text = pl.Name
						UI.toast("Objetivo: " .. pl.Name)

						refreshPlayers()
					end)
				end
			end
		end

		task.defer(function()
			playerList.CanvasSize = UDim2.fromOffset(0, playerListLayout.AbsoluteContentSize.Y)
		end)
	end

	State.refresh.players = refreshPlayers

	App.bind(search:GetPropertyChangedSignal("Text"), function()
		if App.alive() then
			refreshPlayers()
		end
	end)

	App.bind(S.Players.PlayerAdded, function()
		task.wait(0.3)

		if App.alive() then
			refreshPlayers()
		end
	end)

	App.bind(S.Players.PlayerRemoving, function(pl)
		if State.selected == pl then
			State.selected = nil
			targetLbl.Text = "ninguno"
			UI.toast("El jugador salió")
		end

		task.wait(0.3)

		if App.alive() then
			refreshPlayers()
		end
	end)

	--------------------------------------------------------------
	-- ACCIONES
	--------------------------------------------------------------
	W.h4(p, "Acciones")

	local act = W.rows(p)

	local startBtn = W.Button(act, "INICIAR TP SPAM FALL", {
		prim = true,
		size = UDim2.new(1, 0, 0, 38),
		order = App.ord(act),
	}, function()
		if not App.ready() then
			return
		end

		if not State.selected then
			UI.toast("Elige un jugador primero")
			App.setStatus("Elige un jugador primero", "bad")
			return
		end

		State.cancel = false

		task.spawn(function()
			App.runTPMany(function()
				return App.getTargetPos()
			end, State.selected.Name)
		end)
	end)

	UI.stopBtn = W.Button(act, "STOP / CANCELAR", {
		size = UDim2.new(1, 0, 0, 32),
		order = App.ord(act),
	}, function()
		State.cancel = true
		App.setStatus("Cancelando...", "bad")
	end)

	UI.stopBtn.Visible = false

	function UI.showStop(v)
		if UI.stopBtn then
			UI.stopBtn.Visible = v
		end
	end

	local fallBtn = W.Button(act, "FALL MANUAL", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(act),
	}, function()
		local c, h, hrp = App.getChar()

		if not (c and hrp) then
			App.setStatus("Sin personaje", "bad")
			return
		end

		c:PivotTo(CFrame.new(hrp.Position + Vector3.new(0, CFG.height, 0)))
		hrp.AssemblyLinearVelocity = Vector3.new(0, -CFG.fallVel, 0)

		App.setStatus("Fall manual aplicado", "ok")
		UI.toast("Fall manual")
	end)

	--------------------------------------------------------------
	-- TP CONFIG
	--------------------------------------------------------------
	W.h4(p, "Modos de TP")

	local tpCfg = W.rows(p)

	W.switchRow(tpCfg, "Intentos infinitos", "Sigue intentando hasta llegar", CFG.infiniteAttempts, function(v)
		CFG.infiniteAttempts = v
		App.queueSave()
	end)

	local _, attemptsVal = W.makeRow(tpCfg, "Intentos por TP", "Si infinito está apagado", 170)

	W.Slider(attemptsVal, 1, 999, 1, CFG.attempts, function(v)
		return tostring(math.floor(v))
	end, function(v)
		CFG.attempts = math.floor(v)
		App.queueSave()
	end)

	W.switchRow(tpCfg, "Rondas infinitas", "Repite TPs hasta STOP", CFG.infiniteRuns, function(v)
		CFG.infiniteRuns = v
		App.queueSave()
	end)

	local _, runsVal = W.makeRow(tpCfg, "Rondas / TPs", "Cantidad de TPs completos", 170)

	W.Slider(runsVal, 1, 999, 1, CFG.runs, function(v)
		return tostring(math.floor(v))
	end, function(v)
		CFG.runs = math.floor(v)
		App.queueSave()
	end)

	refreshPlayers()
end
--[[
	HYBRID PRO | PARTE 3/4
	PÁGINA LUGARES
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local State = App.State

	local p = State.pages.places

	State.refresh = State.refresh or {}

	W.h4(p, "Lugares")

	local box = W.rows(p)

	local nameBox = App.new("TextBox", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.65,
		TextColor3 = UI.white,
		Text = "",
		PlaceholderText = "Nombre del lugar...",
		PlaceholderColor3 = Color3.fromRGB(150, 150, 160),
		TextSize = 12,
		Font = W.F.reg,
		ClearTextOnFocus = false,
		LayoutOrder = App.ord(box),
	}, box)

	App.corner(nameBox, 8)
	App.pad(nameBox, 10, 0, 10, 0)

	local saveBtn = W.Button(box, "+ GUARDAR POSICIÓN", {
		prim = true,
		size = UDim2.new(1, 0, 0, 32),
		order = App.ord(box),
	}, function()
		local c, h, hrp = App.getChar()

		if not hrp then
			App.setStatus("Sin personaje para guardar", "bad")
			return
		end

		local nm = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")

		if nm == "" then
			nm = string.format("Lugar %d", #State.places + 1)
		end

		local found

		for _, e in ipairs(State.places) do
			if e.name:lower() == nm:lower() then
				found = e
				break
			end
		end

		if found then
			found.pos = hrp.Position
			App.setStatus("Actualizado: " .. found.name, "ok")
			UI.toast("Actualizado")
		else
			table.insert(State.places, {
				name = nm,
				pos = hrp.Position,
			})
			App.setStatus("Guardado: " .. nm, "ok")
			UI.toast("Guardado")
		end

		nameBox.Text = ""
		App.queueSave()

		if State.refresh.places then
			State.refresh.places()
		end
	end)

	local undoBuf = nil

	local clearBtn = W.Button(box, "LIMPIAR LISTA", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(box),
	}, function()
		if #State.places == 0 then
			return
		end

		undoBuf = {}

		for i, e in ipairs(State.places) do
			undoBuf[i] = {
				name = e.name,
				pos = e.pos,
			}
		end

		State.places = {}

		App.queueSave()

		if State.refresh.places then
			State.refresh.places()
		end

		App.setStatus("Lista borrada", "bad")
		UI.toast("Lista borrada")
	end)

	local undoBtn = W.Button(box, "DESHACER", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(box),
	}, function()
		if not undoBuf then
			UI.toast("Nada que deshacer")
			return
		end

		State.places = undoBuf
		undoBuf = nil

		App.queueSave()

		if State.refresh.places then
			State.refresh.places()
		end

		App.setStatus("Lista restaurada", "ok")
		UI.toast("Restaurado")
	end)

	local placeList = App.new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 220),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = UI.white,
		ScrollBarImageTransparency = 0.35,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(),
		LayoutOrder = App.ord(box),
	}, box)

	App.corner(placeList, 8)

	local placeListLayout = App.list(placeList, {
		Padding = UDim.new(0, 5),
	})

	App.pad(placeList, 4, 4, 4, 4)

	local function refreshPlaces()
		for _, ch in ipairs(placeList:GetChildren()) do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end

		if #State.places == 0 then
			local hint = W.label(placeList, "No hay lugares guardados.\nGuarda una posición y luego usa IR.", 11, W.F.reg, 0.35, {
				LayoutOrder = 1,
			})

			hint.Name = "Hint"
		end

		local _, _, hrp = App.getChar()

		local order = {}

		for _, e in ipairs(State.places) do
			table.insert(order, e)
		end

		table.sort(order, function(a, b)
			return a.name:lower() < b.name:lower()
		end)

		for i, entry in ipairs(order) do
			local row = App.new("Frame", {
				Size = UDim2.new(1, 0, 0, 48),
				BackgroundColor3 = Color3.fromRGB(26, 30, 46),
				BackgroundTransparency = 0.25,
				LayoutOrder = i + 1,
			}, placeList)

			App.corner(row, 8)

			W.label(row, entry.name, 12, W.F.bold, 0, {
				Position = UDim2.fromOffset(8, 4),
				Size = UDim2.new(1, -120, 0, 16),
				AutomaticSize = Enum.AutomaticSize.None,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = false,
			})

			local dist = hrp and (hrp.Position - entry.pos).Magnitude or 0

			W.label(row, string.format("%.0f, %.0f, %.0f | %.0f", entry.pos.X, entry.pos.Y, entry.pos.Z, dist), 10, Enum.Font.Code, 0.3, {
				Position = UDim2.fromOffset(8, 24),
				Size = UDim2.new(1, -120, 0, 14),
				AutomaticSize = Enum.AutomaticSize.None,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = false,
			})

			local goBtn = W.Button(row, "IR", {
				prim = true,
				size = UDim2.fromOffset(50, 32),
			}, function()
				local pos = entry.pos

				task.spawn(function()
					App.runTP(function()
						return pos
					end, entry.name)
				end)
			end)

			goBtn.AnchorPoint = Vector2.new(1, 0.5)
			goBtn.Position = UDim2.new(1, -38, 0.5, 0)

			local delBtn = W.Button(row, "X", {
				size = UDim2.fromOffset(28, 32),
			}, function()
				for j, e in ipairs(State.places) do
					if e == entry then
						table.remove(State.places, j)
						break
					end
				end

				App.queueSave()
				refreshPlaces()

				App.setStatus("Eliminado: " .. entry.name, "bad")
				UI.toast("Eliminado")
			end)

			delBtn.AnchorPoint = Vector2.new(1, 0.5)
			delBtn.Position = UDim2.new(1, -6, 0.5, 0)
		end

		task.defer(function()
			placeList.CanvasSize = UDim2.fromOffset(0, placeListLayout.AbsoluteContentSize.Y)
		end)
	end

	State.refresh.places = refreshPlaces

	refreshPlaces()
end
--[[
	HYBRID PRO | PARTE 3/4
	PÁGINA AJUSTES
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local CFG = App.CFG

	local p = State.pages.set

	W.h4(p, "TP")

	local tpRows = W.rows(p)

	local function addToggle(parentRows, title, key, cb)
		W.switchRow(parentRows, title, "", CFG[key], function(v)
			CFG[key] = v

			if cb then
				cb(v)
			end

			App.queueSave()
		end)
	end

	local function addSlider(parentRows, title, key, min, max, step, fmt, cb)
		local _, val = W.makeRow(parentRows, title, nil, 170)

		W.Slider(val, min, max, step, CFG[key], fmt, function(v)
			CFG[key] = v

			if cb then
				cb(v)
			end

			App.queueSave()
		end)
	end

	addToggle(tpRows, "Intentos infinitos", "infiniteAttempts")
	addToggle(tpRows, "Rondas infinitas", "infiniteRuns")
	addToggle(tpRows, "Escalado progresivo", "escalate")
	addToggle(tpRows, "Debug fall", "debugFall")

	addSlider(tpRows, "Intentos", "attempts", 1, 999, 1, "%.0f")
	addSlider(tpRows, "Rondas / TPs", "runs", 1, 999, 1, "%.0f")

	W.h4(p, "Fall")

	local fallRows = W.rows(p)

	addSlider(fallRows, "Altura", "height", 10, 400, 5, "%.0f")
	addSlider(fallRows, "Velocidad de caída", "fallVel", 0, 220, 5, "%.0f")
	addSlider(fallRows, "Rapidez", "speed", 0.25, 4, 0.05, "%.2fx")
	addSlider(fallRows, "Frames antes", "preFrames", 1, 12, 1, "%.0f")
	addSlider(fallRows, "Frames después", "postFrames", 1, 20, 1, "%.0f")
	addSlider(fallRows, "Espera ms", "delayMs", 0, 1000, 10, "%.0f")
	addSlider(fallRows, "Offset Y", "offsetY", 0, 20, 1, "%.0f")
	addSlider(fallRows, "Distancia éxito", "successDist", 5, 120, 1, "%.0f")
	addSlider(fallRows, "Vel llegada", "landVel", -200, 0, 5, "%.0f")
	addSlider(fallRows, "Ráfaga", "burst", 1, 6, 1, "%.0f")
	addSlider(fallRows, "Falls por intento", "fallsPerAttempt", 1, 4, 1, "%.0f")

	W.h4(p, "Interfaz")

	local uiRows = W.rows(p)

	addSlider(uiRows, "Escala UI", "uiScale", 0.6, 1.4, 0.05, "%.2f", function(v)
		if UI.uiScale then
			UI.uiScale.Scale = v
		end
	end)

	addSlider(uiRows, "Tema HSL", "hue", 0, 360, 5, "%.0f", function(v)
		App.Theme.apply(v)
	end)

	addToggle(uiRows, "Animaciones", "anim", function(v)
		App.S.anim = v
	end)

	addToggle(uiRows, "Lluvia", "rain", function(v)
		App.S.rain = v
	end)

	addToggle(uiRows, "Brillo al tocar", "sheen", function(v)
		App.S.sheen = v
	end)

	addToggle(uiRows, "Borde animado", "spin", function(v)
		App.S.spin = v
	end)

	W.h4(p, "Datos")

	local dataRows = W.rows(p)

	W.Button(dataRows, "GUARDAR CONFIG", {
		prim = true,
		size = UDim2.new(1, 0, 0, 32),
		order = App.ord(dataRows),
	}, function()
		App.doSave()
		UI.toast("Config guardada")
	end)

	W.Button(dataRows, "COPIAR CONFIG", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(dataRows),
	}, function()
		local txt = App.Services.HttpService:JSONEncode(CFG)

		if setclipboard then
			setclipboard(txt)
			UI.toast("Config copiada")
		else
			UI.toast("No hay clipboard")
		end
	end)
end
--[[
	HYBRID PRO | PARTE 3/4
	PÁGINA TEMA + ARTE ASCII SIMPLE
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local State = App.State
	local CFG = App.CFG

	--------------------------------------------------------------
	-- TEMA
	--------------------------------------------------------------
	local pTheme = State.pages.theme

	W.h4(pTheme, "Color del tema")

	local themeRows = W.rows(pTheme)

	local swatchBox = App.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = App.ord(themeRows),
	}, themeRows)

	App.pad(swatchBox, 10, 10)

	App.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(40, 40),
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, swatchBox)

	local THEMES = {
		{"Rojo", 352},
		{"Naranja", 22},
		{"Ámbar", 42},
		{"Verde", 145},
		{"Turquesa", 178},
		{"Azul", 215},
		{"Violeta", 265},
		{"Rosa", 322},
	}

	local themeName = W.label(themeRows, "Rojo", 13, W.F.bold, 0, {
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = App.ord(themeRows),
	})

	for i, t in ipairs(THEMES) do
		local b = App.new("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = UI.white,
			BorderSizePixel = 0,
			LayoutOrder = i,
		}, swatchBox)

		UI.fullCorner(b)

		App.new("UIGradient", {
			Rotation = 45,
			Color = ColorSequence.new(
				App.Theme.hsl(t[2], 1, 0.66),
				App.Theme.hsl(t[2] + 40, 1, 0.56)
			),
		}, b)

		App.bind(b.Activated, function()
			App.Theme.apply(t[2])
			themeName.Text = t[1]
			UI.toast("Tema: " .. t[1])
		end)
	end

	local _, glassVal = W.makeRow(themeRows, "Transparencia", "Cristal del panel", 170)

	W.Slider(glassVal, 30, 90, 5, 60, function(v)
		return string.format("%.2f", v / 100)
	end, function(v)
		UI.setGlass(v / 100)
	end)

	W.switchRow(themeRows, "Lluvia", "", App.S.rain, function(v)
		App.S.rain = v
	end)

	W.switchRow(themeRows, "Brillo al tocar", "", App.S.sheen, function(v)
		App.S.sheen = v
	end)

	W.switchRow(themeRows, "Borde animado", "", App.S.spin, function(v)
		App.S.spin = v
	end)

	W.switchRow(themeRows, "Animaciones", "", App.S.anim, function(v)
		App.S.anim = v
	end)

	--------------------------------------------------------------
	-- ARTE ASCII SIMPLE
	--------------------------------------------------------------
	local pArte = State.pages.arte

	W.h4(pArte, "Arte / Texto ASCII")

	local artRows = W.rows(pArte)

	local BLK_LINES = {
		"###    ### ######   ######  ######   ######  ######   #####",
		"####  #### ##   ## ##      ##       ##    ## ##   ## ##   ##",
		"## #### ## ######  ##      ##   ### ##    ## ##   ## #######",
		"##  ##  ## ##   ## ##      ##    ## ## __ ## ##   ## ##   ##",
		"##      ## ##   ##  ######  ######   ######  ######  ##   ##",
		"                                        ^^",
	}

	local ascii = table.concat(BLK_LINES, "\n")

	local artBox = App.new("TextBox", {
		Size = UDim2.new(1, 0, 0, 180),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.45,
		Text = ascii,
		TextColor3 = Color3.fromRGB(255, 206, 110),
		TextSize = 8,
		Font = Enum.Font.Code,
		MultiLine = true,
		TextWrapped = false,
		TextEditable = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = App.ord(artRows),
	}, artRows)

	App.corner(artBox, 8)
	App.pad(artBox, 8, 8, 8, 8)

	W.Button(artRows, "COPIAR ASCII", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(artRows),
	}, function()
		if setclipboard then
			setclipboard(ascii)
			UI.toast("ASCII copiado")
		else
			UI.toast("No hay clipboard")
		end
	end)

	W.Button(artRows, "GUARDAR ASCII", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(artRows),
	}, function()
		if writefile then
			writefile("HybridProASCII.txt", ascii)
			UI.toast("Guardado HybridProASCII.txt")
		else
			UI.toast("No hay writefile")
		end
	end)
end
--[[
	HYBRID PRO | PARTE 3/4
	PÁGINA TEMA + ARTE ASCII SIMPLE
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local State = App.State
	local CFG = App.CFG

	--------------------------------------------------------------
	-- TEMA
	--------------------------------------------------------------
	local pTheme = State.pages.theme

	W.h4(pTheme, "Color del tema")

	local themeRows = W.rows(pTheme)

	local swatchBox = App.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = App.ord(themeRows),
	}, themeRows)

	App.pad(swatchBox, 10, 10)

	App.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(40, 40),
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, swatchBox)

	local THEMES = {
		{"Rojo", 352},
		{"Naranja", 22},
		{"Ámbar", 42},
		{"Verde", 145},
		{"Turquesa", 178},
		{"Azul", 215},
		{"Violeta", 265},
		{"Rosa", 322},
	}

	local themeName = W.label(themeRows, "Rojo", 13, W.F.bold, 0, {
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = App.ord(themeRows),
	})

	for i, t in ipairs(THEMES) do
		local b = App.new("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = UI.white,
			BorderSizePixel = 0,
			LayoutOrder = i,
		}, swatchBox)

		UI.fullCorner(b)

		App.new("UIGradient", {
			Rotation = 45,
			Color = ColorSequence.new(
				App.Theme.hsl(t[2], 1, 0.66),
				App.Theme.hsl(t[2] + 40, 1, 0.56)
			),
		}, b)

		App.bind(b.Activated, function()
			App.Theme.apply(t[2])
			themeName.Text = t[1]
			UI.toast("Tema: " .. t[1])
		end)
	end

	local _, glassVal = W.makeRow(themeRows, "Transparencia", "Cristal del panel", 170)

	W.Slider(glassVal, 30, 90, 5, 60, function(v)
		return string.format("%.2f", v / 100)
	end, function(v)
		UI.setGlass(v / 100)
	end)

	W.switchRow(themeRows, "Lluvia", "", App.S.rain, function(v)
		App.S.rain = v
	end)

	W.switchRow(themeRows, "Brillo al tocar", "", App.S.sheen, function(v)
		App.S.sheen = v
	end)

	W.switchRow(themeRows, "Borde animado", "", App.S.spin, function(v)
		App.S.spin = v
	end)

	W.switchRow(themeRows, "Animaciones", "", App.S.anim, function(v)
		App.S.anim = v
	end)

	--------------------------------------------------------------
	-- ARTE ASCII SIMPLE
	--------------------------------------------------------------
	local pArte = State.pages.arte

	W.h4(pArte, "Arte / Texto ASCII")

	local artRows = W.rows(pArte)

	local BLK_LINES = {
		"###    ### ######   ######  ######   ######  ######   #####",
		"####  #### ##   ## ##      ##       ##    ## ##   ## ##   ##",
		"## #### ## ######  ##      ##   ### ##    ## ##   ## #######",
		"##  ##  ## ##   ## ##      ##    ## ## __ ## ##   ## ##   ##",
		"##      ## ##   ##  ######  ######   ######  ######  ##   ##",
		"                                        ^^",
	}

	local ascii = table.concat(BLK_LINES, "\n")

	local artBox = App.new("TextBox", {
		Size = UDim2.new(1, 0, 0, 180),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.45,
		Text = ascii,
		TextColor3 = Color3.fromRGB(255, 206, 110),
		TextSize = 8,
		Font = Enum.Font.Code,
		MultiLine = true,
		TextWrapped = false,
		TextEditable = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = App.ord(artRows),
	}, artRows)

	App.corner(artBox, 8)
	App.pad(artBox, 8, 8, 8, 8)

	W.Button(artRows, "COPIAR ASCII", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(artRows),
	}, function()
		if setclipboard then
			setclipboard(ascii)
			UI.toast("ASCII copiado")
		else
			UI.toast("No hay clipboard")
		end
	end)

	W.Button(artRows, "GUARDAR ASCII", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(artRows),
	}, function()
		if writefile then
			writefile("HybridProASCII.txt", ascii)
			UI.toast("Guardado HybridProASCII.txt")
		else
			UI.toast("No hay writefile")
		end
	end)
end
--[[
	HYBRID PRO | PARTE 3/4
	ARRANQUE UI
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI

	task.defer(function()
		if not App.alive() then
			return
		end

		UI.applyLayout()
		UI.open()

		App.setStatus("Listo", "idle")

		if App.UI and App.UI.toast then
			App.UI.toast("Hybrid Pro cargado")
		end
	end)
end
--[[
	HYBRID PRO | PARTE 4/4
	CAOS KIT: LÓGICA
]]

do
	local App = _G.__FALLTP_APP
	local S = App.Services
	local State = App.State
	local CFG = App.CFG
	local K = App.K

	local Caos = {}
	App.Caos = Caos

	function Caos.log(msg)
		msg = tostring(msg)

		table.insert(State.logLines, msg)

		if #State.logLines > 200 then
			table.remove(State.logLines, 1)
		end

		if State.logBox then
			State.logBox.Text = table.concat(State.logLines, "\n")
		end

		print("[CAOS] " .. msg)
	end

	--------------------------------------------------------------
	-- REMOTE INTERACT
	--------------------------------------------------------------
	local Interact

	do
		local ok, ev = pcall(function()
			return S.RS:WaitForChild("Events", 10):WaitForChild("Interact", 10)
		end)

		Interact = ok and ev or nil
	end

	function Caos.interact(inst, key)
		if not Interact then
			return false
		end

		return pcall(function()
			Interact:FireServer(inst, key)
		end)
	end

	--------------------------------------------------------------
	-- UTILIDADES DE CARROS
	--------------------------------------------------------------
	function Caos.seated(h, seat)
		return h ~= nil
			and h.Sit == true
			and (seat == nil or h.SeatPart == seat)
	end

	function Caos.findSeat(car)
		if not car then
			return nil
		end

		return car:FindFirstChild("DriveSeat")
			or car:FindFirstChildWhichIsA("VehicleSeat")
	end

	function Caos.passSeats(car)
		local out = {}

		if not car then
			return out
		end

		for _, d in ipairs(car:GetDescendants()) do
			if d:IsA("Seat") and not d:IsA("VehicleSeat") then
				out[#out + 1] = d
			end
		end

		return out
	end

	function Caos.carRoot(car)
		if not car then
			return nil
		end

		return car.PrimaryPart
			or car:FindFirstChild("Chassis")
			or car:FindFirstChildWhichIsA("BasePart")
	end

	function Caos.listCars()
		local cars = {}
		local seen = {}

		local vf = workspace:FindFirstChild("Vehicles")

		local source = vf and vf:GetChildren() or workspace:GetDescendants()

		for _, o in ipairs(source) do
			if o:IsA("Model") and Caos.findSeat(o) and not seen[o] then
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

	function Caos.noDriver(car)
		local s = Caos.findSeat(car)

		if s and s.Occupant then
			return false
		end

		local drv = car:GetAttribute("Driver")

		return drv == nil or drv == 0
	end

	function Caos.hasPassenger(car)
		for _, s in ipairs(Caos.passSeats(car)) do
			if s.Occupant then
				return true
			end
		end

		return false
	end

	function Caos.nearestCar(maxDist, needNoDriver)
		local _, _, hrp = App.getChar()

		if not hrp then
			return nil
		end

		local best = nil
		local bestDist = math.huge

		for _, car in ipairs(Caos.listCars()) do
			if not needNoDriver or Caos.noDriver(car) then
				local r = Caos.carRoot(car)

				if r then
					local d = (r.Position - hrp.Position).Magnitude

					if d < bestDist then
						best = car
						bestDist = d
					end
				end
			end
		end

		if best and bestDist <= maxDist then
			return best
		end

		return nil
	end

	function Caos.health(car)
		local st = car and car:FindFirstChild("Stats")
		local h = st and st:FindFirstChild("Health")

		if h and (h:IsA("IntValue") or h:IsA("NumberValue")) then
			return h.Value
		end

		return nil
	end

	function Caos.rawTP(pos)
		local c, h, hrp = App.getChar()

		if not (c and hrp) then
			return false
		end

		local cf = CFrame.new(pos)

		pcall(function()
			c:PivotTo(cf)
		end)

		hrp.CFrame = cf
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero

		return true
	end

	function Caos.carOfSeat()
		local _, h = App.getChar()
		local s = h and h.SeatPart

		if not s then
			return nil
		end

		return s:FindFirstAncestorOfClass("Model")
	end

	--------------------------------------------------------------
	-- SENTARSE / BAJARSE
	--------------------------------------------------------------
	function Caos.forceSit(seat)
		if not seat or not seat.Parent then
			return false
		end

		local c, h, hrp = App.getChar()

		if not (h and hrp) then
			return false
		end

		for intento = 1, K.sitTries do
			local _, hh = App.getChar()

			if Caos.seated(hh, seat) then
				return true
			end

			pcall(function()
				seat:Sit(hh)
			end)

			for _ = 1, 3 do
				S.RunService.Heartbeat:Wait()

				local _, h2 = App.getChar()

				if Caos.seated(h2, seat) then
					return true
				end
			end

			if intento >= 2 then
				Caos.interact(seat, "E")
			end
		end

		local _, h3 = App.getChar()

		return Caos.seated(h3, seat)
	end

	function Caos.mountSeat(seat, label)
		if not seat or not seat.Parent then
			Caos.log(label .. ": silla invalida")
			return false
		end

		local c, h, hrp = App.getChar()

		if not hrp then
			return false
		end

		local d = (seat.Position - hrp.Position).Magnitude

		if d > K.proxActionDist then
			Caos.log(string.format("%s: estas a %.0f (max %.0f)", label, d, K.proxActionDist))
			return false
		end

		for i = 1, 3 do
			Caos.rawTP(seat.Position + Vector3.new(0, 2, 0))

			if Caos.forceSit(seat) then
				Caos.log(label .. " OK")
				return true
			end

			Caos.log(label .. " reintento " .. i)

			task.wait(0.12)
		end

		Caos.log(label .. " FALLO")

		return false
	end

	function Caos.grabSeat(car)
		local seat = Caos.findSeat(car)

		if not seat then
			return false
		end

		Caos.rawTP(seat.Position + Vector3.new(0, 2, 0))

		return Caos.forceSit(seat)
	end

	function Caos.unsit()
		local _, h = App.getChar()

		if h then
			pcall(function()
				h.Sit = false
			end)

			pcall(function()
				h:ChangeState(Enum.HumanoidStateType.Jumping)
			end)
		end

		for _ = 1, 25 do
			S.RunService.Heartbeat:Wait()

			local _, hh = App.getChar()

			if not (hh and hh.Sit) then
				return true
			end

			pcall(function()
				hh.Sit = false
			end)
		end

		return false
	end

	--------------------------------------------------------------
	-- ANCLAJE / EJE
	--------------------------------------------------------------
	function Caos.bringToAnchor(car, anchor)
		if not Caos.grabSeat(car) then
			Caos.log("no se pudo montar")
			return false
		end

		for i = 1, 8 do
			if State.cancelSeq then
				return false
			end

			local _, _, hrp = App.getChar()
			local r = Caos.carRoot(car)

			if hrp and r and (r.Position - anchor).Magnitude <= K.anchorMaxDist then
				Caos.log(string.format("anclaje OK dist=%.0f", (r.Position - anchor).Magnitude))
				return true
			end

			pcall(function()
				car:PivotTo(CFrame.new(anchor))
			end)

			task.wait(0.35)
		end

		local _, _, hrp = App.getChar()
		local r = Caos.carRoot(car)

		return hrp ~= nil
			and r ~= nil
			and (r.Position - anchor).Magnitude <= K.anchorMaxDist
	end

	function Caos.straightAxis(car)
		local r = Caos.carRoot(car)

		if not r then
			return nil
		end

		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = {car, S.LP.Character}
		rp.RespectCanCollide = true

		local origin = r.Position + Vector3.new(0, 3, 0)

		local function clearOf(dir)
			local hit = workspace:Raycast(origin, dir * K.straightLen, rp)

			if hit then
				return (hit.Position - origin).Magnitude
			end

			return K.straightLen
		end

		local base = r.CFrame.LookVector
		base = Vector3.new(base.X, 0, base.Z)

		if base.Magnitude < 0.05 then
			base = Vector3.new(0, 0, 1)
		end

		base = base.Unit

		local bestDir = nil
		local bestClear = -1

		for i = 0, 3 do
			local d = CFrame.Angles(0, math.rad(90 * i), 0) * base
			d = Vector3.new(d.X, 0, d.Z).Unit

			local c = math.min(clearOf(d), clearOf(-d))

			if c > bestClear then
				bestDir = d
				bestClear = c
			end
		end

		if not bestDir or bestClear < K.straightMin then
			return nil
		end

		local yaw = math.atan2(-bestDir.X, -bestDir.Z)

		pcall(function()
			car:PivotTo(CFrame.new(r.Position) * CFrame.Angles(0, yaw, 0))
		end)

		local r2 = Caos.carRoot(car)

		if r2 then
			r2.AssemblyLinearVelocity = Vector3.zero
			r2.AssemblyAngularVelocity = Vector3.zero
		end

		return {
			dir = bestDir,
			clear = bestClear,
		}
	end

	--------------------------------------------------------------
	-- DAÑO HASTA FUEGO
	--------------------------------------------------------------
	function Caos.crashToFire(car, anchor, axisDir)
		local _, h = App.getChar()

		if not Caos.seated(h, Caos.findSeat(car)) then
			if not Caos.grabSeat(car) then
				Caos.log("DANO: no soy conductor")
				return false
			end
		end

		local maxHP = math.max(K.carMaxHP, Caos.health(car) or 0)
		local target = maxHP * K.firePercent / 100
		local speed = K.crashSpeedMin
		local dir = axisDir

		Caos.log(string.format(
			"DANO hasta <= %.0f (15%% de %.0f) · v %.0f",
			target,
			maxHP,
			speed
		))

		for cyc = 1, K.crashMaxCycles do
			if State.cancelSeq then
				Caos.log("DANO: cancelado")
				return false
			end

			local hpBefore = Caos.health(car)

			if hpBefore and hpBefore <= target then
				Caos.log("DANO: FUEGO hp=" .. hpBefore)
				return true
			end

			local r = Caos.carRoot(car)

			if not r or not car.Parent then
				break
			end

			local _, hh = App.getChar()

			if not Caos.seated(hh, Caos.findSeat(car)) then
				Caos.grabSeat(car)
			end

			if (r.Position - anchor).Magnitude > K.driftLimit then
				Caos.log(string.format(
					"DANO: deriva %.0f -> reanclar",
					(r.Position - anchor).Magnitude
				))

				if not Caos.bringToAnchor(car, anchor) then
					break
				end

				local ax = Caos.straightAxis(car)

				if ax then
					dir = ax.dir
				end

				r = Caos.carRoot(car)

				if not r then
					break
				end
			end

			if not dir then
				dir = r.CFrame.LookVector
				dir = Vector3.new(dir.X, 0, dir.Z)

				if dir.Magnitude < 0.1 then
					dir = Vector3.new(0, 0, 1)
				else
					dir = dir.Unit
				end
			end

			for _, sign in ipairs({1, -1}) do
				local v = dir * (speed * sign)

				for _ = 1, 3 do
					r.AssemblyLinearVelocity = v
					S.RunService.Heartbeat:Wait()
				end

				task.wait(K.crashTime)

				r.AssemblyLinearVelocity = Vector3.zero

				task.wait(K.crashPause)

				local hpNow = Caos.health(car)

				if hpNow and hpNow <= target then
					Caos.log("DANO: FUEGO hp=" .. hpNow)
					return true
				end

				if State.cancelSeq then
					return false
				end
			end

			local hpAfter = Caos.health(car)
			local drop = (hpBefore or 0) - (hpAfter or 0)

			if drop <= 0 then
				speed = math.min(speed + K.crashStep, K.crashSpeedMax)
			elseif hpAfter and (hpAfter - target) < drop then
				speed = math.max(speed * 0.5, K.crashSpeedMin)
			end

			if cyc % 4 == 0 then
				Caos.log(string.format(
					"DANO ciclo %d hp=%s v=%.0f",
					cyc,
					tostring(Caos.health(car)),
					speed
				))
			end
		end

		return false
	end

	--------------------------------------------------------------
	-- TP VERIFICADO PARA CAOS
	--------------------------------------------------------------
	function Caos.mustFallTP(getPos, tag)
		for i = 1, K.verifyTries do
			if State.cancelSeq then
				return false
			end

			local p = getPos()

			if not p then
				Caos.log(tag .. ": sin destino")
				return false
			end

			if App.runTP(getPos, tag) then
				local _, _, hrp = App.getChar()
				local p2 = getPos() or p

				if hrp and (hrp.Position - p2).Magnitude <= CFG.successDist * 1.5 then
					Caos.log(tag .. " verificado")
					task.wait(K.pauseAfterTP)
					return true
				end
			end

			Caos.log(tag .. " reintento " .. i)

			task.wait(K.pauseBetweenTP)
		end

		return false
	end

	--------------------------------------------------------------
	-- ESCANEO DE CARROS
	--------------------------------------------------------------
	function Caos.scanCars(range, needNoDriver)
		local out = {}

		local _, _, hrp = App.getChar()

		if not hrp then
			return out
		end

		for _, car in ipairs(Caos.listCars()) do
			local seat = Caos.findSeat(car)
			local r = Caos.carRoot(car)

			if seat and r and car.Parent and (not needNoDriver or Caos.noDriver(car)) then
				local d = (r.Position - hrp.Position).Magnitude

				if d <= range then
					out[#out + 1] = {
						car = car,
						seat = seat,
						pos = r.Position,
						dist = d,
						noDriver = Caos.noDriver(car),
					}
				end
			end
		end

		table.sort(out, function(a, b)
			if a.noDriver ~= b.noDriver then
				return a.noDriver
			end

			return a.dist < b.dist
		end)

		return out
	end

	--------------------------------------------------------------
	-- BOMBA
	--------------------------------------------------------------
	function Caos.bomba()
		if State.busy then
			Caos.log("BOMBA: ya hay una secuencia")
			return
		end

		if not App.ready() then
			return
		end

		if not State.selected or not State.selected.Parent then
			Caos.log("BOMBA: elige victima")
			return
		end

		local vp0 = App.getTargetPos()

		if not vp0 then
			Caos.log("BOMBA: victima sin posicion")
			return
		end

		local forced = nil

		if State.pickMode == "sitting" then
			forced = Caos.carOfSeat()

			if not forced then
				Caos.log("BOMBA: no estas en un carro")
				return
			end

			Caos.log("modo SENTADO -> " .. forced.Name)
		elseif State.pickMode == "manual" then
			if State.manualCar and State.manualCar.Parent and Caos.findSeat(State.manualCar) then
				forced = State.manualCar
				Caos.log("modo ELEGIR -> " .. forced.Name)
			else
				Caos.log("modo ELEGIR sin carro valido -> cercano")
			end
		end

		State.busy = true
		State.cancelSeq = false

		Caos.log("=== BOMBA: " .. State.selected.Name .. " ===")

		if not Caos.unsit() then
			Caos.log("BOMBA: no logre bajarme")
			State.busy = false
			return
		end

		Caos.log("1/9 fall TP zona segura")

		if not Caos.mustFallTP(function()
			return App.getSafePos()
		end, "zona segura") then
			Caos.log("BOMBA: no logre el TP a zona segura")
			State.busy = false
			return
		end

		task.wait(K.bombWait)

		local tgt

		if forced then
			local r = Caos.carRoot(forced)
			local _, _, hrp = App.getChar()

			if not r or not hrp then
				Caos.log("BOMBA: carro sin raiz")
				State.busy = false
				return
			end

			tgt = {
				car = forced,
				seat = Caos.findSeat(forced),
				pos = r.Position,
				dist = (r.Position - hrp.Position).Magnitude,
				noDriver = Caos.noDriver(forced),
			}

			if not tgt.seat then
				Caos.log("BOMBA: carro sin asiento")
				State.busy = false
				return
			end

			Caos.log(string.format(
				"2/9 objetivo fijado %s · %.0fm",
				forced.Name,
				tgt.dist
			))
		else
			local list = Caos.scanCars(K.scanRange, true)

			if #list == 0 then
				Caos.log("2/9 sin carros libres -> uso cualquiera")
				list = Caos.scanCars(K.scanRange, false)
			end

			Caos.log(string.format("2/9 carros detectados: %d", #list))

			if #list == 0 then
				Caos.log("BOMBA: no hay carros")
				State.busy = false
				return
			end

			tgt = list[1]

			Caos.log(string.format(
				"objetivo %s · %.0fm · sin conductor=%s",
				tgt.car.Name,
				tgt.dist,
				tostring(tgt.noDriver)
			))
		end

		local _, _, hrpNow = App.getChar()
		local safePos = App.getSafePos()

		if not hrpNow or (hrpNow.Position - safePos).Magnitude > CFG.successDist * 2 then
			Caos.log("3/9 anclaje perdido -> repito fall TP")

			if not Caos.mustFallTP(function()
				return App.getSafePos()
			end, "zona segura 2") then
				Caos.log("BOMBA: anclaje imposible")
				State.busy = false
				return
			end

			task.wait(K.bombWait)
		else
			Caos.log("3/9 anclaje OK")
		end

		Caos.log("4/9 traer carro al ancla")

		if not Caos.bringToAnchor(tgt.car, App.getSafePos()) then
			Caos.log("BOMBA: no agarre el carro")
			State.busy = false
			return
		end

		Caos.log(string.format(
			"4/9 pausa %.1fs para que asiente",
			K.afterAnchorWait
		))

		task.wait(K.afterAnchorWait)

		Caos.log("5/9 enderezando")

		local axis = Caos.straightAxis(tgt.car)

		if axis then
			Caos.log(string.format(
				"5/9 eje recto con %.0f studs de hueco",
				axis.clear
			))
		else
			Caos.log("5/9 sin eje claro, uso la orientacion actual")
		end

		task.wait(0.25)

		Caos.log("6/9 choque")

		if not Caos.crashToFire(tgt.car, App.getSafePos(), axis and axis.dir or nil) then
			Caos.log("BOMBA: no llego al 15%")
			State.busy = false
			return
		end

		Caos.log("7/9 bajando")

		if not Caos.unsit() and not Caos.unsit() then
			Caos.log("BOMBA: sigo dentro, aborto")
			State.busy = false
			return
		end

		task.wait(0.35)

		Caos.log("8/9 fall TP victima")

		if not Caos.mustFallTP(function()
			return App.getTargetPos() or vp0
		end, "victima") then
			Caos.log("BOMBA: no llegue a la victima")
			State.busy = false
			return
		end

		Caos.log(string.format(
			"8/9 pausa %.1fs antes de traer el carro",
			K.afterVictimWait
		))

		task.wait(K.afterVictimWait)

		Caos.log("9/9 traer carro a victima")

		if not Caos.bringToAnchor(tgt.car, App.getTargetPos() or vp0) then
			Caos.log("BOMBA: el carro no llego")
			State.busy = false
			return
		end

		task.wait(0.5)

		local _, hf, hrf = App.getChar()
		local rf = Caos.carRoot(tgt.car)

		local dFin = (hf and rf) and (hf.Position - rf.Position).Magnitude or math.huge
		local okSit = Caos.seated(hf, Caos.findSeat(tgt.car))

		Caos.log(string.format(
			"fin sentado=%s dist=%.0f",
			tostring(okSit),
			dFin
		))

		if okSit and dFin < 40 then
			Caos.log("BOMBA ENTREGADA")
			App.setStatus("Bomba entregada", "ok")
		else
			Caos.log("BOMBA: entrega dudosa")
			App.setStatus("Bomba dudosa", "bad")
		end

		State.busy = false
	end

	--------------------------------------------------------------
	-- ROBAR / GUARDAR / DAÑO / LANZAR / ESCAPE
	--------------------------------------------------------------
	function Caos.robCar(car)
		if State.busy then
			return
		end

		if not App.ready() then
			return
		end

		car = car or State.stealSel or Caos.nearestCar(K.stealRadius, true)

		if not car or not car.Parent then
			Caos.log("ROBAR: sin carro libre")
			return
		end

		if not Caos.noDriver(car) then
			Caos.log("ROBAR: " .. car.Name .. " tiene conductor")
			return
		end

		local _, _, hrp = App.getChar()

		if not hrp then
			return
		end

		State.busy = true

		local anchor = hrp.Position

		Caos.log("ROBAR " .. car.Name)

		local ok = Caos.bringToAnchor(car, anchor)

		Caos.log("ROBAR " .. car.Name .. " = " .. tostring(ok))

		State.busy = false
	end

	function Caos.shopCar(car)
		if State.busy then
			return
		end

		if not App.ready() then
			return
		end

		car = car or Caos.carOfSeat() or Caos.nearestCar(60, false)

		if not car or not car.Parent then
			Caos.log("TIENDA: sin carro")
			return
		end

		local seat = Caos.findSeat(car)

		if not seat then
			Caos.log("TIENDA: sin asiento")
			return
		end

		State.busy = true

		Caos.log("TIENDA " .. car.Name .. " · montando primero")

		local seatedOk = Caos.seated(select(2, App.getChar()), seat)

		if not seatedOk then
			seatedOk = Caos.grabSeat(car)
		end

		if not seatedOk then
			Caos.log("TIENDA: no logre montar")
			State.busy = false
			return
		end

		task.wait(K.storeMountWait)

		local success = false

		for i = 1, K.storeTries do
			Caos.interact(seat, "V")

			if i == math.ceil(K.storeTries / 2) then
				Caos.interact(car, "V")
			end

			Caos.log("TIENDA: V enviado " .. i)

			task.wait(K.storeTryWait)

			if not car.Parent or not seat.Parent then
				success = true
				break
			end

			if car:GetAttribute("Stored") then
				success = true
				break
			end
		end

		task.wait(0.3)

		Caos.log("TIENDA: bajando")

		Caos.unsit()

		if success then
			Caos.log("TIENDA OK: " .. car.Name)
			App.setStatus("Carro guardado", "ok")
		else
			Caos.log("TIENDA FALLÓ: revisa el argumento del remote Interact")
			App.setStatus("No se pudo guardar", "bad")
		end

		State.busy = false
	end

	function Caos.damageCar()
		if State.busy then
			return
		end

		if not App.ready() then
			return
		end

		local car = Caos.carOfSeat() or Caos.nearestCar(600, false)

		if not car then
			Caos.log("DANO: sin carro")
			return
		end

		local _, _, hrp = App.getChar()

		if not hrp then
			return
		end

		local axis = Caos.straightAxis(car)

		Caos.crashToFire(car, hrp.Position, axis and axis.dir or nil)
	end

	function Caos.launch(car, targetPos)
		if State.busy or not car then
			return
		end

		if not App.ready() then
			return
		end

		local _, h = App.getChar()

		if not h then
			return
		end

		if not Caos.seated(h, Caos.findSeat(car)) and not Caos.grabSeat(car) then
			Caos.log("LANZAR: no monte")
			return
		end

		local r = Caos.carRoot(car)

		if not r then
			return
		end

		pcall(function()
			car:PivotTo(CFrame.new(r.Position + Vector3.new(0, K.liftHeight, 0)))
		end)

		r = Caos.carRoot(car)

		if not r then
			return
		end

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

		pcall(function()
			h.Sit = false
		end)

		local _, _, hrp = App.getChar()

		if hrp then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end

		r = Caos.carRoot(car)

		if r then
			r.AssemblyLinearVelocity = dir * K.launchSpeed
		end

		Caos.log("LANZADO " .. car.Name)
	end

	function Caos.escape()
		if State.busy then
			return
		end

		if not App.ready() then
			return
		end

		local c, h, hrp = App.getChar()

		if not hrp then
			return
		end

		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = {c}
		rp.RespectCanCollide = true

		local hit = workspace:Raycast(
			hrp.Position + Vector3.new(0, 2, 0),
			Vector3.new(0, 100, 0),
			rp
		)

		if not hit then
			Caos.log("ESCAPE: no hay techo")
			return
		end

		local near = {}

		for _, car in ipairs(Caos.listCars()) do
			local r = Caos.carRoot(car)

			if r then
				local d = (r.Position - hrp.Position).Magnitude

				if d <= K.escapeCarDist then
					near[#near + 1] = {
						car = car,
						d = d,
					}
				end
			end
		end

		table.sort(near, function(a, b)
			return a.d < b.d
		end)

		if #near == 0 then
			Caos.log("ESCAPE: sin carro cerca")
			return
		end

		State.busy = true

		for i = 1, math.min(3, #near) do
			local car = near[i].car
			local ps = Caos.passSeats(car)[1] or Caos.findSeat(car)

			if ps then
				Caos.rawTP(ps.Position + Vector3.new(0, 2, 0))

				if Caos.forceSit(ps) then
					Caos.log("ESCAPE sentado en " .. car.Name)

					task.wait(0.25)

					local _, h2 = App.getChar()

					if h2 then
						pcall(function()
							h2.Sit = false
						end)

						pcall(function()
							h2:ChangeState(Enum.HumanoidStateType.Jumping)
						end)
					end

					Caos.log("ESCAPE ok")

					State.busy = false

					return
				end

				Caos.log("ESCAPE fallo carro " .. i)
			end
		end

		Caos.log("ESCAPE: ningun carro acepto")

		State.busy = false
	end
end
--[[
	HYBRID PRO | PARTE 4/4
	PÁGINA CAOS
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local State = App.State
	local Caos = App.Caos

	if UI.pages.caos then
		UI.pages.caos:Destroy()
		UI.pages.caos = nil
	end

	if UI.tabs.caos and UI.tabs.caos.btn then
		UI.tabs.caos.btn:Destroy()
		UI.tabs.caos = nil
	end

	local p = W.newPage("caos")
	State.pages.caos = p

	--------------------------------------------------------------
	-- TAB BUTTON
	--------------------------------------------------------------
	local b = App.new("TextButton", {
		Name = "caos",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = UI.white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = 6,
	}, UI.nav)

	App.corner(b, 8)

	local g = App.new("UIGradient", {
		Rotation = 45,
	}, b)

	UI.themed(function()
		local p1, p2 = UI.P()
		g.Color = UI.seq2(p1, p2)
	end)

	local ring = UI.stroke(b, "a", 1.2)
	ring.Enabled = false

	local row = App.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
	}, b)

	App.pad(row, 12, 0)

	App.list(row, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
	})

	App.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "CK",
		Font = UI.F.black,
		TextSize = 14,
		TextColor3 = UI.white,
		Size = UDim2.fromOffset(22, 22),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 1,
	}, row)

	local lbl = App.label(row, "CAOS", {
		size = 14,
		font = UI.F.bold,
		color = UI.white,
		size2 = UDim2.new(),
		auto = Enum.AutomaticSize.XY,
		wrapped = false,
		order = 2,
	})

	lbl.TextTransparency = 0.28

	UI.tabs.caos = {
		btn = b,
		lbl = lbl,
		st = ring,
		on = false,
	}

	App.bind(b.MouseButton1Click, function()
		UI.selectTab("caos")
	end)

	--------------------------------------------------------------
	-- VÍCTIMA / STOP
	--------------------------------------------------------------
	W.h4(p, "CAOS KIT")

	local vRows = W.rows(p)

	local _, vVal = W.makeRow(vRows, "Victima", "Objetivo seleccionado", 180)

	local victimLbl = W.label(vVal, "ninguna", 13, W.F.bold, 0, {
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
	})

	W.Button(vRows, "LIMPIAR VICTIMA", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(vRows),
	}, function()
		State.selected = nil

		if State.refresh.players then
			State.refresh.players()
		end

		Caos.log("Victima limpiada")
	end)

	W.Button(vRows, "STOP CAOS", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(vRows),
	}, function()
		State.cancelSeq = true
		State.cancel = true

		Caos.log("STOP CAOS solicitado")
	end)

	--------------------------------------------------------------
	-- MODOS
	--------------------------------------------------------------
	local modeBox = App.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = App.ord(p),
	}, p)

	App.new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, modeBox)

	local modeBtns = {}

	local function refreshMode()
		for m, mb in pairs(modeBtns) do
			local on = State.pickMode == m

			mb.BackgroundTransparency = on and 0 or 0.85
			mb.TextColor3 = on and UI.black or UI.white
		end
	end

	local function setMode(m)
		State.pickMode = m
		refreshMode()
		Caos.log("modo objetivo: " .. m)
	end

	local function addMode(m, text)
		local mb = App.new("TextButton", {
			Text = text,
			AutoButtonColor = false,
			BackgroundColor3 = UI.white,
			BackgroundTransparency = 0.85,
			TextColor3 = UI.white,
			Font = UI.F.bold,
			TextSize = 11,
			Size = UDim2.fromOffset(92, 26),
			LayoutOrder = #modeBtns + 1,
		}, modeBox)

		App.corner(mb, 6)

		modeBtns[m] = mb

		App.bind(mb.MouseButton1Click, function()
			setMode(m)
		end)
	end

	addMode("near", "CERCA")
	addMode("sitting", "SENTADO")
	addMode("manual", "ELEGIR")

	refreshMode()

	--------------------------------------------------------------
	-- LISTA DE CARROS
	--------------------------------------------------------------
	local listBox = W.rows(p)

	W.label(listBox, "Carros cercanos · toca para elegir", 10, W.F.reg, 0.3, {
		LayoutOrder = App.ord(listBox),
	})

	local carList = App.new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = UI.white,
		ScrollBarImageTransparency = 0.35,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		CanvasSize = UDim2.new(),
		LayoutOrder = App.ord(listBox),
	}, listBox)

	App.corner(carList, 8)

	local carListLayout = App.list(carList, {
		Padding = UDim.new(0, 4),
	})

	App.pad(carList, 4, 4, 4, 4)

	local function refreshCaos()
		for _, ch in ipairs(carList:GetChildren()) do
			if ch:IsA("TextButton") then
				ch:Destroy()
			end
		end

		if victimLbl then
			if State.selected and State.selected.Parent then
				victimLbl.Text = State.selected.Name
			else
				victimLbl.Text = "ninguna"
			end
		end

		local _, _, hrp = App.getChar()
		local rowsCars = {}

		if hrp then
			for _, car in ipairs(Caos.listCars()) do
				local r = Caos.carRoot(car)

				if r then
					local d = (r.Position - hrp.Position).Magnitude

					if d <= 1200 then
						rowsCars[#rowsCars + 1] = {
							car = car,
							d = d,
						}
					end
				end
			end

			table.sort(rowsCars, function(a, b)
				return a.d < b.d
			end)
		end

		if #rowsCars == 0 then
			local hint = W.label(carList, "Sin carros en 1200 studs", 10, W.F.reg, 0.35, {
				LayoutOrder = 1,
			})

			hint.Name = "Hint"
		end

		for i = 1, math.min(#rowsCars, 30) do
			local e = rowsCars[i]
			local isSel = State.manualCar == e.car

			local tag = ""

			if Caos.noDriver(e.car) then
				tag = " · libre"
			elseif Caos.hasPassenger(e.car) then
				tag = " · pas"
			end

			local cb = App.new("TextButton", {
				Text = string.format("%s · %.0f%s", e.car.Name, e.d, tag),
				TextColor3 = isSel and UI.black or UI.white,
				BackgroundColor3 = isSel
					and Color3.fromRGB(255, 187, 56)
					or Color3.fromRGB(28, 32, 48),
				BackgroundTransparency = isSel and 0 or 0.2,
				Size = UDim2.new(1, 0, 0, 22),
				LayoutOrder = i + 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Font = isSel and UI.F.bold or UI.F.reg,
				TextSize = 10,
				TextTruncate = Enum.TextTruncate.AtEnd,
				AutoButtonColor = false,
			}, carList)

			App.corner(cb, 6)
			App.pad(cb, 8, 0, 8, 0)

			App.bind(cb.MouseButton1Click, function()
				State.manualCar = e.car
				State.stealSel = e.car
				State.pickMode = "manual"

				refreshMode()
				refreshCaos()

				Caos.log("elegido " .. e.car.Name)
			end)
		end

		task.defer(function()
			carList.CanvasSize = UDim2.fromOffset(0, carListLayout.AbsoluteContentSize.Y)
		end)
	end

	State.refresh.caos = refreshCaos

	--------------------------------------------------------------
	-- ACCIONES
	--------------------------------------------------------------
	local actions = W.rows(p)

	W.Button(actions, "BOMBA COMPLETA", {
		prim = true,
		size = UDim2.new(1, 0, 0, 34),
		order = App.ord(actions),
	}, function()
		task.spawn(function()
			Caos.bomba()
		end)
	end)

	W.Button(actions, "ROBAR EL ELEGIDO", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(actions),
	}, function()
		task.spawn(function()
			Caos.robCar(State.stealSel)
		end)
	end)

	W.Button(actions, "DANO CHOQUE", {
		size = UDim2.new(1, 0, 0, 30),
		order = App.ord(actions),
	}, function()
		task.spawn(function()
			Caos.damageCar()
		end)
	end)

	W.Button(actions, "LANZAR (MIRA)", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(actions),
	}, function()
		task.spawn(function()
			Caos.launch(Caos.nearestCar(600, false), nil)
		end)
	end)

	W.Button(actions, "LANZAR (VICTIMA)", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(actions),
	}, function()
		task.spawn(function()
			Caos.launch(Caos.nearestCar(600, false), App.getTargetPos())
		end)
	end)

	W.Button(actions, "ESCAPE CERRADO", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(actions),
	}, function()
		task.spawn(function()
			Caos.escape()
		end)
	end)

	W.Button(actions, "GUARDAR (V)", {
		size = UDim2.new(1, 0, 0, 28),
		order = App.ord(actions),
	}, function()
		task.spawn(function()
			Caos.shopCar(Caos.carOfSeat() or Caos.nearestCar(60, false))
		end)
	end)

	--------------------------------------------------------------
	-- LOG
	--------------------------------------------------------------
	local logBox = App.new("TextBox", {
		Size = UDim2.new(1, 0, 0, 110),
		BackgroundColor3 = UI.black,
		BackgroundTransparency = 0.45,
		TextColor3 = UI.white,
		Text = "",
		TextColorPlaceholder = Color3.fromRGB(120, 120, 130),
		PlaceholderText = "Logs CAOS...",
		TextSize = 9,
		Font = Enum.Font.Code,
		MultiLine = true,
		TextEditable = false,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		LayoutOrder = App.ord(p),
	}, p)

	App.corner(logBox, 8)
	App.pad(logBox, 8, 8, 8, 8)

	State.logBox = logBox

	refreshCaos()
	UI.applyLayout()
end
--[[
	HYBRID PRO | PARTE 4/4
	PANEL DE PROXIMIDAD + HIGHLIGHT + BUCLES CAOS
]]

do
	local App = _G.__FALLTP_APP
	local UI = App.UI
	local W = App.Widgets
	local S = App.Services
	local State = App.State
	local K = App.K
	local Caos = App.Caos

	--------------------------------------------------------------
	-- LIMPIEZA
	--------------------------------------------------------------
	local old = UI.root:FindFirstChild("CaosProx")

	if old then
		old:Destroy()
	end

	if State.proxHL then
		State.proxHL:Destroy()
		State.proxHL = nil
	end

	--------------------------------------------------------------
	-- PANEL PROX
	--------------------------------------------------------------
	local prox = App.new("Frame", {
		Name = "CaosProx",
		Size = UDim2.fromOffset(240, 120),
		Position = UDim2.new(0.5, -120, 1, -140),
		BackgroundColor3 = Color3.fromRGB(20, 26, 44),
		BackgroundTransparency = 0.10,
		Visible = false,
		ZIndex = 30,
	}, UI.root)

	App.corner(prox, 14)
	UI.stroke(prox, "a", 1.4)

	local proxHead = App.new("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 22),
		ZIndex = 31,
		Active = true,
	}, prox)

	App.label(proxHead, "CARRO", {
		size = 10,
		font = UI.F.bold,
		color = App.C.muted,
		size2 = UDim2.fromOffset(120, 22),
		pos = UDim2.fromOffset(8, 0),
		wrapped = false,
	})

	local proxName = App.label(prox, "", {
		size = 12,
		font = UI.F.bold,
		size2 = UDim2.new(1, -20, 0, 16),
		pos = UDim2.fromOffset(10, 24),
		wrapped = false,
		truncate = Enum.TextTruncate.AtEnd,
	})

	local function proxBtn(parent, text, color, textColor, x, y)
		local pb = App.new("TextButton", {
			Text = text,
			AutoButtonColor = false,
			BackgroundColor3 = color,
			TextColor3 = textColor,
			TextSize = 10,
			Font = UI.F.bold,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(105, 26),
			ZIndex = 31,
		}, parent)

		App.corner(pb, 8)

		return pb
	end

	local btnUp = proxBtn(prox, "SUBIR", Color3.fromRGB(0, 206, 132), App.C.void, 10, 50)
	local btnTravel = proxBtn(prox, "VIAJERO", Color3.fromRGB(0, 170, 206), App.C.void, 125, 50)
	local blockBtn = proxBtn(prox, "BLOQUEAR", Color3.fromRGB(255, 187, 56), App.C.void, 10, 82)
	local btnSave = proxBtn(prox, "GUARDAR", Color3.fromRGB(128, 92, 255), UI.white, 125, 82)

	App.bind(btnUp.MouseButton1Click, function()
		if not State.proxCar then
			return
		end

		task.spawn(function()
			Caos.mountSeat(Caos.findSeat(State.proxCar), "SUBIR")
		end)
	end)

	App.bind(btnTravel.MouseButton1Click, function()
		if not State.proxCar then
			return
		end

		local ps = Caos.passSeats(State.proxCar)[1]

		if not ps then
			Caos.log("sin PassengerSeat")
			return
		end

		task.spawn(function()
			Caos.mountSeat(ps, "VIAJERO")
		end)
	end)

	App.bind(blockBtn.MouseButton1Click, function()
		if not State.proxCar then
			return
		end

		local ps = Caos.passSeats(State.proxCar)[1]

		if not ps then
			Caos.log("sin PassengerSeat")
			return
		end

		Caos.interact(ps, "F")

		State.blockState[State.proxCar] = not State.blockState[State.proxCar]

		blockBtn.Text = State.blockState[State.proxCar] and "DESBLOQ." or "BLOQUEAR"

		Caos.log("F -> " .. State.proxCar.Name .. " estado=" .. tostring(State.blockState[State.proxCar]))
	end)

	App.bind(btnSave.MouseButton1Click, function()
		if not State.proxCar then
			return
		end

		task.spawn(function()
			Caos.shopCar(State.proxCar)
		end)
	end)

	--------------------------------------------------------------
	-- DRAG PROX
	--------------------------------------------------------------
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	App.bind(proxHead.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			dragging = true
			dragInput = input
			dragStart = input.Position
			startPos = prox.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End
					or input.UserInputState == Enum.UserInputState.Cancel then
					dragging = false
					dragInput = nil
				end
			end)
		end
	end)

	App.bind(S.UIS.InputChanged, function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart

			local x = startPos.X.Offset + delta.X
			local y = startPos.Y.Offset + delta.Y

			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)

			x = math.clamp(x, 4, math.max(4, vp.X - prox.AbsoluteSize.X - 4))
			y = math.clamp(y, 4, math.max(4, vp.Y - prox.AbsoluteSize.Y - 4))

			prox.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
		end
	end)

	--------------------------------------------------------------
	-- HIGHLIGHT
	--------------------------------------------------------------
	local function setHighlight(car)
		if State.proxHL then
			State.proxHL:Destroy()
			State.proxHL = nil
		end

		if car then
			local hl = Instance.new("Highlight")
			hl.Name = "CaosHighlight"
			hl.Adornee = car
			hl.FillColor = Color3.fromRGB(255, 132, 40)
			hl.FillTransparency = 0.62
			hl.OutlineColor = Color3.fromRGB(255, 132, 40)
			hl.OutlineTransparency = 0
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Parent = UI.gui

			State.proxHL = hl
		end
	end

	--------------------------------------------------------------
	-- BUCLES
	--------------------------------------------------------------
	local accProx = 0
	local accCars = 0

	App.bind(S.RunService.Heartbeat, function(dt)
		if not App.alive() then
			return
		end

		accProx = accProx + dt

		if accProx >= K.proxRefresh then
			accProx = 0

			local _, h, hrp = App.getChar()

			if not hrp then
				prox.Visible = false

				if State.proxCar then
					State.proxCar = nil
					setHighlight(nil)
				end
			else
				local car = Caos.nearestCar(K.proxDistance, false)

				if car ~= State.proxCar then
					State.proxCar = car
					setHighlight(car)

					blockBtn.Text = (car and State.blockState[car]) and "DESBLOQ." or "BLOQUEAR"
				end

				if not car then
					prox.Visible = false
				else
					local r = Caos.carRoot(car)

					proxName.Text = string.format(
						"%s · %.0fm",
						car.Name,
						r and (r.Position - hrp.Position).Magnitude or 0
					)

					local seat = h and h.SeatPart

					prox.Visible = not (
						h
						and h.Sit
						and seat
						and seat:IsDescendantOf(car)
					)
				end
			end
		end

		if State.pages.caos and State.pages.caos.Visible then
			accCars = accCars + dt

			if accCars >= K.carPickRefresh then
				accCars = 0

				if State.refresh.caos then
					State.refresh.caos()
				end
			end
		end
	end)

	--------------------------------------------------------------
	-- RESET AL REAPARECER
	--------------------------------------------------------------
	local oldRespawn = App.UI.onRespawn

	App.UI.onRespawn = function()
		if oldRespawn then
			pcall(oldRespawn)
		end

		State.cancelSeq = true
		State.busy = false
		State.proxCar = nil

		setHighlight(nil)

		prox.Visible = false

		if State.refresh.caos then
			task.defer(State.refresh.caos)
		end
	end

	Caos.log("CAOS UI cargada")
	print("[HYBRID PRO] CAOS listo")
end
end
