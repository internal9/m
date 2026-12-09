const TweenService = game:GetService("TweenService")
const ReplStorage = game:GetService("ReplicatedStorage")
const ServerStorage = game:GetService("ServerStorage")

const door_event = ReplStorage.Remotes.DoorEvent
const room_templates = ServerStorage.Rooms:GetChildren()
const rooms = workspace.Rooms

const DOOR_STATES = {
  OPEN = 0,
  CLOSED = 1,
	MOVING = 2,
  KICKED = 3,
}
const DOOR_MOVE_TIMES = {

}

const DOOR_MOVE_ANGLES = {
	NORMAL = math.rad(85),
	KICK = math.rad(125),
	
}

const DOOR_MOVE_TYPES = {
	PEEK = 0,
	NORMAL = 1,
	KICK = 2,
}

const door_tween_info = TweenInfo.new(
	DOOR_TWEEN_TIME,
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)

local function on_door_event(player, door, type)
	if type == DOOR_MOVE_TYPES.PEEK then
		
	elseif type == DOOR_MOVE_TYPES.NORMAL then
		const state = door:GetAttribute("State")
		if state == DOOR_STATES.MOVING or state == DOOR_STATES.KICKED then return end
	  const room = door.Parent.Parent
	  const dir_sign = door:GetAttribute("State") == DOOR_STATES.CLOSE and 1 or -1
	  const new_hinge_cf = closedCFrame * CFrame.Angles(0, math.rad(SWING_ANGLE) * dir_sign, 0)
	  const tween = TweenService:Create(door.PrimaryPart, door_tween_info, {CFrame = new_hinge_cf})
		door_tweens[door] = tween
		tween.Completed:Once(function()
			tween:Destroy()
		end)
	else
		
	end
end

local function new_room(start_cf)
  const room = room_templates[math.random(1, #room_templates)]:Clone()
  room.Doors.Start.Label.Text = 
  room:PivotTo(start_cf)
end

local function init()
  for _, room_template in room_templates do
    room_template.PrimaryPart = room_template.start
    for _, door in room.Doors:GetChildren() do
      door:SetAttribute("State", DOOR_STATES.CLOSED)
    end
  end
  new_room(workspace.start_room.exits[1].CFrame)
  door_event.OnServerEvent:Connect(on_door_event)
end
init()
