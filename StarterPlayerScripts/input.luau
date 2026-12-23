const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")

const player = Players.LocalPlayer
const camera = workspace.CurrentCamera

const INTERACTABLE_RANGE = 20
const TAG_INTERACTABLE = "Interactable"
const TAG_ITEM = "Item"

local current_target
const equipped_items = {}
local current_interactable_handler

local click_conn

local function set_pickup_handler()
	click_conn =
	contexts.InteractAbleHover.LMB.Pressed:Once(function()
		click_conn = nil
		if current_interactable_handler.unique_pickup then
			current_interactable_handler.unique_pickup()
		else
			current_interactable_handler.SOUNDS.PICKUP:Play()
			current_target.Parent = player.Character.Backpack
		end
	end)
end

local function input_context_state(mode)
	if mode == "default" then
		contexts.Default.Enabled = true
		contexts.Menu.Enabled = false
	elseif mode == "menu" then
		contexts.Default.Enabled = false
		contexts.Menu.Enabled = false
	elseif mode == "hoverstart" then
		highlight.start(current_target)
		if current_target:HasTag(TAG_ITEM) then
			contexts.InteractableHover.Enabled = true
			current_interactable_handler = item.handlers[current_target.Name]
			set_pickup_handler()
			current_interactable_handler.enable("hover")
		else	-- static interactable
			current_interactable_handler = interactle.handlers[current_target.Name]
			current_interactable_handler.enable()
		end
		gui.show_controls(current_target.Name, current_target)
	elseif mode == "hoverend" then
		highlight.stop(current_target)
		if click_conn then click_conn:Disconnect() click_conn = nil end
		current_interactable_handler.disable()
	elseif mode == "itemequip" then
		current_interactable_handler.enable("equip")
	elseif mode == "itemunequp" then
		current_interactable_handler.disable()
	elseif mode == "ded" then
		if current_interactable_handler then current_interactable_handler.disable("abort")
		contexts.Default.Enabled = false
	end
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
		if current_target then set_input_context("hoverstart") end
		return
	end
	current_target = target
	if not current_target then
		return
	end
	set_input_context("hoverend")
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
		set_input_context("ded")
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
	set_input_context("default")
end
init()
