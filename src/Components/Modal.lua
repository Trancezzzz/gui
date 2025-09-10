--[[
    Modal Component - Popup dialog with overlay
]]

local Modal = {}
Modal.__index = Modal

function Modal.new(properties, gui)
    local self = setmetatable({}, Modal)
    
    -- Default properties
    self.Properties = {
        Title = properties.Title or "Modal",
        Content = properties.Content or "Modal content goes here.",
        Buttons = properties.Buttons or {"OK"},
        Size = properties.Size or UDim2.new(0, 400, 0, 250),
        Theme = properties.Theme or "Surface",
        CloseOnOverlayClick = properties.CloseOnOverlayClick ~= false,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Overlay = nil
    self.Container = nil
    self.TitleLabel = nil
    self.ContentLabel = nil
    self.ButtonContainer = nil
    self.IsVisible = false
    
    self.Callbacks = {
        OnButtonClick = {},
        OnClose = {}
    }
    
    self:Create()
    return self
end

function Modal:Create()
    -- Create overlay
    self.Overlay = Instance.new("Frame")
    self.Overlay.Name = "ModalOverlay"
    self.Overlay.Size = UDim2.new(1, 0, 1, 0)
    self.Overlay.Position = UDim2.new(0, 0, 0, 0)
    self.Overlay.BackgroundColor3 = Color3.new(0, 0, 0)
    self.Overlay.BackgroundTransparency = 0.5
    self.Overlay.BorderSizePixel = 0
    self.Overlay.Visible = false
    self.Overlay.ZIndex = 100
    
    -- Create modal container
    self.Container = Instance.new("Frame")
    self.Container.Name = "ModalContainer"
    self.Container.Size = self.Properties.Size
    self.Container.Position = UDim2.new(0.5, -self.Properties.Size.X.Offset/2, 0.5, -self.Properties.Size.Y.Offset/2)
    self.Container.BorderSizePixel = 0
    self.Container.ZIndex = 101
    self.Container.Parent = self.Overlay
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.Container.BackgroundColor3 = theme.Surface
    end
    
    -- Create corner
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = self.Container
    
    -- Create title
    self.TitleLabel = Instance.new("TextLabel")
    self.TitleLabel.Name = "Title"
    self.TitleLabel.Size = UDim2.new(1, -20, 0, 40)
    self.TitleLabel.Position = UDim2.new(0, 10, 0, 10)
    self.TitleLabel.BackgroundTransparency = 1
    self.TitleLabel.Text = self.Properties.Title
    self.TitleLabel.Font = Enum.Font.SourceSansBold
    self.TitleLabel.TextSize = 18
    self.TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    self.TitleLabel.TextYAlignment = Enum.TextYAlignment.Center
    self.TitleLabel.ZIndex = 102
    self.TitleLabel.Parent = self.Container
    
    -- Create content
    self.ContentLabel = Instance.new("TextLabel")
    self.ContentLabel.Name = "Content"
    self.ContentLabel.Size = UDim2.new(1, -20, 1, -100)
    self.ContentLabel.Position = UDim2.new(0, 10, 0, 50)
    self.ContentLabel.BackgroundTransparency = 1
    self.ContentLabel.Text = self.Properties.Content
    self.ContentLabel.Font = Enum.Font.SourceSans
    self.ContentLabel.TextSize = 14
    self.ContentLabel.TextXAlignment = Enum.TextXAlignment.Left
    self.ContentLabel.TextYAlignment = Enum.TextYAlignment.Top
    self.ContentLabel.TextWrapped = true
    self.ContentLabel.ZIndex = 102
    self.ContentLabel.Parent = self.Container
    
    -- Apply theme to text
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.TitleLabel.TextColor3 = theme.Text
        self.ContentLabel.TextColor3 = theme.TextSecondary
    end
    
    -- Create button container
    self.ButtonContainer = Instance.new("Frame")
    self.ButtonContainer.Name = "ButtonContainer"
    self.ButtonContainer.Size = UDim2.new(1, -20, 0, 40)
    self.ButtonContainer.Position = UDim2.new(0, 10, 1, -50)
    self.ButtonContainer.BackgroundTransparency = 1
    self.ButtonContainer.ZIndex = 102
    self.ButtonContainer.Parent = self.Container
    
    -- Create button layout
    local buttonLayout = Instance.new("UIListLayout")
    buttonLayout.FillDirection = Enum.FillDirection.Horizontal
    buttonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    buttonLayout.SortOrder = Enum.SortOrder.LayoutOrder
    buttonLayout.Padding = UDim.new(0, 10)
    buttonLayout.Parent = self.ButtonContainer
    
    -- Create buttons
    self:CreateButtons()
    
    -- Set up events
    self:SetupEvents()
end

function Modal:CreateButtons()
    for i, buttonText in ipairs(self.Properties.Buttons) do
        local button = Instance.new("TextButton")
        button.Name = "Button" .. i
        button.Size = UDim2.new(0, 80, 1, 0)
        button.Text = buttonText
        button.Font = Enum.Font.SourceSans
        button.TextSize = 14
        button.BorderSizePixel = 0
        button.LayoutOrder = i
        button.ZIndex = 103
        button.Parent = self.ButtonContainer
        
        -- Apply theme
        if self.GUI and self.GUI.Themes then
            local theme = self.GUI:GetTheme()
            if i == #self.Properties.Buttons then -- Last button (primary)
                button.BackgroundColor3 = theme.Primary
                button.TextColor3 = Color3.new(1, 1, 1)
            else
                button.BackgroundColor3 = theme.Secondary
                button.TextColor3 = theme.Text
            end
        end
        
        -- Create corner
        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = UDim.new(0, 4)
        buttonCorner.Parent = button
        
        -- Button click event
        button.MouseButton1Click:Connect(function()
            self:FireCallback("OnButtonClick", i, buttonText)
            self:Hide()
        end)
        
        -- Hover effects
        button.MouseEnter:Connect(function()
            if self.GUI and self.GUI.Animations then
                local hoverColor = self:GetHoverColor(button.BackgroundColor3)
                self.GUI.Animations:Tween(button, {
                    BackgroundColor3 = hoverColor
                }, 0.15)
            end
        end)
        
        button.MouseLeave:Connect(function()
            if self.GUI and self.GUI.Animations then
                local theme = self.GUI:GetTheme()
                local originalColor
                if i == #self.Properties.Buttons then
                    originalColor = theme.Primary
                else
                    originalColor = theme.Secondary
                end
                self.GUI.Animations:Tween(button, {
                    BackgroundColor3 = originalColor
                }, 0.15)
            end
        end)
    end
end

function Modal:GetHoverColor(baseColor)
    local h, s, v = Color3.toHSV(baseColor)
    local newV = math.min(1, v + 0.1)
    return Color3.fromHSV(h, s, newV)
end

function Modal:SetupEvents()
    -- Close on overlay click
    if self.Properties.CloseOnOverlayClick then
        self.Overlay.MouseButton1Click:Connect(function()
            self:Hide()
        end)
        
        -- Prevent closing when clicking on modal content
        self.Container.MouseButton1Click:Connect(function()
            -- Stop propagation
        end)
    end
end

function Modal:Show()
    if not self.IsVisible then
        self.IsVisible = true
        self.Overlay.Visible = true
        
        -- Animate in
        if self.GUI and self.GUI.Animations then
            self.Container.Size = UDim2.new(0, 0, 0, 0)
            self.Container.Position = UDim2.new(0.5, 0, 0.5, 0)
            
            self.GUI.Animations:Tween(self.Container, {
                Size = self.Properties.Size,
                Position = UDim2.new(0.5, -self.Properties.Size.X.Offset/2, 0.5, -self.Properties.Size.Y.Offset/2)
            }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end
    end
end

function Modal:Hide()
    if self.IsVisible then
        self.IsVisible = false
        
        -- Animate out
        if self.GUI and self.GUI.Animations then
            self.GUI.Animations:Tween(self.Container, {
                Size = UDim2.new(0, 0, 0, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0)
            }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In, function()
                self.Overlay.Visible = false
            end)
        else
            self.Overlay.Visible = false
        end
        
        self:FireCallback("OnClose")
    end
end

function Modal:IsShowing()
    return self.IsVisible
end

function Modal:SetTitle(title)
    self.Properties.Title = title
    if self.TitleLabel then
        self.TitleLabel.Text = title
    end
end

function Modal:SetContent(content)
    self.Properties.Content = content
    if self.ContentLabel then
        self.ContentLabel.Text = content
    end
end

function Modal:OnButtonClick(callback)
    table.insert(self.Callbacks.OnButtonClick, callback)
end

function Modal:OnClose(callback)
    table.insert(self.Callbacks.OnClose, callback)
end

function Modal:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in modal callback: " .. tostring(error))
        end
    end
end

function Modal:UpdateTheme(theme)
    if self.Container then
        self.Container.BackgroundColor3 = theme.Surface
    end
    if self.TitleLabel then
        self.TitleLabel.TextColor3 = theme.Text
    end
    if self.ContentLabel then
        self.ContentLabel.TextColor3 = theme.TextSecondary
    end
    
    -- Update buttons
    for i, child in ipairs(self.ButtonContainer:GetChildren()) do
        if child:IsA("TextButton") then
            if i == #self.Properties.Buttons then
                child.BackgroundColor3 = theme.Primary
                child.TextColor3 = Color3.new(1, 1, 1)
            else
                child.BackgroundColor3 = theme.Secondary
                child.TextColor3 = theme.Text
            end
        end
    end
end

function Modal:Build(parent)
    if self.Overlay then
        self.Overlay.Parent = self.Properties.Parent or parent
    end
end

function Modal:Destroy()
    if self.Overlay then
        self.Overlay:Destroy()
    end
    self.Callbacks = {}
end

return Modal
