--[[
    Toggle Component - Switch/checkbox component
]]

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(properties, gui)
    local self = setmetatable({}, Toggle)
    
    -- Default properties
    self.Properties = {
        Value = properties.Value or false,
        Size = properties.Size or UDim2.new(0, 50, 0, 25),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        Theme = properties.Theme or "Primary",
        Disabled = properties.Disabled or false,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Container = nil
    self.Track = nil
    self.Handle = nil
    
    self.Callbacks = {
        OnToggled = {}
    }
    
    self:Create()
    return self
end

function Toggle:Create()
    -- Create container
    self.Container = Instance.new("Frame")
    self.Container.Name = "ToggleContainer"
    self.Container.Size = self.Properties.Size
    self.Container.Position = self.Properties.Position
    self.Container.BackgroundTransparency = 1
    
    -- Create track
    self.Track = Instance.new("TextButton")
    self.Track.Name = "Track"
    self.Track.Size = UDim2.new(1, 0, 1, 0)
    self.Track.Position = UDim2.new(0, 0, 0, 0)
    self.Track.Text = ""
    self.Track.BorderSizePixel = 0
    self.Track.Parent = self.Container
    
    -- Create track corner
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(0.5, 0)
    trackCorner.Parent = self.Track
    
    -- Create handle
    self.Handle = Instance.new("Frame")
    self.Handle.Name = "Handle"
    self.Handle.Size = UDim2.new(0, 19, 0, 19)
    self.Handle.Position = UDim2.new(0, 3, 0.5, -9.5)
    self.Handle.BorderSizePixel = 0
    self.Handle.BackgroundColor3 = Color3.new(1, 1, 1)
    self.Handle.Parent = self.Track
    
    -- Create handle corner
    local handleCorner = Instance.new("UICorner")
    handleCorner.CornerRadius = UDim.new(0.5, 0)
    handleCorner.Parent = self.Handle
    
    -- Apply theme
    self:UpdateAppearance()
    
    -- Set up events
    self:SetupEvents()
end

function Toggle:SetupEvents()
    self.Track.MouseButton1Click:Connect(function()
        if not self.Properties.Disabled then
            self:SetValue(not self.Properties.Value)
        end
    end)
    
    -- Hover effects
    self.Track.MouseEnter:Connect(function()
        if not self.Properties.Disabled and self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Handle, {
                Size = UDim2.new(0, 21, 0, 21)
            }, 0.1)
        end
    end)
    
    self.Track.MouseLeave:Connect(function()
        if self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Handle, {
                Size = UDim2.new(0, 19, 0, 19)
            }, 0.1)
        end
    end)
end

function Toggle:SetValue(value)
    local oldValue = self.Properties.Value
    self.Properties.Value = value
    
    self:UpdateAppearance()
    
    if oldValue ~= value then
        self:FireCallback("OnToggled", value)
    end
end

function Toggle:UpdateAppearance()
    if not self.Track or not self.Handle then return end
    
    local theme = self.GUI and self.GUI:GetTheme()
    
    if self.Properties.Value then
        -- On state
        if theme then
            self.Track.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
        else
            self.Track.BackgroundColor3 = Color3.fromRGB(52, 152, 219)
        end
        
        if self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Handle, {
                Position = UDim2.new(1, -22, 0.5, -9.5)
            }, 0.2)
        else
            self.Handle.Position = UDim2.new(1, -22, 0.5, -9.5)
        end
    else
        -- Off state
        if theme then
            self.Track.BackgroundColor3 = theme.Border
        else
            self.Track.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
        end
        
        if self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Handle, {
                Position = UDim2.new(0, 3, 0.5, -9.5)
            }, 0.2)
        else
            self.Handle.Position = UDim2.new(0, 3, 0.5, -9.5)
        end
    end
    
    -- Disabled state
    if self.Properties.Disabled then
        self.Track.BackgroundTransparency = 0.5
        self.Handle.BackgroundTransparency = 0.5
    else
        self.Track.BackgroundTransparency = 0
        self.Handle.BackgroundTransparency = 0
    end
end

function Toggle:GetValue()
    return self.Properties.Value
end

function Toggle:SetDisabled(disabled)
    self.Properties.Disabled = disabled
    self:UpdateAppearance()
end

function Toggle:OnToggled(callback)
    table.insert(self.Callbacks.OnToggled, callback)
end

function Toggle:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in toggle callback: " .. tostring(error))
        end
    end
end

function Toggle:SetVisible(visible)
    if self.Container then
        self.Container.Visible = visible
    end
end

function Toggle:UpdateTheme(theme)
    self:UpdateAppearance()
end

function Toggle:Build(parent)
    if self.Container then
        self.Container.Parent = self.Properties.Parent or parent
    end
end

function Toggle:Destroy()
    if self.Container then
        self.Container:Destroy()
    end
    self.Callbacks = {}
end

return Toggle
