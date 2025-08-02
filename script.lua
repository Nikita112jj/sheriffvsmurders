local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Speed = 16
local HitboxSize = 2
local HitboxEnabled = false
local AimbotEnabled = false

-- GUI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "SherifsVsMurdersUI"
ScreenGui.ResetOnSpawn = false

local Frame = Instance.new("Frame", ScreenGui)
Frame.Position = UDim2.new(0, 50, 0, 100)
Frame.Size = UDim2.new(0, 250, 0, 350)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "Sherifs vs Murders"
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 20

-- Close button
local Close = Instance.new("TextButton", Frame)
Close.Text = "X"
Close.Size = UDim2.new(0, 30, 0, 30)
Close.Position = UDim2.new(1, -30, 0, 0)
Close.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
Close.TextColor3 = Color3.fromRGB(255, 255, 255)
Close.Font = Enum.Font.SourceSansBold
Close.TextSize = 20

-- Open Button
local OpenButton = Instance.new("TextButton", ScreenGui)
OpenButton.Text = "O"
OpenButton.Size = UDim2.new(0, 40, 0, 40)
OpenButton.Position = UDim2.new(0.5, -20, 0.5, -20)
OpenButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
OpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenButton.Visible = false
OpenButton.Active = true
OpenButton.Draggable = true

Close.MouseButton1Click:Connect(function()
	Frame.Visible = false
	OpenButton.Visible = true
end)

OpenButton.MouseButton1Click:Connect(function()
	Frame.Visible = true
	OpenButton.Visible = false
end)

-- Speed Input
local SpeedBox = Instance.new("TextBox", Frame)
SpeedBox.PlaceholderText = "Speed (16 - 50)"
SpeedBox.Text = tostring(Speed)
SpeedBox.Position = UDim2.new(0, 10, 0, 40)
SpeedBox.Size = UDim2.new(0, 230, 0, 30)
SpeedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
SpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBox.Font = Enum.Font.SourceSans
SpeedBox.TextSize = 16
SpeedBox.FocusLost:Connect(function()
	local val = tonumber(SpeedBox.Text)
	if val then
		Speed = math.clamp(val, 16, 50)
		SpeedBox.Text = tostring(Speed)
	end
end)

-- Hitbox Size Input
local HitboxBox = Instance.new("TextBox", Frame)
HitboxBox.PlaceholderText = "Hitbox Size (2 - 40)"
HitboxBox.Text = tostring(HitboxSize)
HitboxBox.Position = UDim2.new(0, 10, 0, 80)
HitboxBox.Size = UDim2.new(0, 230, 0, 30)
HitboxBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
HitboxBox.TextColor3 = Color3.fromRGB(255, 255, 255)
HitboxBox.Font = Enum.Font.SourceSans
HitboxBox.TextSize = 16
HitboxBox.FocusLost:Connect(function()
	local val = tonumber(HitboxBox.Text)
	if val then
		HitboxSize = math.clamp(val, 2, 40)
		HitboxBox.Text = tostring(HitboxSize)
	end
end)

-- Toggle Button Creator
local function CreateToggle(name, yPos, callback)
	local button = Instance.new("TextButton", Frame)
	button.Position = UDim2.new(0, 10, 0, yPos)
	button.Size = UDim2.new(0, 230, 0, 30)
	button.Font = Enum.Font.SourceSansBold
	button.TextSize = 18
	button.TextColor3 = Color3.fromRGB(255, 255, 255)

	local state = false
	local function update()
		button.BackgroundColor3 = state and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
		button.Text = name
	end

	button.MouseButton1Click:Connect(function()
		state = not state
		update()
		callback(state)
	end)

	update()
end

-- Toggles
CreateToggle("Hitbox", 130, function(v) HitboxEnabled = v end)
CreateToggle("Aimbot", 170, function(v) AimbotEnabled = v end)

-- Main loop
RunService.RenderStepped:Connect(function()
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("Humanoid") then
		char.Humanoid.WalkSpeed = Speed
	end

	if HitboxEnabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
				local hrp = plr.Character.HumanoidRootPart
				hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
				hrp.Transparency = 1
				hrp.CanCollide = false
			end
		end
	end

	if AimbotEnabled then
		local closest, dist = nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
				local head = plr.Character.Head
				local screen, visible = Camera:WorldToViewportPoint(head.Position)
				if visible then
					local d = (Vector2.new(screen.X, screen.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
					if d < dist then
						dist = d
						closest = head
					end
				end
			end
		end
		if closest then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position)
		end
	end
end)
