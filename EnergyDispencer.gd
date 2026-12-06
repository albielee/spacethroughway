extends Area2D

# Each planet has an energy dispencer with a cable. Carry the plug at the end of
# the cable to the dispencer whose value matches targetDis (same colour).

signal picked_up(dispencer)
signal plugged_in(dispencer)
signal snapped(dispencer, reason)

const COLORS = [Color("ff4f69"), Color("ffda45"), Color("49e7ec"), Color("ff8142"),
				Color("7cff6b"), Color("c38bff")]
const COLOR_NAMES = ["red", "yellow", "cyan", "orange", "green", "violet"]
const MAX_CABLE_LENGTH = 520.0
const PICKUP_DISTANCE = 14.0
const PLUG_DISTANCE = 14.0
const PLUG_HOME = Vector2(6, 0)

onready var plug = $Plug
onready var string = $String

var planet = null
var player = null
var targetDis = 0
var foundTargetDis = null
var dispencerValue = 0
var pickupCooldown = 0.0


static func color_for(v):
	return COLORS[int(v) % COLORS.size()]


static func color_name_for(v):
	return COLOR_NAMES[int(v) % COLOR_NAMES.size()]


func _ready():
	z_index = 10
	$Dispencer/Sprite.modulate = color_for(dispencerValue)
	plug.get_node("Sprite").modulate = color_for(targetDis)
	string.set_color(color_for(targetDis))
	follow_planet()


func is_plugged():
	return foundTargetDis != null


func get_target():
	for d in get_tree().get_nodes_in_group("Dispencer"):
		if d != self and d.dispencerValue == targetDis:
			return d
	return null


func follow_planet():
	if planet != null:
		global_position = planet.global_position + Vector2(0, planet.radius + 5)
		string.gravity = (planet.global_position - global_position).normalized() * 10


func _process(delta):
	if pickupCooldown > 0:
		pickupCooldown -= delta
	follow_planet()

	if foundTargetDis != null:
		plug.global_position = foundTargetDis.global_position
	elif player != null:
		plug.global_position = player.global_position
		if global_position.distance_to(player.global_position) > MAX_CABLE_LENGTH:
			snap_back("The cable can't stretch that far! Wait for the planets to line up.")
			return
		var target = get_target()
		if target and plug.global_position.distance_to(target.global_position) <= PLUG_DISTANCE:
			plug_into(target)
	else:
		plug.position = PLUG_HOME
		try_pickup()


func try_pickup():
	if pickupCooldown > 0:
		return
	for p in get_tree().get_nodes_in_group("Player"):
		if p.carrying == null and p.can_carry() \
				and p.global_position.distance_to(plug.global_position) <= PICKUP_DISTANCE:
			player = p
			p.carrying = self
			emit_signal("picked_up", self)
			return


func plug_into(target):
	foundTargetDis = target
	if player:
		player.carrying = null
	player = null
	emit_signal("plugged_in", self)


func snap_back(reason = ""):
	if player:
		player.carrying = null
	player = null
	plug.position = PLUG_HOME
	pickupCooldown = 1.5
	emit_signal("snapped", self, reason)
