local Svc = {
	Players        = game:GetService("Players"),
	UserInput      = game:GetService("UserInputService"),
	Tween          = game:GetService("TweenService"),
	Run            = game:GetService("RunService"),
	Http           = game:GetService("HttpService"),
}
local LP     = Svc.Players.LocalPlayer

local ControllerType = "Xbox"

local XboxLabels = {
	[Enum.KeyCode.ButtonA]      = "[A]",
	[Enum.KeyCode.ButtonB]      = "[B]",
	[Enum.KeyCode.ButtonX]      = "[X]",
	[Enum.KeyCode.ButtonY]      = "[Y]",
	[Enum.KeyCode.ButtonL1]     = "[LB]",
	[Enum.KeyCode.ButtonR1]     = "[RB]",
	[Enum.KeyCode.ButtonL2]     = "[LT]",
	[Enum.KeyCode.ButtonR2]     = "[RT]",
	[Enum.KeyCode.ButtonL3]     = "[LS]",
	[Enum.KeyCode.ButtonR3]     = "[RS]",
	[Enum.KeyCode.DPadUp]       = "[Up]",
	[Enum.KeyCode.DPadDown]     = "[Down]",
	[Enum.KeyCode.DPadLeft]     = "[Left]",
	[Enum.KeyCode.DPadRight]    = "[Right]",
	[Enum.KeyCode.ButtonSelect] = "[Select]",
	[Enum.KeyCode.ButtonStart]  = "[Start]",
}

local PSLabels = {
	[Enum.KeyCode.ButtonA]      = "[❌]",
	[Enum.KeyCode.ButtonB]      = "[⭕]",
	[Enum.KeyCode.ButtonX]      = "[⏹️]",
	[Enum.KeyCode.ButtonY]      = "[🔼]",
	[Enum.KeyCode.ButtonL1]     = "[L1]",
	[Enum.KeyCode.ButtonR1]     = "[R1]",
	[Enum.KeyCode.ButtonL2]     = "[L2]",
	[Enum.KeyCode.ButtonR2]     = "[R2]",
	[Enum.KeyCode.ButtonL3]     = "[L3]",
	[Enum.KeyCode.ButtonR3]     = "[R3]",
	[Enum.KeyCode.DPadUp]       = "[Up]",
	[Enum.KeyCode.DPadDown]     = "[Down]",
	[Enum.KeyCode.DPadLeft]     = "[Left]",
	[Enum.KeyCode.DPadRight]    = "[Right]",
	[Enum.KeyCode.ButtonSelect] = "[Share]",
	[Enum.KeyCode.ButtonStart]  = "[Options]",
}

local function getKeyLabel(keyCode)
	if keyCode == nil then return "None" end
	local map = (ControllerType == "PS") and PSLabels or XboxLabels
	return map[keyCode] or keyCode.Name
end

local function isControllerKey(keyCode)
	return XboxLabels[keyCode] ~= nil
end

local mobileBadgeRegistry = {}

local function updateMobileBadge(id, keyCode)
	local entry = mobileBadgeRegistry[id]
	if not entry then return end
	entry.keyCode = keyCode
	if entry.label then
		if keyCode then
			entry.label.Text = getKeyLabel(keyCode)
			entry.label.Visible = true
		else
			entry.label.Text = ""
			entry.label.Visible = false
		end
	end
end

local function refreshAllMobileBadges()
	for id, data in pairs(mobileBadgeRegistry) do
		if data.label and data.keyCode then
			data.label.Text = getKeyLabel(data.keyCode)
		end
	end
end

local syncMobileButton

local TryhardAnim = {
	conn = nil,
	original = nil,
	pack = {
		idle1    = "rbxassetid://133806214992291",
		idle2    = "rbxassetid://94970088341563",
		walk     = "rbxassetid://707897309",
		run      = "rbxassetid://707861613",
		jump     = "rbxassetid://116936326516985",
		fall     = "rbxassetid://116936326516985",
		climb    = "rbxassetid://116936326516985",
		swim     = "rbxassetid://116936326516985",
		swimidle = "rbxassetid://116936326516985",
	}
}

function TryhardAnim:IsPackAnim(id)
	if not id then return false end
	for _, v in pairs(self.pack) do
		if v == id then return true end
	end
	return false
