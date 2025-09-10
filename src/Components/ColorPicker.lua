--[[
    ColorPicker Component - Color selection tool
]]

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

function ColorPicker.new(properties, gui)
    local self = setmetatable({}, ColorPicker)
    
    -- Default properties
    self.Properties = {
        Color = properties.Color or Color3.new(1, 0, 0),
        Size = properties.Size or UDim2.new(0, 200, 0, 150),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Container = nil
    self.ColorCanvas = nil
    self.HueSlider = nil
    self.ColorPreview = nil
    self.IsDragging = false
    self.DragTarget = nil
    
    self.Callbacks = {
        OnColorChanged = {}
    }
    
    self:Create()
    return self
end

function ColorPicker:Create()
    -- Create container
    self.Container = Instance.new("Frame")
    self.Container.Name = "ColorPickerContainer"
    self.Container.Size = self.Properties.Size
    self.Container.Position = self.Properties.Position
    self.Container.BackgroundTransparency = 1
    
    -- Create color canvas
    self.ColorCanvas = Instance.new("Frame")
    self.ColorCanvas.Name = "ColorCanvas"
    self.ColorCanvas.Size = UDim2.new(1, -30, 1, -30)
    self.ColorCanvas.Position = UDim2.new(0, 0, 0, 0)
    self.ColorCanvas.BorderSizePixel = 1
    self.ColorCanvas.BackgroundColor3 = Color3.new(1, 0, 0)
    self.ColorCanvas.Parent = self.Container
    
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.ColorCanvas.BorderColor3 = theme.Border
    end
    
    -- Create saturation/brightness gradient
    local saturationGradient = Instance.new("UIGradient")
    saturationGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.new(1, 0, 0))
    }
    saturationGradient.Rotation = 0
    saturationGradient.Parent = self.ColorCanvas
    
    local brightnessOverlay = Instance.new("Frame")
    brightnessOverlay.Size = UDim2.new(1, 0, 1, 0)
    brightnessOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
    brightnessOverlay.BorderSizePixel = 0
    brightnessOverlay.Parent = self.ColorCanvas
    
    local brightnessGradient = Instance.new("UIGradient")
    brightnessGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
        ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0))
    }
    brightnessGradient.Transparency = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(1, 0)
    }
    brightnessGradient.Rotation = 90
    brightnessGradient.Parent = brightnessOverlay
    
    -- Create hue slider
    self.HueSlider = Instance.new("Frame")
    self.HueSlider.Name = "HueSlider"
    self.HueSlider.Size = UDim2.new(0, 20, 1, -30)
    self.HueSlider.Position = UDim2.new(1, -20, 0, 0)
    self.HueSlider.BorderSizePixel = 1
    self.HueSlider.Parent = self.Container
    
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.HueSlider.BorderColor3 = theme.Border
    end
    
    -- Create hue gradient
    local hueGradient = Instance.new("UIGradient")
    hueGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
        ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
        ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
        ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
        ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
        ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1))
    }
    hueGradient.Rotation = 90
    hueGradient.Parent = self.HueSlider
    
    -- Create color preview
    self.ColorPreview = Instance.new("Frame")
    self.ColorPreview.Name = "ColorPreview"
    self.ColorPreview.Size = UDim2.new(1, 0, 0, 20)
    self.ColorPreview.Position = UDim2.new(0, 0, 1, -20)
    self.ColorPreview.BorderSizePixel = 1
    self.ColorPreview.BackgroundColor3 = self.Properties.Color
    self.ColorPreview.Parent = self.Container
    
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.ColorPreview.BorderColor3 = theme.Border
    end
    
    -- Set up events
    self:SetupEvents()
    
    -- Set initial color
    self:SetColor(self.Properties.Color)
end

function ColorPicker:SetupEvents()
    local function startDrag(target)
        self.IsDragging = true
        self.DragTarget = target
    end
    
    local function stopDrag()
        self.IsDragging = false
        self.DragTarget = nil
    end
    
    local function updateColor()
        if not self.IsDragging then return end
        
        local mousePos = UserInputService:GetMouseLocation()
        
        if self.DragTarget == "canvas" then
            local canvasPos = self.ColorCanvas.AbsolutePosition
            local canvasSize = self.ColorCanvas.AbsoluteSize
            
            local relativeX = math.max(0, math.min(1, (mousePos.X - canvasPos.X) / canvasSize.X))
            local relativeY = math.max(0, math.min(1, (mousePos.Y - canvasPos.Y) / canvasSize.Y))
            
            local h, _, _ = Color3.toHSV(self.Properties.Color)
            local s = relativeX
            local v = 1 - relativeY
            
            self:SetColor(Color3.fromHSV(h, s, v))
            
        elseif self.DragTarget == "hue" then
            local sliderPos = self.HueSlider.AbsolutePosition
            local sliderSize = self.HueSlider.AbsoluteSize
            
            local relativeY = math.max(0, math.min(1, (mousePos.Y - sliderPos.Y) / sliderSize.Y))
            local h = relativeY
            local _, s, v = Color3.toHSV(self.Properties.Color)
            
            self:SetColor(Color3.fromHSV(h, s, v))
        end
    end
    
    -- Canvas events
    self.ColorCanvas.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            startDrag("canvas")
            updateColor()
        end
    end)
    
    -- Hue slider events
    self.HueSlider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            startDrag("hue")
            updateColor()
        end
    end)
    
    -- Global mouse events
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            stopDrag()
        end
    end)
    
    -- Update while dragging
    RunService.Heartbeat:Connect(function()
        if self.IsDragging then
            updateColor()
        end
    end)
end

function ColorPicker:SetColor(color)
    self.Properties.Color = color
    
    -- Update preview
    if self.ColorPreview then
        self.ColorPreview.BackgroundColor3 = color
    end
    
    -- Update canvas background to current hue
    if self.ColorCanvas then
        local h, _, _ = Color3.toHSV(color)
        self.ColorCanvas.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
    end
    
    self:FireCallback("OnColorChanged", color)
end

function ColorPicker:GetColor()
    return self.Properties.Color
end

function ColorPicker:OnColorChanged(callback)
    table.insert(self.Callbacks.OnColorChanged, callback)
end

function ColorPicker:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in color picker callback: " .. tostring(error))
        end
    end
end

function ColorPicker:SetVisible(visible)
    if self.Container then
        self.Container.Visible = visible
    end
end

function ColorPicker:UpdateTheme(theme)
    if self.ColorCanvas then
        self.ColorCanvas.BorderColor3 = theme.Border
    end
    if self.HueSlider then
        self.HueSlider.BorderColor3 = theme.Border
    end
    if self.ColorPreview then
        self.ColorPreview.BorderColor3 = theme.Border
    end
end

function ColorPicker:Build(parent)
    if self.Container then
        self.Container.Parent = self.Properties.Parent or parent
    end
end

function ColorPicker:Destroy()
    if self.Container then
        self.Container:Destroy()
    end
    self.Callbacks = {}
end

return ColorPicker
