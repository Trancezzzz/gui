--[[
    Aimbot Example - Advanced aimbot with ESP functionality
    This example demonstrates aimbot features with visual ESP enhancements
    
    Usage for executors:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Trancezzzz/gui/master/examples/aimbot_example.lua"))()
]]

-- Load the GUI library (for executor compatibility)
local GUI
if script and script.Parent then
    -- Running from Roblox Studio
    GUI = require(script.Parent.Parent.src.init)
else
    -- Running from executor - load from GitHub
    GUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Trancezzzz/gui/master/src/init.lua"))()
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
local gui = GUI.new()
local currentTarget = nil
local aimbotEnabled = false
local smoothing = 0.1
local fovRadius = 100
local targetPart = "Head" -- Head, HumanoidRootPart, etc.
local connection = nil

-- ESP Variables
local espEnabled = false
local boxESP = false
local chamsESP = false
local skeletonESP = false
local nameESP = false
local distanceESP = false
local espConnections = {}
local espObjects = {}
local espColors = {
    Enemy = Color3.fromRGB(255, 0, 0),
    Friendly = Color3.fromRGB(0, 255, 0),
    Box = Color3.fromRGB(255, 255, 255),
    Skeleton = Color3.fromRGB(255, 255, 0),
    Name = Color3.fromRGB(255, 255, 255)
}

-- Set theme
gui:SetTheme("Dark")

-- Create main window
local mainWindow = gui:CreateFrame({
    Size = UDim2.new(0, 450, 0, 400),
    Position = UDim2.new(0.5, -225, 0.5, -200),
    CornerRadius = 10,
    Theme = "Surface"
})

-- Create title bar
local titleBar = gui:CreateFrame({
    Size = UDim2.new(1, 0, 0, 35),
    Position = UDim2.new(0, 0, 0, 0),
    CornerRadius = 0,
    Theme = "Primary",
    Parent = mainWindow.Frame
})

local titleText = gui:CreateTextLabel({
    Text = "Aimbot Control Panel",
    Size = UDim2.new(1, -40, 1, 0),
    Position = UDim2.new(0, 10, 0, 0),
    Font = Enum.Font.SourceSansBold,
    TextSize = 16,
    TextColor3 = Color3.new(1, 1, 1),
    Parent = titleBar.Frame
})

-- Close button
local closeButton = gui:CreateButton({
    Text = "×",
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -35, 0, 2.5),
    Theme = "Danger",
    CornerRadius = 4,
    Parent = titleBar.Frame
})

closeButton:OnClick(function()
    if connection then
        connection:Disconnect()
    end
    gui:Destroy()
end)

-- Create tabs
local tabs = gui:CreateTabs({
    Tabs = {"Aimbot", "ESP", "Settings", "Players"},
    Size = UDim2.new(1, -20, 1, -55),
    Position = UDim2.new(0, 10, 0, 45),
    Parent = mainWindow.Frame
})

-- Aimbot Tab Content
local aimbotContent = tabs:GetTabContent(1)

-- Enable/Disable Toggle
local enableToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 150, 0, 20),
    Parent = aimbotContent
})

local enableLabel = gui:CreateTextLabel({
    Text = "Enable Aimbot",
    Size = UDim2.new(0, 130, 0, 25),
    Position = UDim2.new(0, 10, 0, 20),
    Parent = aimbotContent
})

enableToggle:OnToggled(function(value)
    aimbotEnabled = value
    if value then
        startAimbot()
        gui:ShowNotification("Aimbot enabled", 2, "Success")
    else
        stopAimbot()
        gui:ShowNotification("Aimbot disabled", 2, "Info")
    end
end)

-- Target Selection Dropdown
local targetLabel = gui:CreateTextLabel({
    Text = "Target Player:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 10, 0, 60),
    Parent = aimbotContent
})

local playerOptions = {}
local function updatePlayerList()
    playerOptions = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(playerOptions, player.Name)
        end
    end
    return playerOptions
end

local targetDropdown = gui:CreateDropdown({
    Options = updatePlayerList(),
    DefaultText = "Select target...",
    Size = UDim2.new(0, 200, 0, 35),
    Position = UDim2.new(0, 120, 0, 60),
    Searchable = true,
    Parent = aimbotContent
})

targetDropdown:OnSelectionChanged(function(index, playerName)
    local targetPlayer = Players:FindFirstChild(playerName)
    if targetPlayer and targetPlayer.Character then
        currentTarget = targetPlayer
        gui:ShowNotification("Target set to " .. playerName, 2, "Info")
    end
end)

