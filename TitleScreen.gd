extends Control

const HUD = preload("res://HUD.gd")

var title_font = HUD.make_font(72)
var big_font = HUD.make_font(26)
var font = HUD.make_font(18)
var t = 0.0
var stars = preload("res://space_background.png")
var nebula = preload("res://nebula_1.png")
var spaceman = preload("res://Player/spaceman_space.png")
var shark = preload("res://Sharks/shark_1_swim.png")

func _ready():
	anchor_right = 1
	anchor_bottom = 1

func _process(delta):
	t += delta
	update()
	if Input.is_action_just_pressed("ui_accept"):
		get_tree().change_scene("res://World.tscn")

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		get_tree().change_scene("res://World.tscn")

func centered(f, text, y, col = Color.white):
	var w = f.get_string_size(text).x
	draw_string(f, Vector2((rect_size.x - w) / 2, y), text, col)

func _draw():
	draw_rect(Rect2(Vector2.ZERO, rect_size), Color("2b0f54"))
	draw_texture_rect_region(stars, Rect2(Vector2.ZERO, rect_size), Rect2(Vector2(t * 6, 0), rect_size))
	var n = nebula.get_size()
	draw_texture_rect(nebula, Rect2(Vector2(rect_size.x * 0.08, rect_size.y * 0.52), n * 1.2), false, Color(1, 1, 1, 0.8))

	#Floating spaceman
	var frame = Vector2(16, 20)
	var sp = Vector2(rect_size.x * 0.5 - frame.x * 3, rect_size.y * 0.47 + sin(t * 1.5) * 10)
	draw_texture_rect_region(spaceman, Rect2(sp, frame * 6), Rect2(Vector2.ZERO, frame))

	#Shark circling in the distance
	var sh = Vector2(32, 16)
	var a = t * 0.4
	var spos = Vector2(rect_size.x * 0.5 + cos(a) * 420, rect_size.y * 0.55 + sin(a) * 120)
	var heading = Vector2(-sin(a) * 420, cos(a) * 120).angle()
	draw_set_transform(spos, heading, Vector2(3, 3))
	draw_texture_rect_region(shark, Rect2(-sh / 2, sh), Rect2(Vector2(32 * (int(t * 12) % 8), 0), sh))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

	centered(title_font, "SPACETHROUGHWAY", rect_size.y * 0.24, Color("49e7ec"))
	centered(font, "The solar system's power grid is down. Reconnect the energy cables!", rect_size.y * 0.24 + 45, Color(1, 1, 1, 0.85))

	var y = rect_size.y * 0.70
	centered(font, "Walk to a planet's socket to grab its plug, then carry it to the socket of the same colour.", y)
	centered(font, "Jump between planets and jetpack through space. Watch your oxygen and beware the sharks!", y + 26)
	centered(font, "Arrows / WASD: move and jetpack     Up / W / Space: jump     E: drop plug     Esc: pause", y + 62, Color(1, 1, 1, 0.7))

	if int(t * 2) % 2 == 0:
		centered(big_font, "Press Enter or click to start", rect_size.y * 0.93, Color("ffda45"))
