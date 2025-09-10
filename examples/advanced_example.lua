--[[
    Advanced Example - Complex GUI with tabs, dropdowns, and sliders
    This example demonstrates advanced components and features
]]

-- Load the GUI library
local GUI = require(script.Parent.Parent.src.init)

-- Create a new GUI instance
local gui = GUI.new()

-- Set theme
gui:SetTheme("Dark")

-- Create main container
local mainFrame = gui:CreateFrame({
    Size = UDim2.new(0, 600, 0, 450),
    Position = UDim2.new(0.5, -300, 0.5, -225),
    CornerRadius = 12,
    Theme = "Surface"
})

-- Create tabs
local tabs = gui:CreateTabs({
    Tabs = {"Settings", "Controls", "About"},
    Size = UDim2.new(1, -20, 1, -20),
    Position = UDim2.new(0, 10, 0, 10),
    Parent = mainFrame.Frame
})

-- Settings Tab Content
local settingsContent = tabs:GetTabContent(1)

-- Theme selector
local themeLabel = gui:CreateTextLabel({
    Text = "Theme:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 0, 0, 10),
    Parent = settingsContent
})

local themeDropdown = gui:CreateDropdown({
    Options = {"Light", "Dark", "Blue", "Green"},
    DefaultText = "Select theme...",
    Size = UDim2.new(0, 200, 0, 35),
    Position = UDim2.new(0, 110, 0, 10),
    Parent = settingsContent
})

themeDropdown:OnSelectionChanged(function(index, value)
    gui:SetTheme(value)
    gui:ShowNotification("Theme changed to " .. value, 2, "Info")
end)

-- Volume slider
local volumeLabel = gui:CreateTextLabel({
    Text = "Volume:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 0, 0, 60),
    Parent = settingsContent
})

local volumeSlider = gui:CreateSlider({
    MinValue = 0,
    MaxValue = 100,
    Value = 50,
    Size = UDim2.new(0, 200, 0, 20),
    Position = UDim2.new(0, 110, 0, 65),
    Parent = settingsContent
})

volumeSlider:OnValueChanged(function(value)
    print("Volume set to:", value)
end)

-- Quality dropdown
local qualityLabel = gui:CreateTextLabel({
    Text = "Quality:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 0, 0, 110),
    Parent = settingsContent
})

local qualityDropdown = gui:CreateDropdown({
    Options = {"Low", "Medium", "High", "Ultra"},
    DefaultText = "Medium",
    Size = UDim2.new(0, 200, 0, 35),
    Position = UDim2.new(0, 110, 0, 110),
    Searchable = true,
    Parent = settingsContent
})

-- Auto-save toggle
local autoSaveToggle = gui:CreateToggle({
    Value = true,
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 110, 0, 160),
    Parent = settingsContent
})

local autoSaveLabel = gui:CreateTextLabel({
    Text = "Auto-save",
    Size = UDim2.new(0, 100, 0, 25),
    Position = UDim2.new(0, 0, 0, 160),
    Parent = settingsContent
})

-- Progress bar
local progressLabel = gui:CreateTextLabel({
    Text = "Loading Progress:",
    Size = UDim2.new(0, 150, 0, 30),
    Position = UDim2.new(0, 0, 0, 200),
    Parent = settingsContent
})

local progressBar = gui:CreateProgressBar({
    Value = 75,
    MaxValue = 100,
    Size = UDim2.new(0, 200, 0, 20),
    Position = UDim2.new(0, 110, 0, 205),
    Parent = settingsContent
})

-- Controls Tab Content
local controlsContent = tabs:GetTabContent(2)

-- Color picker
local colorLabel = gui:CreateTextLabel({
    Text = "UI Color:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 0, 0, 10),
    Parent = controlsContent
})

local colorPicker = gui:CreateColorPicker({
    Color = Color3.fromRGB(52, 152, 219),
    Size = UDim2.new(0, 200, 0, 150),
    Position = UDim2.new(0, 110, 0, 10),
    Parent = controlsContent
})

colorPicker:OnColorChanged(function(color)
    print("Color changed to:", color)
end)

-- Sensitivity slider
local sensitivityLabel = gui:CreateTextLabel({
    Text = "Sensitivity:",
    Size = UDim2.new(0, 100, 0, 30),
    Position = UDim2.new(0, 0, 0, 180),
    Parent = controlsContent
})

local sensitivitySlider = gui:CreateSlider({
    MinValue = 0.1,
    MaxValue = 5.0,
    Value = 1.0,
    Step = 0.1,
    Size = UDim2.new(0, 200, 0, 20),
    Position = UDim2.new(0, 110, 0, 185),
    Parent = controlsContent
})

-- About Tab Content
local aboutContent = tabs:GetTabContent(3)

local aboutText = gui:CreateTextLabel({
    Text = "Roblox GUI Library v1.0.0\n\nA comprehensive GUI library for creating modern interfaces in Roblox.\n\nFeatures:\n• Modern components\n• Theme system\n• Smooth animations\n• Executor compatibility\n\nCreated for the Roblox community.",
    Size = UDim2.new(1, -20, 1, -60),
    Position = UDim2.new(0, 10, 0, 10),
    TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top,
    Parent = aboutContent
})

local githubButton = gui:CreateButton({
    Text = "View on GitHub",
    Size = UDim2.new(0, 150, 0, 35),
    Position = UDim2.new(0.5, -75, 1, -45),
    Theme = "Primary",
    Parent = aboutContent
})

githubButton:OnClick(function()
    gui:ShowNotification("GitHub link would open here!", 3, "Info")
end)

-- Tab change handler
tabs:OnTabChanged(function(index, tabName)
    gui:ShowNotification("Switched to " .. tabName .. " tab", 1, "Info")
end)

-- Build the GUI
gui:Build()

print("Advanced GUI example loaded!")
