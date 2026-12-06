extends Camera2D

const ZOOM_PLANET = 0.4
const ZOOM_SPACE = 0.6

onready var turn_towards = preload("res://turnTowards.gd").new()

var player = null
var rot = 0

func _ready():
	var players = get_tree().get_nodes_in_group("Player")
	if players.size() > 0:
		player = players[0]
	zoom = Vector2(ZOOM_PLANET, ZOOM_PLANET)

func _physics_process(delta):
	if player == null:
		return
	set_global_position(player.get_global_position())
	rot = turn_towards.rot_towards(rot, player.get_rotation(), min(1.0, 2.5 * delta))
	set_rotation(rot)
	var target_zoom = ZOOM_SPACE if player.state == 1 else ZOOM_PLANET
	zoom = zoom.linear_interpolate(Vector2(target_zoom, target_zoom), min(1.0, 1.5 * delta))
