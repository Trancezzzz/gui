--[[
    Slider Component - Value input slider with customizable range
]]

local Slider = {}
Slider.__index = Slider

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

function Slider.new(properties, gui)
    local self = setmetatable({}, Slider)
    
    -- Default properties
    self.Properties = {
        MinValue = properties.MinValue or 0,
        MaxValue = properties.MaxValue or 100,
        Value = properties.Value or 50,
        Step = properties.Step or 1,
        Size = properties.Size or UDim2.new(0, 200, 0, 20),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        FillColor3 = properties.FillColor3,
        HandleColor3 = properties.HandleColor3,
        Theme = properties.Theme or "Primary",
        ShowValue = properties.ShowValue ~= false,
        Disabled = properties.Disabled or false,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Container = nil
    self.Track = nil
    self.Fill = nil
    self.Handle = nil
    self.ValueLabel = nil
    self.IsDragging = false
    
    self.Callbacks = {
        OnValueChanged = {}
    }
    
    self:Create()
    return self
end

function Slider:Create()
    -- Create container
    self.Container = Instance.new("Frame")
    self.Container.Name = "SliderContainer"
    self.Container.Size = self.Properties.Size
    self.Container.Position = self.Properties.Position
    self.Container.BackgroundTransparency = 1
    
    -- Create track
    self.Track = Instance.new("Frame")
    self.Track.Name = "Track"
    self.Track.Size = UDim2.new(1, 0, 0, 6)
    self.Track.Position = UDim2.new(0, 0, 0.5, -3)
    self.Track.BorderSizePixel = 0
    self.Track.Parent = self.Container
    
    -- Create track corner
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(0, 3)
    trackCorner.Parent = self.Track
    
    -- Create fill
    self.Fill = Instance.new("Frame")
    self.Fill.Name = "Fill"
    self.Fill.Size = UDim2.new(0.5, 0, 1, 0)
    self.Fill.Position = UDim2.new(0, 0, 0, 0)
    self.Fill.BorderSizePixel = 0
    self.Fill.Parent = self.Track
    
    -- Create fill corner
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 3)
    fillCorner.Parent = self.Fill
    
    -- Create handle
    self.Handle = Instance.new("Frame")
    self.Handle.Name = "Handle"
    self.Handle.Size = UDim2.new(0, 16, 0, 16)
    self.Handle.Position = UDim2.new(0.5, -8, 0.5, -8)
    self.Handle.BorderSizePixel = 0
    self.Handle.Parent = self.Container
    
    -- Create handle corner
    local handleCorner = Instance.new("UICorner")
    handleCorner.CornerRadius = UDim.new(0, 8)
    handleCorner.Parent = self.Handle
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.Track.BackgroundColor3 = theme.Border
        self.Fill.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
        self.Handle.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
    end
    
    -- Apply custom colors
    if self.Properties.BackgroundColor3 then
        self.Track.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    if self.Properties.FillColor3 then
        self.Fill.BackgroundColor3 = self.Properties.FillColor3
    end
    if self.Properties.HandleColor3 then
        self.Handle.BackgroundColor3 = self.Properties.HandleColor3
    end
    
    -- Create value label
    if self.Properties.ShowValue then
        self.ValueLabel = Instance.new("TextLabel")
        self.ValueLabel.Name = "ValueLabel"
        self.ValueLabel.Size = UDim2.new(0, 40, 0, 20)
        self.ValueLabel.Position = UDim2.new(1, 10, 0.5, -10)
        self.ValueLabel.BackgroundTransparency = 1
        self.ValueLabel.Text = tostring(self.Properties.Value)
        self.ValueLabel.Font = Enum.Font.SourceSans
        self.ValueLabel.TextSize = 12
        self.ValueLabel.TextXAlignment = Enum.TextXAlignment.Left
        self.ValueLabel.Parent = self.Container
        
        if self.GUI and self.GUI.Themes then
            local theme = self.GUI:GetTheme()
            self.ValueLabel.TextColor3 = theme.Text
        end
    end
    
    -- Set initial value
    self:SetValue(self.Properties.Value)
    
    -- Set up events
    self:SetupEvents()
end

