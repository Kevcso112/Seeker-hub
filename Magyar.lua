local URL = "https://raw.githubusercontent.com/Kevcso112/my-scripts/refs/heads/main/Magyar.lua"
local WAIT = 60

if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local me = Players.LocalPlayer
local env = getgenv()
if env.magyarStop then env.magyarStop() end

local WORDS = { szia = true, sziasztok = true, magyar = true, vagyok = true, igen = true, hogy = true, csumi = true, nem = true }

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = me:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel", gui)
label.Size = UDim2.fromOffset(260, 40)
label.Position = UDim2.new(0.5, -130, 0, 10)
label.TextScaled = true

local button = Instance.new("TextButton", gui)
button.Size = UDim2.fromOffset(100, 32)
button.Position = UDim2.new(0.5, -50, 0, 54)
button.Text = "Leállítás"
button.TextScaled = true

local running, found, conn = true, false, nil
env.magyarStop = function()
	running = false
	if conn then conn:Disconnect() end
	gui:Destroy()
end
button.Activated:Connect(env.magyarStop)

conn = TextChatService.MessageReceived:Connect(function(msg)
	local p = msg.TextSource and Players:GetPlayerByUserId(msg.TextSource.UserId)
	if not p or p == me then return end
	local text = msg.Text:lower()
	local hu = text:find("ő") or text:find("ű") or text:find("Ő") or text:find("Ű")
	for word in text:gmatch("%a+") do
		if WORDS[word] then hu = true end
	end
	if hu then
		found = true
		label.Text = "Magyar lehet: " .. p.DisplayName
	end
end)

-- a teleport utáni újraindítás (executoronként más a neve)
local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
local queued = false

local function hop()
	if queue and not queued then
		queue('loadstring(game:HttpGet("' .. URL .. '"))()')
		queued = true
	end
	local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"
	local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
	local list = {}
	if ok and data.data then
		for _, s in ipairs(data.data) do
			-- legalább 5 játékos, hogy legyen kivel beszélni
			if s.id ~= game.JobId and s.playing and s.playing >= 5 and s.playing < s.maxPlayers - 1 then
				table.insert(list, s.id)
			end
		end
	end
	local done, err = pcall(function()
		if #list > 0 then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(#list)], me)
		else
			-- ha nincs lista, a Roblox válasszon szervert
			TeleportService:Teleport(game.PlaceId, me)
		end
	end)
	if not done then warn("[Magyar] " .. tostring(err)) end
	return done
end

local failConn = TeleportService.TeleportInitFailed:Connect(function(player, result, message)
	if player == me then warn("[Magyar] teleport hiba: " .. tostring(result) .. " " .. tostring(message)) end
end)

task.spawn(function()
	task.wait(5)
	if not running then return end
	local channels = TextChatService:WaitForChild("TextChannels", 20)
	local general = channels and channels:WaitForChild("RBXGeneral", 20)
	if general then general:SendAsync("van itt magyar?") end

	while running and not found do
		for i = WAIT, 1, -1 do
			if not running or found then return end
			label.Text = "Várok magyarra: " .. i .. " mp"
			task.wait(1)
		end
		label.Text = "Szerverváltás..."
		if not queue then label.Text = "Váltás (utána futtasd újra!)" task.wait(3) end
		if not hop() then label.Text = "Nem sikerült, újrapróbálom" end
		task.wait(15)
	end
end)
