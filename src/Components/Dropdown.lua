--[[
    Dropdown Component - Select menu with search functionality
]]

local Dropdown = {}
Dropdown.__index = Dropdown

local UserInputService = game:GetService("UserInputService")

function Dropdown.new(properties, gui)
    local self = setmetatable({}, Dropdown)
    
    -- Default properties
    self.Properties = {
        Options = properties.Options or {"Option 1", "Option 2", "Option 3"},
        DefaultText = properties.DefaultText or "Select an option...",
        Size = properties.Size or UDim2.new(0, 200, 0, 35),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = properties.BackgroundColor3,
        TextColor3 = properties.TextColor3,
        Font = properties.Font or Enum.Font.SourceSans,
        TextSize = properties.TextSize or 14,
        CornerRadius = properties.CornerRadius or 6,
        Theme = properties.Theme or "Surface",
        MaxVisibleOptions = properties.MaxVisibleOptions or 5,
        Searchable = properties.Searchable or false,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Container = nil
    self.Button = nil
    self.DropdownFrame = nil
    self.OptionsFrame = nil
    self.SearchBox = nil
    self.IsOpen = false
    self.SelectedIndex = nil
    self.SelectedValue = nil
    self.FilteredOptions = {}
    
    self.Callbacks = {
        OnSelectionChanged = {}
    }
    
    self:Create()
    return self
end

function Dropdown:Create()
    -- Create container
    self.Container = Instance.new("Frame")
    self.Container.Name = "DropdownContainer"
    self.Container.Size = self.Properties.Size
    self.Container.Position = self.Properties.Position
    self.Container.BackgroundTransparency = 1
    
    -- Create main button
    self.Button = Instance.new("TextButton")
    self.Button.Name = "DropdownButton"
    self.Button.Size = UDim2.new(1, 0, 1, 0)
    self.Button.Position = UDim2.new(0, 0, 0, 0)
    self.Button.Text = self.Properties.DefaultText
    self.Button.Font = self.Properties.Font
    self.Button.TextSize = self.Properties.TextSize
    self.Button.TextXAlignment = Enum.TextXAlignment.Left
    self.Button.BorderSizePixel = 1
    self.Button.Parent = self.Container
    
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
    
    -- Create arrow icon
    local arrow = Instance.new("TextLabel")
    arrow.Name = "Arrow"
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(1, -25, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Text = "▼"
    arrow.TextColor3 = self.Button.TextColor3
    arrow.TextSize = 12
    arrow.TextXAlignment = Enum.TextXAlignment.Center
    arrow.TextYAlignment = Enum.TextYAlignment.Center
    arrow.Parent = self.Button
    
    -- Add padding to button text
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 30)
    padding.Parent = self.Button
    
    -- Create dropdown frame
    self:CreateDropdownFrame()
    
    -- Set up events
    self:SetupEvents()
    
    -- Initialize filtered options
    self.FilteredOptions = self.Properties.Options
end

function Dropdown:CreateDropdownFrame()
    -- Create dropdown container
    self.DropdownFrame = Instance.new("Frame")
    self.DropdownFrame.Name = "DropdownFrame"
    self.DropdownFrame.Size = UDim2.new(1, 0, 0, 200)
    self.DropdownFrame.Position = UDim2.new(0, 0, 1, 2)
    self.DropdownFrame.BackgroundTransparency = 0
    self.DropdownFrame.BorderSizePixel = 1
    self.DropdownFrame.Visible = false
    self.DropdownFrame.ZIndex = 10
    self.DropdownFrame.Parent = self.Container
    
    -- Apply theme
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.DropdownFrame.BackgroundColor3 = theme.Surface
        self.DropdownFrame.BorderColor3 = theme.Border
    end
    
    -- Create corner radius
    if self.Properties.CornerRadius > 0 then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, self.Properties.CornerRadius)
        corner.Parent = self.DropdownFrame
    end
    
    -- Create search box if searchable
    if self.Properties.Searchable then
        self.SearchBox = Instance.new("TextBox")
        self.SearchBox.Name = "SearchBox"
        self.SearchBox.Size = UDim2.new(1, -10, 0, 30)
        self.SearchBox.Position = UDim2.new(0, 5, 0, 5)
        self.SearchBox.PlaceholderText = "Search..."
        self.SearchBox.Font = self.Properties.Font
        self.SearchBox.TextSize = self.Properties.TextSize - 2
        self.SearchBox.TextXAlignment = Enum.TextXAlignment.Left
        self.SearchBox.BorderSizePixel = 1
        self.SearchBox.Parent = self.DropdownFrame
        
        if self.GUI and self.GUI.Themes then
            self.GUI.Themes:ApplyTheme(self.SearchBox, "Surface")
        end
        
        -- Search functionality
        self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            self:FilterOptions(self.SearchBox.Text)
        end)
    end
    
    -- Create scrolling frame for options
    self.OptionsFrame = Instance.new("ScrollingFrame")
    self.OptionsFrame.Name = "OptionsFrame"
    self.OptionsFrame.Size = UDim2.new(1, -10, 1, self.Properties.Searchable and -40 or -10)
    self.OptionsFrame.Position = UDim2.new(0, 5, 0, self.Properties.Searchable and 35 or 5)
    self.OptionsFrame.BackgroundTransparency = 1
    self.OptionsFrame.BorderSizePixel = 0
    self.OptionsFrame.ScrollBarThickness = 6
    self.OptionsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.OptionsFrame.Parent = self.DropdownFrame
    
    -- Create list layout
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 2)
    listLayout.Parent = self.OptionsFrame
    
    -- Update canvas size
    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        self.OptionsFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y)
    end)
    
    self:CreateOptionButtons()
end

