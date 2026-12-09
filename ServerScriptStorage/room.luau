const TweenService = game:GetService("TweenService")
const ReplStorage = game:GetService("ReplicatedStorage")
const ServerStorage = game:GetService("ServerStorage")

const door_event = ReplStorage.Remotes.DoorEvent
const room_templates = ServerStorage.Rooms:GetChildren()
const rooms = workspace.Rooms

const SWING_ANGLE = 90
const TWEEN_TIME = 0.5

const door_tween_info = TweenInfo.new(
	TWEEN_TIME,
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)

const DOOR_STATES = {
  OPEN = 0,
  CLOSED = 1,
  KICKED = 2,
}

local function on_door_open(player, door)
  const room = door.Parent.Parent
  const openCFrame = closedCFrame * CFrame.Angles(0, math.rad(SWING_ANGLE), 0)
  const dir_sign = door:GetAttribute("State") == DOOR_STATES.CLOSE and 1 or -1
  TweenService.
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
  door_event.OnServerEvent:Connect(on_door_open)
end
init()