end

function TryhardAnim:SaveOriginal(char)
	local animate = char:FindFirstChild("Animate")
	if not animate then return end
	local function g(obj) return obj and obj.AnimationId or nil end
	local ids = {
		idle1    = g(animate.idle     and animate.idle.Animation1),
		idle2    = g(animate.idle     and animate.idle.Animation2),
		walk     = g(animate.walk     and animate.walk.WalkAnim),
		run      = g(animate.run      and animate.run.RunAnim),
		jump     = g(animate.jump     and animate.jump.JumpAnim),
		fall     = g(animate.fall     and animate.fall.FallAnim),
		climb    = g(animate.climb    and animate.climb.ClimbAnim),
		swim     = g(animate.swim     and animate.swim.Swim),
		swimidle = g(animate.swimidle and animate.swimidle.SwimIdle),
	}
	if not self:IsPackAnim(ids.walk) then
		self.original = ids
	end
end

function TryhardAnim:Apply(char)
	local animate = char:FindFirstChild("Animate")
	if not animate then return end
	local function s(obj, id) if obj then obj.AnimationId = id end end
	s(animate.idle     and animate.idle.Animation1,     self.pack.idle1)
	s(animate.idle     and animate.idle.Animation2,     self.pack.idle2)
	s(animate.walk     and animate.walk.WalkAnim,       self.pack.walk)
	s(animate.run      and animate.run.RunAnim,         self.pack.run)
	s(animate.jump     and animate.jump.JumpAnim,       self.pack.jump)
	s(animate.fall     and animate.fall.FallAnim,       self.pack.fall)
	s(animate.climb    and animate.climb.ClimbAnim,     self.pack.climb)
	s(animate.swim     and animate.swim.Swim,           self.pack.swim)
	s(animate.swimidle and animate.swimidle.SwimIdle,   self.pack.swimidle)
end

function TryhardAnim:Restore(char)
	if not self.original then return end
	local animate = char:FindFirstChild("Animate")
	if not animate then return end
	local function s(obj, id) if obj and id then obj.AnimationId = id end end
	s(animate.idle     and animate.idle.Animation1,     self.original.idle1)
	s(animate.idle     and animate.idle.Animation2,     self.original.idle2)
	s(animate.walk     and animate.walk.WalkAnim,       self.original.walk)
	s(animate.run      and animate.run.RunAnim,         self.original.run)
	s(animate.jump     and animate.jump.JumpAnim,       self.original.jump)
	s(animate.fall     and animate.fall.FallAnim,       self.original.fall)
	s(animate.climb    and animate.climb.ClimbAnim,     self.original.climb)
	s(animate.swim     and animate.swim.Swim,           self.original.swim)
	s(animate.swimidle and animate.swimidle.SwimIdle,   self.original.swimidle)
end

function TryhardAnim:Start()
	if self.conn then self.conn:Disconnect() end
	local char = LP.Character
	if char then
		self:SaveOriginal(char)
		self:Apply(char)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			for _, track in ipairs(hum:GetPlayingAnimationTracks()) do track:Stop(0) end
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end
	self.conn = Svc.Run.Heartbeat:Connect(function()
		if not S.animEnabled then return end
		local c = LP.Character
		if c then self:Apply(c) end
	end)
end

function TryhardAnim:Stop()
	if self.conn then self.conn:Disconnect() end
	self.conn = nil
	local char = LP.Character
	if char then self:Restore(char) end
end

local fpsBoost = { enabled = false, connection = nil }
local autoStealScale = nil
local topBarScale = nil
local notifUIScale = nil

local function isPlayerCharacter(model)
	return Svc.Players:GetPlayerFromCharacter(model) ~= nil
end

local function handleAnimator(animator)
	local model = animator:FindFirstAncestorOfClass("Model")
	if model and isPlayerCharacter(model) then return end
	for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) end
	animator.AnimationPlayed:Connect(function(track) track:Stop(0) end)
end

