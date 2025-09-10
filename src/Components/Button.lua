--[[
    Button Component - Interactive button with hover effects and animations
]]

local Button = {}
Button.__index = Button

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

function Button.new(properties, gui)
    local self = setmetatable({}, Button)
    
    -- Default properties
    self.Properties = {
        Text = properties.Text or "Button",
        Size = properties.Size or UDim2.new(0, 100, 0, 35),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        TextColor3 = properties.TextColor3,
        Font = properties.Font or Enum.Font.SourceSans,
        TextSize = properties.TextSize or 14,
        CornerRadius = properties.CornerRadius or 6,
        BorderSizePixel = properties.BorderSizePixel or 0,
        BorderColor3 = properties.BorderColor3,
        Theme = properties.Theme or "Primary",
        Animation = properties.Animation ~= false,
        Disabled = properties.Disabled or false,
        Icon = properties.Icon,
        IconSize = properties.IconSize or 16,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Button = nil
    self.Callbacks = {
        OnClick = {},
        OnHover = {},
        OnLeave = {}
    }
    
    self:Create()
    return self
end

function Button:Create()
    -- Create main button
    self.Button = Instance.new("TextButton")
    self.Button.Name = "Button"
    self.Button.Text = self.Properties.Text
    self.Button.Size = self.Properties.Size
    self.Button.Position = self.Properties.Position
    self.Button.Font = self.Properties.Font
    self.Button.TextSize = self.Properties.TextSize
    self.Button.BorderSizePixel = self.Properties.BorderSizePixel
    self.Button.AutoButtonColor = false
    
    -- Apply theme or custom colors
    if self.Properties.BackgroundColor3 then
        self.Button.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    
    if self.Properties.TextColor3 then
        self.Button.TextColor3 = self.Properties.TextColor3
    end
    
    if self.Properties.BorderColor3 then
        self.Button.BorderColor3 = self.Properties.BorderColor3
    end
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        self.GUI.Themes:ApplyTheme(self.Button, self.Properties.Theme)
    end
    
    -- Create corner radius
    if self.Properties.CornerRadius > 0 then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        corner.Parent = self.Button
    end
    
    -- Create icon if specified
    if self.Properties.Icon then
        self:CreateIcon()
    end
    
    -- Set up events
    self:SetupEvents()
    
    -- Apply disabled state
    if self.Properties.Disabled then
        self:SetDisabled(true)
    end
end

function Button:CreateIcon()
    local icon = Instance.new("ImageLabel")
    icon.Name = "Icon"
    icon.Size = UDim2.new(0, self.Properties.IconSize, 0, self.Properties.IconSize)
    icon.Position = UDim2.new(0, 8, 0.5, -self.Properties.IconSize/2)
    icon.BackgroundTransparency = 1
    icon.Image = self.Properties.Icon
    icon.ImageColor3 = self.Button.TextColor3
    icon.Parent = self.Button
    
    -- Adjust text position to accommodate icon
    self.Button.TextXAlignment = Enum.TextXAlignment.Left
    local textPadding = Instance.new("UIPadding")
    textPadding.PaddingLeft = UDim.new(0, self.Properties.IconSize + 16)
    textPadding.Parent = self.Button
end

function Button:SetupEvents()
    -- Click event
    self.Button.MouseButton1Click:Connect(function()
        if not self.Properties.Disabled then
            self:FireCallback("OnClick")
            
            if self.Properties.Animation and self.GUI and self.GUI.Animations then
                self.GUI.Animations:PlayPreset(self.Button, "Press")
            end
        end
    end)
    
    -- Hover events
    self.Button.MouseEnter:Connect(function()
        if not self.Properties.Disabled then
            self:FireCallback("OnHover")
            
            if self.Properties.Animation and self.GUI and self.GUI.Animations then
                local theme = self.GUI:GetTheme()
                local hoverColor = self:GetHoverColor(self.Button.BackgroundColor3)
                
                self.GUI.Animations:Tween(self.Button, {
                    BackgroundColor3 = hoverColor
                }, 0.15)
            end
        end
    end)
    
    self.Button.MouseLeave:Connect(function()
        if not self.Properties.Disabled then
            self:FireCallback("OnLeave")
            
            if self.Properties.Animation and self.GUI and self.GUI.Animations then
                local originalColor = self.Properties.BackgroundColor3
                if not originalColor and self.GUI and self.GUI.Themes then
                    local theme = self.GUI:GetTheme()
                    originalColor = theme[self.Properties.Theme] or theme.Primary
                end
                
                self.GUI.Animations:Tween(self.Button, {
                    BackgroundColor3 = originalColor
                }, 0.15)
            end
        end
    end)
end

function Button:GetHoverColor(baseColor)
    -- Lighten or darken the color for hover effect
    local h, s, v = Color3.toHSV(baseColor)
    local newV = math.min(1, v + 0.1)
    return Color3.fromHSV(h, s, newV)
end

function Button:OnClick(callback)
    table.insert(self.Callbacks.OnClick, callback)
end

function Button:OnHover(callback)
    table.insert(self.Callbacks.OnHover, callback)
end

function Button:OnLeave(callback)
    table.insert(self.Callbacks.OnLeave, callback)
end

function Button:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in button callback: " .. tostring(error))
        end
    end
end

function Button:SetText(text)
    self.Properties.Text = text
    if self.Button then
        self.Button.Text = text
    end
end

function Button:GetText()
    return self.Properties.Text
end

function Button:SetDisabled(disabled)
    self.Properties.Disabled = disabled
    
    if self.Button then
        if disabled then
            self.Button.BackgroundTransparency = 0.5
            self.Button.TextTransparency = 0.5
        else
            self.Button.BackgroundTransparency = 0
            self.Button.TextTransparency = 0
        end
    end
end

function Button:IsDisabled()
    return self.Properties.Disabled
end

function Button:SetVisible(visible)
    if self.Button then
        self.Button.Visible = visible
    end
end

function Button:IsVisible()
    return self.Button and self.Button.Visible
end

function Button:SetPosition(position)
    self.Properties.Position = position
    if self.Button then
        self.Button.Position = position
    end
end

function Button:SetSize(size)
    self.Properties.Size = size
    if self.Button then
        self.Button.Size = size
    end
end

function Button:UpdateTheme(theme)
    if self.Button then
        self.GUI.Themes:ApplyTheme(self.Button, self.Properties.Theme)
    end
end

function Button:Build(parent)
    if self.Button then
        self.Button.Parent = self.Properties.Parent or parent
    end
end

function Button:Destroy()
    if self.Button then
        self.Button:Destroy()
    end
    self.Callbacks = {}
end

return Button
