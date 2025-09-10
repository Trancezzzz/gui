--[[
    Standalone Aimbot Script with ESP - No External Dependencies
    
    Usage:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Trancezzzz/gui/master/examples/aimbot_standalone.lua"))()
]]

-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Variables
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Aimbot Variables
local aimbotEnabled = false
local currentTarget = nil
local targetBodyPart = "Head"
local smoothing = 0.1
local fov = 100
local autoTarget = false
local connection = nil

-- ESP Variables
local espEnabled = false
local boxESP = false
local chamsESP = false
local nameESP = false
local healthESP = false
local espObjects = {}
local espConnections = {}

-- Create ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AimbotESP"
screenGui.ResetOnSpawn = false
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Create main frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 400, 0, 300)
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -150)
mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Add corner radius
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = mainFrame

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Aimbot & ESP"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Close button
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(1, -30, 0, 0)
closeButton.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
closeButton.BorderSizePixel = 0
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextScaled = true
closeButton.Font = Enum.Font.SourceSansBold
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- Content frame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "Content"
contentFrame.Size = UDim2.new(1, -20, 1, -50)
contentFrame.Position = UDim2.new(0, 10, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- Create sections
local sections = {}

-- Aimbot Section
local aimbotSection = Instance.new("Frame")
aimbotSection.Name = "AimbotSection"
aimbotSection.Size = UDim2.new(0.48, 0, 0.48, 0)
aimbotSection.Position = UDim2.new(0, 0, 0, 0)
aimbotSection.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
aimbotSection.BorderSizePixel = 0
aimbotSection.Parent = contentFrame

local aimbotCorner = Instance.new("UICorner")
aimbotCorner.CornerRadius = UDim.new(0, 6)
aimbotCorner.Parent = aimbotSection

local aimbotTitle = Instance.new("TextLabel")
aimbotTitle.Name = "Title"
aimbotTitle.Size = UDim2.new(1, 0, 0, 25)
aimbotTitle.Position = UDim2.new(0, 0, 0, 0)
aimbotTitle.BackgroundTransparency = 1
aimbotTitle.Text = "AIMBOT"
aimbotTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
aimbotTitle.TextScaled = true
aimbotTitle.Font = Enum.Font.SourceSansBold
aimbotTitle.Parent = aimbotSection

-- Aimbot Toggle
local aimbotToggle = Instance.new("TextButton")
aimbotToggle.Name = "AimbotToggle"
aimbotToggle.Size = UDim2.new(1, -10, 0, 25)
aimbotToggle.Position = UDim2.new(0, 5, 0, 30)
aimbotToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
aimbotToggle.BorderSizePixel = 0
aimbotToggle.Text = "Enable Aimbot: OFF"
aimbotToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
aimbotToggle.TextScaled = true
aimbotToggle.Font = Enum.Font.SourceSans
aimbotToggle.Parent = aimbotSection

local aimbotToggleCorner = Instance.new("UICorner")
aimbotToggleCorner.CornerRadius = UDim.new(0, 4)
aimbotToggleCorner.Parent = aimbotToggle

-- Auto Target Toggle
local autoTargetToggle = Instance.new("TextButton")
autoTargetToggle.Name = "AutoTargetToggle"
autoTargetToggle.Size = UDim2.new(1, -10, 0, 25)
autoTargetToggle.Position = UDim2.new(0, 5, 0, 60)
autoTargetToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
autoTargetToggle.BorderSizePixel = 0
autoTargetToggle.Text = "Auto Target: OFF"
autoTargetToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
autoTargetToggle.TextScaled = true
autoTargetToggle.Font = Enum.Font.SourceSans
autoTargetToggle.Parent = aimbotSection

local autoTargetCorner = Instance.new("UICorner")
autoTargetCorner.CornerRadius = UDim.new(0, 4)
autoTargetCorner.Parent = autoTargetToggle

-- ESP Section
local espSection = Instance.new("Frame")
espSection.Name = "ESPSection"
espSection.Size = UDim2.new(0.48, 0, 0.48, 0)
espSection.Position = UDim2.new(0.52, 0, 0, 0)
espSection.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
espSection.BorderSizePixel = 0
espSection.Parent = contentFrame

local espCorner = Instance.new("UICorner")
espCorner.CornerRadius = UDim.new(0, 6)
espCorner.Parent = espSection

local espTitle = Instance.new("TextLabel")
espTitle.Name = "Title"
espTitle.Size = UDim2.new(1, 0, 0, 25)
espTitle.Position = UDim2.new(0, 0, 0, 0)
espTitle.BackgroundTransparency = 1
espTitle.Text = "ESP"
espTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
espTitle.TextScaled = true
espTitle.Font = Enum.Font.SourceSansBold
espTitle.Parent = espSection

-- ESP Toggle
local espToggle = Instance.new("TextButton")
espToggle.Name = "ESPToggle"
espToggle.Size = UDim2.new(1, -10, 0, 20)
espToggle.Position = UDim2.new(0, 5, 0, 30)
espToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
espToggle.BorderSizePixel = 0
espToggle.Text = "Enable ESP: OFF"
espToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
espToggle.TextScaled = true
espToggle.Font = Enum.Font.SourceSans
espToggle.Parent = espSection

local espToggleCorner = Instance.new("UICorner")
espToggleCorner.CornerRadius = UDim.new(0, 4)
espToggleCorner.Parent = espToggle

-- Box ESP Toggle
local boxESPToggle = Instance.new("TextButton")
boxESPToggle.Name = "BoxESPToggle"
boxESPToggle.Size = UDim2.new(1, -10, 0, 20)
boxESPToggle.Position = UDim2.new(0, 5, 0, 55)
boxESPToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
boxESPToggle.BorderSizePixel = 0
boxESPToggle.Text = "Box ESP: OFF"
boxESPToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
boxESPToggle.TextScaled = true
boxESPToggle.Font = Enum.Font.SourceSans
boxESPToggle.Parent = espSection

local boxESPCorner = Instance.new("UICorner")
boxESPCorner.CornerRadius = UDim.new(0, 4)
boxESPCorner.Parent = boxESPToggle

-- Name ESP Toggle
local nameESPToggle = Instance.new("TextButton")
nameESPToggle.Name = "NameESPToggle"
nameESPToggle.Size = UDim2.new(1, -10, 0, 20)
nameESPToggle.Position = UDim2.new(0, 5, 0, 80)
nameESPToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
nameESPToggle.BorderSizePixel = 0
nameESPToggle.Text = "Name ESP: OFF"
nameESPToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
nameESPToggle.TextScaled = true
nameESPToggle.Font = Enum.Font.SourceSans
nameESPToggle.Parent = espSection

local nameESPCorner = Instance.new("UICorner")
nameESPCorner.CornerRadius = UDim.new(0, 4)
nameESPCorner.Parent = nameESPToggle

-- Health ESP Toggle
local healthESPToggle = Instance.new("TextButton")
healthESPToggle.Name = "HealthESPToggle"
healthESPToggle.Size = UDim2.new(1, -10, 0, 20)
healthESPToggle.Position = UDim2.new(0, 5, 0, 105)
healthESPToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
healthESPToggle.BorderSizePixel = 0
healthESPToggle.Text = "Health ESP: OFF"
healthESPToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
healthESPToggle.TextScaled = true
healthESPToggle.Font = Enum.Font.SourceSans
healthESPToggle.Parent = espSection

local healthESPCorner = Instance.new("UICorner")
healthESPCorner.CornerRadius = UDim.new(0, 4)
healthESPCorner.Parent = healthESPToggle

-- Settings Section
local settingsSection = Instance.new("Frame")
settingsSection.Name = "SettingsSection"
settingsSection.Size = UDim2.new(1, 0, 0.48, 0)
settingsSection.Position = UDim2.new(0, 0, 0.52, 0)
settingsSection.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
settingsSection.BorderSizePixel = 0
settingsSection.Parent = contentFrame

local settingsCorner = Instance.new("UICorner")
settingsCorner.CornerRadius = UDim.new(0, 6)
settingsCorner.Parent = settingsSection

local settingsTitle = Instance.new("TextLabel")
settingsTitle.Name = "Title"
settingsTitle.Size = UDim2.new(1, 0, 0, 25)
settingsTitle.Position = UDim2.new(0, 0, 0, 0)
settingsTitle.BackgroundTransparency = 1
settingsTitle.Text = "SETTINGS"
settingsTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
settingsTitle.TextScaled = true
settingsTitle.Font = Enum.Font.SourceSansBold
settingsTitle.Parent = settingsSection

-- Smoothing Label
local smoothingLabel = Instance.new("TextLabel")
smoothingLabel.Name = "SmoothingLabel"
smoothingLabel.Size = UDim2.new(0.3, 0, 0, 20)
smoothingLabel.Position = UDim2.new(0, 5, 0, 30)
smoothingLabel.BackgroundTransparency = 1
smoothingLabel.Text = "Smoothing: 0.1"
smoothingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
smoothingLabel.TextScaled = true
smoothingLabel.Font = Enum.Font.SourceSans
smoothingLabel.TextXAlignment = Enum.TextXAlignment.Left
smoothingLabel.Parent = settingsSection

-- FOV Label
local fovLabel = Instance.new("TextLabel")
fovLabel.Name = "FOVLabel"
fovLabel.Size = UDim2.new(0.3, 0, 0, 20)
fovLabel.Position = UDim2.new(0, 5, 0, 55)
fovLabel.BackgroundTransparency = 1
fovLabel.Text = "FOV: 100"
fovLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
fovLabel.TextScaled = true
fovLabel.Font = Enum.Font.SourceSans
fovLabel.TextXAlignment = Enum.TextXAlignment.Left
fovLabel.Parent = settingsSection

-- Helper Functions
function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local distance = (player.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            if distance < shortestDistance then
                shortestDistance = distance
                closestPlayer = player
            end
        end
    end
    
    return closestPlayer
end

function aimAtTarget(target)
    if not target or not target.Character then return end
    
    local targetPart = target.Character:FindFirstChild(targetBodyPart)
    if not targetPart then return end
    
    local targetPosition = targetPart.Position
    local cameraPosition = Camera.CFrame.Position
    local direction = (targetPosition - cameraPosition).Unit
    
    local newCFrame = CFrame.lookAt(cameraPosition, targetPosition)
    
    -- Smooth camera movement
    local tween = TweenService:Create(Camera, TweenInfo.new(smoothing, Enum.EasingStyle.Sine), {
        CFrame = newCFrame
    })
    tween:Play()
end

function startAimbot()
    if connection then
        connection:Disconnect()
    end
    
    connection = RunService.Heartbeat:Connect(function()
        if not aimbotEnabled then return end
        
        local target = currentTarget
        if autoTarget then
            target = getClosestPlayer()
        end
        
        if target then
            aimAtTarget(target)
        end
    end)
end

function stopAimbot()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- ESP Functions
function createBoxESP(player)
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local character = player.Character
    local rootPart = character.HumanoidRootPart
    
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "BoxESP"
    billboardGui.Adornee = rootPart
    billboardGui.Size = UDim2.new(4, 0, 6, 0)
    billboardGui.StudsOffset = Vector3.new(0, 0, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = rootPart
    
    local boxFrame = Instance.new("Frame")
    boxFrame.Size = UDim2.new(1, 0, 1, 0)
    boxFrame.BackgroundTransparency = 1
    boxFrame.BorderSizePixel = 2
    boxFrame.BorderColor3 = Color3.fromRGB(255, 0, 0)
    boxFrame.Parent = billboardGui
    
    return billboardGui
end

function createNameESP(player)
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local rootPart = player.Character.HumanoidRootPart
    
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "NameESP"
    billboardGui.Adornee = rootPart
    billboardGui.Size = UDim2.new(0, 200, 0, 30)
    billboardGui.StudsOffset = Vector3.new(0, -4, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = rootPart
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
    nameLabel.Parent = billboardGui
    
    return billboardGui
end

function createHealthESP(player)
    if not player.Character or not player.Character:FindFirstChild("Humanoid") or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local humanoid = player.Character.Humanoid
    local rootPart = player.Character.HumanoidRootPart
    
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "HealthESP"
    billboardGui.Adornee = rootPart
    billboardGui.Size = UDim2.new(0, 100, 0, 10)
    billboardGui.StudsOffset = Vector3.new(0, 3, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = rootPart
    
    -- Background frame
    local backgroundFrame = Instance.new("Frame")
    backgroundFrame.Size = UDim2.new(1, 0, 1, 0)
    backgroundFrame.BackgroundColor3 = Color3.new(0, 0, 0)
    backgroundFrame.BorderSizePixel = 1
    backgroundFrame.BorderColor3 = Color3.new(1, 1, 1)
    backgroundFrame.Parent = billboardGui
    
    -- Health bar frame
    local healthFrame = Instance.new("Frame")
    healthFrame.Size = UDim2.new(humanoid.Health / humanoid.MaxHealth, 0, 1, 0)
    healthFrame.Position = UDim2.new(0, 0, 0, 0)
    healthFrame.BackgroundColor3 = Color3.fromHSV(humanoid.Health / humanoid.MaxHealth * 0.33, 1, 1)
    healthFrame.BorderSizePixel = 0
    healthFrame.Parent = backgroundFrame
    
    -- Health text
    local healthText = Instance.new("TextLabel")
    healthText.Size = UDim2.new(1, 0, 1, 0)
    healthText.BackgroundTransparency = 1
    healthText.Text = math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
    healthText.TextColor3 = Color3.new(1, 1, 1)
    healthText.TextScaled = true
    healthText.Font = Enum.Font.SourceSansBold
    healthText.TextStrokeTransparency = 0
    healthText.TextStrokeColor3 = Color3.new(0, 0, 0)
    healthText.Parent = backgroundFrame
    
    return billboardGui
end

function updatePlayerESP(player)
    if not espEnabled or player == LocalPlayer then return end
    
    -- Clean up existing ESP
    if espObjects[player] then
        for _, espObject in pairs(espObjects[player]) do
            if espObject then
                espObject:Destroy()
            end
        end
    end
    
    espObjects[player] = {}
    
    if not player.Character then return end
    
    -- Create ESP objects based on enabled features
    if boxESP then
        local boxObj = createBoxESP(player)
        if boxObj then
            table.insert(espObjects[player], boxObj)
        end
    end
    
    if nameESP then
        local nameObj = createNameESP(player)
        if nameObj then
            table.insert(espObjects[player], nameObj)
        end
    end
    
    if healthESP then
        local healthObj = createHealthESP(player)
        if healthObj then
            table.insert(espObjects[player], healthObj)
        end
    end
end

function updateESP()
    if not espEnabled then return end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            updatePlayerESP(player)
        end
    end
end

function startESP()
    updateESP()
    
    -- Start health bar update loop
    if espConnections.healthUpdate then
        espConnections.healthUpdate:Disconnect()
    end
    
    espConnections.healthUpdate = RunService.Heartbeat:Connect(function()
        if not espEnabled or not healthESP then return end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character:FindFirstChild("HumanoidRootPart") then
                local healthGui = player.Character.HumanoidRootPart:FindFirstChild("HealthESP")
                if healthGui then
                    local humanoid = player.Character.Humanoid
                    local healthFrame = healthGui.Frame.Frame
                    local healthText = healthGui.Frame.TextLabel
                    
                    -- Update health bar size and color
                    local healthPercent = humanoid.Health / humanoid.MaxHealth
                    healthFrame.Size = UDim2.new(healthPercent, 0, 1, 0)
                    healthFrame.BackgroundColor3 = Color3.fromHSV(healthPercent * 0.33, 1, 1)
                    
                    -- Update health text
                    healthText.Text = math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
                end
            end
        end
    end)
end

function stopESP()
    for _, connection in pairs(espConnections) do
        if connection then
            connection:Disconnect()
        end
    end
    espConnections = {}
    
    for player, objects in pairs(espObjects) do
        for _, espObject in pairs(objects) do
            if espObject then
                espObject:Destroy()
            end
        end
    end
    espObjects = {}
end

-- Event Handlers
aimbotToggle.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    if aimbotEnabled then
        aimbotToggle.Text = "Enable Aimbot: ON"
        aimbotToggle.BackgroundColor3 = Color3.fromRGB(85, 255, 85)
        startAimbot()
    else
        aimbotToggle.Text = "Enable Aimbot: OFF"
        aimbotToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
        stopAimbot()
    end
end)

autoTargetToggle.MouseButton1Click:Connect(function()
    autoTarget = not autoTarget
    if autoTarget then
        autoTargetToggle.Text = "Auto Target: ON"
        autoTargetToggle.BackgroundColor3 = Color3.fromRGB(85, 255, 85)
    else
        autoTargetToggle.Text = "Auto Target: OFF"
        autoTargetToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
    end
end)

espToggle.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    if espEnabled then
        espToggle.Text = "Enable ESP: ON"
        espToggle.BackgroundColor3 = Color3.fromRGB(85, 255, 85)
        startESP()
    else
        espToggle.Text = "Enable ESP: OFF"
        espToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
        stopESP()
    end
end)

boxESPToggle.MouseButton1Click:Connect(function()
    boxESP = not boxESP
    if boxESP then
        boxESPToggle.Text = "Box ESP: ON"
        boxESPToggle.BackgroundColor3 = Color3.fromRGB(85, 255, 85)
    else
        boxESPToggle.Text = "Box ESP: OFF"
        boxESPToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
    end
    if espEnabled then
        updateESP()
    end
end)

nameESPToggle.MouseButton1Click:Connect(function()
    nameESP = not nameESP
    if nameESP then
        nameESPToggle.Text = "Name ESP: ON"
        nameESPToggle.BackgroundColor3 = Color3.fromRGB(85, 255, 85)
    else
        nameESPToggle.Text = "Name ESP: OFF"
        nameESPToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
    end
    if espEnabled then
        updateESP()
    end
end)

healthESPToggle.MouseButton1Click:Connect(function()
    healthESP = not healthESP
    if healthESP then
        healthESPToggle.Text = "Health ESP: ON"
        healthESPToggle.BackgroundColor3 = Color3.fromRGB(85, 255, 85)
    else
        healthESPToggle.Text = "Health ESP: OFF"
        healthESPToggle.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
    end
    if espEnabled then
        updateESP()
    end
end)

-- Player management
Players.PlayerAdded:Connect(function(player)
    wait(1)
    if espEnabled then
        updatePlayerESP(player)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if currentTarget == player then
        currentTarget = nil
    end
    if espObjects[player] then
        for _, espObject in pairs(espObjects[player]) do
            if espObject then
                espObject:Destroy()
            end
        end
        espObjects[player] = nil
    end
end)

-- Right-click instant aim
Mouse.Button2Down:Connect(function()
    if aimbotEnabled then
        local target = currentTarget
        if autoTarget then
            target = getClosestPlayer()
        end
        if target then
            aimAtTarget(target)
        end
    end
end)

-- Initialize
print("Aimbot & ESP Script Loaded Successfully!")
