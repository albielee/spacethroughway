extends KinematicBody2D

signal died(reason)
signal damaged(health)

var speed = Vector2.ZERO
var xDirection = 1
var yDirection = 1
var velocity = Vector2()
var closestPlanet = null
var playerRot = 0
var state = 0 #0 = on planet gravity
var stateDelay = 0

# Gameplay
var health = MAX_HEALTH
var oxygen = MAX_OXYGEN
var invulnerable = 0.0
var carrying = null       # EnergyDispencer whose plug we are holding
var home_planet = null
var alive = true
var controls_enabled = true

const MAX_SPEED = 2000
const MAX_VERTICAL_SPEED = 10000
const MAX_SPACE_SPEED = 6600
const JUMP_SPEED = 3000
const ACCELERATION = 50
const FRICTION = 0.1
const SPACE_FRICTION = 0.02
const MAX_HEALTH = 3
const MAX_OXYGEN = 25.0
const OXYGEN_REFILL_RATE = 12.0
const KNOCKBACK = 5000
const TurnTowards = preload("res://turnTowards.gd")

onready var ANIM = $AnimatedSprite
onready var particleJetUp = $ParticlesJetUp
onready var particleJetRight = $ParticlesJetRight
onready var particleJetLeft = $ParticlesJetLeft
onready var particleJetDown = $ParticlesJetDown
onready var turn_towards = TurnTowards.new()

#States
enum {
	PLANET = 0,
	SPACE = 1
}

func _ready():
	add_to_group("Player")
	z_index = 100


func can_carry():
	return alive


func _physics_process(delta):
	if !alive:
		return

	var nextPlanet = get_closest_planet()

	#Switch area state
	if nextPlanet and nextPlanet.is_in_gravity_field(get_global_position()):
		state = PLANET
		stateDelay = 20

		#If changing planet
		if nextPlanet != closestPlanet:
			closestPlanet = nextPlanet
			#invert y velocity so player moves towards planet centre
			if speed.y < 0:
				speed.y = -speed.y
	elif stateDelay == 0:
		state = SPACE

	#Ride along with the planet we are standing on
	if state == PLANET and closestPlanet:
		global_position += closestPlanet.frame_motion

	#Jet Particles
	particleJetRight.emitting = false
	particleJetUp.emitting = false
	particleJetLeft.emitting = false
	particleJetDown.emitting = false

	#State delay allows for the certainty of a state changed. This stops the player jumping
	#between space and planet states at the edge of a planets atmosphere
	if stateDelay > 0:
		stateDelay -= 1

	#movement for space or planet
	match state:
		PLANET:
			planetState(delta)
		SPACE:
			spaceState(delta)

	update_status(delta)

	#Get up direction so that the floor can be determined based on rotation
	var up_direction = Vector2(sin(playerRot), -cos(playerRot))

	#Set rotation and rotation of velocity vector
	velocity = Vector2(speed.x * delta, speed.y * delta)
	velocity = velocity.rotated(playerRot)

	set_rotation(playerRot)
	velocity = move_and_slide(velocity, up_direction)

	#Drop the plug
	if Input.is_action_just_pressed("pickup") and carrying != null:
		carrying.snap_back("You let go of the plug.")

	update()


func update_status(delta):
	if invulnerable > 0:
		invulnerable -= delta
		ANIM.visible = int(invulnerable * 12) % 2 == 0
	else:
		ANIM.visible = true

	if state == SPACE:
		oxygen -= delta
		if oxygen <= 0:
			oxygen = 0
			die("You ran out of oxygen. Planets refill your air!")
	else:
		oxygen = min(MAX_OXYGEN, oxygen + OXYGEN_REFILL_RATE * delta)


func take_damage(from_position, amount = 1, reason = "You were eaten by a space shark!"):
	if !alive or invulnerable > 0:
		return
	health -= amount
	invulnerable = 1.5
	if carrying != null:
		carrying.snap_back("You dropped the plug!")
	#Knock the player away from whatever hit them
	var away = (global_position - from_position).normalized()
	speed = away.rotated(-playerRot) * KNOCKBACK
	emit_signal("damaged", health)
	if health <= 0:
		die(reason)


func die(reason):
	if !alive:
		return
	alive = false
	if carrying != null:
		carrying.snap_back("")
	ANIM.visible = false
	emit_signal("died", reason)


func respawn():
	alive = true
	health = MAX_HEALTH
	oxygen = MAX_OXYGEN
	invulnerable = 2.0
	speed = Vector2.ZERO
	state = PLANET
	stateDelay = 20
	if home_planet:
		closestPlanet = home_planet
		global_position = home_planet.surface_point(Vector2.UP, 9)
	playerRot = 0
	rotation = 0
	ANIM.visible = true


func input_strength(action):
	if !controls_enabled or !alive:
		return 0.0
	return Input.get_action_strength(action)


func input_just_pressed(action):
	return controls_enabled and alive and Input.is_action_just_pressed(action)


