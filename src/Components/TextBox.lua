--[[
    TextBox Component - Input field with validation and styling
]]

local TextBox = {}
TextBox.__index = TextBox

local UserInputService = game:GetService("UserInputService")

function TextBox.new(properties, gui)
    local self = setmetatable({}, TextBox)
    
    -- Default properties
    self.Properties = {
        Text = properties.Text or "",
        PlaceholderText = properties.PlaceholderText or "Enter text...",
        Size = properties.Size or UDim2.new(0, 200, 0, 35),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        TextColor3 = properties.TextColor3,
        PlaceholderColor3 = properties.PlaceholderColor3,
        Font = properties.Font or Enum.Font.SourceSans,
        TextSize = properties.TextSize or 14,
        CornerRadius = properties.CornerRadius or 6,
        BorderSizePixel = properties.BorderSizePixel or 1,
        BorderColor3 = properties.BorderColor3,
        Theme = properties.Theme or "Surface",
        Validation = properties.Validation, -- "text", "number", "email"
        MaxLength = properties.MaxLength,
        Multiline = properties.Multiline or false,
        ClearTextOnFocus = properties.ClearTextOnFocus or false,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.TextBox = nil
    self.Callbacks = {
        OnTextChanged = {},
        OnFocused = {},
        OnFocusLost = {},
        OnValidation = {}
    }
    
    self:Create()
    return self
end

function TextBox:Create()
    -- Create main textbox
    self.TextBox = Instance.new("TextBox")
    self.TextBox.Name = "TextBox"
    self.TextBox.Text = self.Properties.Text
    self.TextBox.PlaceholderText = self.Properties.PlaceholderText
    self.TextBox.Size = self.Properties.Size
    self.TextBox.Position = self.Properties.Position
    self.TextBox.Font = self.Properties.Font
    self.TextBox.TextSize = self.Properties.TextSize
    self.TextBox.BorderSizePixel = self.Properties.BorderSizePixel
    self.TextBox.ClearTextOnFocus = self.Properties.ClearTextOnFocus
    self.TextBox.MultiLine = self.Properties.Multiline
    self.TextBox.TextXAlignment = Enum.TextXAlignment.Left
    self.TextBox.TextYAlignment = self.Properties.Multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
    
    -- Apply custom colors or theme
    if self.Properties.BackgroundColor3 then
        self.TextBox.BackgroundColor3 = self.Properties.BackgroundColor3
    end
    
    if self.Properties.TextColor3 then
        self.TextBox.TextColor3 = self.Properties.TextColor3
    end
    
    if self.Properties.PlaceholderColor3 then
        self.TextBox.PlaceholderColor3 = self.Properties.PlaceholderColor3
    end
    
    if self.Properties.BorderColor3 then
        self.TextBox.BorderColor3 = self.Properties.BorderColor3
    end
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        self.GUI.Themes:ApplyTheme(self.TextBox, self.Properties.Theme)
    end
    
    -- Create corner radius
    if self.Properties.CornerRadius > 0 then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        corner.Parent = self.TextBox
    end
    
    -- Add padding
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.PaddingTop = UDim.new(0, 4)
    padding.PaddingBottom = UDim.new(0, 4)
    padding.Parent = self.TextBox
    
    -- Set up events
    self:SetupEvents()
end

function TextBox:SetupEvents()
    -- Text changed event
    self.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
        local text = self.TextBox.Text
        
        -- Apply max length
        if self.Properties.MaxLength and string.len(text) > self.Properties.MaxLength then
            text = string.sub(text, 1, self.Properties.MaxLength)
            self.TextBox.Text = text
        end
        
        -- Validate input
        local isValid = self:ValidateText(text)
        self:FireCallback("OnValidation", text, isValid)
        
        -- Update border color based on validation
        if self.GUI and self.GUI.Themes then
            local theme = self.GUI:GetTheme()
            if isValid then
                self.TextBox.BorderColor3 = theme.Border
            else
                self.TextBox.BorderColor3 = theme.Danger
            end
        end
        
        self:FireCallback("OnTextChanged", text)
    end)
    
    -- Focus events
    self.TextBox.Focused:Connect(function()
        self:FireCallback("OnFocused")
        
        -- Animate focus
        if self.GUI and self.GUI.Animations then
            local theme = self.GUI:GetTheme()
            self.GUI.Animations:Tween(self.TextBox, {
                BorderColor3 = theme.Primary,
                BorderSizePixel = 2
            }, 0.2)
        end
    end)
    
    self.TextBox.FocusLost:Connect(function(enterPressed)
        self:FireCallback("OnFocusLost", enterPressed)
        
        -- Animate focus lost
        if self.GUI and self.GUI.Animations then
            local theme = self.GUI:GetTheme()
            self.GUI.Animations:Tween(self.TextBox, {
                BorderColor3 = theme.Border,
                BorderSizePixel = self.Properties.BorderSizePixel
            }, 0.2)
        end
    end)
end

function TextBox:ValidateText(text)
    if not self.Properties.Validation then
        return true
    end
    
    if self.Properties.Validation == "text" then
        return string.len(text) > 0
    elseif self.Properties.Validation == "number" then
        return tonumber(text) ~= nil
    elseif self.Properties.Validation == "email" then
        local pattern = "^[%w%._%+%-]+@[%w%._%+%-]+%.%w+$"
        return string.match(text, pattern) ~= nil
    end
    
    return true
end

function TextBox:OnTextChanged(callback)
    table.insert(self.Callbacks.OnTextChanged, callback)
end

function TextBox:OnFocused(callback)
    table.insert(self.Callbacks.OnFocused, callback)
end

function TextBox:OnFocusLost(callback)
    table.insert(self.Callbacks.OnFocusLost, callback)
end

function TextBox:OnValidation(callback)
    table.insert(self.Callbacks.OnValidation, callback)
end

function TextBox:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in textbox callback: " .. tostring(error))
        end
    end
end

function TextBox:SetText(text)
    self.Properties.Text = text
    if self.TextBox then
        self.TextBox.Text = text
    end
end

function TextBox:GetText()
    return self.TextBox and self.TextBox.Text or self.Properties.Text
end

function TextBox:SetPlaceholderText(text)
    self.Properties.PlaceholderText = text
    if self.TextBox then
        self.TextBox.PlaceholderText = text
    end
end

function TextBox:SetVisible(visible)
    if self.TextBox then
        self.TextBox.Visible = visible
    end
end

function TextBox:IsVisible()
    return self.TextBox and self.TextBox.Visible
end

function TextBox:SetPosition(position)
    self.Properties.Position = position
    if self.TextBox then
        self.TextBox.Position = position
    end
end

function TextBox:SetSize(size)
    self.Properties.Size = size
    if self.TextBox then
        self.TextBox.Size = size
    end
end

function TextBox:Focus()
    if self.TextBox then
        self.TextBox:CaptureFocus()
    end
end

function TextBox:ReleaseFocus()
    if self.TextBox then
        self.TextBox:ReleaseFocus()
    end
end

function TextBox:UpdateTheme(theme)
    if self.TextBox then
        self.GUI.Themes:ApplyTheme(self.TextBox, self.Properties.Theme)
    end
end

function TextBox:Build(parent)
    if self.TextBox then
        self.TextBox.Parent = self.Properties.Parent or parent
    end
end

function TextBox:Destroy()
    if self.TextBox then
        self.TextBox:Destroy()
    end
    self.Callbacks = {}
end

return TextBox