-- Refresh players button
local refreshButton = gui:CreateButton({
    Text = "Refresh",
    Size = UDim2.new(0, 80, 0, 35),
    Position = UDim2.new(0, 330, 0, 60),
    Theme = "Secondary",
    Parent = aimbotContent
})

refreshButton:OnClick(function()
    targetDropdown:SetOptions(updatePlayerList())
    gui:ShowNotification("Player list refreshed", 1, "Info")
end)

-- Target Part Selection
local partLabel = gui:CreateTextLabel({
    Text = "Target Part:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 10, 0, 110),
    Parent = aimbotContent
})

local partDropdown = gui:CreateDropdown({
    Options = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"},
    DefaultText = "Head",
    Size = UDim2.new(0, 150, 0, 35),
    Position = UDim2.new(0, 120, 0, 110),
    Parent = aimbotContent
})

partDropdown:OnSelectionChanged(function(index, partName)
    targetPart = partName
    gui:ShowNotification("Target part set to " .. partName, 2, "Info")
end)

-- Manual Aim Button
local aimButton = gui:CreateButton({
    Text = "Aim at Target",
    Size = UDim2.new(0, 120, 0, 40),
    Position = UDim2.new(0, 10, 0, 160),
    Theme = "Primary",
    Parent = aimbotContent
})

aimButton:OnClick(function()
    if currentTarget then
        aimAtTarget(currentTarget, true)
    else
        gui:ShowNotification("No target selected!", 2, "Warning")
    end
end)

-- ESP Tab Content
local espContent = tabs:GetTabContent(2)

-- ESP Master Toggle
local espMasterToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 120, 0, 20),
    Parent = espContent
})

local espMasterLabel = gui:CreateTextLabel({
    Text = "Enable ESP",
    Size = UDim2.new(0, 110, 0, 25),
    Position = UDim2.new(0, 10, 0, 20),
    Parent = espContent
})

espMasterToggle:OnToggled(function(value)
    espEnabled = value
    if value then
        startESP()
        gui:ShowNotification("ESP enabled", 2, "Success")
    else
        stopESP()
        gui:ShowNotification("ESP disabled", 2, "Info")
    end
end)

-- Box ESP Toggle
local boxToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 120, 0, 60),
    Parent = espContent
})

local boxLabel = gui:CreateTextLabel({
    Text = "Box ESP",
    Size = UDim2.new(0, 110, 0, 25),
    Position = UDim2.new(0, 10, 0, 60),
    Parent = espContent
})

boxToggle:OnToggled(function(value)
    boxESP = value
    updateESP()
end)

-- Chams ESP Toggle
local chamsToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 120, 0, 100),
    Parent = espContent
})

local chamsLabel = gui:CreateTextLabel({
    Text = "Chams ESP",
    Size = UDim2.new(0, 110, 0, 25),
    Position = UDim2.new(0, 10, 0, 100),
    Parent = espContent
})

chamsToggle:OnToggled(function(value)
    chamsESP = value
    updateESP()
end)

-- Skeleton ESP Toggle
local skeletonToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 120, 0, 140),
    Parent = espContent
})

local skeletonLabel = gui:CreateTextLabel({
    Text = "Skeleton ESP",
    Size = UDim2.new(0, 110, 0, 25),
    Position = UDim2.new(0, 10, 0, 140),
    Parent = espContent
})

skeletonToggle:OnToggled(function(value)
    skeletonESP = value
    updateESP()
end)

-- Name ESP Toggle
local nameToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 300, 0, 60),
    Parent = espContent
})

local nameESPLabel = gui:CreateTextLabel({
    Text = "Name ESP",
    Size = UDim2.new(0, 110, 0, 25),
    Position = UDim2.new(0, 190, 0, 60),
    Parent = espContent
})

nameToggle:OnToggled(function(value)
    nameESP = value
    updateESP()
end)

-- Distance ESP Toggle
local distanceToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 300, 0, 100),
    Parent = espContent
})

local distanceESPLabel = gui:CreateTextLabel({
    Text = "Distance ESP",
    Size = UDim2.new(0, 110, 0, 25),
    Position = UDim2.new(0, 190, 0, 100),
    Parent = espContent
})

distanceToggle:OnToggled(function(value)
    distanceESP = value
    updateESP()
end)

