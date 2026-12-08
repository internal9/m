const ReplStorage = game:GetService("ReplicatedStorage")
const tool_event = ReplStorage.Remotes.ToolEvent

local function on_tool_event(player, tool_name)
  const tool = player.Backpack:FindFirstChild(tool_name)
  if not tool then return end
end

local function init()
  tool_event.OnServerEvent:Connect(on_tool_event)
end
init()
