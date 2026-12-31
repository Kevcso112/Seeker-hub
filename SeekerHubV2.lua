-- Script a ServerScriptService-be
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local MAIN = "kevcso113_ps4"        -- fő fiók, @ nélkül
local SEEKER = "kevcs_seeker123" -- seeker fiók, @ nélkül
local LIFT, SEGMENTS = 2.5, 14

local COLORS = {
	black = Color3.fromRGB(20, 20, 25), red = Color3.fromRGB(200, 30, 30),
	blue = Color3.fromRGB(30, 110, 230), green = Color3.fromRGB(40, 180, 70),
	purple = Color3.fromRGB(130, 40, 190), white = Color3.fromRGB(235, 235, 235),
	yellow = Color3.fromRGB(240, 200, 40), gray = Color3.fromRGB(110, 110, 120),
}

local mode, targetName = "behind", MAIN
local parasite, tentacles, color = nil, {}, COLORS.red
local hidden = {}

local function charOf(name)
	local p = Players:FindFirstChild(name)
	local c = p and p.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if root and hum then return c, root, hum, p end
end

local function setVisible(visible)
	local c, _, hum = charOf(SEEKER)
	if not c then return end
	if visible then
		for o, t in hidden do
			if o.Parent then o.Transparency = t end
		end
		hidden = {}
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	else
		for _, o in c:GetDescendants() do
			if (o:IsA("BasePart") or o:IsA("Decal")) and hidden[o] == nil then
				hidden[o] = o.Transparency
				o.Transparency = 1
			end
		end
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end

-- ===== PARASITE =====
local function parasiteOff()
	if not parasite then return end
	if parasite.hum.Parent then parasite.hum.HipHeight = parasite.hip end
	parasite.folder:Destroy()
	parasite, tentacles = nil, {}
end

local function part(shape, folder)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Material = Enum.Material.Metal
	p.Color = color
	p.Parent = folder
	return p
end

local function parasiteOn()
	local _, _, hum = charOf(MAIN)
	if not hum then return end
	if parasite then
		for _, p in parasite.folder:GetChildren() do
			if p:IsA("BasePart") then p.Color = color end
		end
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Parasite"
	folder.Parent = workspace
	parasite = { folder = folder, hum = hum, hip = hum.HipHeight }
	setVisible(false)

	hum.HipHeight += LIFT
	for i, o in { Vector3.new(-5, 0, -3), Vector3.new(5, 0, -3), Vector3.new(-4, 0, 4), Vector3.new(4, 0, 4) } do
		local t = { offset = o, side = math.sign(o.X), up = i <= 2 and 1 or 0, pair = (i == 1 or i == 4) and 1 or 2, parts = {} }
		for n = 1, SEGMENTS do t.parts[n] = part(Enum.PartType.Cylinder, folder) end
		t.tip = part(Enum.PartType.Ball, folder)
		t.tip.Size = Vector3.one * 0.8
		tentacles[i] = t
	end
end

local function updateTentacles(dt, c, root)
	local torso = c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
	if not torso then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { c, parasite.folder }
	local stepping = {}
	for _, t in tentacles do
		if t.from then stepping[t.pair] = true end
	end
	for _, t in tentacles do
		local want = root.CFrame:PointToWorldSpace(t.offset) + root.AssemblyLinearVelocity * 0.15
		local hit = workspace:Raycast(want + Vector3.new(0, 4, 0), Vector3.new(0, -20, 0), params)
		want = hit and hit.Position or want - Vector3.new(0, 3, 0)
		if not t.foot or (t.foot - want).Magnitude > 15 then t.foot, t.from = want, nil end
		if not t.from and (t.foot - want).Magnitude > 3 and not stepping[3 - t.pair] then
			t.from, t.to, t.time = t.foot, want, 0
			stepping[t.pair] = true
		end
		if t.from then
			t.time = math.min(t.time + dt / 0.18, 1)
			t.foot = t.from:Lerp(t.to, t.time) + Vector3.new(0, math.sin(t.time * math.pi) * 2, 0)
			if t.time >= 1 then t.from = nil end
		end
		local p0 = torso.CFrame:PointToWorldSpace(Vector3.new(t.side * 0.4, t.up * 0.4, 0.55))
		local p1 = torso.CFrame:PointToWorldSpace(Vector3.new(t.side * 3, 1.5 + t.up * 1.5, 2.5))
		local p2, p3 = t.foot + Vector3.new(0, 4, 0), t.foot
		local last = p0
		for n, seg in t.parts do
			local a = n / SEGMENTS
			local b = 1 - a
			local pos = p0 * b^3 + p1 * (3 * b^2 * a) + p2 * (3 * b * a^2) + p3 * a^3
			local len = (pos - last).Magnitude
			local thick = 0.65 - 0.35 * a
			seg.Size = Vector3.new(len + 0.12, thick, thick)
			if len > 0.001 then
				seg.CFrame = CFrame.lookAt((pos + last) / 2, pos) * CFrame.Angles(0, math.rad(90), 0)
			end
			last = pos
		end
		t.tip.Position = p3
	end
end

-- ===== PARANCSOK =====
local function command(sender, text)
	if sender.Name ~= MAIN and sender.Name ~= targetName then return end
	local cmd, arg = text:lower():match("^;(%a+)%s*([%w_]*)")
	if not cmd then return end

	if cmd == "parasite" then
		if sender.Name ~= MAIN then return end
		if arg == "off" then parasiteOff() return end
		color = COLORS[arg] or COLORS.red
		parasiteOn()
		return
	end
	if parasite and cmd ~= "off" then return end

	if cmd == "behind" or cmd == "up" or cmd == "surf" then
		setVisible(true)
		mode = cmd
	elseif cmd == "on" then
		setVisible(true)
	elseif cmd == "off" then
		setVisible(false)
	elseif cmd == "back" then
		setVisible(true)
		mode, targetName = "behind", MAIN
	elseif cmd == "give" and sender.Name == MAIN and arg ~= "" then
		for _, p in Players:GetPlayers() do
			if p.Name ~= SEEKER and p.Name:lower():sub(1, #arg) == arg then
				targetName = p.Name
				break
			end
		end
	end
end

local function setup(p)
	p.Chatted:Connect(function(text) command(p, text) end)
	p.CharacterRemoving:Connect(function()
		if p.Name == MAIN then
			parasiteOff()
		elseif p.Name == SEEKER then
			hidden = {}
		end
	end)
end
for _, p in Players:GetPlayers() do setup(p) end
Players.PlayerAdded:Connect(setup)

RunService.Heartbeat:Connect(function(dt)
	if targetName ~= MAIN and not Players:FindFirstChild(targetName) then targetName = MAIN end

	local mine, myRoot = charOf(MAIN)
	if parasite and mine and #tentacles > 0 then updateTentacles(dt, mine, myRoot) end

	local seeker, root = charOf(SEEKER)
	if not seeker then return end
	local target, targetRoot, hum = charOf(targetName)
	if not target then
		root.Anchored = false
		return
	end
	root.Anchored = true

	local float = math.sin(os.clock() * 2) * 0.5
	local offset = CFrame.new(0, 1.5 + float, 4)
	if mode == "up" then
		offset = CFrame.new(0, 7 + float, 0)
	elseif mode == "surf" then
		local feet = hum.RigType == Enum.HumanoidRigType.R6 and 3 + hum.HipHeight or hum.HipHeight + targetRoot.Size.Y / 2
		offset = CFrame.new(0, -(feet + 0.5), 0) * CFrame.Angles(math.rad(-90), 0, 0)
	end
	seeker:PivotTo(targetRoot.CFrame * offset)
end)
