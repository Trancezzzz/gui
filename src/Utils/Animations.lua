--[[
    Animations Module - Animation utilities for GUI components
]]

local Animations = {}
Animations.__index = Animations

local TweenService = game:GetService("TweenService")

-- Animation presets
local ANIMATION_PRESETS = {
    FadeIn = {
        Properties = {BackgroundTransparency = 0, TextTransparency = 0},
        Duration = 0.3,
        EasingStyle = Enum.EasingStyle.Quad,
        EasingDirection = Enum.EasingDirection.Out
    },
    
    FadeOut = {
        Properties = {BackgroundTransparency = 1, TextTransparency = 1},
        Duration = 0.3,
        EasingStyle = Enum.EasingStyle.Quad,
        EasingDirection = Enum.EasingDirection.Out
    },
    
    SlideUp = {
        Properties = {},
        Duration = 0.4,
        EasingStyle = Enum.EasingStyle.Back,
        EasingDirection = Enum.EasingDirection.Out,
        CustomLogic = function(object, targetPosition)
            return {Position = targetPosition}
        end
    },
    
    SlideDown = {
        Properties = {},
        Duration = 0.4,
        EasingStyle = Enum.EasingStyle.Back,
        EasingDirection = Enum.EasingDirection.Out,
        CustomLogic = function(object, targetPosition)
            return {Position = targetPosition}
        end
    },
    
    Scale = {
        Properties = {Size = UDim2.new(1.1, 0, 1.1, 0)},
        Duration = 0.2,
        EasingStyle = Enum.EasingStyle.Quad,
        EasingDirection = Enum.EasingDirection.Out
    },
    
    Bounce = {
        Properties = {Size = UDim2.new(1.2, 0, 1.2, 0)},
        Duration = 0.3,
        EasingStyle = Enum.EasingStyle.Elastic,
        EasingDirection = Enum.EasingDirection.Out
    },
    
    Hover = {
        Properties = {BackgroundTransparency = 0.1},
        Duration = 0.15,
        EasingStyle = Enum.EasingStyle.Quad,
        EasingDirection = Enum.EasingDirection.Out
    },
    
    Press = {
        Properties = {Size = UDim2.new(0.95, 0, 0.95, 0)},
        Duration = 0.1,
        EasingStyle = Enum.EasingStyle.Quad,
        EasingDirection = Enum.EasingDirection.Out
    }
}

function Animations.new()
    local self = setmetatable({}, Animations)
    self.Enabled = true
    self.ActiveTweens = {}
    return self
end

function Animations:SetEnabled(enabled)
    self.Enabled = enabled
    
    if not enabled then
        -- Stop all active tweens
        for _, tween in pairs(self.ActiveTweens) do
            if tween then
                tween:Cancel()
            end
        end
        self.ActiveTweens = {}
    end
end

function Animations:IsEnabled()
    return self.Enabled
end

function Animations:Tween(object, properties, duration, easingStyle, easingDirection, callback)
    if not self.Enabled then
        -- Apply properties immediately if animations are disabled
        for property, value in pairs(properties) do
            object[property] = value
        end
        if callback then
            callback()
        end
        return
    end
    
    local tweenInfo = TweenInfo.new(
        duration or 0.3,
        easingStyle or Enum.EasingStyle.Quad,
        easingDirection or Enum.EasingDirection.Out,
        0,
        false,
        0
    )
    
    local tween = TweenService:Create(object, tweenInfo, properties)
    
    -- Store reference to active tween
    table.insert(self.ActiveTweens, tween)
    
    -- Clean up reference when tween completes
    tween.Completed:Connect(function()
        for i, activeTween in ipairs(self.ActiveTweens) do
            if activeTween == tween then
                table.remove(self.ActiveTweens, i)
                break
            end
        end
        
        if callback then
            callback()
        end
    end)
    
    tween:Play()
    return tween
end

function Animations:PlayPreset(object, presetName, customProperties)
    local preset = ANIMATION_PRESETS[presetName]
    if not preset then
        warn("Animation preset '" .. presetName .. "' not found")
        return
    end
    
    local properties = {}
    
    -- Copy preset properties
    for property, value in pairs(preset.Properties) do
        properties[property] = value
    end
    
    -- Override with custom properties
    if customProperties then
        for property, value in pairs(customProperties) do
            properties[property] = value
        end
    end
    
    -- Handle custom logic
    if preset.CustomLogic then
        local customProps = preset.CustomLogic(object, customProperties)
        for property, value in pairs(customProps) do
            properties[property] = value
        end
    end
    
    return self:Tween(
        object,
        properties,
        preset.Duration,
        preset.EasingStyle,
        preset.EasingDirection
    )