local function stripVisuals(obj)
	local model = obj:FindFirstAncestorOfClass("Model")
	local isPlayer = model and isPlayerCharacter(model)
	if obj:IsA("Animator") then handleAnimator(obj) end
	if obj:IsA("Accessory") or obj:IsA("Clothing") then
		if obj:FindFirstAncestorOfClass("Model") then obj:Destroy() end
	end
	if not isPlayer then
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or
			obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Highlight") then
			obj.Enabled = false
		end
		if obj:IsA("Explosion") then obj:Destroy() end
		if obj:IsA("MeshPart") then obj.TextureID = "" end
	end
	if obj:IsA("BasePart") then
		obj.Material = Enum.Material.Plastic
		obj.Reflectance = 0
		obj.CastShadow = false
	end
	if obj:IsA("SurfaceAppearance") or obj:IsA("Texture") or obj:IsA("Decal") then obj:Destroy() end
end

local PGui = LP:WaitForChild("PlayerGui")

local function equipBat()
	local char = LP.Character
	if not char then return end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") and tool.Name == "Bat" then humanoid:EquipTool(tool); return end
	end
	local backpack = LP:FindFirstChildOfClass("Backpack")
	if not backpack then return end
	for _, tool in ipairs(backpack:GetChildren()) do
		if tool:IsA("Tool") and tool.Name == "Bat" then humanoid:EquipTool(tool); return end
	end
end

local T = {
	Red = Color3.fromRGB(0, 230, 100),
	RedDark = Color3.fromRGB(0, 45, 25),
	RedGlow = Color3.fromRGB(100, 255, 160),
	RedDim = Color3.fromRGB(5, 20, 15),
	White = Color3.fromRGB(255, 255, 255),
	BG = Color3.fromRGB(25, 30, 25),
	BGLight = Color3.fromRGB(35, 45, 35),
	BGLighter = Color3.fromRGB(45, 55, 45),
	Border = Color3.fromRGB(10, 40, 25),
	TextDim = Color3.fromRGB(140, 150, 140),
	TextBright = Color3.fromRGB(225, 235, 225),
}

