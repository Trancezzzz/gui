--[[
    Utilities Module - Helper functions and utilities for GUI components
]]

local Utilities = {}
Utilities.__index = Utilities

local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

function Utilities.new()
    local self = setmetatable({}, Utilities)
    return self
end

-- String utilities
function Utilities:TruncateText(text, maxLength)
    if string.len(text) <= maxLength then
        return text
    end
    return string.sub(text, 1, maxLength - 3) .. "..."
end

function Utilities:ValidateEmail(email)
    local pattern = "^[%w%._%+%-]+@[%w%._%+%-]+%.%w+$"
    return string.match(email, pattern) ~= nil
end

function Utilities:ValidateNumber(text)
    return tonumber(text) ~= nil
end

function Utilities:SanitizeInput(text)
    -- Remove potentially harmful characters
    return string.gsub(text, "[<>\"'&]", "")
end

-- Color utilities
function Utilities:LerpColor(color1, color2, alpha)
    return Color3.new(
        color1.R + (color2.R - color1.R) * alpha,
        color1.G + (color2.G - color1.G) * alpha,
        color1.B + (color2.B - color1.B) * alpha
    )
end

function Utilities:HexToColor3(hex)
    hex = hex:gsub("#", "")
    local r = tonumber(hex:sub(1, 2), 16) / 255
    local g = tonumber(hex:sub(3, 4), 16) / 255
    local b = tonumber(hex:sub(5, 6), 16) / 255
    return Color3.new(r, g, b)
end

function Utilities:Color3ToHex(color)
    local r = math.floor(color.R * 255)
    local g = math.floor(color.G * 255)
    local b = math.floor(color.B * 255)
    return string.format("#%02X%02X%02X", r, g, b)
end

function Utilities:GetContrastColor(backgroundColor)
    local brightness = (backgroundColor.R * 299 + backgroundColor.G * 587 + backgroundColor.B * 114) / 1000
    return brightness > 0.5 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
end

-- UI utilities
function Utilities:GetTextSize(text, font, fontSize)
    local textBounds = TextService:GetTextSize(text, fontSize, font, Vector2.new(math.huge, math.huge))
    return textBounds
end

function Utilities:FitTextToSize(text, font, maxSize, maxFontSize)
    local fontSize = maxFontSize or 14
    local textSize = self:GetTextSize(text, font, fontSize)
    
    while (textSize.X > maxSize.X or textSize.Y > maxSize.Y) and fontSize > 8 do
        fontSize = fontSize - 1
        textSize = self:GetTextSize(text, font, fontSize)
    end
    
    return fontSize
end

function Utilities:CreateCorner(radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    return corner
end

function Utilities:CreateStroke(thickness, color, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = thickness or 1
    stroke.Color = color or Color3.fromRGB(200, 200, 200)
    stroke.Transparency = transparency or 0
    return stroke
end

function Utilities:CreateGradient(color1, color2, rotation)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, color1),
        ColorSequenceKeypoint.new(1, color2)
    }
    gradient.Rotation = rotation or 0
    return gradient
end

function Utilities:CreateShadow(size, transparency)
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
    shadow.ImageColor3 = Color3.new(0, 0, 0)
    shadow.ImageTransparency = transparency or 0.8
    shadow.Size = UDim2.new(1, size or 6, 1, size or 6)
    shadow.Position = UDim2.new(0, -(size or 6)/2, 0, -(size or 6)/2)
    shadow.ZIndex = -1
    return shadow
end

-- Input utilities
function Utilities:IsMouseInBounds(object, mousePosition)
    local absolutePosition = object.AbsolutePosition
    local absoluteSize = object.AbsoluteSize
    
    return mousePosition.X >= absolutePosition.X and
           mousePosition.X <= absolutePosition.X + absoluteSize.X and
           mousePosition.Y >= absolutePosition.Y and
           mousePosition.Y <= absolutePosition.Y + absoluteSize.Y
end

function Utilities:GetMousePosition()
    return UserInputService:GetMouseLocation()
end

-- Math utilities
function Utilities:Clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

function Utilities:Lerp(a, b, t)
    return a + (b - a) * t
end

function Utilities:Round(number, decimals)
    local multiplier = 10 ^ (decimals or 0)
    return math.floor(number * multiplier + 0.5) / multiplier
end

-- Table utilities
function Utilities:DeepCopy(original)
    local copy = {}
    for key, value in pairs(original) do
        if type(value) == "table" then
            copy[key] = self:DeepCopy(value)
        else
            copy[key] = value
        end
    end
    return copy
end

function Utilities:MergeTables(table1, table2)
    local result = self:DeepCopy(table1)
    for key, value in pairs(table2) do
        result[key] = value
    end
    return result
end

-- Screen utilities
function Utilities:GetScreenSize()
    local camera = workspace.CurrentCamera
    return camera.ViewportSize
end

function Utilities:IsPortrait()
    local screenSize = self:GetScreenSize()
    return screenSize.Y > screenSize.X
end

function Utilities:GetScaleFactor()
    local screenSize = self:GetScreenSize()
    local baseSize = 1080 -- Base resolution height
    return screenSize.Y / baseSize
end

-- Executor detection utilities
function Utilities:GetExecutorInfo()
    local info = {
        Name = "Unknown",
        HasGethui = gethui ~= nil,
        HasProtectGui = false,
        HasGetRawMetatable = getrawmetatable ~= nil,
        HasGetGenv = getgenv ~= nil
    }
    
    -- Detect common executors without using their specific functions
    if gethui then
        info.Name = "Executor with gethui support"
    end
    
    return info
end

function Utilities:GetBestParent()
    -- Try different parent options for executor compatibility
    if gethui then
        return gethui()
    elseif game:GetService("CoreGui") then
        return game:GetService("CoreGui")
    else
        return game.Players.LocalPlayer:WaitForChild("PlayerGui")
    end
end

-- Performance utilities
function Utilities:Debounce(func, delay)
    local lastCall = 0
    return function(...)
        local now = tick()
        if now - lastCall >= delay then
            lastCall = now
            return func(...)
        end
    end
end

function Utilities:Throttle(func, delay)
    local lastCall = 0
    local timer = nil
    
    return function(...)
        local now = tick()
        local args = {...}
        
        if now - lastCall >= delay then
            lastCall = now
            return func(unpack(args))
        else
            if timer then
                timer:Disconnect()
            end
            timer = game:GetService("RunService").Heartbeat:Connect(function()
                if tick() - lastCall >= delay then
                    timer:Disconnect()
                    timer = nil
                    lastCall = tick()
                    func(unpack(args))
                end
            end)
        end
    end
end

return Utilities
