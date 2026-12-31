local BASE = "https://raw.githubusercontent.com/Kevcso112/my-scripts/refs/heads/main/"
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local env = getgenv()
if env.kevcsoLoader then env.kevcsoLoader:Destroy() end

local GRAY = Color3.fromRGB(100, 100, 105)
local DARK = Color3.fromRGB(70, 70, 75)
local BLUE = Color3.fromRGB(40, 140, 255)
local BLACK = Color3.new(0, 0, 0)

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
env.kevcsoLoader = gui

local function new(class, parent, x, y, w, h, color, text)
	local o = Instance.new(class)
	o.Position = UDim2.fromOffset(x, y)
	o.Size = UDim2.fromOffset(w, h)
	o.BackgroundColor3 = color
	o.BorderSizePixel = 0
	if text then
		o.Text = text
		o.TextColor3 = BLACK
		o.Font = Enum.Font.SourceSansBold
		o.TextSize = 20
	end
	o.Parent = parent
	return o
end

local main = new("Frame", gui, 0, 0, 300, 170, GRAY)
main.Position = UDim2.new(0.5, -150, 0.5, -85)

local top = new("TextLabel", main, 0, 0, 300, 34, DARK, "  kevcso's script loader")
top.TextXAlignment = Enum.TextXAlignment.Left
local mini = new("TextButton", main, 232, 0, 34, 34, BLUE, "-")
local close = new("TextButton", main, 266, 0, 34, 34, BLUE, "X")

local seeker = new("TextButton", main, 20, 52, 260, 46, BLUE, "seekerhub")
local finder = new("TextButton", main, 20, 108, 260, 46, BLUE, "magyar serv finder")
local seekerv2 = new("TextButton", main, 20, 164, 260, 46, BLUE, "seekerv2")

local small = new("TextButton", gui, 10, 120, 44, 44, BLUE, "K")
small.Visible = false

local confirm = new("Frame", main, 0, 34, 300, 136, GRAY)
confirm.Visible = false
confirm.ZIndex = 5
local q = new("TextLabel", confirm, 0, 15, 300, 40, GRAY, "Biztosan be akarod zárni?")
q.ZIndex = 6
local yes = new("TextButton", confirm, 30, 70, 110, 44, BLUE, "Igen")
local no = new("TextButton", confirm, 160, 70, 110, 44, BLUE, "Nem")
yes.ZIndex, no.ZIndex = 6, 6

mini.Activated:Connect(function() main.Visible, small.Visible = false, true end)
small.Activated:Connect(function() main.Visible, small.Visible = true, false end)
close.Activated:Connect(function() confirm.Visible = true end)
no.Activated:Connect(function() confirm.Visible = false end)
yes.Activated:Connect(function() gui:Destroy() env.kevcsoLoader = nil end)

local loading = {}
local function load(button, file, name)
	button.Activated:Connect(function()
		if loading[button] or confirm.Visible then return end
		loading[button] = true
		button.Text = "Betöltés..."
		local ok, err = pcall(function()
			local f = assert(loadstring(game:HttpGet(BASE .. file)))
			task.spawn(f)
		end)
		button.Text = ok and name or "Hiba! (/console)"
		if not ok then warn("[Loader] " .. tostring(err)) end
		task.wait(2)
		button.Text = name
		loading[button] = false
	end)
end
load(seeker, "Seeker_Hub.lua", "seekerhub")
load(finder, "Magyar.lua", "magyar serv finder")
load(seekerv2, "SeekerHubV2.lua", "seekerv2")

-- a fejlécnél fogva mozgatható
local dragStart, startPos
top.Active = true
top.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragStart, startPos = i.Position, main.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then dragStart = nil end
		end)
	end
end)
UIS.InputChanged:Connect(function(i)
	if dragStart and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
