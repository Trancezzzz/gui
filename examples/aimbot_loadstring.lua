--[[
    Aimbot Script with ESP - Executor Ready
    
    Usage:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Trancezzzz/gui/master/examples/aimbot_loadstring.lua"))()
]]

-- Load GUI Library from GitHub with error handling
local GUI
local success, result = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/Trancezzzz/gui/refs/heads/master/src/init.lua"))()
end)

if success then
    GUI = result
else
    error("Failed to load GUI library: " .. tostring(result))
end

-- Verify GUI loaded properly
if not GUI or not GUI.new then
    error("GUI library did not load correctly - missing required functions")
end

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
local skeletonESP = false
local nameESP = false
local distanceESP = false
local healthESP = false
local espObjects = {}
local espConnections = {}
local espColors = {
    Box = Color3.fromRGB(255, 0, 0),
    Enemy = Color3.fromRGB(255, 0, 0),
    Skeleton = Color3.fromRGB(0, 255, 0),
    Name = Color3.fromRGB(255, 255, 255)
}

-- Create GUI instance
local gui = GUI.new()
gui:SetTheme("Dark")

-- Create main window
local mainWindow = gui:CreateScreenGui({
    Name = "AimbotESP",
    ResetOnSpawn = false
})

local mainFrame = gui:CreateFrame({
    Size = UDim2.new(0, 500, 0, 400),
    Position = UDim2.new(0.5, -250, 0.5, -200),
    CornerRadius = 12,
    Theme = "Surface",
    Parent = mainWindow
})

-- Create tabs
local tabs = gui:CreateTabs({
    Tabs = {"Aimbot", "Settings", "ESP", "Players"},
    Size = UDim2.new(1, -20, 1, -20),
    Position = UDim2.new(0, 10, 0, 10),
    Parent = mainFrame.Frame
})

-- Aimbot Tab Content
local aimbotContent = tabs:GetTabContent(1)

local aimbotToggle = gui:CreateToggle({
    Text = "Enable Aimbot",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 10),
    Parent = aimbotContent
})

local targetDropdown = gui:CreateDropdown({
    Text = "Target Player",
    Options = {"None"},
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 50),
    Parent = aimbotContent
})

local bodyPartDropdown = gui:CreateDropdown({
    Text = "Target Body Part",
    Options = {"Head", "UpperTorso", "LowerTorso", "HumanoidRootPart"},
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 90),
    Parent = aimbotContent
})

local aimButton = gui:CreateButton({
    Text = "Aim at Target",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 130),
    Parent = aimbotContent
})

-- Settings Tab Content
local settingsContent = tabs:GetTabContent(2)

local smoothingSlider = gui:CreateSlider({
    Text = "Smoothing",
    Min = 0.01,
    Max = 1,
    Value = 0.1,
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 10),
    Parent = settingsContent
})

local fovSlider = gui:CreateSlider({
    Text = "FOV",
    Min = 10,
    Max = 360,
    Value = 100,
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 50),
    Parent = settingsContent
})

local autoTargetToggle = gui:CreateToggle({
    Text = "Auto Target Closest",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 90),
    Parent = settingsContent
})

-- ESP Tab Content
local espContent = tabs:GetTabContent(3)

local espToggle = gui:CreateToggle({
    Text = "Enable ESP",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 10),
    Parent = espContent
})

local boxESPToggle = gui:CreateToggle({
    Text = "Box ESP",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 50),
    Parent = espContent
})

local chamsESPToggle = gui:CreateToggle({
    Text = "Chams ESP",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 90),
    Parent = espContent
})

local skeletonESPToggle = gui:CreateToggle({
    Text = "Skeleton ESP",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 10, 0, 130),
    Parent = espContent
})

local nameESPToggle = gui:CreateToggle({
    Text = "Name ESP",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 220, 0, 10),
    Parent = espContent
})

local distanceESPToggle = gui:CreateToggle({
    Text = "Distance ESP",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 220, 0, 50),
    Parent = espContent
})

local healthESPToggle = gui:CreateToggle({
    Text = "Health Bar ESP",
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 220, 0, 90),
    Parent = espContent
})

local espColorPicker = gui:CreateColorPicker({
    Text = "ESP Color",
    Color = Color3.fromRGB(255, 0, 0),
    Size = UDim2.new(0, 200, 0, 30),
    Position = UDim2.new(0, 220, 0, 130),
    Parent = espContent
})

-- Players Tab Content
local playersContent = tabs:GetTabContent(4)

local playersList = gui:CreateScrollingFrame({
    Size = UDim2.new(1, -20, 1, -20),
    Position = UDim2.new(0, 10, 0, 10),
    Parent = playersContent
})

-- Helper Functions
function updatePlayerList()
    local players = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(players, player.Name)
        end
    end
    return #players > 0 and players or {"No players available"}
end

function getPlayerByName(name)
    for _, player in pairs(Players:GetPlayers()) do
        if player.Name == name then
            return player
        end
    end
    return nil
end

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
    boxFrame.BorderColor3 = espColors.Box
    boxFrame.Parent = billboardGui
    
    return billboardGui
end

