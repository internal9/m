const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")

const player = Players.LocalPlayer
const camera = workspace.CurrentCamera

const INTERACTABLE_RANGE = 20
const TAG_INTERACTABLE = "Interactable"
const TAG_ITEM = "Item"
const WALK_SPEED = 16
const RUN_SPEED = 30

const ray_params = RaycastParams.new()
const held_inputs = {}
const active_continuous = {}

local current_target: Model? = nil
local equipped_item: Instance? = nil

-- Placeholder item module (replace with your require)
const item = {
	handlers = {},
	pickup = function(name, instance) end,
}

local function toggle_run(is_active)
	const character = player.Character
	const humanoid = character and character.Humanoid
	if not humanoid then return end
	humanoid.WalkSpeed = is_active and RUN_SPEED or WALK_SPEED
end

const default_actions = {
	continuous = {
		[{ Enum.KeyCode.LeftShift }] = toggle_run,
	},
	once = {},
}

local function get_input_key(input)
	const input_type = input.UserInputType
	if input_type == Enum.UserInputType.Keyboard then return input.KeyCode end
	if
		input_type == Enum.UserInputType.MouseButton1
		or input_type == Enum.UserInputType.MouseButton2
		or input_type == Enum.UserInputType.MouseButton3
	then
		return input_type
	end
	return nil
end

local function matches_input_combo(combo)
	for _, key in combo do
		if not held_inputs[key] then
			return false
		end
	end
	return true
end

local function process_inputs(is_starting, actions, instance)
	if is_starting then
		for combo, callback in actions.once do
			if not matches_input_combo(combo) then continue end
			callback(true, instance)
			return true
		end
		for combo, callback in actions.continuous do
			if active_continuous[combo] or not matches_input_combo(combo) then continue end
			active_continuous[combo] = callback
			callback(true, instance)
			return true
		end
		return false
	else
		for combo, callback in active_continuous do
			if matches_input_combo(combo) then continue end
			active_continuous[combo] = nil
			callback(false, instance)
		end
	end
end

local function reset_all_inputs()
	table.clear(held_inputs)
	for combo, callback in active_continuous do
		active_continuous[combo] = nil
		callback(false)
	end
end

local function on_input_began(input, processed)
	if processed then return end
	const key = get_input_key(input)
	if not key then return end
	held_inputs[key] = true
	if equipped_item and item.actions[equipped_item.Name] then
		if process_inputs(true, item.actions.equipped[equipped_item.Name], equipped_item) then return end
	end
	-- just in case current_target was destroyed by item
	if current_target and current_target:IsDescendantOf(workspace) then
		if current_target:HasTag(TAG_ITEM) then
			if process_inputs(true, item.actions.global[equipped_item.Name], current_target) then return end
		end
		if process_inputs(true, interactable.actions[current_target.Name], current_target) then return end
	end
	process_inputs(true)
end

local function on_input_ended(input)
	const key = get_input_key(input)
	if not key then return end
	held_inputs[key] = nil
	process_inputs(false)
end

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

local function get_mouse_target()
	const mouse_pos = UserInputService:GetMouseLocation()
	const unit_ray = camera:ViewportPointToRay(mouse_pos.X, mouse_pos.Y)
	const result = workspace:Raycast(unit_ray.Origin, unit_ray.Direction * INTERACTABLE_RANGE, ray_params)
	if not result then return end
	const model = result.Instance:FindFirstAncestorOfClass("Model")
	if not model or not model:HasTag(TAG_INTERACTABLE) then return end
	return model
end

local function on_step()
	const target = get_mouse_target()
	if target == current_target then return end
	current_target = target
end

local function on_character_added(character)
	ray_params.ExcludeInstances = {character}
	const humanoid = character:WaitForChild("Humanoid")
	local died_conn, ancestry_conn
	local function cleanup()
		if died_conn then died_conn:Disconnect() end
		if ancestry_conn then ancestry_conn:Disconnect() end
		reset_all_inputs()
	end
	died_conn = humanoid.Died:Once(cleanup)
	ancestry_conn = humanoid.AncestryChanged:Once(function()
		if humanoid:IsDescendantOf(workspace) then return end
		cleanup()
	end)
end

local function init()
	RunService.RenderStepped:Connect(on_step)
	UserInputService.InputBegan:Connect(on_input_began)
	UserInputService.InputEnded:Connect(on_input_ended)
	UserInputService.WindowFocusReleased:Connect(reset_all_inputs)
	if player.Character then on_character_added(player.Character) end
	player.CharacterAdded:Connect(on_character_added)
end

init()
