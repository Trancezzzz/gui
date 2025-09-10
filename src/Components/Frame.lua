--[[
    Frame Component - Container frame with styling options
]]

local Frame = {}
Frame.__index = Frame

function Frame.new(properties, gui)
    local self = setmetatable({}, Frame)
    
    -- Default properties
    self.Properties = {
        Size = properties.Size or UDim2.new(0, 200, 0, 150),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        BackgroundTransparency = properties.BackgroundTransparency or 0,
        BorderSizePixel = properties.BorderSizePixel or 0,
        BorderColor3 = properties.BorderColor3,
        CornerRadius = properties.CornerRadius or 0,
        Theme = properties.Theme or "Surface",
        Gradient = properties.Gradient,
        Shadow = properties.Shadow or false,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Frame = nil
    
    self:Create()
    return self
end

function Frame:Create()
    -- Create main frame
    self.Frame = Instance.new("Frame")
    self.Frame.Name = "Frame"
    self.Frame.Size = self.Properties.Size
    self.Frame.Position = self.Properties.Position
    self.Frame.BackgroundTransparency = self.Properties.BackgroundTransparency
    self.Frame.BorderSizePixel = self.Properties.BorderSizePixel
    
    -- Apply custom colors or theme
    if self.Properties.BackgroundColor3 then
        self.Frame.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    
    if self.Properties.BorderColor3 then
        self.Frame.BorderColor3 = self.Properties.BorderColor3
    end
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        self.GUI.Themes:ApplyTheme(self.Frame, self.Properties.Theme)
    end
    
    -- Create corner radius
    if self.Properties.CornerRadius > 0 then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        corner.Parent = self.Frame
    end
    
    -- Create gradient
    if self.Properties.Gradient then
        self:CreateGradient()
    end
    
    -- Create shadow
    if self.Properties.Shadow then
        self:CreateShadow()
    end
end

function Frame:CreateGradient()
    local gradient = Instance.new("UIGradient")
    
    if type(self.Properties.Gradient) == "table" then
        if self.Properties.Gradient.Color then
            gradient.Color = self.Properties.Gradient.Color
        elseif self.Properties.Gradient.StartColor and self.Properties.Gradient.EndColor then
            gradient.Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, self.Properties.Gradient.StartColor),
                ColorSequenceKeypoint.new(1, self.Properties.Gradient.EndColor)
            }
        end
        
        gradient.Rotation = self.Properties.Gradient.Rotation or 0
        gradient.Transparency = self.Properties.Gradient.Transparency or NumberSequence.new(0)
    end
    
    gradient.Parent = self.Frame
end

function Frame:CreateShadow()
    local shadow = Instance.new("Frame")
    shadow.Name = "Shadow"
    shadow.BackgroundColor3 = Color3.new(0, 0, 0)
    shadow.BackgroundTransparency = 0.8
    shadow.BorderSizePixel = 0
    shadow.Size = UDim2.new(1, 4, 1, 4)
    shadow.Position = UDim2.new(0, 2, 0, 2)
    shadow.ZIndex = self.Frame.ZIndex - 1
    shadow.Parent = self.Frame.Parent
    
    -- Create corner for shadow
    if self.Properties.CornerRadius > 0 then
        local shadowCorner = Instance.new("UICorner")
        shadowCorner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        shadowCorner.Parent = shadow
    end
    
    self.Shadow = shadow
end

function Frame:SetVisible(visible)
    if self.Frame then
        self.Frame.Visible = visible
        if self.Shadow then
            self.Shadow.Visible = visible
        end
    end
end

function Frame:IsVisible()
    return self.Frame and self.Frame.Visible
end

function Frame:SetPosition(position)
    self.Properties.Position = position
    if self.Frame then
        self.Frame.Position = position
        if self.Shadow then
            self.Shadow.Position = UDim2.new(position.X.Scale, position.X.Offset + 2, position.Y.Scale, position.Y.Offset + 2)
        end
    end
end

function Frame:SetSize(size)
    self.Properties.Size = size
    if self.Frame then
        self.Frame.Size = size
    end
end

function Frame:SetBackgroundColor3(color)
    self.Properties.BackgroundColor3 = color
    if self.Frame then
        self.Frame.BackgroundColor3 = color
    end
end

function Frame:SetBackgroundTransparency(transparency)
    self.Properties.BackgroundTransparency = transparency
    if self.Frame then
        self.Frame.BackgroundTransparency = transparency
    end
end

function Frame:UpdateTheme(theme)
    if self.Frame then
        self.GUI.Themes:ApplyTheme(self.Frame, self.Properties.Theme)
    end
end

function Frame:Build(parent)
    if self.Frame then
        self.Frame.Parent = self.Properties.Parent or parent
        if self.Shadow then
            self.Shadow.Parent = self.Properties.Parent or parent
        end
    end
end

function Frame:Destroy()
    if self.Frame then
        self.Frame:Destroy()
    end
    if self.Shadow then
        self.Shadow:Destroy()
    end
end

return Frame
