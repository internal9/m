const ReplStorage = game:GetService("ReplicatedStorage")
const item_event = ReplStorage.Remotes.ItemEvent
const item_handlers = {}

local function on_item_event(player, name, action)
  const item = player.Character:FindFirstChild(name)
  if not item then return end
  const item_handler = item_handlers[name]
  if not item_handler then return end
  item_handler[action](item)
end

local function init()
  for name, item_handler in script.Parent.items do
    item_handlers[name] = require(item_handler)
  end
  item_event.OnServerEvent:Connect(on_item_event)
end
init()
