--[[
    ScrollingFrame Component - Scrollable container
]]

local ScrollingFrame = {}
ScrollingFrame.__index = ScrollingFrame

function ScrollingFrame.new(properties, gui)
    local self = setmetatable({}, ScrollingFrame)
    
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
        ScrollBarThickness = properties.ScrollBarThickness or 12,
        ScrollBarImageColor3 = properties.ScrollBarImageColor3,
        ScrollBarImageTransparency = properties.ScrollBarImageTransparency or 0,
        CanvasSize = properties.CanvasSize or UDim2.new(0, 0, 2, 0),
        ScrollingDirection = properties.ScrollingDirection or Enum.ScrollingDirection.XY,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.ScrollingFrame = nil
    
    self:Create()
    return self
end

function ScrollingFrame:Create()
    -- Create main scrolling frame
    self.ScrollingFrame = Instance.new("ScrollingFrame")
    self.ScrollingFrame.Name = "ScrollingFrame"
    self.ScrollingFrame.Size = self.Properties.Size
    self.ScrollingFrame.Position = self.Properties.Position
    self.ScrollingFrame.BackgroundTransparency = self.Properties.BackgroundTransparency
    self.ScrollingFrame.BorderSizePixel = self.Properties.BorderSizePixel
    self.ScrollingFrame.ScrollBarThickness = self.Properties.ScrollBarThickness
    self.ScrollingFrame.ScrollBarImageTransparency = self.Properties.ScrollBarImageTransparency
    self.ScrollingFrame.CanvasSize = self.Properties.CanvasSize
    self.ScrollingFrame.ScrollingDirection = self.Properties.ScrollingDirection
    
    -- Apply custom colors or theme
    if self.Properties.BackgroundColor3 then
        self.ScrollingFrame.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    
    if self.Properties.BorderColor3 then
        self.ScrollingFrame.BorderColor3 = self.Properties.BorderColor3
    end
    
    if self.Properties.ScrollBarImageColor3 then
        self.ScrollingFrame.ScrollBarImageColor3 = self.Properties.ScrollBarImageColor3
    end
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        self.GUI.Themes:ApplyTheme(self.ScrollingFrame, self.Properties.Theme)
        local theme = self.GUI:GetTheme()
        self.ScrollingFrame.ScrollBarImageColor3 = theme.Secondary
    end
    
    -- Create corner radius
    if self.Properties.CornerRadius > 0 then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        corner.Parent = self.ScrollingFrame
    end
    
    -- Add UI list layout for automatic sizing
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 5)
    listLayout.Parent = self.ScrollingFrame
    
    -- Update canvas size when content changes
    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        self.ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
    end)
end

function ScrollingFrame:SetVisible(visible)
    if self.ScrollingFrame then
        self.ScrollingFrame.Visible = visible
    end
end

function ScrollingFrame:IsVisible()
    return self.ScrollingFrame and self.ScrollingFrame.Visible
end

function ScrollingFrame:SetPosition(position)
    self.Properties.Position = position
    if self.ScrollingFrame then
        self.ScrollingFrame.Position = position
    end
end

function ScrollingFrame:SetSize(size)
    self.Properties.Size = size
    if self.ScrollingFrame then
        self.ScrollingFrame.Size = size
    end
end

function ScrollingFrame:SetCanvasSize(canvasSize)
    self.Properties.CanvasSize = canvasSize
    if self.ScrollingFrame then
        self.ScrollingFrame.CanvasSize = canvasSize
    end
end

function ScrollingFrame:UpdateTheme(theme)
    if self.ScrollingFrame then
        self.GUI.Themes:ApplyTheme(self.ScrollingFrame, self.Properties.Theme)
        self.ScrollingFrame.ScrollBarImageColor3 = theme.Secondary
    end
end

function ScrollingFrame:Build(parent)
    if self.ScrollingFrame then
        self.ScrollingFrame.Parent = self.Properties.Parent or parent
    end
end

function ScrollingFrame:Destroy()
    if self.ScrollingFrame then
        self.ScrollingFrame:Destroy()
    end
end

return ScrollingFrame