end

function Animations:FadeIn(object, duration, callback)
    local originalTransparency = object.BackgroundTransparency
    object.BackgroundTransparency = 1
    
    if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
        object.TextTransparency = 1
    end
    
    return self:Tween(object, {
        BackgroundTransparency = originalTransparency,
        TextTransparency = 0
    }, duration or 0.3, nil, nil, callback)
end

function Animations:FadeOut(object, duration, callback)
    return self:Tween(object, {
        BackgroundTransparency = 1,
        TextTransparency = 1
    }, duration or 0.3, nil, nil, callback)
end

function Animations:SlideIn(object, direction, duration, callback)
    local originalPosition = object.Position
    local startPosition
    
    if direction == "Up" then
        startPosition = UDim2.new(originalPosition.X.Scale, originalPosition.X.Offset, 1, originalPosition.Y.Offset)
    elseif direction == "Down" then
        startPosition = UDim2.new(originalPosition.X.Scale, originalPosition.X.Offset, -1, originalPosition.Y.Offset)
    elseif direction == "Left" then
        startPosition = UDim2.new(-1, originalPosition.X.Offset, originalPosition.Y.Scale, originalPosition.Y.Offset)
    elseif direction == "Right" then
        startPosition = UDim2.new(1, originalPosition.X.Offset, originalPosition.Y.Scale, originalPosition.Y.Offset)
    else
        startPosition = originalPosition
    end
    
    object.Position = startPosition
    
    return self:Tween(object, {
        Position = originalPosition
    }, duration or 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out, callback)
end

function Animations:Bounce(object, scale, duration, callback)
    local originalSize = object.Size
    local bounceSize = UDim2.new(
        originalSize.X.Scale * (scale or 1.2),
        originalSize.X.Offset * (scale or 1.2),
        originalSize.Y.Scale * (scale or 1.2),
        originalSize.Y.Offset * (scale or 1.2)
    )
    
    local tween1 = self:Tween(object, {
        Size = bounceSize
    }, (duration or 0.3) / 2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
    tween1.Completed:Connect(function()
        self:Tween(object, {
            Size = originalSize
        }, (duration or 0.3) / 2, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out, callback)
    end)
    
    return tween1
end

function Animations:Pulse(object, intensity, duration, callback)
    local originalTransparency = object.BackgroundTransparency
    local pulseTransparency = math.max(0, originalTransparency - (intensity or 0.3))
    
    local tween1 = self:Tween(object, {
        BackgroundTransparency = pulseTransparency
    }, (duration or 0.6) / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    
    tween1.Completed:Connect(function()
        self:Tween(object, {
            BackgroundTransparency = originalTransparency
        }, (duration or 0.6) / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, callback)
    end)
    
    return tween1
end

function Animations:Shake(object, intensity, duration, callback)
    local originalPosition = object.Position
    local shakeAmount = intensity or 5
    local shakeDuration = duration or 0.5
    local shakeSteps = 10
    local stepDuration = shakeDuration / shakeSteps
    
    local function shakeStep(step)
        if step > shakeSteps then
            object.Position = originalPosition
            if callback then
                callback()
            end
            return
        end
        
        local randomX = math.random(-shakeAmount, shakeAmount)
        local randomY = math.random(-shakeAmount, shakeAmount)
        
        local shakePosition = UDim2.new(
            originalPosition.X.Scale,
            originalPosition.X.Offset + randomX,
            originalPosition.Y.Scale,
            originalPosition.Y.Offset + randomY
        )
        
        self:Tween(object, {
            Position = shakePosition
        }, stepDuration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, function()
            shakeStep(step + 1)
        end)
    end
    
    shakeStep(1)
end

function Animations:CreateCustomPreset(name, properties, duration, easingStyle, easingDirection)
    ANIMATION_PRESETS[name] = {
        Properties = properties,
        Duration = duration or 0.3,
        EasingStyle = easingStyle or Enum.EasingStyle.Quad,
        EasingDirection = easingDirection or Enum.EasingDirection.Out
    }
end

function Animations:GetPresets()
    local presets = {}
    for name, _ in pairs(ANIMATION_PRESETS) do
        table.insert(presets, name)
    end
    return presets
end

return Animations
