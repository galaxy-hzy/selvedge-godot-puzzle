extends Control
const Weaving = preload("res://loom.gd")
const Album = preload("res://folio.gd")
const UI = preload("res://view.gd")
var engine = Weaving.new()
var folio: RefCounted
var painter = UI.new()
var screen := "cover"
var before := "cover"
var guide_return := "cover"
var hover := ""
var tip := {}
var cursor := 0
var page := 0
var still: Image
var _texture: ImageTexture
var _spark_time := 0.0
var _spark_at := Vector2.ZERO
var _celebrate := false

func _ready():
	# Tests inject an in-memory album before adding the real scene to their viewport.
	if folio == null:
		folio = Album.new()
	redraw()
	set_process(false)

func redraw():
	still = painter.render(screen,engine,folio,hover,tip,cursor,page)
	if _texture==null:
		_texture=ImageTexture.create_from_image(still)
	else:
		_texture.update(still)
	queue_redraw()

func _draw():
	draw_texture(_texture,Vector2.ZERO)
	# Transient brass filings. They never alter the persistent board texture.
	if _spark_time>0:
		var t = 1.0-_spark_time
		var count = 39 if _celebrate else 11
		for i in count:
			var angle = i*TAU/count
			var r = Vector2(cos(angle),sin(angle))*(18+t*(67+(i*43)%55))
			if _celebrate:
				r *= Vector2(2.96,1.65)
			r.y += t*t*48
			var tint = Color(UI.PALETTE[i%6] if _celebrate else UI.GOLD,1.0-t)
			draw_circle(_spark_at+r,1.5+i%4,tint)

func _process(dt):
	_spark_time = maxf(0.0,_spark_time-dt*(1.1 if _celebrate else 2.9))
	if _spark_time<=0:
		set_process(false)
	queue_redraw()

func sparks(pos:Vector2,celebrate=false):
	_spark_time = 1.0
	_spark_at = pos
	_celebrate = celebrate
	set_process(true)

func begin(index:int):
	if not folio.enter(index):
		return
	engine.load_pattern(index)
	screen = "loom"
	tip = {}

func play(number:int):
	if screen!="loom" or not engine.pick(number):
		return
	tip = {}
	if engine.status=="won":
		folio.seal(engine.level,engine.awards())
		screen="result"
		sparks(Vector2(800,280),true)
	else:
		sparks(Vector2(UI.X0+(UI.X1-UI.X0)*engine.moves.size()/engine.spec.cap,220))

func dispatch(action:String):
	if action.is_empty():
		return
	_spark_time = 0
	hover = ""
	match action:
		"start": begin(folio.last)
		"cover": screen = "cover"
		"guide":
			if screen=="guide":
				screen=guide_return
			else:
				guide_return=screen
				page=0 if screen=="cover" else floori(engine.level/4.0)
				screen="guide"
		"folio":
			if screen=="folio":
				screen=before
			else:
				before=screen
				cursor=folio.last
				screen="folio"
		"back":
			if screen=="guide":
				screen=guide_return
			elif screen=="folio":
				screen=before
			elif screen=="inspect":
				screen="result"
			elif screen=="result":
				screen="inspect"
			else:
				screen="cover"
		"page_next":
			if page==2:
				screen=guide_return
			else:
				page+=1
		"undo":
			if screen=="loom":
				engine.rewind(engine.moves.size()-1)
				tip={}
		"reset":
			engine.restart()
			screen="loom"
			tip={}
		"hint":
			if screen=="loom":
				tip=engine.hint()
				if tip.size() and tip.undo==0:
					hover="card"+str(tip.card)
		"inspect": screen="inspect"
		"result": screen="result"
		"next":
			if engine.level==11:
				before="result"
				cursor=11
				screen="folio"
			else:
				begin(engine.level+1)
		_:
			if action.begins_with("card"):
				play(int(action.trim_prefix("card")))
			elif action.begins_with("pattern"):
				begin(int(action.trim_prefix("pattern")))
			elif action.begins_with("back") and screen=="loom":
				engine.rewind(int(action.trim_prefix("back"))-1)
				tip={}
			elif action.begins_with("page"):
				page=int(action.trim_prefix("page"))
	redraw()

func key_action(code: int) -> String:
	var confirm = code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
	var digit = code-KEY_0
	if code>=KEY_KP_1 and code<=KEY_KP_5:
		digit=code-KEY_KP_1+1
	if code==KEY_ESCAPE:
		return "back"
	if code==KEY_I and screen in ["loom","cover","inspect","guide"]:
		return "guide"
	if code==KEY_M and screen in ["loom","cover","inspect","folio","result"]:
		return "folio"
	if screen=="guide":
		if confirm or code==KEY_RIGHT: return "page_next"
		if code==KEY_LEFT: return "page"+str(maxi(page-1,0))
		if digit>=1 and digit<=3: return "page"+str(digit-1)
	elif screen=="cover":
		if confirm: return "start"
	elif screen=="folio":
		if confirm: return "pattern"+str(cursor)
		if code==KEY_T: return "cover"
		var steps={KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-4,KEY_DOWN:4}
		if steps.has(code):
			cursor=clampi(cursor+steps[code],0,folio.open_until())
			return "refresh"
	elif screen=="result":
		if confirm: return "next"
		if code==KEY_R: return "reset"
		if code==KEY_V: return "inspect"
	elif screen=="inspect":
		if confirm or code==KEY_V: return "result"
	elif screen=="loom":
		if code==KEY_Z or code==KEY_BACKSPACE: return "undo"
		if code==KEY_R: return "reset"
		if code==KEY_H: return "hint"
		if engine.status!="live": return ""
		if digit>=1 and digit<=engine.spec.cards.size(): return "card"+str(digit)
		if confirm and hover.begins_with("card"): return hover
		if code in [KEY_LEFT,KEY_RIGHT]:
			var dir = 1 if code==KEY_RIGHT else -1
			var previous = int(hover.trim_prefix("card"))-1 if hover.begins_with("card") else (-1 if dir>0 else 0)
			hover="card"+str(1+posmod(previous+dir,engine.spec.cards.size()))
			redraw()
	return ""

func _input(event:InputEvent):
	var action := ""
	if event is InputEventKey:
		if not event.pressed or event.echo or event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
			return
		action=key_action(event.keycode)
	elif event is InputEventMouseMotion:
		var id=painter.at(event.position)
		if id!=hover:
			hover=id
			if screen=="folio" and id.begins_with("pattern"):
				cursor=int(id.trim_prefix("pattern"))
			redraw()
		return
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			action=painter.at(event.position)
		elif event.button_index==MOUSE_BUTTON_RIGHT and screen=="loom":
			action="undo"
	if not action.is_empty():
		get_viewport().set_input_as_handled()
		dispatch(action)
