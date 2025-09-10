--[[
    ImageLabel Component - Image display with effects
]]

local ImageLabel = {}
ImageLabel.__index = ImageLabel

function ImageLabel.new(properties, gui)
    local self = setmetatable({}, ImageLabel)
    
    -- Default properties
    self.Properties = {
        Image = properties.Image or "",
        Size = properties.Size or UDim2.new(0, 100, 0, 100),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        BackgroundTransparency = properties.BackgroundTransparency or 1,
        ImageColor3 = properties.ImageColor3 or Color3.new(1, 1, 1),
        ImageTransparency = properties.ImageTransparency or 0,
        ScaleType = properties.ScaleType or Enum.ScaleType.Fit,
        CornerRadius = properties.CornerRadius or 0,
        BorderSizePixel = properties.BorderSizePixel or 0,
        BorderColor3 = properties.BorderColor3,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.ImageLabel = nil
    
    self:Create()
    return self
end

function ImageLabel:Create()
    -- Create main image label
    self.ImageLabel = Instance.new("ImageLabel")
    self.ImageLabel.Name = "ImageLabel"
    self.ImageLabel.Image = self.Properties.Image
    self.ImageLabel.Size = self.Properties.Size
    self.ImageLabel.Position = self.Properties.Position
    self.ImageLabel.BackgroundTransparency = self.Properties.BackgroundTransparency
    self.ImageLabel.ImageColor3 = self.Properties.ImageColor3
    self.ImageLabel.ImageTransparency = self.Properties.ImageTransparency
    self.ImageLabel.ScaleType = self.Properties.ScaleType
    self.ImageLabel.BorderSizePixel = self.Properties.BorderSizePixel
    
    -- Apply custom colors
    if self.Properties.BackgroundColor3 then
        self.ImageLabel.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    
    if self.Properties.BorderColor3 then
        self.ImageLabel.BorderColor3 = self.Properties.BorderColor3
    end
    
    -- Create corner radius
    if self.Properties.CornerRadius > 0 then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        corner.Parent = self.ImageLabel
    end
end

function ImageLabel:SetImage(image)
    self.Properties.Image = image
    if self.ImageLabel then
        self.ImageLabel.Image = image
    end
end

function ImageLabel:GetImage()
    return self.Properties.Image
end

function ImageLabel:SetVisible(visible)
    if self.ImageLabel then
        self.ImageLabel.Visible = visible
    end
end

function ImageLabel:IsVisible()
    return self.ImageLabel and self.ImageLabel.Visible
end

function ImageLabel:SetPosition(position)
    self.Properties.Position = position
    if self.ImageLabel then
        self.ImageLabel.Position = position
    end
end

function ImageLabel:SetSize(size)
    self.Properties.Size = size
    if self.ImageLabel then
        self.ImageLabel.Size = size
    end
end

function ImageLabel:SetImageColor3(color)
    self.Properties.ImageColor3 = color
    if self.ImageLabel then
        self.ImageLabel.ImageColor3 = color
    end
end

function ImageLabel:SetImageTransparency(transparency)
    self.Properties.ImageTransparency = transparency
    if self.ImageLabel then
        self.ImageLabel.ImageTransparency = transparency
    end
end

function ImageLabel:Build(parent)
    if self.ImageLabel then
        self.ImageLabel.Parent = self.Properties.Parent or parent
    end
end

function ImageLabel:Destroy()
    if self.ImageLabel then
        self.ImageLabel:Destroy()
    end
end

return ImageLabel