function Slider:SetupEvents()
    local function startDrag()
        if self.Properties.Disabled then return end
        self.IsDragging = true
    end
    
    local function stopDrag()
        self.IsDragging = false
    end
    
    local function updateSlider()
        if not self.IsDragging then return end
        
        local mousePos = UserInputService:GetMouseLocation()
        local trackPos = self.Track.AbsolutePosition
        local trackSize = self.Track.AbsoluteSize
        
        local relativeX = math.max(0, math.min(1, (mousePos.X - trackPos.X) / trackSize.X))
        local newValue = self.Properties.MinValue + (self.Properties.MaxValue - self.Properties.MinValue) * relativeX
        
        -- Apply step
        if self.Properties.Step > 0 then
            newValue = math.floor(newValue / self.Properties.Step + 0.5) * self.Properties.Step
        end
        
        self:SetValue(newValue)
    end
    
    -- Handle mouse events
    self.Handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            startDrag()
        end
    end)
    
    self.Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            startDrag()
            updateSlider()
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            stopDrag()
        end
    end)
    
    -- Update slider while dragging
    RunService.Heartbeat:Connect(function()
        if self.IsDragging then
            updateSlider()
        end
    end)
    
    -- Hover effects
    self.Handle.MouseEnter:Connect(function()
        if not self.Properties.Disabled and self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Handle, {
                Size = UDim2.new(0, 18, 0, 18)
            }, 0.1)
        end
    end)
    
    self.Handle.MouseLeave:Connect(function()
        if not self.IsDragging and self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Handle, {
                Size = UDim2.new(0, 16, 0, 16)
            }, 0.1)
        end
    end)
end

function Slider:SetValue(value)
    -- Clamp value to range
    value = math.max(self.Properties.MinValue, math.min(self.Properties.MaxValue, value))
    
    -- Apply step
    if self.Properties.Step > 0 then
        value = math.floor(value / self.Properties.Step + 0.5) * self.Properties.Step
    end
    
    local oldValue = self.Properties.Value
    self.Properties.Value = value
    
    -- Update visual elements
    local percentage = (value - self.Properties.MinValue) / (self.Properties.MaxValue - self.Properties.MinValue)
    
    if self.Fill then
        self.Fill.Size = UDim2.new(percentage, 0, 1, 0)
    end
    
    if self.Handle then
        self.Handle.Position = UDim2.new(percentage, -8, 0.5, -8)
    end
    
    if self.ValueLabel then
        self.ValueLabel.Text = tostring(value)
    end
    
    -- Fire callback if value changed
    if oldValue ~= value then
        self:FireCallback("OnValueChanged", value)
    end
end

function Slider:GetValue()
    return self.Properties.Value
end

function Slider:SetMinValue(minValue)
    self.Properties.MinValue = minValue
    self:SetValue(self.Properties.Value) -- Re-clamp current value
end

function Slider:SetMaxValue(maxValue)
    self.Properties.MaxValue = maxValue
    self:SetValue(self.Properties.Value) -- Re-clamp current value
end

function Slider:SetStep(step)
    self.Properties.Step = step
    self:SetValue(self.Properties.Value) -- Re-apply step
end

function Slider:SetDisabled(disabled)
    self.Properties.Disabled = disabled
    
    if self.Container then
        local alpha = disabled and 0.5 or 1
        self.Container.BackgroundTransparency = 1 - (1 - self.Container.BackgroundTransparency) * alpha
        
        for _, child in pairs(self.Container:GetChildren()) do
            if child:IsA("GuiObject") then
                child.BackgroundTransparency = 1 - (1 - child.BackgroundTransparency) * alpha
                if child:IsA("TextLabel") then
                    child.TextTransparency = 1 - alpha
                end
            end
        end
    end
end

function Slider:OnValueChanged(callback)
    table.insert(self.Callbacks.OnValueChanged, callback)
end

function Slider:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in slider callback: " .. tostring(error))
        end
    end
end

function Slider:SetVisible(visible)
    if self.Container then
        self.Container.Visible = visible
    end
end

function Slider:UpdateTheme(theme)
    if self.Track then
        self.Track.BackgroundColor3 = theme.Border
    end
    if self.Fill then
        self.Fill.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
    end
    if self.Handle then
        self.Handle.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
    end
    if self.ValueLabel then
        self.ValueLabel.TextColor3 = theme.Text
    end
end

function Slider:Build(parent)
    if self.Container then
        self.Container.Parent = self.Properties.Parent or parent
    end
end

function Slider:Destroy()
    if self.Container then
        self.Container:Destroy()
    end
    self.Callbacks = {}
end

return Slider