function createChamsESP(player)
    if not player.Character then return end
    
    local character = player.Character
    local chamsObjects = {}
    
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            local highlight = Instance.new("Highlight")
            highlight.Name = "ChamsESP"
            highlight.Adornee = part
            highlight.FillColor = espColors.Enemy
            highlight.FillTransparency = 0.5
            highlight.OutlineColor = espColors.Enemy
            highlight.OutlineTransparency = 0
            highlight.Parent = part
            
            table.insert(chamsObjects, highlight)
        end
    end
    
    return chamsObjects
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
    nameLabel.TextColor3 = espColors.Name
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
    healthFrame.BackgroundColor3 = Color3.fromHSV(humanoid.Health / humanoid.MaxHealth * 0.33, 1, 1) -- Green to red gradient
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
    
    -- Store references for updating
    billboardGui:SetAttribute("HealthFrame", healthFrame)
    billboardGui:SetAttribute("HealthText", healthText)
    billboardGui:SetAttribute("Humanoid", humanoid)
    
    return billboardGui
end

function updatePlayerESP(player)
    if not espEnabled or player == LocalPlayer then return end
    
    -- Clean up existing ESP
    if espObjects[player] then
        for _, espObject in pairs(espObjects[player]) do
            if typeof(espObject) == "Instance" then
                espObject:Destroy()
            elseif typeof(espObject) == "table" then
                for _, obj in pairs(espObject) do
                    if typeof(obj) == "Instance" then
                        obj:Destroy()
                    end
                end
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
    
    if chamsESP then
        local chamsObjs = createChamsESP(player)
        if chamsObjs then
            table.insert(espObjects[player], chamsObjs)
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
            if typeof(espObject) == "Instance" then
                espObject:Destroy()
            elseif typeof(espObject) == "table" then
                for _, obj in pairs(espObject) do
                    if typeof(obj) == "Instance" then
                        obj:Destroy()
                    end
                end
            end
        end
    end
    espObjects = {}
end

-- Event Handlers
aimbotToggle.OnToggle:Connect(function(enabled)
    aimbotEnabled = enabled
    if enabled then
        startAimbot()
        gui:CreateNotification({
            Title = "Aimbot",
            Text = "Aimbot enabled",
            Duration = 2
        })
    else
        stopAimbot()
        gui:CreateNotification({
            Title = "Aimbot",
            Text = "Aimbot disabled",
            Duration = 2
        })
    end
end)

targetDropdown.OnOptionSelected:Connect(function(option)
    if option == "None" or option == "No players available" then
        currentTarget = nil
    else
        currentTarget = getPlayerByName(option)
    end
end)

bodyPartDropdown.OnOptionSelected:Connect(function(option)
    targetBodyPart = option
end)

aimButton.OnClick:Connect(function()
    local target = currentTarget
    if autoTarget then
        target = getClosestPlayer()
    end
    
    if target then
        aimAtTarget(target)
    else
        gui:CreateNotification({
            Title = "Aimbot",
            Text = "No target selected",
            Duration = 2
        })
    end
end)

smoothingSlider.OnValueChanged:Connect(function(value)
    smoothing = value
end)

fovSlider.OnValueChanged:Connect(function(value)
    fov = value
end)

autoTargetToggle.OnToggle:Connect(function(enabled)
    autoTarget = enabled
end)

-- ESP Event Handlers
espToggle.OnToggle:Connect(function(enabled)
    espEnabled = enabled
    if enabled then
        startESP()
        gui:CreateNotification({
            Title = "ESP",
            Text = "ESP enabled",
            Duration = 2
        })
    else
        stopESP()
        gui:CreateNotification({
            Title = "ESP",
            Text = "ESP disabled",
            Duration = 2
        })
    end
end)

boxESPToggle.OnToggle:Connect(function(enabled)
    boxESP = enabled
    if espEnabled then
        updateESP()
    end
end)

chamsESPToggle.OnToggle:Connect(function(enabled)
    chamsESP = enabled
    if espEnabled then
        updateESP()
    end
end)

nameESPToggle.OnToggle:Connect(function(enabled)
    nameESP = enabled
    if espEnabled then
        updateESP()
    end
end)

healthESPToggle.OnToggle:Connect(function(enabled)
    healthESP = enabled
    if espEnabled then
        updateESP()
    end
end)

espColorPicker.OnColorChanged:Connect(function(color)
    espColors.Box = color
    espColors.Enemy = color
    espColors.Name = color
    if espEnabled then
        updateESP()
    end
end)

-- Player management
Players.PlayerAdded:Connect(function(player)
    wait(1)
    targetDropdown:SetOptions(updatePlayerList())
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
            if typeof(espObject) == "Instance" then
                espObject:Destroy()
            elseif typeof(espObject) == "table" then
                for _, obj in pairs(espObject) do
                    if typeof(obj) == "Instance" then
                        obj:Destroy()
                    end
                end
            end
        end
        espObjects[player] = nil
    end
    targetDropdown:SetOptions(updatePlayerList())
end)

-- Initialize
targetDropdown:SetOptions(updatePlayerList())
bodyPartDropdown:SetValue("Head")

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

gui:CreateNotification({
    Title = "Aimbot & ESP",
    Text = "Script loaded successfully!",
    Duration = 3
})
