extends Node

# Runs a round of Spacethroughway: reconnect every planet's energy cable
# while avoiding the space sharks, the sun and running out of oxygen.

enum { PLAYING, DEAD, WON, PAUSED }

const SUN_DANGER_RADIUS = 40
const RESPAWN_DELAY = 2.5

onready var player = $Player
onready var sun = $Sun

var state = PLAYING
var elapsed = 0.0
var deaths = 0
var dispencers = []
var message = ""
var message_time = 0.0
var death_reason = ""
var respawn_timer = 0.0
var hud = null


func _ready():
	randomize()
	pause_mode = PAUSE_MODE_PROCESS
	player.home_planet = $Planets.get_child(0)
	player.connect("died", self, "_on_player_died")
	player.connect("damaged", self, "_on_player_damaged")

	for d in get_tree().get_nodes_in_group("Dispencer"):
		dispencers.append(d)
		d.connect("picked_up", self, "_on_plug_picked_up")
		d.connect("plugged_in", self, "_on_plug_plugged_in")
		d.connect("snapped", self, "_on_plug_snapped")
	dispencers.sort_custom(self, "_sort_by_value")

	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud = preload("res://HUD.gd").new()
	hud.game = self
	layer.add_child(hud)

	player.respawn()
	show_message("Reconnect the energy cables on all %d planets!" % dispencers.size(), 5)


func _sort_by_value(a, b):
	return a.dispencerValue < b.dispencerValue


func show_message(text, duration = 3.0):
	message = text
	message_time = duration


func format_time(t):
	return "%02d:%02d" % [int(t) / 60, int(t) % 60]


func connected_count():
	var n = 0
	for d in dispencers:
		if d.is_plugged():
			n += 1
	return n


func _process(delta):
	if message_time > 0:
		message_time -= delta

	match state:
		PLAYING:
			elapsed += delta
			check_sun()
			if Input.is_action_just_pressed("ui_cancel"):
				set_paused(true)
		PAUSED:
			if Input.is_action_just_pressed("ui_cancel"):
				set_paused(false)
			elif Input.is_key_pressed(KEY_Q):
				get_tree().paused = false
				get_tree().change_scene("res://TitleScreen.tscn")
		DEAD:
			respawn_timer -= delta
			if respawn_timer <= 0:
				state = PLAYING
				player.respawn()
		WON:
			if Input.is_action_just_pressed("ui_accept"):
				get_tree().reload_current_scene()
			elif Input.is_action_just_pressed("ui_cancel"):
				get_tree().change_scene("res://TitleScreen.tscn")


func set_paused(p):
	state = PAUSED if p else PLAYING
	get_tree().paused = p


func check_sun():
	if player.alive and player.global_position.distance_to(sun.global_position) < SUN_DANGER_RADIUS:
		player.take_damage(sun.global_position, 1, "You flew too close to the sun!")


func _on_player_died(reason):
	deaths += 1
	death_reason = reason
	state = DEAD
	respawn_timer = RESPAWN_DELAY


func _on_player_damaged(health):
	if health > 0:
		show_message("Ouch! %d health left" % health, 1.5)


func _on_plug_picked_up(d):
	var cname = d.color_name_for(d.targetDis)
	show_message("Got the %s plug! Follow the arrow to the %s socket." % [cname, cname], 3)


func _on_plug_plugged_in(_d):
	var n = connected_count()
	if n >= dispencers.size():
		state = WON
		player.controls_enabled = false
		show_message("", 0)
	else:
		show_message("Connected! %d of %d cables done." % [n, dispencers.size()], 3)


func _on_plug_snapped(_d, reason):
	if reason != "":
		show_message(reason, 3)
