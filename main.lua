llocal player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Ждём персонаж
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local flying = false
local noclip = false
local flySpeed = 50

-- Удаляем старый GUI если есть
local oldGui = playerGui:FindFirstChild("FlyNoclipGui")
if oldGui then oldGui:Destroy() end

-- Создаём GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlyNoclipGui"
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 150)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local function createButton(text, posY)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 18
    btn.Text = text
    btn.Parent = frame
    return btn
end

local noclipBtn = createButton("Сквозь стены: ВЫКЛ", 5)
local flyBtn = createButton("Летать: ВЫКЛ", 50)
local hideBtn = createButton("Скрыть интерфейс", 95)

-- Noclip функция
local function setNoclip(state)
    noclip = state
    if noclip then
        for _, part in pairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        for _, part in pairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- Полёт
local bodyVelocity
local bodyGyro

local function startFly()
    flying = true
    bodyVelocity = Instance.new("BodyVelocity", rootPart)
    bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)

    bodyGyro = Instance.new("BodyGyro", rootPart)
    bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bodyGyro.CFrame = rootPart.CFrame
end

local function stopFly()
    flying = false
    if bodyVelocity then bodyVelocity:Destroy() end
    if bodyGyro then bodyGyro:Destroy() end
end

-- Управление полётом
local UserInputService = game:GetService("UserInputService")
local flyDirection = Vector3.new(0, 0, 0)

UserInputService.InputBegan:Connect(function(input)
    if not flying then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.W then
            flyDirection = flyDirection + workspace.CurrentCamera.CFrame.LookVector
        elseif input.KeyCode == Enum.KeyCode.S then
            flyDirection = flyDirection - workspace.CurrentCamera.CFrame.LookVector
        elseif input.KeyCode == Enum.KeyCode.A then
            flyDirection = flyDirection - workspace.CurrentCamera.CFrame.RightVector
        elseif input.KeyCode == Enum.KeyCode.D then
            flyDirection = flyDirection + workspace.CurrentCamera.CFrame.RightVector
        elseif input.KeyCode == Enum.KeyCode.Space then
            flyDirection = flyDirection + Vector3.new(0, 1, 0)
        elseif input.KeyCode == Enum.KeyCode.LeftControl then
            flyDirection = flyDirection - Vector3.new(0, 1, 0)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if not flying then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.W then
            flyDirection = flyDirection - workspace.CurrentCamera.CFrame.LookVector
        elseif input.KeyCode == Enum.KeyCode.S then
            flyDirection = flyDirection + workspace.CurrentCamera.CFrame.LookVector
        elseif input.KeyCode == Enum.KeyCode.A then
            flyDirection = flyDirection + workspace.CurrentCamera.CFrame.RightVector
        elseif input.KeyCode == Enum.KeyCode.D then
            flyDirection = flyDirection - workspace.CurrentCamera.CFrame.RightVector
        elseif input.KeyCode == Enum.KeyCode.Space then
            flyDirection = flyDirection - Vector3.new(0, 1, 0)
        elseif input.KeyCode == Enum.KeyCode.LeftControl then
            flyDirection = flyDirection + Vector3.new(0, 1, 0)
        end
    end
end)

game:GetService("RunService").Heartbeat:Connect(function()
    if flying and bodyVelocity then
        if flyDirection.Magnitude > 0 then
            bodyVelocity.Velocity = flyDirection.Unit * flySpeed
        else
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        end
        bodyGyro.CFrame = workspace.CurrentCamera.CFrame
    end
end)

-- Кнопки
noclipBtn.MouseButton1Click:Connect(function()
    if noclip then
        noclipBtn.Text = "Сквозь стены: ВЫКЛ"
        setNoclip(false)
    else
        noclipBtn.Text = "Сквозь стены: ВКЛ"
        setNoclip(true)
    end
end)

flyBtn.MouseButton1Click:Connect(function()
    if flying then
        flyBtn.Text = "Летать: ВЫКЛ"
        stopFly()
    else
        flyBtn.Text = "Летать: ВКЛ"
        startFly()
    end
end)

hideBtn.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
    if frame.Visible then
        hideBtn.Text = "Скрыть интерфейс"
    else
        hideBtn.Text = "Показать интерфейс"
    end
end)

print("FlyNoclip GUI загружен и готов к работе!")
