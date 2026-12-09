const ServerStorage = game:GetService("ServerStorage")
const UserInputService = game:GetService("UserInputService")
const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const item_handlers = {}
const server_event = ReplStorage.ServerEvent
const player = Players.LocalPlayer
const camera = workspace.CurrentCamera
const TAG_ITEM = "item"
const MAX_DISTANCE = 20

local current_item = nil
local current_item_handler = nil

local function item_equip(instance)
	if not instance:IsA("Tool") then return end
	current_item = instance
	current_item_handler = item_handlers[current_item.Name]
	if current_item_handler then current_item_handler.equip(current_item) end
end

local function item_unequip(instance)
	if not instance:IsA("Tool") then return end
	if current_item_handler then current_item_handler.unequip(current_item) end
  	current_item, current_item_handler = nil
end

local function init()
	const item_handlers = script.Parent.items
	for _, item in ServerStorage.items:GetChildren() do
		item_handlers[item.Name] = require(item_handlers[item.Name])
		// prevent pickup when character touches item
		item.Handle.CanTouch = false
		CollectionService:AddTag(item, TAG_ITEM)
	end
	const existing_item = character:FindFirstChildOfClass("Tool")
	if existing_item then current_item = existing_item end
	character.ChildAdded:Connect(item_equip)
	character.ChildRemoved:Connect(item_unequip)
end
init()
