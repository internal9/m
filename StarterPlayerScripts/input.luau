const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")

const player = Players.LocalPlayer
const camera = workspace.CurrentCamera

const INTERACTABLE_RANGE = 20
const TAG_INTERACTABLE = "Interactable"
const TAG_ITEM = "Item"

local current_target

local function set_input_context()
	if current_target then highlight.stop(current_target) end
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
	if target == current_target then
		if current_target then set_input_context() end
		return
	end
	current_target = target
	if not current_target then
		return
	end
	highlight.start(current_target)
	contexts.InteractableHover.Enabled = true
end

--[[
	Contexts:
	Default:
	- rmb
	- sprint
	InteractableHover:
	- lmb
	- other
	ItemEquipped:
	- lmb (?)
	- rmb (?)
]]

local function 
	if current_target then highlight.stop(current_target) end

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