local S = {
	animEnabled = false,
	autoTPEnabled = false,
	autoTPConn = nil,
	autoTPYValue = 20,
	hespEnabled = false,
	hespConnections = {},
	autoStealEnabled = false,
	AUTO_STEAL_PROX_RADIUS = 8,
	STEAL_DURATION = 0.25,
	CONFIG_FILE = "AutoStealConfig_FandyHub.json",
	allAnimalsCache = {},
	IsStealing = false,
	StealData = {},
	stealStartTime = nil,
	progressConnection = nil,
	circleParts = {},
	CIRCLE_RADIUS = 8,
	autoStealUI = nil,
	autoStealBgFrame = nil,
	autoStealTitleLabel = nil,
	autoStealDurationBox = nil,
	autoStealNumberBox = nil,
	autoStealBarFill = nil,
	autoStealTyping = false,
	autoStealHeartbeat = nil,
	autoStealScanTask = nil,
	selectedPreset = "Normal Ping",
	pingPresets = {
		["Bad Ping (100+)"]    = { normalSpeed = 57.5, stealSpeed = 27.5, gravity = 45},
		["Normal Ping (40-100)"] = { normalSpeed = 58.9, stealSpeed = 29.7, gravity = 40},
		["Good Ping (0-40)"]   = { normalSpeed = 60.2, stealSpeed = 30.2, gravity = 35},
	},
	antiRagdollActive = false,
	antiRagdollConnections = {},
	tpCooldown = false,
	tpWasRagdolled = false,
	tpStateConn = nil,
	tpChildConn = nil,
	tpChildRemConn = nil,
	RagdollTP = false,
	TP_PRE_STEP = Vector3.new(-452.5, -3.6, 57.7),
	TP_STEPS = {
		Left  = { Vector3.new(-475.0, -4.6, 94.7),  Vector3.new(-482.6, -4.7, 94.6) },
		Right = { Vector3.new(-475.2, -4.6, 23.5),  Vector3.new(-482.2, -4.7, 23.4) },
	},
	TP_PRE_STEP_DELAY = 0.10,
	TP_STEP_DELAY     = 0.10,
	TP_COOLDOWN_SEC   = 1.2,
	TP_RAGDOLL_STATES = {
		[Enum.HumanoidStateType.Physics]     = true,
		[Enum.HumanoidStateType.FallingDown] = true,
		[Enum.HumanoidStateType.Ragdoll]     = true,
	},
	medusaNames = { ["medusa's head"] = true, ["medusa"] = true },
	medusaCounterConn = nil,
	medusaToolConns   = {},
	medusaPlayerConns = {},
	lastMedusaUse     = 0,
	CounterMedusa     = false,
	menuKey          = nil,
	hideAllKey       = nil,
	aimbotActive      = false,
	aimbotConn        = nil,
	aimbotCircleParts = {},
	aimbotCircleConn  = nil,
	aimbotRange       = 20,
	AIMBOT_PARTS      = 65,
	aimbotAlignOri    = nil,
	aimbotAttach      = nil,
	aimbotConnection  = nil,
	speedBoostActive = false,
	speedBoostConn   = nil,
	speedBoostFire   = nil,
	stealSpeedConn   = nil,
	gravityEnabled = false,
	gravityConn    = nil,
	gravityPercent = 100,
	infJumpEnabled    = false,
	infJumpConnection = nil,
	infJumpCooldown   = false,
	unwalkActive      = false,
	savedAnimations   = {},
	speedDisplayVisible  = true,
	speedDisplayGui      = nil,
	DCDisplayGui      = nil,
	statusDisplayVisible = true,
	statusDisplayGui     = nil,
	statusContainer      = nil,
	activeFeatures       = {},
	menuOpen             = true,
	uiHidden             = false,
	connections   = { FreezePlayer = {} },
	featureStates = { FreezePlayer = false },
	dropping     = false,
	noCollideConn = nil,
	fovConn      = nil,
	sbObj          = nil,
	stealSpeedObj  = nil,
	gravityObj     = nil,
	autoStealObj   = nil,
	autoLeftEnabled  = false,
	autoRightEnabled = false,
	autoLeftConn     = nil,
	autoRightConn    = nil,
	autoMovePositions = {
		L1 = Vector3.new(-474.48, -6.65, 96.13),
		L2 = Vector3.new(-484.21, -4.68, 96.82),
		R1 = Vector3.new(-474.48, -6.65, 23.80),
		R2 = Vector3.new(-484.21, -4.68, 21.41),
	},
	autoMoveMarkers  = {},
	autoMoveSettingsGui = nil,
	autoPlayLeftEnabled  = false,
	autoPlayRightEnabled = false,
	autoPlayLeftConn     = nil,
	autoPlayRightConn    = nil,
	autoPlayLeftSettingsGui  = nil,
	autoPlayRightSettingsGui = nil,
	autoPlayLeftMarkers  = {},
	autoPlayRightMarkers = {},
	autoPlayLeftPositions = {
		LP1 = Vector3.new(-475.3, -6.7, 92.2),
		LP2 = Vector3.new(-488.8, -4.6, 99.3),
		LP3 = Vector3.new(-475.3, -6.7, 92.2),
		LP4 = Vector3.new(-475.3, -6.6, 21.6),
	},
	autoPlayRightPositions = {
		RP1 = Vector3.new(-475.3, -6.7, 26.3),
		RP2 = Vector3.new(-488.8, -4.6, 19.3),
		RP3 = Vector3.new(-475.3, -6.7, 26.3),
		RP4 = Vector3.new(-475.8, -6.7, 99.8),
	},
}

local SAVE_FILE = "FandyHubDuelsV2SaveMobile.json"
local SaveData = {}

local function loadSave()
	if not isfile or not isfile(SAVE_FILE) then return {} end
	local ok, data = pcall(function() return Svc.Http:JSONDecode(readfile(SAVE_FILE)) end)
	return (ok and type(data) == "table") and data or {}
end

local function writeSave()
	if not writefile then return end
	pcall(function() writefile(SAVE_FILE, Svc.Http:JSONEncode(SaveData)) end)
end

SaveData = loadSave()

local function saveValue(key, value)
	SaveData[key] = value
	writeSave()
end

local function getSaved(key, default)
	local v = SaveData[key]
	return (v ~= nil) and v or default
end

local function serializePositions(tbl)
	local result = {}
	for k, v in pairs(tbl) do
		if typeof(v) == "Vector3" then result[k] = {X = v.X, Y = v.Y, Z = v.Z} end
	end
	return result
