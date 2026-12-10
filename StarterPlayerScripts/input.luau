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

local function mouse_target()
	const mouse_pos = UserInputService:GetMouseLocation()
	const unit_ray = camera:ViewportPointToRay(mouse_pos.X, mouse_pos.Y)
	const result = workspace:Raycast(unitRay.Origin, unit_ray.Direction * INTERACTABLE_RANGE, ray_params)
	return result and result.Instance or nil
end

local function 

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
  held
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
end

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
