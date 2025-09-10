--[[
    Tabs Component - Tabbed interface for organizing content
]]

local Tabs = {}
Tabs.__index = Tabs

function Tabs.new(properties, gui)
    local self = setmetatable({}, Tabs)
    
    -- Default properties
    self.Properties = {
        Tabs = properties.Tabs or {"Tab 1", "Tab 2", "Tab 3"},
        Size = properties.Size or UDim2.new(0, 400, 0, 300),
        Position = properties.Position or UDim2.new(0, 0, 0, 0),
        Theme = properties.Theme or "Primary",
        TabHeight = properties.TabHeight or 35,
        Parent = properties.Parent
    }
    
    self.GUI = gui
    self.Container = nil
    self.TabBar = nil
    self.ContentFrame = nil
    self.TabButtons = {}
    self.TabContents = {}
    self.ActiveTab = 1
    
    self.Callbacks = {
        OnTabChanged = {}
    }
    
    self:Create()
    return self
end

function Tabs:Create()
    -- Create container
    self.Container = Instance.new("Frame")
    self.Container.Name = "TabsContainer"
    self.Container.Size = self.Properties.Size
    self.Container.Position = self.Properties.Position
    self.Container.BackgroundTransparency = 1
    
    -- Create tab bar
    self.TabBar = Instance.new("Frame")
    self.TabBar.Name = "TabBar"
    self.TabBar.Size = UDim2.new(1, 0, 0, self.Properties.TabHeight)
    self.TabBar.Position = UDim2.new(0, 0, 0, 0)
    self.TabBar.BackgroundTransparency = 1
    self.TabBar.Parent = self.Container
    
    -- Create tab bar layout
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = self.TabBar
    
    -- Create content frame
    self.ContentFrame = Instance.new("Frame")
    self.ContentFrame.Name = "ContentFrame"
    self.ContentFrame.Size = UDim2.new(1, 0, 1, -self.Properties.TabHeight)
    self.ContentFrame.Position = UDim2.new(0, 0, 0, self.Properties.TabHeight)
    self.ContentFrame.BackgroundTransparency = 0
    self.ContentFrame.BorderSizePixel = 1
    self.ContentFrame.Parent = self.Container
    
    -- Apply theme to content frame
    if self.GUI and self.GUI.Themes then
        local theme = self.GUI:GetTheme()
        self.ContentFrame.BackgroundColor3 = theme.Surface
        self.ContentFrame.BorderColor3 = theme.Border
    end
    
    -- Create corner for content frame
    local contentCorner = Instance.new("UICorner")
    contentCorner.CornerRadius = UDim.new(0, 6)
    contentCorner.Parent = self.ContentFrame
    
    -- Create tabs
    self:CreateTabs()
    
    -- Set initial active tab
    self:SetActiveTab(1)
end

function Tabs:CreateTabs()
    local tabWidth = 1 / #self.Properties.Tabs
    
    for i, tabName in ipairs(self.Properties.Tabs) do
        -- Create tab button
        local tabButton = Instance.new("TextButton")
        tabButton.Name = "Tab" .. i
        tabButton.Size = UDim2.new(tabWidth, -2, 1, 0)
        tabButton.Text = tabName
        tabButton.Font = Enum.Font.SourceSans
        tabButton.TextSize = 14
        tabButton.BorderSizePixel = 0
        tabButton.LayoutOrder = i
        tabButton.Parent = self.TabBar
        
        -- Apply theme
        if self.GUI and self.GUI.Themes then
            local theme = self.GUI:GetTheme()
            tabButton.BackgroundColor3 = theme.Secondary
            tabButton.TextColor3 = theme.Text
        end
        
        -- Create corner for tab button
        local tabCorner = Instance.new("UICorner")
        tabCorner.CornerRadius = UDim.new(0, 6)
        tabCorner.Parent = tabButton
        
        -- Tab click event
        tabButton.MouseButton1Click:Connect(function()
            self:SetActiveTab(i)
        end)
        
        -- Hover effects
        tabButton.MouseEnter:Connect(function()
            if i ~= self.ActiveTab and self.GUI and self.GUI.Animations then
                local theme = self.GUI:GetTheme()
                local hoverColor = self:GetHoverColor(tabButton.BackgroundColor3)
                self.GUI.Animations:Tween(tabButton, {
                    BackgroundColor3 = hoverColor
                }, 0.15)
            end
        end)
        
        tabButton.MouseLeave:Connect(function()
            if i ~= self.ActiveTab and self.GUI and self.GUI.Animations then
                local theme = self.GUI:GetTheme()
                self.GUI.Animations:Tween(tabButton, {
                    BackgroundColor3 = theme.Secondary
                }, 0.15)
            end
        end)
        
        table.insert(self.TabButtons, tabButton)
        
        -- Create tab content
        local tabContent = Instance.new("ScrollingFrame")
        tabContent.Name = "TabContent" .. i
        tabContent.Size = UDim2.new(1, -10, 1, -10)
        tabContent.Position = UDim2.new(0, 5, 0, 5)
        tabContent.BackgroundTransparency = 1
        tabContent.BorderSizePixel = 0
        tabContent.ScrollBarThickness = 6
        tabContent.CanvasSize = UDim2.new(0, 0, 0, 0)
        tabContent.Visible = false
        tabContent.Parent = self.ContentFrame
        
        -- Add list layout to tab content
        local contentLayout = Instance.new("UIListLayout")
        contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
        contentLayout.Padding = UDim.new(0, 5)
        contentLayout.Parent = tabContent
        
        -- Update canvas size
        contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            tabContent.CanvasSize = UDim2.new(0, 0, 0, contentLayout.AbsoluteContentSize.Y + 10)
        end)
        
        table.insert(self.TabContents, tabContent)
    end
