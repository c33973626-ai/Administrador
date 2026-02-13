-- CONFIG
local ADMIN_ID = 9169693047
local player = game.Players.LocalPlayer
if player.UserId ~= ADMIN_ID then return end

local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

--------------------------------------------------
-- GUI BASE
--------------------------------------------------

local gui = Instance.new("ScreenGui", player.PlayerGui)
gui.Name = "KeylessAdmin"

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,400,0,350)
main.Position = UDim2.new(0.5,-200,0.5,-175)
main.BackgroundColor3 = Color3.fromRGB(20,20,20)
main.BorderSizePixel = 0
main.Visible = false
main.Active = true
main.Draggable = true

local corner = Instance.new("UICorner", main)
corner.CornerRadius = UDim.new(0,12)

--------------------------------------------------
-- TOGGLE (RightShift)
--------------------------------------------------

UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		main.Visible = not main.Visible
	end
end)

--------------------------------------------------
-- LAYOUT
--------------------------------------------------

local layout = Instance.new("UIListLayout", main)
layout.Padding = UDim.new(0,6)

local function makeButton(text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1,-10,0,35)
	b.BackgroundColor3 = Color3.fromRGB(35,35,35)
	b.TextColor3 = Color3.new(1,1,1)
	b.Text = text
	b.Parent = main
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
	return b
end

--------------------------------------------------
-- FLY
--------------------------------------------------

local flying = false
local flyBtn = makeButton("FLY OFF")
local bodyVel

flyBtn.MouseButton1Click:Connect(function()
	flying = not flying
	flyBtn.Text = flying and "FLY ON" or "FLY OFF"

	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	if flying then
		bodyVel = Instance.new("BodyVelocity")
		bodyVel.MaxForce = Vector3.new(1e5,1e5,1e5)
		bodyVel.Parent = hrp

		RunService:BindToRenderStep("FlyMove", Enum.RenderPriority.Character.Value, function()
			bodyVel.Velocity = workspace.CurrentCamera.CFrame.LookVector * 70
		end)
	else
		RunService:UnbindFromRenderStep("FlyMove")
		if bodyVel then bodyVel:Destroy() end
	end
end)

--------------------------------------------------
-- SPEED
--------------------------------------------------

local speed = 16
local speedBtn = makeButton("SPEED: 16")

speedBtn.MouseButton1Click:Connect(function()
	speed += 10
	if speed > 100 then speed = 16 end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = speed end
	speedBtn.Text = "SPEED: "..speed
end)

--------------------------------------------------
-- SUPER JUMP
--------------------------------------------------

local jumpOn = false
local jumpBtn = makeButton("SUPER JUMP OFF")

jumpBtn.MouseButton1Click:Connect(function()
	jumpOn = not jumpOn
	jumpBtn.Text = jumpOn and "SUPER JUMP ON" or "SUPER JUMP OFF"
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.JumpPower = jumpOn and 100 or 50
	end
end)

--------------------------------------------------
-- ESP
--------------------------------------------------

local espOn = false
local espBtn = makeButton("ESP OFF")
local highlights = {}

local function addESP(plr)
	if plr == player then return end
	if not plr.Character then return end
	local h = Instance.new("Highlight")
	h.FillColor = Color3.fromRGB(255,0,0)
	h.OutlineTransparency = 1
	h.Parent = plr.Character
	highlights[plr] = h
end

local function removeESP()
	for _,v in pairs(highlights) do
		if v then v:Destroy() end
	end
	highlights = {}
end

espBtn.MouseButton1Click:Connect(function()
	espOn = not espOn
	espBtn.Text = espOn and "ESP ON" or "ESP OFF"

	if espOn then
		for _,plr in pairs(Players:GetPlayers()) do
			addESP(plr)
		end
	else
		removeESP()
	end
end)

--------------------------------------------------
-- TELEPORT TO RANDOM PLAYER
--------------------------------------------------

local tpBtn = makeButton("TELEPORT RANDOM")

tpBtn.MouseButton1Click:Connect(function()
	for _,plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			player.Character:MoveTo(plr.Character.HumanoidRootPart.Position)
			break
		end
	end
end)

--------------------------------------------------
-- RESET
--------------------------------------------------

local resetBtn = makeButton("RESET")

resetBtn.MouseButton1Click:Connect(function()
	if player.Character then
		player.Character:BreakJoints()
	end
end)
