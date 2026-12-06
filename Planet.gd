extends RigidBody2D

const Dispencer = preload("res://EnergyDispencer.tscn")

export var gravityForce = 100
export var orbitRadius = 100
export var orbitTime = 10
export var orbitDirection = 1
export var planetType = 0
export var hasDispencer = false
export var targetDispencer = 0
export var dispencerValue = 0

onready var gravityCentre = $GravityCentre
onready var atmos = $Atmosphere
onready var originalPosition = transform.origin

var rot = 0
var radius = 0
var effectRadius = 64
# How far the planet moved during the last physics frame. The player uses
# this to ride along with the planet while standing on it.
var frame_motion = Vector2.ZERO
var dispencer = null


func _ready():
	atmos.set_gravity_is_point(true)

	var changeType = 0
	if planetType <= 3:
		$Back.set_animation("Small")
		$Front.set_animation("Small")
		radius = 15
	else:
		$Back.set_animation("Medium")
		$Front.set_animation("Medium")
		radius = 30
		changeType = 4
	effectRadius = radius * 2.5

	# Give every planet its own shapes so the sizes do not leak between instances
	$Radius.shape = $Radius.shape.duplicate()
	$Radius.shape.radius = radius
	var effect = atmos.get_node("GravityEffect")
	effect.shape = effect.shape.duplicate()
	effect.shape.radius = effectRadius

	set_mode(MODE_KINEMATIC)
	$Back.frame = planetType - changeType
	$Front.frame = planetType - changeType
	$Front.z_index = 1000
	$Back.z_index = 100

	update_orbit(0)
	frame_motion = Vector2.ZERO

	# Create the energy dispencer (properties must be set before it enters the tree)
	if hasDispencer:
		dispencer = Dispencer.instance()
		dispencer.planet = self
		dispencer.targetDis = targetDispencer
		dispencer.dispencerValue = dispencerValue
		add_child(dispencer)


func _physics_process(delta):
	update_orbit(delta)


func update_orbit(delta):
	var before = global_position
	if orbitRadius:
		rot += orbitDirection * (delta * 60) / orbitTime
		var v = 2 * PI * orbitRadius
		transform.origin = originalPosition + Vector2(v * sin(rot), v * cos(rot))
	frame_motion = global_position - before


func surface_point(direction = Vector2.UP, height = 8):
	return global_position + direction.normalized() * (radius + height)


func is_in_gravity_field(pos):
	return gravityCentre.get_global_position().distance_to(pos) <= effectRadius