end

local function deserializePositions(saved)
	local result = {}
	for k, v in pairs(saved or {}) do
		if typeof(v) == "table" and v.X then result[k] = Vector3.new(v.X, v.Y, v.Z) end
	end
	return result
end

local function loadPositions(key)
	local saved = getSaved(key, nil)
	if typeof(saved) == "table" then
		local converted = {}
		for k, v in pairs(saved) do
			if typeof(v) == "table" and v.X then converted[k] = Vector3.new(v.X, v.Y, v.Z) end
		end
		return converted
	end
	return nil
end

local move = loadPositions("autoMovePositions")
if move then S.autoMovePositions = move end
local left = loadPositions("autoPlayLeftPositions")
if left then S.autoPlayLeftPositions = left end
local right = loadPositions("autoPlayRightPositions")
if right then S.autoPlayRightPositions = right end

local Tabs = {}
local ActiveTab = nil

local SG, NotificationContainer, NotifList, TitleBar, TogBtn, Menu, MHdr, TabBar, Scroll

local function getHRP()
	local char = LP.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
end

local function Tween(obj, props, t, style, dir)
	Svc.Tween:Create(obj, TweenInfo.new(t or .2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props):Play()
end

local function Corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = p
	return c
end

local function Stroke(p, color, thick)
	local s = Instance.new("UIStroke")
	s.Color = color or T.Border
	s.Thickness = thick or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

local function Pad(p, t, b, l, r)
	local u = Instance.new("UIPadding")
	u.PaddingTop = UDim.new(0, t or 6)
	u.PaddingBottom = UDim.new(0, b or 6)
	u.PaddingLeft = UDim.new(0, l or 8)
	u.PaddingRight = UDim.new(0, r or 8)
	u.Parent = p
end

local function Label(p, text, size, color, font, xalign)
	local l = Instance.new("TextLabel")
	l.Text = text or ""
	l.TextSize = size or 13
	l.TextColor3 = color or T.TextBright
	l.Font = font or Enum.Font.GothamBold
	l.TextXAlignment = xalign or Enum.TextXAlignment.Left
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 0, (size or 13) + 6)
	l.Parent = p
	return l
end

local function Glow(parent, color)
	local g = Instance.new("ImageLabel")
	g.BackgroundTransparency = 1
	g.Image = "rbxassetid://5028857084"
	g.ImageColor3 = color or T.Red
	g.ImageTransparency = 0.65
	g.ScaleType = Enum.ScaleType.Slice
	g.SliceCenter = Rect.new(24, 24, 276, 276)
	g.Size = UDim2.new(1, 28, 1, 28)
	g.Position = UDim2.new(0, -14, 0, -14)
	g.ZIndex = parent.ZIndex - 1
	g.Parent = parent
	return g
end

local function MakeDraggable(handle, target)
	local dragging = false
	local dragStart, startPos
	local moved = false
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragStart = i.Position
			startPos = target.Position
			moved = false
			local conn
			conn = Svc.UserInput.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					local delta = input.Position - dragStart
					if not dragging and delta.Magnitude > 6 then dragging = true; moved = true end
					if dragging then
						target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
					end
				end
			end)
			handle.InputEnded:Connect(function(endInput)
				if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
					dragging = false
					conn:Disconnect()
				end
			end)
		end
	end)
	return function() return moved end
end

local function loadAutoStealConfig()
	if not isfile or not isfile(S.CONFIG_FILE) then return 8, 0.25 end
	local ok, data = pcall(function() return Svc.Http:JSONDecode(readfile(S.CONFIG_FILE)) end)
	if ok and data then
		return typeof(data.radius) == "number" and math.clamp(data.radius, 5, 200) or 8,
			typeof(data.duration) == "number" and math.clamp(data.duration, 0.05, 60) or 0.25
	end
	return 8, 0.25
end

local function saveAutoStealConfig(radius, duration)
	if not writefile then return end
	pcall(function() writefile(S.CONFIG_FILE, Svc.Http:JSONEncode({radius = radius, duration = duration})) end)
end

S.AUTO_STEAL_PROX_RADIUS, S.STEAL_DURATION = loadAutoStealConfig()
S.CIRCLE_RADIUS = S.AUTO_STEAL_PROX_RADIUS

