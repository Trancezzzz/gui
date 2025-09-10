--[[
    Executor Example - GUI designed specifically for script executors
    This example shows how to use the library in executor environments
]]

-- Load the GUI library
local GUI = require(script.Parent.Parent.src.init)

-- Create a new GUI instance
local gui = GUI.new()

-- Set dark theme (better for executors)
gui:SetTheme("Dark")

-- Create main window
local mainWindow = gui:CreateFrame({
    Size = UDim2.new(0, 500, 0, 350),
    Position = UDim2.new(0.5, -250, 0.5, -175),
    CornerRadius = 8,
    Theme = "Surface"
})

-- Create title bar
local titleBar = gui:CreateFrame({
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 0, 0),
    CornerRadius = 0,
    Theme = "Primary",
    Parent = mainWindow.Frame
})

local titleText = gui:CreateTextLabel({
    Text = "Script Executor GUI",
    Size = UDim2.new(1, -60, 1, 0),
    Position = UDim2.new(0, 10, 0, 0),
    Font = Enum.Font.SourceSansBold,
    TextSize = 14,
    TextColor3 = Color3.new(1, 1, 1),
    Parent = titleBar.Frame
})

-- Close button
local closeButton = gui:CreateButton({
    Text = "×",
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -30, 0, 0),
    Theme = "Danger",
    CornerRadius = 0,
    Parent = titleBar.Frame
})

closeButton:OnClick(function()
    gui:Destroy()
end)

-- Create tabs for different functions
local tabs = gui:CreateTabs({
    Tabs = {"Scripts", "Settings", "Console"},
    Size = UDim2.new(1, -20, 1, -50),
    Position = UDim2.new(0, 10, 0, 40),
    Parent = mainWindow.Frame
})

-- Scripts Tab
local scriptsContent = tabs:GetTabContent(1)

-- Script input area
local scriptInput = gui:CreateTextBox({
    Text = "-- Enter your script here\nprint('Hello from executor!')",
    Size = UDim2.new(1, -20, 0, 150),
    Position = UDim2.new(0, 10, 0, 10),
    Multiline = true,
    Font = Enum.Font.Code,
    TextSize = 12,
    Parent = scriptsContent
})

-- Execute button
local executeButton = gui:CreateButton({
    Text = "Execute Script",
    Size = UDim2.new(0, 120, 0, 35),
    Position = UDim2.new(0, 10, 0, 170),
    Theme = "Success",
    Parent = scriptsContent
})

executeButton:OnClick(function()
    local script = scriptInput:GetText()
    if script and script ~= "" then
        -- In a real executor, you would execute the script here
        gui:ShowNotification("Script executed!", 2, "Success")
        print("Executing script:", script)
    else
        gui:ShowNotification("Please enter a script first!", 2, "Warning")
    end
end)

-- Clear button
local clearButton = gui:CreateButton({
    Text = "Clear",
    Size = UDim2.new(0, 80, 0, 35),
    Position = UDim2.new(0, 140, 0, 170),
    Theme = "Secondary",
    Parent = scriptsContent
})

clearButton:OnClick(function()
    scriptInput:SetText("")
end)

-- Load script button
local loadButton = gui:CreateButton({
    Text = "Load Script",
    Size = UDim2.new(0, 100, 0, 35),
    Position = UDim2.new(0, 230, 0, 170),
    Theme = "Primary",
    Parent = scriptsContent
})

loadButton:OnClick(function()
    gui:ShowModal("Load Script", "Enter script URL or select from library:", {"Cancel", "Load"})
end)

-- Settings Tab
local settingsContent = tabs:GetTabContent(2)

-- Auto-inject toggle
local autoInjectToggle = gui:CreateToggle({
    Value = false,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 150, 0, 20),
    Parent = settingsContent
})

local autoInjectLabel = gui:CreateTextLabel({
    Text = "Auto-inject on game join",
    Size = UDim2.new(0, 140, 0, 25),
    Position = UDim2.new(0, 10, 0, 20),
    Parent = settingsContent
})

-- Top most toggle
local topMostToggle = gui:CreateToggle({
    Value = true,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 150, 0, 60),
    Parent = settingsContent
})

local topMostLabel = gui:CreateTextLabel({
    Text = "Keep window on top",
    Size = UDim2.new(0, 140, 0, 25),
    Position = UDim2.new(0, 10, 0, 60),
    Parent = settingsContent
})

-- Injection delay slider
local delayLabel = gui:CreateTextLabel({
    Text = "Injection delay (seconds):",
    Size = UDim2.new(0, 150, 0, 25),
    Position = UDim2.new(0, 10, 0, 100),
    Parent = settingsContent
})

local delaySlider = gui:CreateSlider({
    MinValue = 0,
    MaxValue = 10,
    Value = 2,
    Step = 0.5,
    Size = UDim2.new(0, 200, 0, 20),
    Position = UDim2.new(0, 170, 0, 105),
    Parent = settingsContent
})

-- Theme selector
local themeLabel = gui:CreateTextLabel({
    Text = "Theme:",
    Size = UDim2.new(0, 60, 0, 25),
    Position = UDim2.new(0, 10, 0, 140),
    Parent = settingsContent
})

local themeDropdown = gui:CreateDropdown({
    Options = {"Dark", "Light", "Blue"},
    DefaultText = "Dark",
    Size = UDim2.new(0, 120, 0, 35),
    Position = UDim2.new(0, 80, 0, 140),
    Parent = settingsContent
})

themeDropdown:OnSelectionChanged(function(index, value)
    gui:SetTheme(value)
    gui:ShowNotification("Theme changed to " .. value, 2, "Info")
end)

-- Console Tab
local consoleContent = tabs:GetTabContent(3)

-- Console output
local consoleOutput = gui:CreateScrollingFrame({
    Size = UDim2.new(1, -20, 1, -50),
    Position = UDim2.new(0, 10, 0, 10),
    Theme = "Background",
    Parent = consoleContent
})

-- Add some sample console messages
local messages = {
    "[INFO] Executor initialized",
    "[SUCCESS] Script loaded successfully",
    "[WARNING] Game may have anti-cheat",
    "[ERROR] Failed to hook function",
    "[INFO] Ready for script execution"
}

for i, message in ipairs(messages) do
    local messageLabel = gui:CreateTextLabel({
        Text = message,
        Size = UDim2.new(1, -10, 0, 20),
        Position = UDim2.new(0, 5, 0, (i-1) * 25),
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = consoleOutput.ScrollingFrame
    })
end

-- Clear console button
local clearConsoleButton = gui:CreateButton({
    Text = "Clear Console",
    Size = UDim2.new(0, 120, 0, 30),
    Position = UDim2.new(1, -130, 1, -35),
    Theme = "Secondary",
    Parent = consoleContent
})

clearConsoleButton:OnClick(function()
    -- Clear console messages
    for _, child in pairs(consoleOutput.ScrollingFrame:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    gui:ShowNotification("Console cleared", 1, "Info")
end)

-- Make window draggable (simplified version)
local dragging = false
local dragStart = nil
local startPos = nil

titleBar.Frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainWindow.Frame.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainWindow.Frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Build the GUI
gui:Build()

-- Show welcome notification
gui:ShowNotification("Executor GUI loaded successfully!", 3, "Success")

print("Executor GUI example loaded!")