function Dropdown:CreateOptionButtons()
    -- Clear existing options
    for _, child in pairs(self.OptionsFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    -- Create option buttons
    for i, option in ipairs(self.FilteredOptions) do
        local optionButton = Instance.new("TextButton")
        optionButton.Name = "Option" .. i
        optionButton.Size = UDim2.new(1, 0, 0, 30)
        optionButton.Text = option
        optionButton.Font = self.Properties.Font
        optionButton.TextSize = self.Properties.TextSize
        optionButton.TextXAlignment = Enum.TextXAlignment.Left
        optionButton.BorderSizePixel = 0
        optionButton.BackgroundTransparency = 1
        optionButton.Parent = self.OptionsFrame
        
        if self.GUI and self.GUI.Themes then
            local theme = self.GUI:GetTheme()
            optionButton.TextColor3 = theme.Text
        end
        
        -- Add padding
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 8)
        padding.Parent = optionButton
        
        -- Hover effect
        optionButton.MouseEnter:Connect(function()
            if self.GUI and self.GUI.Themes then
                local theme = self.GUI:GetTheme()
                optionButton.BackgroundTransparency = 0.9
                optionButton.BackgroundColor3 = theme.Primary
            end
        end)
        
        optionButton.MouseLeave:Connect(function()
            optionButton.BackgroundTransparency = 1
        end)
        
        -- Click event
        optionButton.MouseButton1Click:Connect(function()
            self:SelectOption(i, option)
        end)
    end
end

function Dropdown:SetupEvents()
    -- Toggle dropdown
    self.Button.MouseButton1Click:Connect(function()
        self:Toggle()
    end)
    
    -- Close dropdown when clicking outside
    UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and self.IsOpen then
            local mousePos = UserInputService:GetMouseLocation()
            if not self:IsMouseInBounds(mousePos) then
                self:Close()
            end
        end
    end)
end

function Dropdown:IsMouseInBounds(mousePos)
    local containerPos = self.Container.AbsolutePosition
    local containerSize = self.Container.AbsoluteSize
    local dropdownPos = self.DropdownFrame.AbsolutePosition
    local dropdownSize = self.DropdownFrame.AbsoluteSize
    
    -- Check if mouse is in container or dropdown
    local inContainer = mousePos.X >= containerPos.X and mousePos.X <= containerPos.X + containerSize.X and
                       mousePos.Y >= containerPos.Y and mousePos.Y <= containerPos.Y + containerSize.Y
    
    local inDropdown = mousePos.X >= dropdownPos.X and mousePos.X <= dropdownPos.X + dropdownSize.X and
                      mousePos.Y >= dropdownPos.Y and mousePos.Y <= dropdownPos.Y + dropdownSize.Y
    
    return inContainer or inDropdown
end

function Dropdown:Toggle()
    if self.IsOpen then
        self:Close()
    else
        self:Open()
    end
end

function Dropdown:Open()
    self.IsOpen = true
    self.DropdownFrame.Visible = true
    
    -- Animate arrow
    if self.GUI and self.GUI.Animations then
        local arrow = self.Button:FindFirstChild("Arrow")
        if arrow then
            self.GUI.Animations:Tween(arrow, {Rotation = 180}, 0.2)
        end
    end
    
    -- Focus search box if searchable
    if self.Properties.Searchable and self.SearchBox then
        self.SearchBox:CaptureFocus()
    end
end

function Dropdown:Close()
    self.IsOpen = false
    self.DropdownFrame.Visible = false
    
    -- Animate arrow
    if self.GUI and self.GUI.Animations then
        local arrow = self.Button:FindFirstChild("Arrow")
        if arrow then
            self.GUI.Animations:Tween(arrow, {Rotation = 0}, 0.2)
        end
    end
    
    -- Clear search
    if self.Properties.Searchable and self.SearchBox then
        self.SearchBox.Text = ""
        self:FilterOptions("")
    end
end

function Dropdown:SelectOption(index, value)
    self.SelectedIndex = index
    self.SelectedValue = value
    self.Button.Text = value
    
    self:Close()
    self:FireCallback("OnSelectionChanged", index, value)
end

function Dropdown:FilterOptions(searchText)
    if searchText == "" then
        self.FilteredOptions = self.Properties.Options
    else
        self.FilteredOptions = {}
        for _, option in ipairs(self.Properties.Options) do
            if string.lower(option):find(string.lower(searchText), 1, true) then
                table.insert(self.FilteredOptions, option)
            end
        end
    end
    
    self:CreateOptionButtons()
end

function Dropdown:OnSelectionChanged(callback)
    table.insert(self.Callbacks.OnSelectionChanged, callback)
end

function Dropdown:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in dropdown callback: " .. tostring(error))
        end
    end
end

function Dropdown:SetOptions(options)
    self.Properties.Options = options
    self.FilteredOptions = options
    self:CreateOptionButtons()
end

function Dropdown:GetSelectedValue()
    return self.SelectedValue
end

function Dropdown:GetSelectedIndex()
    return self.SelectedIndex
end

function Dropdown:SetVisible(visible)
    if self.Container then
        self.Container.Visible = visible
    end
end

function Dropdown:UpdateTheme(theme)
    if self.Button then
        self.GUI.Themes:ApplyTheme(self.Button, self.Properties.Theme)
    end
    if self.DropdownFrame then
        self.DropdownFrame.BackgroundColor3 = theme.Surface
        self.DropdownFrame.BorderColor3 = theme.Border
    end
end

function Dropdown:Build(parent)
    if self.Container then
        self.Container.Parent = self.Properties.Parent or parent
    end
end

function Dropdown:Destroy()
    if self.Container then
        self.Container:Destroy()
    end
    self.Callbacks = {}
end

return Dropdown
