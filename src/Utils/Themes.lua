--[[
    Themes Module - Theme management for GUI components
]]

local Themes = {}
Themes.__index = Themes

-- Predefined themes
local THEMES = {
    Light = {
        Primary = Color3.fromRGB(52, 152, 219),
        Secondary = Color3.fromRGB(149, 165, 166),
        Success = Color3.fromRGB(46, 204, 113),
        Warning = Color3.fromRGB(241, 196, 15),
        Danger = Color3.fromRGB(231, 76, 60),
        Background = Color3.fromRGB(255, 255, 255),
        Surface = Color3.fromRGB(248, 249, 250),
        Text = Color3.fromRGB(33, 37, 41),
        TextSecondary = Color3.fromRGB(108, 117, 125),
        Border = Color3.fromRGB(222, 226, 230),
        Shadow = Color3.fromRGB(0, 0, 0),
        Overlay = Color3.fromRGB(0, 0, 0)
    },
    
    Dark = {
        Primary = Color3.fromRGB(52, 152, 219),
        Secondary = Color3.fromRGB(149, 165, 166),
        Success = Color3.fromRGB(46, 204, 113),
        Warning = Color3.fromRGB(241, 196, 15),
        Danger = Color3.fromRGB(231, 76, 60),
        Background = Color3.fromRGB(33, 37, 41),
        Surface = Color3.fromRGB(52, 58, 64),
        Text = Color3.fromRGB(248, 249, 250),
        TextSecondary = Color3.fromRGB(173, 181, 189),
        Border = Color3.fromRGB(73, 80, 87),
        Shadow = Color3.fromRGB(0, 0, 0),
        Overlay = Color3.fromRGB(0, 0, 0)
    },
    
    Blue = {
        Primary = Color3.fromRGB(0, 123, 255),
        Secondary = Color3.fromRGB(108, 117, 125),
        Success = Color3.fromRGB(40, 167, 69),
        Warning = Color3.fromRGB(255, 193, 7),
        Danger = Color3.fromRGB(220, 53, 69),
        Background = Color3.fromRGB(240, 248, 255),
        Surface = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(33, 37, 41),
        TextSecondary = Color3.fromRGB(108, 117, 125),
        Border = Color3.fromRGB(176, 216, 255),
        Shadow = Color3.fromRGB(0, 0, 0),
        Overlay = Color3.fromRGB(0, 0, 0)
    },
    
    Green = {
        Primary = Color3.fromRGB(40, 167, 69),
        Secondary = Color3.fromRGB(108, 117, 125),
        Success = Color3.fromRGB(40, 167, 69),
        Warning = Color3.fromRGB(255, 193, 7),
        Danger = Color3.fromRGB(220, 53, 69),
        Background = Color3.fromRGB(248, 255, 248),
        Surface = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(33, 37, 41),
        TextSecondary = Color3.fromRGB(108, 117, 125),
        Border = Color3.fromRGB(195, 230, 203),
        Shadow = Color3.fromRGB(0, 0, 0),
        Overlay = Color3.fromRGB(0, 0, 0)
    }
}

function Themes.new()
    local self = setmetatable({}, Themes)
    self.CurrentTheme = "Light"
    self.CustomThemes = {}
    return self
end

function Themes:SetTheme(themeName)
    if THEMES[themeName] or self.CustomThemes[themeName] then
        self.CurrentTheme = themeName
        return true
    end
    return false
end

function Themes:GetCurrentTheme()
    return self.CustomThemes[self.CurrentTheme] or THEMES[self.CurrentTheme] or THEMES.Light
end

function Themes:GetThemeName()
    return self.CurrentTheme
end

function Themes:CreateTheme(name, colors)
    self.CustomThemes[name] = colors
end

function Themes:GetAllThemes()
    local allThemes = {}
    
    -- Add predefined themes
    for name, _ in pairs(THEMES) do
        table.insert(allThemes, name)
    end
    
    -- Add custom themes
    for name, _ in pairs(self.CustomThemes) do
        table.insert(allThemes, name)
    end
    
    return allThemes
end

function Themes:GetColor(colorName)
    local theme = self:GetCurrentTheme()
    return theme[colorName] or Color3.fromRGB(255, 255, 255)
end

function Themes:GetGradient(startColor, endColor)
    local theme = self:GetCurrentTheme()
    local start = theme[startColor] or startColor
    local endCol = theme[endColor] or endColor
    
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, start),
        ColorSequenceKeypoint.new(1, endCol)
    }
    
    return gradient
end

function Themes:ApplyTheme(guiObject, style)
    local theme = self:GetCurrentTheme()
    
    if style == "Primary" then
        guiObject.BackgroundColor3 = theme.Primary
        guiObject.TextColor3 = theme.Text
    elseif style == "Secondary" then
        guiObject.BackgroundColor3 = theme.Secondary
        guiObject.TextColor3 = theme.Text
    elseif style == "Success" then
        guiObject.BackgroundColor3 = theme.Success
        guiObject.TextColor3 = theme.Text
    elseif style == "Warning" then
        guiObject.BackgroundColor3 = theme.Warning
        guiObject.TextColor3 = theme.Text
    elseif style == "Danger" then
        guiObject.BackgroundColor3 = theme.Danger
        guiObject.TextColor3 = theme.Text
    elseif style == "Surface" then
        guiObject.BackgroundColor3 = theme.Surface
        guiObject.TextColor3 = theme.Text
    else
        guiObject.BackgroundColor3 = theme.Background
        guiObject.TextColor3 = theme.Text
    end
    
    if guiObject:IsA("TextButton") or guiObject:IsA("TextLabel") or guiObject:IsA("TextBox") then
        guiObject.BorderColor3 = theme.Border
    end
end

return Themes
