--[[
    Notification Component - Toast notifications
]]

local Notification = {}
Notification.__index = Notification

local TweenService = game:GetService("TweenService")

function Notification.new(properties, gui)
    local self = setmetatable({}, Notification)
    
    -- Default properties
    self.Properties = {
        Text = properties.Text or "Notification",
        Duration = properties.Duration or 3,
        Type = properties.Type or "Info", -- "Info", "Success", "Warning", "Error"
        Position = properties.Position or "TopRight", -- "TopRight", "TopLeft", "BottomRight", "BottomLeft"
        Size = properties.Size or UDim2.new(0, 300, 0, 60),
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Container = nil
    self.IsVisible = false
    
    self:Create()
    return self
end

function Notification:Create()
    -- Create container
    self.Container = Instance.new("Frame")
    self.Container.Name = "Notification"
    self.Container.Size = self.Properties.Size
    self.Container.BorderSizePixel = 0
    self.Container.ZIndex = 200
    self.Container.Visible = false
    
    -- Position based on type
    self:SetPosition()
    
    -- Apply theme based on type
    self:ApplyTypeTheme()
    
    -- Create corner
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = self.Container
    
    -- Create text label
    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "Text"
    textLabel.Size = UDim2.new(1, -20, 1, 0)
    textLabel.Position = UDim2.new(0, 10, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = self.Properties.Text
    textLabel.Font = Enum.Font.SourceSans
    textLabel.TextSize = 14
    textLabel.TextColor3 = Color3.new(1, 1, 1)
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.TextYAlignment = Enum.TextYAlignment.Center
    textLabel.TextWrapped = true
    textLabel.ZIndex = 201
    textLabel.Parent = self.Container
    
    -- Create close button
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 20, 0, 20)
    closeButton.Position = UDim2.new(1, -25, 0, 5)
    closeButton.BackgroundTransparency = 1
    closeButton.Text = "×"
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.TextSize = 16
    closeButton.TextColor3 = Color3.new(1, 1, 1)
    closeButton.ZIndex = 201
    closeButton.Parent = self.Container
    
    closeButton.MouseButton1Click:Connect(function()
        self:Hide()
    end)
end

function Notification:SetPosition()
    local position
    if self.Properties.Position == "TopRight" then
        position = UDim2.new(1, -320, 0, 20)
    elseif self.Properties.Position == "TopLeft" then
        position = UDim2.new(0, 20, 0, 20)
    elseif self.Properties.Position == "BottomRight" then
        position = UDim2.new(1, -320, 1, -80)
    elseif self.Properties.Position == "BottomLeft" then
        position = UDim2.new(0, 20, 1, -80)
    else
        position = UDim2.new(1, -320, 0, 20)
    end
    
    self.Container.Position = position
end

function Notification:ApplyTypeTheme()
    local color
    if self.Properties.Type == "Success" then
        color = Color3.fromRGB(46, 204, 113)
    elseif self.Properties.Type == "Warning" then
        color = Color3.fromRGB(241, 196, 15)
    elseif self.Properties.Type == "Error" then
        color = Color3.fromRGB(231, 76, 60)
    else -- Info
        color = Color3.fromRGB(52, 152, 219)
    end
    
    self.Container.BackgroundColor3 = color
end

function Notification:Show()
    if not self.IsVisible then
        self.IsVisible = true
        self.Container.Visible = true
        
        -- Animate in
        if self.GUI and self.GUI.Animations then
            local startPos = self.Container.Position
            local slideOffset = self.Properties.Position:find("Right") and UDim2.new(0, 320, 0, 0) or UDim2.new(0, -320, 0, 0)
            
            self.Container.Position = UDim2.new(startPos.X.Scale + slideOffset.X.Scale, startPos.X.Offset + slideOffset.X.Offset, startPos.Y.Scale, startPos.Y.Offset)
            
            self.GUI.Animations:Tween(self.Container, {
                Position = startPos
            }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end
        
        -- Auto hide after duration
        if self.Properties.Duration > 0 then
            wait(self.Properties.Duration)
            self:Hide()
        end
    end
end

function Notification:Hide()
    if self.IsVisible then
        self.IsVisible = false
        
        -- Animate out
        if self.GUI and self.GUI.Animations then
            local currentPos = self.Container.Position
            local slideOffset = self.Properties.Position:find("Right") and UDim2.new(0, 320, 0, 0) or UDim2.new(0, -320, 0, 0)
            
            self.GUI.Animations:Tween(self.Container, {
                Position = UDim2.new(currentPos.X.Scale + slideOffset.X.Scale, currentPos.X.Offset + slideOffset.X.Offset, currentPos.Y.Scale, currentPos.Y.Offset)
            }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In, function()
                self.Container.Visible = false
            end)
        else
            self.Container.Visible = false
        end
    end
end

function Notification:Build(parent)
    if self.Container then
        self.Container.Parent = self.Properties.Parent or parent
    end
end

function Notification:Destroy()
    if self.Container then
        self.Container:Destroy()
    end
end

return Notification
