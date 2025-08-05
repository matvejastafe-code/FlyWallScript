local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- Интерфейс
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "FlyWallGui"

local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0, 200, 0, 150)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)

local function createButton(name, text, posY)
	local btn = Instance.new("TextButton", frame)
	btn.Name = name
	btn.Size = UDim2.new(1, -20, 0, 40)
	btn.Position = UDim2.new(0, 10, 0, posY)
	btn.Text = text
	btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 18
	return btn
end

local wallBtn = createButton("WallBtn", "Сквозь стены: ВЫКЛ", 0)
local flyBtn = createButton("FlyBtn", "Полет: ВЫКЛ", 0.35)
local hideBtn = createButton("HideBtn", "Скрыть интерфейс", 0.7)

-- Сквозь стены
local canGoThroughWalls = false
wallBtn.MouseButton1Click:Connect(function()
	canGoThroughWalls = not canGoThroughWalls
	wallBtn.Text = "Сквозь стены: " .. (canGoThroughWalls and "ВКЛ" or "ВЫКЛ")

	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.CanCollide = not canGoThroughWalls
		end
	end
end)

-- Полет
local flying = false
local flySpeed = 50
local velocity = Instance.new("BodyVelocity")
velocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
velocity.P = 1250

flyBtn.MouseButton1Click:Connect(function()
	flying = not flying
	flyBtn.Text = "Полет: " .. (flying and "ВКЛ" or "ВЫКЛ")

	if flying then
		velocity.Parent = humanoidRootPart
	else
		velocity.Parent = nil
	end
end)

-- Движение в полете
local direction = Vector3.zero

UserInputService.InputBegan:Connect(function(input)
	if not flying then return end
	if input.UserInputType == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.W then direction += Vector3.new(0, 0, -1) end
		if input.KeyCode == Enum.KeyCode.S then direction += Vector3.new(0, 0, 1) end
		if input.KeyCode == Enum.KeyCode.A then direction += Vector3.new(-1, 0, 0) end
		if input.KeyCode == Enum.KeyCode.D then direction += Vector3.new(1, 0, 0) end
		if input.KeyCode == Enum.KeyCode.Space then direction += Vector3.new(0, 1, 0) end
		if input.KeyCode == Enum.KeyCode.LeftControl then direction += Vector3.new(0, -1, 0) end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if not flying then return end
	if input.UserInputType == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.W then direction -= Vector3.new(0, 0, -1) end
		if input.KeyCode == Enum.KeyCode.S then direction -= Vector3.new(0, 0, 1) end
		if input.KeyCode == Enum.KeyCode.A then direction -= Vector3.new(-1, 0, 0) end
		if input.KeyCode == Enum.KeyCode.D then direction -= Vector3.new(1, 0, 0) end
		if input.KeyCode == Enum.KeyCode.Space then direction -= Vector3.new(0, 1, 0) end
		if input.KeyCode == Enum.KeyCode.LeftControl then direction -= Vector3.new(0, -1, 0) end
	end
end)

RunService.RenderStepped:Connect(function()
	if flying then
		local cam = workspace.CurrentCamera
		local moveDirection = cam.CFrame:VectorToWorldSpace(direction).Unit
		if direction.Magnitude > 0 then
			velocity.Velocity = moveDirection * flySpeed
		else
			velocity.Velocity = Vector3.zero
		end
	end
end)

-- Скрыть интерфейс
local visible = true
hideBtn.MouseButton1Click:Connect(function()
	visible = not visible
	frame.Visible = visible
end)
