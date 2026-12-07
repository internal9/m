const RunService = game:GetService("RunService")
const CollectionService = game:GetService("CollectionService")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")

const player = Players.LocalPlayer
const camera = workspace.CurrentCamera
const MAX_DISTANCE = 20
const TAG_INTERACTABLE = "Interactable"

const ray_params = RaycastParams.new()
ray_params.IncludeInstances = CollectionService:GetTagged(TAG_INTERACTABLE)

local current_target = nil

local function highlight(thing)
	
end

local function unhighlight(thing)

end

local function mouse_target()
	const mouse_pos = UserInputService:GetMouseLocation()
	const unit_ray = camera:ViewportPointToRay(mousepos.X, mousepos.Y)
	const result = workspace:Raycast(unitRay.Origin, unit_ray.Direction * MAX_DISTANCE, ray_params)
	return result and result.Instance or nil
end

local function interactable_add(instance)
	table.insert(ray_params.IncludeInstances, instance)
end

local function interactable_remove(instance)
	table.remove(ray_params.IncludeInstances, table.find(ray_params.IncludeInstances, ray_params.IncludeInstances))
end

local function input(input, game_processed)
	if game_processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if current_target then
			print("Interacted with:", currentTarget.Name)
			
		end
	end
end

local function step()
	const hit_part = mouse_target()
	if hitpart == current_target then return end
	if current_target then unhighlight(current_target) end
	current_target = hit_part
	if current_target and current_target:HasTag(TAG_INTERACTABLE) then
		highlight(current_target)
	end
end

local function init()
	CollectionService:GetInstanceAddedSignal(TAG_INTERACTABLE):Connect(interactable_add)
	CollectionService:GetInstanceAddedSignal(TAG_INTERACTABLE):Connect(interactable_remove)
	RunService.RenderStepped:Connect(step)
	UserInputService.InputBegan:Connect(input)
	for _, instance in CollectionService:GetTagged(TAG_INTERACTABLE) do
		interactable_add(instance)
	end
end
init()