func planetState(delta):
	applyPlanetJump(delta)
	applyPlanetMovement(delta)
	applyPlanetGravity(delta)

	#Rotate player towards planet
	if closestPlanet:
		var planetT = closestPlanet.gravityCentre.get_global_position()
		var smoothForce = 500
		var smooth = smoothForce / max(1.0, get_global_position().distance_to(closestPlanet.get_global_position()))
		playerRot = turn_towards.turn_towards(playerRot, get_global_position(), planetT, min(1.0, smooth * delta))
	else:
		playerRot = get_rotation()


func spaceState(delta):
	applySpaceMovement(delta)


func applySpaceMovement(delta):
	if input_just_pressed("move_right"):
		ANIM.frame = 0 if xDirection != 1 else 1
		ANIM.play("Space")
	if input_just_pressed("move_left"):
		ANIM.frame = 0 if xDirection != -1 else 1
		ANIM.play("Space")
	if input_just_pressed("move_down") or input_just_pressed("move_up"):
		ANIM.play("Space")

	if input_strength("move_right"):
		particleJetRight.emitting = true
		xDirection = 1
		speed.x += ACCELERATION * xDirection
	elif input_strength("move_left"):
		particleJetLeft.emitting = true
		xDirection = -1
		speed.x += ACCELERATION * xDirection
	else:
		speed.x = lerp(speed.x, 0, SPACE_FRICTION)

	if input_strength("move_down"):
		particleJetDown.emitting = true
		yDirection = 1
		speed.y += ACCELERATION * yDirection
	elif input_strength("move_up"):
		particleJetUp.emitting = true
		yDirection = -1
		speed.y += ACCELERATION * yDirection
	else:
		speed.y = lerp(speed.y, 0, SPACE_FRICTION)

	speed = speed.limit_length(MAX_SPACE_SPEED)

	ANIM.set_flip_h(1 - xDirection)
	particleJetDown.position = Vector2(-6 * xDirection, -2 * yDirection)
	particleJetUp.position = Vector2(-6 * xDirection, -2 * yDirection)


func applyPlanetMovement(delta):
	var flr = is_on_floor()

	if ANIM.frame == 6:
		ANIM.frame = 1
	if input_just_pressed("move_left") or input_just_pressed("move_right"):
		ANIM.frame = 0
	if input_strength("move_left"):
		xDirection = -1
		speed.x += ACCELERATION * xDirection
		if flr:
			ANIM.play("Run")
	elif input_strength("move_right"):
		xDirection = 1
		speed.x += ACCELERATION * xDirection
		if flr:
			ANIM.play("Run")
	else:
		speed.x = lerp(speed.x, 0, FRICTION)
		if flr:
			ANIM.play("Idle")
			speed.y = lerp(speed.y, 0, FRICTION)
	ANIM.set_flip_h(1 - xDirection)
	speed.x = clamp(speed.x, -MAX_SPEED, MAX_SPEED)


func applyPlanetJump(delta):
	var flr = is_on_floor()
	if flr:
		if input_strength("move_up"):
			speed.y = -JUMP_SPEED
		else:
			speed.y += JUMP_SPEED * delta
	speed.y = clamp(speed.y, -MAX_VERTICAL_SPEED, MAX_VERTICAL_SPEED)
	#Animation
	if speed.y < 0:
		ANIM.play("Jump")
	elif !flr:
		ANIM.play("Fall")


func applyPlanetGravity(delta):
	if closestPlanet != null:
		var pos = get_global_position()
		if closestPlanet.is_in_gravity_field(pos) and !is_on_floor():
			speed.y += closestPlanet.gravityForce / max(1.0, pos.distance_to(closestPlanet.get_global_position()) - closestPlanet.radius)


func get_closest_planet():
	var distance = -1
	var foundPlanet = null
	for planet in get_tree().get_nodes_in_group("Planet"):
		if planet.gravityCentre:
			var d = planet.gravityCentre.get_global_position().distance_to(get_global_position())
			if distance < 0 or d < distance:
				foundPlanet = planet
				distance = d
	return foundPlanet


#Where the guide arrow should point: the target socket while carrying a plug,
#otherwise the nearest plug that still needs connecting.
func get_guide_target():
	if carrying != null:
		var t = carrying.get_target()
		if t:
			return [t.global_position, carrying.color_for(carrying.targetDis)]
		return null
	var best = null
	var best_d = -1
	for d in get_tree().get_nodes_in_group("Dispencer"):
		if !d.is_plugged():
			var dist = d.plug.global_position.distance_to(global_position)
			if best_d < 0 or dist < best_d:
				best_d = dist
				best = d
	if best:
		return [best.plug.global_position, best.color_for(best.targetDis)]
	return null


func _draw():
	if !alive:
		return
	var guide = get_guide_target()
	if guide == null:
		return
	var to_target = guide[0] - global_position
	if to_target.length() < 30:
		return
	var dir = to_target.rotated(-rotation).normalized()
	var tip = dir * 22
	var side = dir.tangent() * 4
	var base = dir * 15
	var col = guide[1]
	col.a = 0.85
	draw_colored_polygon(PoolVector2Array([tip, base + side, base - side]), col)