local function createHESP(plr)
	if plr == LP then return end
	if not plr.Character then return end
	if plr.Character:FindFirstChild("ESP_Hitbox") then return end
	local char = plr.Character
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	if not (hrp and head) then return end
	local hitbox = Instance.new("BoxHandleAdornment")
	hitbox.Name = "ESP_Hitbox"
	hitbox.Adornee = hrp
	hitbox.Size = Vector3.new(4, 6, 2)
	hitbox.Color3 = T.Red
	hitbox.Transparency = 0.6
	hitbox.ZIndex = 10
	hitbox.AlwaysOnTop = true
	hitbox.Parent = char
end

local function removeHESP(plr)
	if not plr.Character then return end
	local hitbox = plr.Character:FindFirstChild("ESP_Hitbox")
	if hitbox then hitbox:Destroy() end
end

local function enableHESP()
	S.hespEnabled = true
	for _, plr in ipairs(Svc.Players:GetPlayers()) do
		if plr ~= LP then
			if plr.Character then task.wait(0.1); createHESP(plr) end
			local conn = plr.CharacterAdded:Connect(function()
				task.wait(0.1)
				if S.hespEnabled then createHESP(plr) end
			end)
			table.insert(S.hespConnections, conn)
		end
	end
	local playerAddedConn = Svc.Players.PlayerAdded:Connect(function(plr)
		if plr == LP then return end
		if plr.Character then task.wait(0.1); if S.hespEnabled then createHESP(plr) end end
		local charAddedConn = plr.CharacterAdded:Connect(function()
			task.wait(0.1)
			if S.hespEnabled then createHESP(plr) end
		end)
		table.insert(S.hespConnections, charAddedConn)
	end)
	table.insert(S.hespConnections, playerAddedConn)
end

local function disableHESP()
	S.hespEnabled = false
	for _, plr in ipairs(Svc.Players:GetPlayers()) do removeHESP(plr) end
	for _, conn in ipairs(S.hespConnections) do
		if conn and conn.Connected then conn:Disconnect() end
	end
	S.hespConnections = {}
end

