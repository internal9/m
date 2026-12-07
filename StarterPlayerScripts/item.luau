const ServerStorage = game:GetService("ServerStorage")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")

const items = ServerStorage.Items:GetChildren()
const server_event = ReplStorage.ServerEvent
const player = Players.LocalPlayer
const camera = workspace.CurrentCamera
const MAX_DISTANCE = 20

local current_item = nil

local function item_equip(instance)
	if not instance:IsA("Tool") then return end
  current_item = instance
end

local function item_unequip(instance)
	if not instance:IsA("Tool") then return end
  current_item = nil
end

local function init()
  const existing_item = character:FindFirstChildOfClass("Tool")
	if existing_item then current_item = existing_item end
	character.ChildAdded:Connect(item_equip)
	character.ChildRemoved:Connect(item_unequip)
end
init()
