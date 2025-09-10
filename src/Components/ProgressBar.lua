--[[
    ProgressBar Component - Progress indicator
]]

local ProgressBar = {}
ProgressBar.__index = ProgressBar

function ProgressBar.new(properties, gui)
    local self = setmetatable({}, ProgressBar)
    
    -- Default properties
    self.Properties = {
        Value = properties.Value or 0,
        MaxValue = properties.MaxValue or 100,
        Size = properties.Size or UDim2.new(0, 200, 0, 20),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        FillColor3 = properties.FillColor3,
        Theme = properties.Theme or "Primary",
        ShowText = properties.ShowText ~= false,
        Text = properties.Text or "{value}/{max} ({percent}%)",
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Container = nil
    self.Track = nil
    self.Fill = nil
    self.TextLabel = nil
    
    self:Create()
    return self
end

function ProgressBar:Create()
    -- Create container
    self.Container = Instance.new("Frame")
    self.Container.Name = "ProgressBarContainer"
    self.Container.Size = self.Properties.Size
    self.Container.Position = self.Properties.Position
    self.Container.BackgroundTransparency = 1
    
    -- Create track
    self.Track = Instance.new("Frame")
    self.Track.Name = "Track"
    self.Track.Size = UDim2.new(1, 0, 1, 0)
    self.Track.Position = UDim2.new(0, 0, 0, 0)
    self.Track.BorderSizePixel = 0
    self.Track.Parent = self.Container
    
    -- Create track corner
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(0, 4)
    trackCorner.Parent = self.Track
    
    -- Create fill
    self.Fill = Instance.new("Frame")
    self.Fill.Name = "Fill"
    self.Fill.Size = UDim2.new(0, 0, 1, 0)
    self.Fill.Position = UDim2.new(0, 0, 0, 0)
    self.Fill.BorderSizePixel = 0
    self.Fill.Parent = self.Track
    
    -- Create fill corner
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = self.Fill
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.Track.BackgroundColor3 = theme.Border
        self.Fill.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
    end
    
    -- Apply custom colors
    if self.Properties.BackgroundColor3 then
        self.Track.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    if self.Properties.FillColor3 then
        self.Fill.BackgroundColor3 = self.Properties.FillColor3
    end
    
    -- Create text label
    if self.Properties.ShowText then
        self.TextLabel = Instance.new("TextLabel")
        self.TextLabel.Name = "TextLabel"
        self.TextLabel.Size = UDim2.new(1, 0, 1, 0)
        self.TextLabel.Position = UDim2.new(0, 0, 0, 0)
        self.TextLabel.BackgroundTransparency = 1
        self.TextLabel.Font = Enum.Font.SourceSans
        self.TextLabel.TextSize = 12
        self.TextLabel.TextXAlignment = Enum.TextXAlignment.Center
        self.TextLabel.TextYAlignment = Enum.TextYAlignment.Center
        self.TextLabel.ZIndex = 2
        self.TextLabel.Parent = self.Container
        
        if self.GUI and self.GUI.Themes then
            local theme = self.GUI:GetTheme()
            self.TextLabel.TextColor3 = theme.Text
        end
    end
    
    -- Set initial value
    self:SetValue(self.Properties.Value)
end

function ProgressBar:SetValue(value)
    value = math.max(0, math.min(self.Properties.MaxValue, value))
    self.Properties.Value = value
    
    -- Update fill
    local percentage = value / self.Properties.MaxValue
    if self.Fill then
        if self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Fill, {
                Size = UDim2.new(percentage, 0, 1, 0)
            }, 0.3)
        else
            self.Fill.Size = UDim2.new(percentage, 0, 1, 0)
        end
    end
    
    -- Update text
    if self.TextLabel then
        local text = self.Properties.Text
        text = string.gsub(text, "{value}", tostring(value))
        text = string.gsub(text, "{max}", tostring(self.Properties.MaxValue))
        text = string.gsub(text, "{percent}", tostring(math.floor(percentage * 100)))
        self.TextLabel.Text = text
    end
end

function ProgressBar:GetValue()
    return self.Properties.Value
end

function ProgressBar:SetMaxValue(maxValue)
    self.Properties.MaxValue = maxValue
    self:SetValue(self.Properties.Value) -- Re-calculate percentage
end

function ProgressBar:SetVisible(visible)
    if self.Container then
        self.Container.Visible = visible
    end
end

function ProgressBar:UpdateTheme(theme)
    if self.Track then
        self.Track.BackgroundColor3 = theme.Border
    end
    if self.Fill then
        self.Fill.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
    end
    if self.TextLabel then
        self.TextLabel.TextColor3 = theme.Text
    end
end

function ProgressBar:Build(parent)
    if self.Container then
        self.Container.Parent = self.Properties.Parent or parent
    end
end

function ProgressBar:Destroy()
    if self.Container then
        self.Container:Destroy()
    end
end

return ProgressBar
