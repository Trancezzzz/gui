# Roblox GUI Library

A comprehensive, all-in-one GUI library for Roblox that provides modern, customizable UI components with built-in animations, themes, and utilities.

## Features

- 🎨 **Modern Design**: Clean, professional UI components
- 🎭 **Theming System**: Dark/Light themes with custom color schemes
- ✨ **Smooth Animations**: Built-in tweening and transitions
- 🧩 **Modular Components**: Easy to use and customize
- 📱 **Responsive Design**: Adapts to different screen sizes
- 🎯 **Event System**: Robust callback and event handling
- 🔧 **Utility Functions**: Helper functions for common tasks

## Components

### Core Components
- **Button**: Interactive buttons with hover effects
- **Frame**: Container frames with styling options
- **TextBox**: Input fields with validation
- **TextLabel**: Styled text display
- **ImageLabel**: Image display with effects
- **ScrollingFrame**: Scrollable containers

### Advanced Components
- **Dropdown**: Select menus with search
- **Slider**: Value input sliders
- **Tabs**: Tabbed interfaces
- **Modal**: Popup dialogs and modals
- **Notification**: Toast notifications
- **ProgressBar**: Progress indicators
- **Toggle**: Switch/checkbox components
- **ColorPicker**: Color selection tool

## Quick Start

```lua
-- Load the library
local GUI = require(script.Parent.src.init)

-- Create a new GUI instance
local gui = GUI.new()

-- Create a button
local button = gui:CreateButton({
    Text = "Click Me!",
    Size = UDim2.new(0, 200, 0, 50),
    Position = UDim2.new(0.5, -100, 0.5, -25),
    Theme = "Primary"
})

-- Add click event
button:OnClick(function()
    print("Button clicked!")
end)

-- Create the GUI
gui:Build(game.Players.LocalPlayer.PlayerGui)
```

## Installation

1. Download or clone this repository
2. Place the `src` folder in your Roblox project
3. Require the main module: `local GUI = require(path.to.src.init)`

## Documentation

### Creating Components

```lua
-- Button with custom styling
local button = gui:CreateButton({
    Text = "Custom Button",
    Size = UDim2.new(0, 150, 0, 40),
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundColor3 = Color3.fromRGB(52, 152, 219),
    TextColor3 = Color3.white,
    CornerRadius = 8,
    Animation = true
})

-- TextBox with validation
local textBox = gui:CreateTextBox({
    PlaceholderText = "Enter your name...",
    Size = UDim2.new(0, 200, 0, 35),
    Position = UDim2.new(0, 10, 0, 60),
    Validation = "text", -- "text", "number", "email"
    MaxLength = 50
})

-- Dropdown menu
local dropdown = gui:CreateDropdown({
    Options = {"Option 1", "Option 2", "Option 3"},
    DefaultText = "Select an option...",
    Size = UDim2.new(0, 200, 0, 35),
    Position = UDim2.new(0, 10, 0, 110)
})
```

### Theming

```lua
-- Apply a theme
gui:SetTheme("Dark") -- "Light", "Dark", "Blue", "Green"

-- Create custom theme
gui:CreateTheme("Custom", {
    Primary = Color3.fromRGB(231, 76, 60),
    Secondary = Color3.fromRGB(52, 73, 94),
    Background = Color3.fromRGB(44, 62, 80),
    Surface = Color3.fromRGB(52, 73, 94),
    Text = Color3.white,
    TextSecondary = Color3.fromRGB(189, 195, 199)
})
```

### Animations

```lua
-- Enable animations globally
gui:EnableAnimations(true)

-- Custom animation for component
button:Animate("hover", {
    BackgroundColor3 = Color3.fromRGB(41, 128, 185),
    Size = UDim2.new(0, 210, 0, 55)
}, 0.2)
```

## Examples

Check the `examples` folder for complete implementation examples:
- Basic UI Setup
- Login Form
- Settings Panel
- Dashboard Interface
- Game Menu

## API Reference

### GUI Class
- `GUI.new()` - Create new GUI instance
- `gui:CreateButton(properties)` - Create button component
- `gui:CreateTextBox(properties)` - Create text input
- `gui:CreateFrame(properties)` - Create container frame
- `gui:SetTheme(themeName)` - Apply theme
- `gui:Build(parent)` - Build GUI in parent

### Component Properties
All components support these base properties:
- `Size` - UDim2 size
- `Position` - UDim2 position
- `BackgroundColor3` - Background color
- `BorderColor3` - Border color
- `BorderSizePixel` - Border width
- `Visible` - Visibility
- `ZIndex` - Layer order
- `Parent` - Parent object

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For issues, questions, or contributions, please visit our GitHub repository.