-- ESP Color Picker
local colorLabel = gui:CreateTextLabel({
    Text = "ESP Color:",
    Size = UDim2.new(0, 80, 0, 25),
    Position = UDim2.new(0, 10, 0, 180),
    Parent = espContent
})

local espColorPicker = gui:CreateColorPicker({
    Color = espColors.Enemy,
    Size = UDim2.new(0, 150, 0, 80),
    Position = UDim2.new(0, 100, 0, 180),
    Parent = espContent
})

espColorPicker:OnColorChanged(function(color)
    espColors.Enemy = color
    espColors.Box = color
    updateESP()
end)

-- Settings Tab Content
local settingsContent = tabs:GetTabContent(3)

-- Smoothing Slider
local smoothLabel = gui:CreateTextLabel({
    Text = "Smoothing:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 10, 0, 20),
    Parent = settingsContent
})

local smoothSlider = gui:CreateSlider({
    MinValue = 0.01,
    MaxValue = 1.0,
    Value = smoothing,
    Step = 0.01,
    Size = UDim2.new(0, 200, 0, 20),
    Position = UDim2.new(0, 120, 0, 25),
    Parent = settingsContent
})

smoothSlider:OnValueChanged(function(value)
    smoothing = value
end)

-- FOV Radius Slider
local fovLabel = gui:CreateTextLabel({
    Text = "FOV Radius:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 10, 0, 70),
    Parent = settingsContent
})

local fovSlider = gui:CreateSlider({
    MinValue = 50,
    MaxValue = 500,
    Value = fovRadius,
    Step = 10,
    Size = UDim2.new(0, 200, 0, 20),
    Position = UDim2.new(0, 120, 0, 75),
    Parent = settingsContent
})

fovSlider:OnValueChanged(function(value)
    fovRadius = value
end)

-- Auto-target toggle
local autoTargetToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 120, 0, 120),
    Parent = settingsContent
})

local autoTargetLabel = gui:CreateTextLabel({
    Text = "Auto-target closest",
    Size = UDim2.new(0, 110, 0, 25),
    Position = UDim2.new(0, 10, 0, 120),
    Parent = settingsContent
})

-- Players Tab Content
local playersContent = tabs:GetTabContent(4)

-- Create scrolling frame for player list
local playersList = gui:CreateScrollingFrame({
    Size = UDim2.new(1, -20, 1, -20),
    Position = UDim2.new(0, 10, 0, 10),
    Parent = playersContent
})

