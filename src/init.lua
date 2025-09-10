--[[
    Roblox GUI Library - Main Entry Point
    A comprehensive GUI library for creating modern Roblox interfaces
    
    Author: GUI Library Team
    Version: 1.0.0
]]

local GUI = {}
GUI.__index = GUI

-- Import utility modules
local Themes = require(script.Utils.Themes)
local Animations = require(script.Utils.Animations)
local Events = require(script.Utils.Events)
local Utilities = require(script.Utils.Utilities)

-- Import components
local Button = require(script.Components.Button)
local Frame = require(script.Components.Frame)
local TextBox = require(script.Components.TextBox)
local TextLabel = require(script.Components.TextLabel)
local ImageLabel = require(script.Components.ImageLabel)
local ScrollingFrame = require(script.Components.ScrollingFrame)
local Dropdown = require(script.Components.Dropdown)
local Slider = require(script.Components.Slider)
local Tabs = require(script.Components.Tabs)
local Modal = require(script.Components.Modal)
local Notification = require(script.Components.Notification)
local ProgressBar = require(script.Components.ProgressBar)
local Toggle = require(script.Components.Toggle)
local ColorPicker = require(script.Components.ColorPicker)

-- Services
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Constructor
function GUI.new()
    local self = setmetatable({}, GUI)
    
    -- Initialize properties
    self.Components = {}
    self.CurrentTheme = "Light"
    self.AnimationsEnabled = true
    self.Parent = nil
    self.ScreenGui = nil
    
    -- Initialize utilities
    self.Themes = Themes.new()
    self.Animations = Animations.new()
    self.Events = Events.new()
    self.Utilities = Utilities.new()
    
    return self
end

-- Create ScreenGui container
function GUI:CreateScreenGui(name)
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = name or "GUILibrary"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    self.ScreenGui = screenGui
    return screenGui
end

-- Component creation methods
function GUI:CreateButton(properties)
    local button = Button.new(properties, self)
    table.insert(self.Components, button)
    return button
end

function GUI:CreateFrame(properties)
    local frame = Frame.new(properties, self)
    table.insert(self.Components, frame)
    return frame
end

function GUI:CreateTextBox(properties)
    local textBox = TextBox.new(properties, self)
    table.insert(self.Components, textBox)
    return textBox
end

function GUI:CreateTextLabel(properties)
    local textLabel = TextLabel.new(properties, self)
    table.insert(self.Components, textLabel)
    return textLabel
end

function GUI:CreateImageLabel(properties)
    local imageLabel = ImageLabel.new(properties, self)
    table.insert(self.Components, imageLabel)
    return imageLabel
end

function GUI:CreateScrollingFrame(properties)
    local scrollingFrame = ScrollingFrame.new(properties, self)
    table.insert(self.Components, scrollingFrame)
    return scrollingFrame
end

function GUI:CreateDropdown(properties)
    local dropdown = Dropdown.new(properties, self)
    table.insert(self.Components, dropdown)
    return dropdown
end

function GUI:CreateSlider(properties)
    local slider = Slider.new(properties, self)
    table.insert(self.Components, slider)
    return slider
end

function GUI:CreateTabs(properties)
    local tabs = Tabs.new(properties, self)
    table.insert(self.Components, tabs)
    return tabs
end

function GUI:CreateModal(properties)
    local modal = Modal.new(properties, self)
    table.insert(self.Components, modal)
    return modal
end

function GUI:CreateNotification(properties)
    local notification = Notification.new(properties, self)
    table.insert(self.Components, notification)
    return notification
end

function GUI:CreateProgressBar(properties)
    local progressBar = ProgressBar.new(properties, self)
    table.insert(self.Components, progressBar)
    return progressBar
end

function GUI:CreateToggle(properties)
    local toggle = Toggle.new(properties, self)
    table.insert(self.Components, toggle)
    return toggle
end

function GUI:CreateColorPicker(properties)
    local colorPicker = ColorPicker.new(properties, self)
    table.insert(self.Components, colorPicker)
    return colorPicker
end

-- Theme management
function GUI:SetTheme(themeName)
    self.CurrentTheme = themeName
    self.Themes:SetTheme(themeName)
    
    -- Update all components with new theme
    for _, component in pairs(self.Components) do
        if component.UpdateTheme then
            component:UpdateTheme(self.Themes:GetCurrentTheme())
        end
    end
end

function GUI:GetTheme()
    return self.Themes:GetCurrentTheme()
end

function GUI:CreateTheme(name, colors)
    self.Themes:CreateTheme(name, colors)
end

-- Animation management
function GUI:EnableAnimations(enabled)
    self.AnimationsEnabled = enabled
    self.Animations:SetEnabled(enabled)
end

function GUI:IsAnimationsEnabled()
    return self.AnimationsEnabled
end

-- Build the GUI
function GUI:Build(parent)
    if not self.ScreenGui then
        self:CreateScreenGui()
    end
    
    -- For executor use - use CoreGui or gethui() if available
    local targetParent
    if parent then
        targetParent = parent
    elseif gethui then
        targetParent = gethui()
    elseif game:GetService("CoreGui") then
        targetParent = game:GetService("CoreGui")
    else
        targetParent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    end
    
    self.Parent = targetParent
    self.ScreenGui.Parent = self.Parent
    
    -- Build all components
    for _, component in pairs(self.Components) do
        if component.Build then
            component:Build(self.ScreenGui)
        end
    end
    
    return self.ScreenGui
end

-- Destroy the GUI
function GUI:Destroy()
    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end
    
    -- Clean up components
    for _, component in pairs(self.Components) do
        if component.Destroy then
            component:Destroy()
        end
    end
    
    self.Components = {}
end

-- Utility methods
function GUI:GetComponent(name)
    for _, component in pairs(self.Components) do
        if component.Name == name then
            return component
        end
    end
    return nil
end

function GUI:GetAllComponents()
    return self.Components
end

function GUI:ShowNotification(text, duration, notificationType)
    local notification = self:CreateNotification({
        Text = text,
        Duration = duration or 3,
        Type = notificationType or "Info"
    })
    notification:Show()
    return notification
end

function GUI:ShowModal(title, content, buttons)
    local modal = self:CreateModal({
        Title = title,
        Content = content,
        Buttons = buttons or {"OK"}
    })
    modal:Show()
    return modal
end

-- Event handling
function GUI:OnResize(callback)
    self.Events:Connect("Resize", callback)
end

function GUI:OnThemeChanged(callback)
    self.Events:Connect("ThemeChanged", callback)
end

-- Static methods
function GUI.GetVersion()
    return "1.0.0"
end

function GUI.GetInfo()
    return {
        Name = "Roblox GUI Library",
        Version = GUI.GetVersion(),
        Author = "GUI Library Team",
        Description = "A comprehensive GUI library for creating modern Roblox interfaces"
    }
end

return GUI
