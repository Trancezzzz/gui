--[[
    Roblox GUI Library - Main Entry Point
    A comprehensive GUI library for creating modern Roblox interfaces
    
    Author: GUI Library Team
    Version: 1.0.0
]]

local GUI = {}
GUI.__index = GUI

-- Import utility modules with loadstring compatibility
local Themes, Animations, Events, Utilities
local Button, Frame, TextBox, TextLabel, ImageLabel, ScrollingFrame
local Dropdown, Slider, Tabs, Modal, Notification, ProgressBar, Toggle, ColorPicker

if script and script.Parent then
    -- Running locally (Roblox Studio)
    Themes = require(script.Utils.Themes)
    Animations = require(script.Utils.Animations)
    Events = require(script.Utils.Events)
    Utilities = require(script.Utils.Utilities)
    
    Button = require(script.Components.Button)
    Frame = require(script.Components.Frame)
    TextBox = require(script.Components.TextBox)
    TextLabel = require(script.Components.TextLabel)
    ImageLabel = require(script.Components.ImageLabel)
    ScrollingFrame = require(script.Components.ScrollingFrame)
    Dropdown = require(script.Components.Dropdown)
    Slider = require(script.Components.Slider)
    Tabs = require(script.Components.Tabs)
    Modal = require(script.Components.Modal)
    Notification = require(script.Components.Notification)
    ProgressBar = require(script.Components.ProgressBar)
    Toggle = require(script.Components.Toggle)
    ColorPicker = require(script.Components.ColorPicker)
else
    -- Running from loadstring - load from GitHub
    local baseUrl = "https://raw.githubusercontent.com/Trancezzzz/gui/master/src/"
    
    Themes = loadstring(game:HttpGet(baseUrl .. "Utils/Themes.lua"))()
    Animations = loadstring(game:HttpGet(baseUrl .. "Utils/Animations.lua"))()
    Events = loadstring(game:HttpGet(baseUrl .. "Utils/Events.lua"))()
    Utilities = loadstring(game:HttpGet(baseUrl .. "Utils/Utilities.lua"))()
    
    Button = loadstring(game:HttpGet(baseUrl .. "Components/Button.lua"))()
    Frame = loadstring(game:HttpGet(baseUrl .. "Components/Frame.lua"))()
    TextBox = loadstring(game:HttpGet(baseUrl .. "Components/TextBox.lua"))()
    TextLabel = loadstring(game:HttpGet(baseUrl .. "Components/TextLabel.lua"))()
    ImageLabel = loadstring(game:HttpGet(baseUrl .. "Components/ImageLabel.lua"))()
    ScrollingFrame = loadstring(game:HttpGet(baseUrl .. "Components/ScrollingFrame.lua"))()
    Dropdown = loadstring(game:HttpGet(baseUrl .. "Components/Dropdown.lua"))()
    Slider = loadstring(game:HttpGet(baseUrl .. "Components/Slider.lua"))()
    Tabs = loadstring(game:HttpGet(baseUrl .. "Components/Tabs.lua"))()
    Modal = loadstring(game:HttpGet(baseUrl .. "Components/Modal.lua"))()
    Notification = loadstring(game:HttpGet(baseUrl .. "Components/Notification.lua"))()
    ProgressBar = loadstring(game:HttpGet(baseUrl .. "Components/ProgressBar.lua"))()
    Toggle = loadstring(game:HttpGet(baseUrl .. "Components/Toggle.lua"))()
    ColorPicker = loadstring(game:HttpGet(baseUrl .. "Components/ColorPicker.lua"))()
end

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
function GUI:CreateScreenGui(properties)
    local screenGui = Instance.new("ScreenGui")
    
    if type(properties) == "table" then
        screenGui.Name = properties.Name or "GUILibrary"
        screenGui.ResetOnSpawn = properties.ResetOnSpawn ~= nil and properties.ResetOnSpawn or false
        screenGui.ZIndexBehavior = properties.ZIndexBehavior or Enum.ZIndexBehavior.Sibling
        
        -- Set parent if provided
        if properties.Parent then
            screenGui.Parent = properties.Parent
        else
            screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
        end
    else
        -- Backward compatibility - if string is passed, treat as name
        screenGui.Name = properties or "GUILibrary"
        screenGui.ResetOnSpawn = false
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    end
    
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
    
    -- For executor compatibility - use PlayerGui only to avoid detection
    local targetParent
    if parent then
        targetParent = parent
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