end

function Tabs:GetHoverColor(baseColor)
    local h, s, v = Color3.toHSV(baseColor)
    local newV = math.min(1, v + 0.1)
    return Color3.fromHSV(h, s, newV)
end

function Tabs:SetActiveTab(index)
    if index < 1 or index > #self.Properties.Tabs then
        return
    end
    
    local oldTab = self.ActiveTab
    self.ActiveTab = index
    
    -- Update tab button appearances
    for i, tabButton in ipairs(self.TabButtons) do
        if i == index then
            -- Active tab
            if self.GUI and self.GUI.Themes then
                local theme = self.GUI:GetTheme()
                tabButton.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
                tabButton.TextColor3 = Color3.new(1, 1, 1)
            end
        else
            -- Inactive tab
            if self.GUI and self.GUI.Themes then
                local theme = self.GUI:GetTheme()
                tabButton.BackgroundColor3 = theme.Secondary
                tabButton.TextColor3 = theme.Text
            end
        end
    end
    
    -- Update tab content visibility
    for i, tabContent in ipairs(self.TabContents) do
        tabContent.Visible = (i == index)
    end
    
    -- Fire callback if tab changed
    if oldTab ~= index then
        self:FireCallback("OnTabChanged", index, self.Properties.Tabs[index])
    end
end

function Tabs:GetActiveTab()
    return self.ActiveTab
end

function Tabs:GetTabContent(index)
    return self.TabContents[index]
end

function Tabs:AddTab(name)
    table.insert(self.Properties.Tabs, name)
    -- Recreate tabs to update layout
    for _, button in ipairs(self.TabButtons) do
        button:Destroy()
    end
    for _, content in ipairs(self.TabContents) do
        content:Destroy()
    end
    self.TabButtons = {}
    self.TabContents = {}
    self:CreateTabs()
    self:SetActiveTab(self.ActiveTab)
end

function Tabs:RemoveTab(index)
    if #self.Properties.Tabs <= 1 then
        return -- Don't remove the last tab
    end
    
    table.remove(self.Properties.Tabs, index)
    
    -- Adjust active tab if necessary
    if self.ActiveTab == index then
        self.ActiveTab = math.min(self.ActiveTab, #self.Properties.Tabs)
    elseif self.ActiveTab > index then
        self.ActiveTab = self.ActiveTab - 1
    end
    
    -- Recreate tabs
    for _, button in ipairs(self.TabButtons) do
        button:Destroy()
    end
    for _, content in ipairs(self.TabContents) do
        content:Destroy()
    end
    self.TabButtons = {}
    self.TabContents = {}
    self:CreateTabs()
    self:SetActiveTab(self.ActiveTab)
end

function Tabs:OnTabChanged(callback)
    table.insert(self.Callbacks.OnTabChanged, callback)
end

function Tabs:FireCallback(eventName, ...)
    for _, callback in ipairs(self.Callbacks[eventName]) do
        local success, error = pcall(callback, self, ...)
        if not success then
            warn("Error in tabs callback: " .. tostring(error))
        end
    end
end

function Tabs:SetVisible(visible)
    if self.Container then
        self.Container.Visible = visible
    end
end

function Tabs:UpdateTheme(theme)
    -- Update content frame
    if self.ContentFrame then
        self.ContentFrame.BackgroundColor3 = theme.Surface
        self.ContentFrame.BorderColor3 = theme.Border
    end
    
    -- Update tab buttons
    for i, tabButton in ipairs(self.TabButtons) do
        if i == self.ActiveTab then
            tabButton.BackgroundColor3 = theme[self.Properties.Theme] or theme.Primary
            tabButton.TextColor3 = Color3.new(1, 1, 1)
        else
            tabButton.BackgroundColor3 = theme.Secondary
            tabButton.TextColor3 = theme.Text
        end
    end
end

function Tabs:Build(parent)
    if self.Container then
        self.Container.Parent = self.Properties.Parent or parent
    end
end

function Tabs:Destroy()
    if self.Container then
        self.Container:Destroy()
    end
    self.Callbacks = {}
end

return Tabs