local function createAutoStealCircle(character)
	for _, p in ipairs(S.circleParts) do if p then p:Destroy() end end
	S.circleParts = {}
	character:WaitForChild("HumanoidRootPart")
	local points = {}
	for i = 0, 64 do
		local angle = math.rad(i * 360 / 65)
		points[#points+1] = Vector3.new(math.cos(angle), 0, math.sin(angle)) * S.CIRCLE_RADIUS
	end
	for i = 1, #points do
		local ni = (i % #points) + 1
		local p1, p2 = points[i], points[ni]
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.Size = Vector3.new((p2 - p1).Magnitude, 0.2, 0.3)
		part.Color = T.Red
		part.Material = Enum.Material.Neon
		part.Transparency = 0.3
		part.Parent = workspace
		S.circleParts[#S.circleParts+1] = part
	end
end

local function updateAutoStealCircle(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local points = {}
	for i = 0, 64 do
		local angle = math.rad(i * 360 / 65)
		points[#points+1] = Vector3.new(math.cos(angle), 0, math.sin(angle)) * S.CIRCLE_RADIUS
	end
	for i, part in ipairs(S.circleParts) do
		local ni = (i % #points) + 1
		local p1, p2 = points[i], points[ni]
		local center = (p1 + p2) / 2 + root.Position
		part.CFrame = CFrame.new(center, center + Vector3.new(p2.X - p1.X, 0, p2.Z - p1.Z)) * CFrame.Angles(0, math.pi/2, 0)
	end
end

local function updateAutoStealCircleRadius()
	S.CIRCLE_RADIUS = S.AUTO_STEAL_PROX_RADIUS
	if LP.Character then createAutoStealCircle(LP.Character) end
end

local function isMyBaseForSteal(plotName)
	local plots = workspace:FindFirstChild("Plots")
	if not plots then return false end
	local plot = plots:FindFirstChild(plotName)
	if not plot then return false end
	local sign = plot:FindFirstChild("PlotSign")
	local yourBase = sign and sign:FindFirstChild("YourBase")
	return yourBase and yourBase:IsA("BillboardGui") and yourBase.Enabled
end

local function scanPlotsForSteal()
	S.allAnimalsCache = {}
	local plots = workspace:FindFirstChild("Plots")
	if not plots then return end
	for _, plot in ipairs(plots:GetChildren()) do
		if not isMyBaseForSteal(plot.Name) then
			local podiums = plot:FindFirstChild("AnimalPodiums")
			if podiums then
				for _, podium in ipairs(podiums:GetChildren()) do
					if podium:IsA("Model") and podium:FindFirstChild("Base") then
						S.allAnimalsCache[#S.allAnimalsCache+1] = {
							plot = plot.Name,
							slot = podium.Name,
							worldPosition = podium:GetPivot().Position
						}
					end
				end
			end
		end
	end
end

local function resetAutoStealProgressBar()
	if S.autoStealBarFill then S.autoStealBarFill.Size = UDim2.new(0, 0, 1, 0) end
end

local function executeSteal(prompt, name)
	if S.IsStealing then return end
	if not prompt or not prompt.Parent then return end
	if not S.StealData[prompt] then
		S.StealData[prompt] = {hold = {}, trigger = {}, ready = true}
		pcall(function()
			if getconnections then
				for _, c in ipairs(getconnections(prompt.PromptButtonHoldBegan)) do
					if c.Function then table.insert(S.StealData[prompt].hold, c.Function) end
				end
				for _, c in ipairs(getconnections(prompt.Triggered)) do
					if c.Function then table.insert(S.StealData[prompt].trigger, c.Function) end
				end
			end
		end)
	end
	local data = S.StealData[prompt]
	if not data.ready then return end
	data.ready = false
	S.IsStealing = true
	S.stealStartTime = tick()
	if S.progressConnection then S.progressConnection:Disconnect(); S.progressConnection = nil end
	S.progressConnection = Svc.Run.Heartbeat:Connect(function()
		if not S.IsStealing then
			if S.progressConnection then S.progressConnection:Disconnect(); S.progressConnection = nil end
			return
		end
		local prog = math.clamp((tick() - S.stealStartTime) / S.STEAL_DURATION, 0, 1)
		if S.autoStealBarFill then S.autoStealBarFill.Size = UDim2.new(prog, 0, 1, 0) end
	end)
	task.spawn(function()
		for _, f in ipairs(data.hold) do task.spawn(f) end
		task.wait(S.STEAL_DURATION)
		for _, f in ipairs(data.trigger) do task.spawn(f) end
		if S.progressConnection then S.progressConnection:Disconnect(); S.progressConnection = nil end
		resetAutoStealProgressBar()
		data.ready = true
		S.IsStealing = false
	end)
end

local function createAutoStealUI()
	if S.autoStealUI then S.autoStealUI:Destroy() end
	S.autoStealUI = Instance.new("ScreenGui")
	S.autoStealUI.Name = "AutoStealUI"
	S.autoStealUI.ResetOnSpawn = false
	S.autoStealUI.DisplayOrder = 999999
	S.autoStealUI.Parent = PGui
	S.autoStealBgFrame = Instance.new("Frame")
	S.autoStealBgFrame.Size = UDim2.new(0, 210, 0, 26)
	S.autoStealBgFrame.Position = UDim2.new(0.5, -105, 1, -66)
	S.autoStealBgFrame.BackgroundColor3 = T.BG
	S.autoStealBgFrame.BackgroundTransparency = 0.4
	S.autoStealBgFrame.BorderSizePixel = 0
	S.autoStealBgFrame.Parent = S.autoStealUI
	autoStealScale = Instance.new("UIScale")
	autoStealScale.Scale = 1
	autoStealScale.Parent = S.autoStealBgFrame
	Corner(S.autoStealBgFrame, 5)
	local bgStroke = Instance.new("UIStroke")
	bgStroke.Thickness = 1
	bgStroke.Color = Color3.fromRGB(0, 220, 70)
	bgStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bgStroke.Parent = S.autoStealBgFrame
	task.spawn(function()
		local steps = { T.Red, Color3.fromRGB(255,255,255), T.Red }
		local i = 1
		while S.autoStealUI and S.autoStealUI.Parent do
			i = (i % #steps) + 1
			Svc.Tween:Create(bg