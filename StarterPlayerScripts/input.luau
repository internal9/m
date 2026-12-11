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

local function update_default_actions(is_starting)
	if is_starting then
		for combo, callback in default_actions.once do
			if matches_input_combo(combo) then
				callback(true)
				return
			end
		end
		for combo, callback in default_actions.continuous do
			if not active_continuous[combo] and matches_input_combo(combo) then
				active_continuous[combo] = callback
				callback(true)
				return
			end
		end
	else
		for combo, callback in active_continuous do
			if not matches_input_combo(combo) then
				active_continuous[combo] = nil
				callback(false)
			end
		end
	end
end

local function reset_all_inputs()
	for combo, callback in active_continuous do
		active_continuous[combo] = nil
		callback(false)
	end
	table.clear(held_inputs)
end

local function on_input_began(input, processed)
	if processed then return end
	const key = get_input_key(input)
	if not key then return end
	held_inputs[key] = true
	if equipped_item and item.handlers[equipped_item.Name] then
		const handled = item.handlers[equipped_item.Name].input(held_inputs, equipped_item)
		if handled then return end
	end
	-- just in case current_target was destroyed by item
	if current_target and current_target:IsDescendantOf(workspace) then
		if current_target:HasTag(TAG_ITEM) and key == Enum.UserInputType.MouseButton1 then
			item.pickup(current_target.Name, current_target)
			return
		end
	end
	update_default_actions(true)
end

local function on_input_ended(input)
	const key = get_input_key(input)
	if not key then return end
	held_inputs[key] = nil
	update_default_actions(false)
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
