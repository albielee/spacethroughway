extends Control

# Draws the in-game overlay: health, oxygen, cables, timer and messages.

var game = null
var font = null
var big_font = null
var title_font = null

func _ready():
	anchor_right = 1
	anchor_bottom = 1
	mouse_filter = MOUSE_FILTER_IGNORE
	font = make_font(18)
	big_font = make_font(28)
	title_font = make_font(54)

static func make_font(size):
	var f = DynamicFont.new()
	f.font_data = load("res://fonts/DejaVuSansMono-Bold.ttf")
	f.size = size
	f.outline_size = 2
	f.outline_color = Color(0.08, 0.02, 0.18)
	return f

func _process(_delta):
	update()

func draw_text_centered(f, text, y, col = Color.white):
	var w = f.get_string_size(text).x
	draw_string(f, Vector2((rect_size.x - w) / 2, y), text, col)

func _draw():
	if game == null:
		return
	var player = game.player
	var x = 24
	var y = 36

	#Health
	draw_string(font, Vector2(x, y), "HEALTH", Color.white)
	for i in range(player.MAX_HEALTH):
		var col = Color("ff4f69") if i < player.health else Color(1, 1, 1, 0.15)
		draw_rect(Rect2(x + 90 + i * 26, y - 15, 20, 18), col)

	#Oxygen
	y += 30
	draw_string(font, Vector2(x, y), "OXYGEN", Color.white)
	var frac = player.oxygen / player.MAX_OXYGEN
	var bar = Rect2(x + 90, y - 15, 180, 18)
	draw_rect(bar, Color(1, 1, 1, 0.15))
	var o2col = Color("49e7ec")
	if frac < 0.3 and int(OS.get_ticks_msec() / 200) % 2 == 0:
		o2col = Color("ff4f69")
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), o2col)

	#Cables
	y += 30
	draw_string(font, Vector2(x, y), "CABLES", Color.white)
	var i = 0
	for d in game.dispencers:
		var c = d.color_for(d.targetDis)
		var r = Rect2(x + 90 + i * 26, y - 15, 20, 18)
		if d.is_plugged():
			draw_rect(r, c)
		else:
			draw_rect(r, c, false, 2.0)
		i += 1

	#Timer
	var t = game.format_time(game.elapsed)
	var tw = font.get_string_size(t).x
	draw_string(font, Vector2(rect_size.x - tw - 24, 36), t, Color.white)

	#Controls reminder
	var help = "Arrows/WASD move   Up/W/Space jump   E drop plug   Esc menu"
	draw_text_centered(font, help, rect_size.y - 20, Color(1, 1, 1, 0.55))

	#Carry hint
	if player.carrying != null and game.state == game.PLAYING:
		var cname = player.carrying.color_name_for(player.carrying.targetDis)
		var ccol = player.carrying.color_for(player.carrying.targetDis)
		draw_text_centered(font, "Carrying the %s plug: bring it to the %s socket" % [cname, cname], rect_size.y - 50, ccol)

	#Message
	if game.message_time > 0 and game.message != "":
		var a = clamp(game.message_time, 0, 1)
		draw_text_centered(big_font, game.message, rect_size.y * 0.28, Color(1, 1, 1, a))

	#Overlays
	if game.state == game.DEAD:
		draw_rect(Rect2(Vector2.ZERO, rect_size), Color(0.05, 0, 0.1, 0.5))
		draw_text_centered(title_font, "LOST IN SPACE", rect_size.y * 0.42, Color("ff4f69"))
		draw_text_centered(big_font, game.death_reason, rect_size.y * 0.42 + 50)
		draw_text_centered(font, "Respawning...", rect_size.y * 0.42 + 90, Color(1, 1, 1, 0.7))
	elif game.state == game.WON:
		draw_rect(Rect2(Vector2.ZERO, rect_size), Color(0.05, 0, 0.1, 0.6))
		draw_text_centered(title_font, "SYSTEM POWERED!", rect_size.y * 0.38, Color("ffda45"))
		draw_text_centered(big_font, "All cables connected in %s" % game.format_time(game.elapsed), rect_size.y * 0.38 + 55)
		draw_text_centered(big_font, "Deaths: %d" % game.deaths, rect_size.y * 0.38 + 95)
		draw_text_centered(font, "Press Enter to play again, Esc for the title screen", rect_size.y * 0.38 + 150, Color(1, 1, 1, 0.8))
	elif game.state == game.PAUSED:
		draw_rect(Rect2(Vector2.ZERO, rect_size), Color(0.05, 0, 0.1, 0.6))
		draw_text_centered(title_font, "PAUSED", rect_size.y * 0.42, Color.white)
		draw_text_centered(font, "Esc to resume, Q to quit to the title screen", rect_size.y * 0.42 + 50, Color(1, 1, 1, 0.8))
