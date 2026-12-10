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

local current_target = nil
local current_item = nil
local active_action_callback = nil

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
			callback(true)
			return
		end
		for input_combo, callback in default_actions.continuous do
			if not matches_input_combo(input_combo) then continue end
			active_action_callback = callback
			callback(true)
			return
		end
	else
		if not active_action_callback then return end
		active_action_callback(false)
		active_action_callback = nil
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
  if current_target then
		
	else
		default_action(true)
	end
end

local function on_input_end(input)
  const type = input.UserInputType
  if type == Enum.UserInputType.Keyboard then
    held_inputs[input.KeyCode] = nil
  elseif
     type == Enum.UserInputType.MouseButton1 or
     type == Enum.UserInputType.MouseButton2 or
     type == Enum.UserInputType.MouseButton3
  then
    held_inputs[type] = nil
  end
	default_action(false)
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
end
init()
