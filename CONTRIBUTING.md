# Contributing to Roblox GUI Library

Thank you for your interest in contributing to the Roblox GUI Library! This document provides guidelines for contributing to the project.

## How to Contribute

### Reporting Issues
- Use the GitHub issue tracker to report bugs
- Include detailed steps to reproduce the issue
- Provide information about your Roblox environment
- Include screenshots if applicable

### Suggesting Features
- Open an issue with the "enhancement" label
- Describe the feature and its use case
- Explain how it would benefit users

### Code Contributions

#### Getting Started
1. Fork the repository
2. Clone your fork locally
3. Create a new branch for your feature/fix
4. Make your changes
5. Test thoroughly
6. Submit a pull request

#### Code Style
- Use consistent indentation (4 spaces)
- Follow Lua naming conventions
- Add comments for complex logic
- Keep functions focused and small
- Use descriptive variable names

#### Component Guidelines
- All components should extend the base component pattern
- Include proper error handling
- Support theming system
- Add animation support where appropriate
- Include callback events for user interaction

#### Testing
- Test components in different themes
- Verify executor compatibility
- Test on different screen sizes
- Ensure no memory leaks

### Pull Request Process
1. Update documentation if needed
2. Add examples for new components
3. Ensure all tests pass
4. Update the README if adding new features
5. Request review from maintainers

## Development Setup

### Prerequisites
- Roblox Studio or compatible executor
- Basic knowledge of Lua and Roblox GUI systems

### Project Structure
```
src/
├── init.lua              # Main library entry point
├── Components/           # GUI components
└── Utils/               # Utility modules
examples/                # Usage examples
```

### Adding New Components
1. Create component file in `src/Components/`
2. Follow the existing component pattern
3. Add to main `init.lua` exports
4. Create example usage
5. Update documentation

## Code of Conduct

- Be respectful and inclusive
- Focus on constructive feedback
- Help others learn and grow
- Keep discussions on-topic

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

## Questions?

Feel free to open an issue for any questions about contributing!
