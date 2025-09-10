--[[
    Events Module - Event handling system for GUI components
]]

local Events = {}
Events.__index = Events

function Events.new()
    local self = setmetatable({}, Events)
    self.Connections = {}
    self.EventListeners = {}
    return self
end

function Events:Connect(eventName, callback)
    if not self.EventListeners[eventName] then
        self.EventListeners[eventName] = {}
    end
    
    table.insert(self.EventListeners[eventName], callback)
    
    -- Return a connection object that can be used to disconnect
    local connection = {
        Disconnect = function()
            self:Disconnect(eventName, callback)
        end
    }
    
    return connection
end

function Events:Disconnect(eventName, callback)
    if not self.EventListeners[eventName] then
        return
    end
    
    for i, listener in ipairs(self.EventListeners[eventName]) do
        if listener == callback then
            table.remove(self.EventListeners[eventName], i)
            break
        end
    end
end

function Events:Fire(eventName, ...)
    if not self.EventListeners[eventName] then
        return
    end
    
    for _, callback in ipairs(self.EventListeners[eventName]) do
        local success, error = pcall(callback, ...)
        if not success then
            warn("Error in event callback for '" .. eventName .. "': " .. tostring(error))
        end
    end
end

function Events:DisconnectAll()
    for _, connections in pairs(self.Connections) do
        for _, connection in pairs(connections) do
            if connection and connection.Disconnect then
                connection:Disconnect()
            end
        end
    end
    
    self.Connections = {}
    self.EventListeners = {}
end

function Events:AddConnection(name, connection)
    if not self.Connections[name] then
        self.Connections[name] = {}
    end
    
    table.insert(self.Connections[name], connection)
end

function Events:RemoveConnections(name)
    if self.Connections[name] then
        for _, connection in pairs(self.Connections[name]) do
            if connection and connection.Disconnect then
                connection:Disconnect()
            end
        end
        self.Connections[name] = nil
    end
end

return Events