-- Function to update player list in players tab
local function updatePlayersTab()
    -- Clear existing players
    for _, child in pairs(playersList.ScrollingFrame:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    
    local yPos = 0
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local playerFrame = gui:CreateFrame({
                Size = UDim2.new(1, -10, 0, 40),
                Position = UDim2.new(0, 5, 0, yPos),
                Theme = "Surface",
                Parent = playersList.ScrollingFrame
            })
            
            local playerName = gui:CreateTextLabel({
                Text = player.Name,
                Size = UDim2.new(0, 150, 1, 0),
                Position = UDim2.new(0, 10, 0, 0),
                Parent = playerFrame.Frame
            })
            
            local selectButton = gui:CreateButton({
                Text = "Select",
                Size = UDim2.new(0, 60, 0, 30),
                Position = UDim2.new(1, -70, 0, 5),
                Theme = "Primary",
                Parent = playerFrame.Frame
            })
            
            selectButton:OnClick(function()
                currentTarget = player
                gui:ShowNotification("Target set to " .. player.Name, 2, "Success")
            end)
            
            yPos = yPos + 45
        end
    end
end

-- Aimbot Functions
function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local character = player.Character
            local humanoidRootPart = character.HumanoidRootPart
            
            local screenPoint, onScreen = Camera:WorldToScreenPoint(humanoidRootPart.Position)
            if onScreen then
                local mousePos = UserInputService:GetMouseLocation()
                local distance = (Vector2.new(screenPoint.X, screenPoint.Y) - mousePos).Magnitude
                
                if distance < fovRadius and distance < shortestDistance then
                    shortestDistance = distance
                    closestPlayer = player
                end
            end
        end
    end
    
    return closestPlayer
end

function aimAtTarget(target, smooth)
    if not target or not target.Character then return end
    
    local character = target.Character
    local targetBodyPart = character:FindFirstChild(targetPart)
    
    if not targetBodyPart then return end
    
    local targetPosition = targetBodyPart.Position
    local cameraPosition = Camera.CFrame.Position
    local direction = (targetPosition - cameraPosition).Unit
    local newCFrame = CFrame.lookAt(cameraPosition, targetPosition)
    
    if smooth then
        -- Smooth camera movement
        local currentCFrame = Camera.CFrame
        local lerpedCFrame = currentCFrame:Lerp(newCFrame, smoothing)
        Camera.CFrame = lerpedCFrame
    else
        -- Instant snap
        Camera.CFrame = newCFrame
    end
end

function startAimbot()
    if connection then
        connection:Disconnect()
    end
    
    connection = RunService.Heartbeat:Connect(function()
        if aimbotEnabled then
            local target = currentTarget
            
            -- Auto-target closest player if enabled
            if autoTargetToggle:GetValue() then
                target = getClosestPlayer()
            end
            
            if target then
                aimAtTarget(target, true)
            end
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
    
    -- Create BillboardGui for the box
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "BoxESP"
    billboardGui.Adornee = rootPart
    billboardGui.Size = UDim2.new(4, 0, 6, 0)
    billboardGui.StudsOffset = Vector3.new(0, 0, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = rootPart
    
    -- Create the box frame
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

function createSkeletonESP(player)
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then return end
    
    local character = player.Character
    local humanoid = character.Humanoid
    local rootPart = character.HumanoidRootPart
    
    if not rootPart then return end
    
    local skeletonObjects = {}
    
    -- Define skeleton connections
    local connections = {
        {"Head", "UpperTorso"},
        {"UpperTorso", "LowerTorso"},
        {"UpperTorso", "LeftUpperArm"},
        {"UpperTorso", "RightUpperArm"},
        {"LeftUpperArm", "LeftLowerArm"},
        {"RightUpperArm", "RightLowerArm"},
        {"LeftLowerArm", "LeftHand"},
        {"RightLowerArm", "RightHand"},
        {"LowerTorso", "LeftUpperLeg"},
        {"LowerTorso", "RightUpperLeg"},
        {"LeftUpperLeg", "LeftLowerLeg"},
        {"RightUpperLeg", "RightLowerLeg"},
        {"LeftLowerLeg", "LeftFoot"},
        {"RightLowerLeg", "RightFoot"}
    }
    
    -- Create lines between body parts
    for _, connection in pairs(connections) do
        local part1 = character:FindFirstChild(connection[1])
        local part2 = character:FindFirstChild(connection[2])
        
        if part1 and part2 then
            local attachment1 = Instance.new("Attachment")
            attachment1.Parent = part1
            
            local attachment2 = Instance.new("Attachment")
            attachment2.Parent = part2
            
            local beam = Instance.new("Beam")
            beam.Name = "SkeletonESP"
            beam.Attachment0 = attachment1
            beam.Attachment1 = attachment2
            beam.Color = ColorSequence.new(espColors.Skeleton)
            beam.Width0 = 0.1
            beam.Width1 = 0.1
            beam.Transparency = NumberSequence.new(0)
            beam.Parent = part1
            
            table.insert(skeletonObjects, {beam, attachment1, attachment2})
        end
    end
    
    return skeletonObjects
end

function createNameESP(player)
    if not player.Character or not player.Character:FindFirstChild("Head") then return end
    
    local head = player.Character.Head
    
    -- Create BillboardGui for the name
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "NameESP"
    billboardGui.Adornee = head
    billboardGui.Size = UDim2.new(0, 200, 0, 30)
    billboardGui.StudsOffset = Vector3.new(0, 2, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = head
    
    -- Create the name label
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

function createDistanceESP(player)
    if not player.Character or not player.Character:FindFirstChild("Head") then return end
    
    local head = player.Character.Head
    
    -- Create BillboardGui for the distance
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "DistanceESP"
    billboardGui.Adornee = head
    billboardGui.Size = UDim2.new(0, 100, 0, 20)
    billboardGui.StudsOffset = Vector3.new(0, -2, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = head
    
    -- Create the distance label
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Size = UDim2.new(1, 0, 1, 0)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.Text = "0m"
    distanceLabel.TextColor3 = espColors.Name
    distanceLabel.TextScaled = true
    distanceLabel.Font = Enum.Font.SourceSans
    distanceLabel.TextStrokeTransparency = 0
    distanceLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
    distanceLabel.Parent = billboardGui
    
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
                    elseif typeof(obj) == "table" then
                        for _, subObj in pairs(obj) do
                            if typeof(subObj) == "Instance" then
                                subObj:Destroy()
                            end
                        end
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
    
    if skeletonESP then
        local skeletonObjs = createSkeletonESP(player)
        if skeletonObjs then
            table.insert(espObjects[player], skeletonObjs)
        end
    end
    
    if nameESP then
        local nameObj = createNameESP(player)
        if nameObj then
            table.insert(espObjects[player], nameObj)
        end
    end
    
    if distanceESP then
        local distanceObj = createDistanceESP(player)
        if distanceObj then
            table.insert(espObjects[player], distanceObj)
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
    -- Create ESP for all current players
    updateESP()
    
    -- Update distance ESP continuously
    if espConnections.distanceUpdate then
        espConnections.distanceUpdate:Disconnect()
    end
    
    espConnections.distanceUpdate = RunService.Heartbeat:Connect(function()
        if not espEnabled or not distanceESP then return end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local distanceGui = player.Character.Head:FindFirstChild("DistanceESP")
                if distanceGui then
                    local distance = (player.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    distanceGui.TextLabel.Text = math.floor(distance) .. "m"
                end
            end
        end
    end)
end

function stopESP()
    -- Disconnect all ESP connections
    for _, connection in pairs(espConnections) do
        if connection then
            connection:Disconnect()
        end
    end
    espConnections = {}
    
    -- Clean up all ESP objects
    for player, objects in pairs(espObjects) do
        for _, espObject in pairs(objects) do
            if typeof(espObject) == "Instance" then
                espObject:Destroy()
            elseif typeof(espObject) == "table" then
                for _, obj in pairs(espObject) do
                    if typeof(obj) == "Instance" then
                        obj:Destroy()
                    elseif typeof(obj) == "table" then
                        for _, subObj in pairs(obj) do
                            if typeof(subObj) == "Instance" then
                                subObj:Destroy()
                            end
                        end
                    end
                end
            end
        end
    end
    espObjects = {}
end

-- Update player lists periodically
spawn(function()
    while true do
        wait(2)
        if tabs:GetActiveTab() == 4 then -- Players tab
            updatePlayersTab()
        end
    end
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

skeletonESPToggle.OnToggle:Connect(function(enabled)
    skeletonESP = enabled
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

distanceESPToggle.OnToggle:Connect(function(enabled)
    distanceESP = enabled
    if espEnabled then
        updateESP()
    end
end)

espColorPicker.OnColorChanged:Connect(function(color)
    espColors.Box = color
    espColors.Enemy = color
    espColors.Skeleton = color
    espColors.Name = color
    if espEnabled then
        updateESP()
    end
end)

-- Handle player joining/leaving for ESP
Players.PlayerAdded:Connect(function(player)
    wait(1) -- Wait for character to load
    targetDropdown:SetOptions(updatePlayerList())
    if espEnabled then
        updatePlayerESP(player)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    -- Clean up ESP objects for leaving player
    if espObjects[player] then
        for _, espObject in pairs(espObjects[player]) do
            if typeof(espObject) == "Instance" then
                espObject:Destroy()
            elseif typeof(espObject) == "table" then
                for _, obj in pairs(espObject) do
                    if typeof(obj) == "Instance" then
                        obj:Destroy()
                    elseif typeof(obj) == "table" then
                        for _, subObj in pairs(obj) do
                            if typeof(subObj) == "Instance" then
                                subObj:Destroy()
                            end
                        end
                    end
                end
            end
        end
        espObjects[player] = nil
    end
    targetDropdown:SetOptions(updatePlayerList())
end)

-- Handle character respawning for ESP
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        wait(0.5) -- Wait for character to fully load
        if espEnabled then
            updatePlayerESP(player)
        end
    end)
end)

-- Handle existing players' character respawning
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            wait(0.5)
            if espEnabled then
                updatePlayerESP(player)
            end
        end)
    end
end

Players.PlayerRemoving:Connect(function(player)
    if currentTarget == player then
        currentTarget = nil
        gui:ShowNotification("Target left the game", 2, "Warning")
    end
    targetDropdown:SetOptions(updatePlayerList())
end)

-- Keybind for quick toggle (Right Click)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.UserInputType == Enum.UserInputType.MouseButton2 then -- Right click
        if aimbotEnabled and currentTarget then
            aimAtTarget(currentTarget, false) -- Instant snap
        end
    end
end)

-- Build the GUI
gui:Build()

-- Initial setup
updatePlayerList()
updatePlayersTab()

gui:ShowNotification("Aimbot loaded! Right-click for instant aim.", 4, "Info")

print("Aimbot script loaded successfully!")
