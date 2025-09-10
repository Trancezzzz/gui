--[[
    Basic Example - Simple GUI with buttons and text
    This example shows how to create a basic interface with the GUI library
]]

-- Load the GUI library
local GUI = require(script.Parent.Parent.src.init)

-- Create a new GUI instance
local gui = GUI.new()

-- Set theme (optional)
gui:SetTheme("Dark")

-- Create a main frame
local mainFrame = gui:CreateFrame({
    Size = UDim2.new(0, 400, 0, 300),
    Position = UDim2.new(0.5, -200, 0.5, -150),
    CornerRadius = 10,
    Theme = "Surface"
})

-- Create a title
local title = gui:CreateTextLabel({
    Text = "Basic GUI Example",
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.new(0, 10, 0, 10),
    Font = Enum.Font.SourceSansBold,
    TextSize = 18,
    Parent = mainFrame.Frame
})

-- Create a button
local button1 = gui:CreateButton({
    Text = "Click Me!",
    Size = UDim2.new(0, 150, 0, 40),
    Position = UDim2.new(0, 20, 0, 60),
    Theme = "Primary",
    Parent = mainFrame.Frame
})

-- Add click event to button
button1:OnClick(function()
    print("Button 1 clicked!")
    gui:ShowNotification("Button clicked!", 2, "Success")
end)

-- Create another button
local button2 = gui:CreateButton({
    Text = "Danger Button",
    Size = UDim2.new(0, 150, 0, 40),
    Position = UDim2.new(0, 190, 0, 60),
    Theme = "Danger",
    Parent = mainFrame.Frame
})

button2:OnClick(function()
    gui:ShowModal("Warning", "Are you sure you want to continue?", {"Cancel", "Continue"})
end)

-- Create a text input
local textBox = gui:CreateTextBox({
    PlaceholderText = "Enter your name...",
    Size = UDim2.new(1, -40, 0, 35),
    Position = UDim2.new(0, 20, 0, 120),
    Parent = mainFrame.Frame
})

-- Create a submit button
local submitButton = gui:CreateButton({
    Text = "Submit",
    Size = UDim2.new(0, 100, 0, 35),
    Position = UDim2.new(1, -120, 0, 170),
    Theme = "Success",
    Parent = mainFrame.Frame
})

submitButton:OnClick(function()
    local name = textBox:GetText()
    if name ~= "" then
        gui:ShowNotification("Hello, " .. name .. "!", 3, "Info")
    else
        gui:ShowNotification("Please enter your name first!", 2, "Warning")
    end
end)

-- Create a toggle
local toggle = gui:CreateToggle({
    Size = UDim2.new(0, 50, 0, 25),
    Position = UDim2.new(0, 20, 0, 220),
    Parent = mainFrame.Frame
})

local toggleLabel = gui:CreateTextLabel({
    Text = "Enable notifications",
    Size = UDim2.new(0, 200, 0, 25),
    Position = UDim2.new(0, 80, 0, 220),
    Parent = mainFrame.Frame
})

toggle:OnToggled(function(value)
    if value then
        gui:ShowNotification("Notifications enabled!", 2, "Success")
    else
        gui:ShowNotification("Notifications disabled!", 2, "Info")
    end
end)

-- Build the GUI (this will show it)
gui:Build()

print("Basic GUI example loaded! Check your screen.")
