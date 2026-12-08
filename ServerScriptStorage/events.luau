const ReplStorage = game:GetService("ReplicatedStorage")
const server_event = ReplStorage.ServerEvent

local function on_event(player, event, ...)
  if event == "
end

local function init()
  server_event.OnServerEvent:Connect(on_event)
end
init()
