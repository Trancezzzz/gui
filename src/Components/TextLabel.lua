--[[
    TextLabel Component - Styled text display
]]

local TextLabel = {}
TextLabel.__index = TextLabel

function TextLabel.new(properties, gui)
    local self = setmetatable({}, TextLabel)
    
    -- Default properties
    self.Properties = {
        Text = properties.Text or "Label",
        Size = properties.Size or UDim2.new(0, 200, 0, 30),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        BackgroundTransparency = properties.BackgroundTransparency or 1,
        TextColor3 = properties.TextColor3,
        Font = properties.Font or Enum.Font.SourceSans,
        TextSize = properties.TextSize or 14,
        TextXAlignment = properties.TextXAlignment or Enum.TextXAlignment.Left,
        TextYAlignment = properties.TextYAlignment or Enum.TextYAlignment.Center,
        TextWrapped = properties.TextWrapped or false,
        TextScaled = properties.TextScaled or false,
        CornerRadius = properties.CornerRadius or 0,
        BorderSizePixel = properties.BorderSizePixel or 0,
        BorderColor3 = properties.BorderColor3,
        Theme = properties.Theme or "Text",
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Label = nil
    
    self:Create()
    return self
end

function TextLabel:Create()
    -- Create main label
    self.Label = Instance.new("TextLabel")
    self.Label.Name = "TextLabel"
    self.Label.Text = self.Properties.Text
    self.Label.Size = self.Properties.Size
    self.Label.Position = self.Properties.Position
    self.Label.BackgroundTransparency = self.Properties.BackgroundTransparency
    self.Label.Font = self.Properties.Font
    self.Label.TextSize = self.Properties.TextSize
    self.Label.TextXAlignment = self.Properties.TextXAlignment
    self.Label.TextYAlignment = self.Properties.TextYAlignment
    self.Label.TextWrapped = self.Properties.TextWrapped
    self.Label.TextScaled = self.Properties.TextScaled
    self.Label.BorderSizePixel = self.Properties.BorderSizePixel
    
    -- Apply custom colors or theme
    if self.Properties.BackgroundColor3 then
        self.Label.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    
    if self.Properties.TextColor3 then
        self.Label.TextColor3 = self.Properties.TextColor3
    end
    
    if self.Properties.BorderColor3 then
        self.Label.BorderColor3 = self.Properties.BorderColor3
    end
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.Label.TextColor3 = theme[self.Properties.Theme] or theme.Text
        if self.Properties.BackgroundColor3 == nil and self.Properties.BackgroundTransparency < 1 then
            self.Label.BackgroundColor3 = theme.Surface
        end
    end
    
    -- Create corner radius
    if self.Properties.CornerRadius > 0 then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        corner.Parent = self.Label
    end
end

function TextLabel:SetText(text)
    self.Properties.Text = text
    if self.Label then
        self.Label.Text = text
    end
end

function TextLabel:GetText()
    return self.Properties.Text
end

function TextLabel:SetVisible(visible)
    if self.Label then
        self.Label.Visible = visible
    end
end

function TextLabel:IsVisible()
    return self.Label and self.Label.Visible
end

function TextLabel:SetPosition(position)
    self.Properties.Position = position
    if self.Label then
        self.Label.Position = position
    end
end

function TextLabel:SetSize(size)
    self.Properties.Size = size
    if self.Label then
        self.Label.Size = size
    end
end

function TextLabel:SetTextColor3(color)
    self.Properties.TextColor3 = color
    if self.Label then
        self.Label.TextColor3 = color
    end
end

function TextLabel:UpdateTheme(theme)
    if self.Label then
        self.Label.TextColor3 = theme[self.Properties.Theme] or theme.Text
        if self.Properties.BackgroundColor3 == nil and self.Properties.BackgroundTransparency < 1 then
            self.Label.BackgroundColor3 = theme.Surface
        end
    end
end

function TextLabel:Build(parent)
    if self.Label then
        self.Label.Parent = self.Properties.Parent or parent
    end
end

function TextLabel:Destroy()
    if self.Label then
        self.Label:Destroy()
    end
end

return TextLabel
