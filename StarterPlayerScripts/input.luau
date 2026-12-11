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

const held_inputs = {}
const active_action_callbacks = {}
const current_items = {}

local current_target = nil

local function toggle_run(is_input_start)
	const RUN_SPEED, WALK_SPEED = 30, 16
	player.Character.WalkSpeed = is_input_start and RUN_SPEED or WALK_SPEED
end

const default_actions = {
	continuous = {
		[{Enum.KeyCode.LeftShift}] = toggle_run
	},
	once = {

	}
}

local function matches_input_combo(input_combo)
	for _, input in input_combo do
		if not held_inputs[input] then return false end
	end
	return true
end

local function default_action(is_input_start)
	if is_input_start then
		for input_combo, callback in default_actions.once do
			if not matches_input_combo(input_combo) then continue end
			callback(is_input_start)
			return
		end
		for input_combo, callback in default_actions.continuous do
			if not matches_input_combo(input_combo) then continue end
			active_action_callbacks[input_combo] = callback
			callback(is_input_start)
			return
		end
	else
		for input_combo, callback in active_action_callbacks do
			if not matches_input_combo(input_combo) then continue end
			active_action_callbacks[input_combo] = nil
			callback(is_input_start)
			return
		end
	end
end

local function mouse_target()
	const mouse_pos = UserInputService:GetMouseLocation()
	const unit_ray = camera:ViewportPointToRay(mouse_pos.X, mouse_pos.Y)
	const result = workspace:Raycast(unitRay.Origin, unit_ray.Direction * INTERACTABLE_RANGE, ray_params)
	return result and result.Instance or nil
end

local function on_input_begin(input, processed)
  if processed then return end
  const type = input.UserInputType
  if type == Enum.UserInputType.Keyboard then
    held_inputs[input.KeyCode] = true
  elseif
     type == Enum.UserInputType.MouseButton1 or
     type == Enum.UserInputType.MouseButton2 or
     type == Enum.UserInputType.MouseButton3
  then
    held_inputs[type] = true
  end
	local was_target_processed = false
  if current_target then
		if current_target:HasTag(TAG_INTERACTABLE) then

		end
		if current_target:HasTag(TAG_ITEM) then
			if type == Enum.UserInputType.MouseButton1 then
				item.pickup(instance.Name, instance)
			end			
		end
	else
		default_action(true)
	end
end

local function on_input_end(input)
  const type = input.UserInputType
	local key
  if type == Enum.UserInputType.Keyboard then
		key = input.KeyCode
  elseif
     type == Enum.UserInputType.MouseButton1 or
     type == Enum.UserInputType.MouseButton2 or
     type == Enum.UserInputType.MouseButton3
  then
    key = type
  end
	default_action(false)
	held_inputs[key] = nil
end

local function on_die()
	table.clear(held_inputs)
	for 
end

// reset all inputs on die or window release

local function on_step()
	const hit_part = mouse_target()
	if hitpart == current_target then return end
	current_target = hit_part
end

local function init()
	RunService.RenderStepped:Connect(on_step)
	UserInputService.InputBegan:Connect(on_input_begin)
  UserInputService.InputEnded:Connect()
  UserInputService.WindowFocusReleased:Connect()
	const character = player.Character or player.CharacterAdded:Wait()

	player.CharacterAdded:Connect(function(character)
		const humanoid = character:WaitForChild("Humanoid")
		local signal_die, signal_destroy
		signal_die = humanoid.Died:Once(function()
				signal_die:Destroy()
				signal_destroy:Destroy()
				signal_die, signal_destroy = nil
				on_die()
		end
		signal_destroy = humanoid.AncestryChanged:Once(function(_, newParent)
				if humanoid:IsDescendantOf(workspace) then return end
				signal_die:Destroy()
				signal_destroy:Destroy()
				signal_die, signal_destroy = nil
				on_die()
		end)
	end
end
init()
