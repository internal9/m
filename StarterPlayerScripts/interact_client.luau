const RunService = game:GetService("RunService")
const ReplStorage = game:GetService("ReplicatedStorage")
const CollectionService = game:GetService("CollectionService")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")

const server_event = ReplStorage.ServerEvent
const player = Players.LocalPlayer
const camera = workspace.CurrentCamera
const interactable_handlers = {}
const INTERACTABLE_RANGE = 20
const TAG_INTERACTABLE = "Interactable"
const ray_params = RaycastParams.new()

local current_target = nil

local function highlight(thing)
	
end

local function unhighlight(thing)

end

local function mouse_target()
	const mouse_pos = UserInputService:GetMouseLocation()
	const unit_ray = camera:ViewportPointToRay(mouse_pos.X, mouse_pos.Y)
	const result = workspace:Raycast(unitRay.Origin, unit_ray.Direction * INTERACTABLE_RANGE, ray_params)
	return result and result.Instance or nil
end

local function interactable_add(instance)
	table.insert(ray_params.IncludeInstances, instance)
end

local function interactable_remove(instance)
	table.remove(ray_params.IncludeInstances, table.find(ray_params.IncludeInstances, ray_params.IncludeInstances))
end

const INTERACT_TYPES = {
	CLICK = 0,
	KICK = 1,
}

local function input(input, game_processed)
	if not current_target then return end
	const interactable_handler = interactable_handlers[current_target.Name]
	if not interactable_handler then return end
	const is_input_valid = interactable_handler(input, game_processed)
	

	if game_processed then return end
	local interact_type
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		print("Interacted with:", currentTarget.Name)
		interact_type = INTERACT_TYPES.CLICK
	elseif input.KeyCode == Enum.KeyCode.K then
		interact_type = INTERACT_TYPES.KICK
	end
	client_event
	server_event:FireServer(interact_type, current_target)
end

local function step()
	const hit_part = mouse_target()
	if hitpart == current_target then return end
	if current_target then unhighlight(current_target) end
	current_target = hit_part
	if not current_target then return end
	highlight(current_target)
end

local function init()
	for name, interactable_handler in script.Parent.interactables:GetChildren() do
		interactables[name] = require(interactable_handler)
	end
	CollectionService:GetInstanceAddedSignal(TAG_INTERACTABLE):Connect(interactable_add)
	CollectionService:GetInstanceAddedSignal(TAG_INTERACTABLE):Connect(interactable_remove)
	RunService.RenderStepped:Connect(step)
	UserInputService.InputBegan:Connect(input)
	ray_params.IncludeInstances = CollectionService:GetTagged(TAG_INTERACTABLE)
end
init()
