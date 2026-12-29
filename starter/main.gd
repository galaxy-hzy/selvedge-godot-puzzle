extends Control
## Starter plate. It reads the brief's raw card rows without mutating the warp.
## Student tasks: implement signed moves, pins, budget, progress, input and coaching.
const Art = preload("res://atlas.gd")
const Data = preload("res://patterns.gd")
var art = Art.new()
var index := 0
var chosen := 1
var hover := ""
var still: Image
var _texture: ImageTexture

func _ready():
	refresh()

func refresh():
	var p = Data.PATTERNS[index]
	art.start(hover)
	art.mark(80,69)
	art.label("WORKBENCH",134,67,25,Art.PAPER,0,1.25,2.5)
	art.label("%02d  %s"%[index+1,p.name],800,66,29,Art.PAPER,.5,1.2,2.2,650)
	art.button("prev",1194,40,166,53,"< PREV")
	art.button("next",1378,40,166,53,"NEXT >")
	art.line(54,113,1548,113,Art.STEEL,2)
	art.label("STARTER  /  DATA VIEW",58,150,16,Art.GOLD)
	art.label("PAR %02d  /  LIMIT %02d"%[p.par,p.cap],794,150,16,Art.DIM,.5)
	art.label("%d STRANDS   %d PINS"%[p.start.size(),p.pins.size()],1540,150,16,Art.PAPER,1)
	art.weave(p,[p.start],[],[],false)
	art.label("CARD %d"%chosen,69,698,18,Art.GOOD)
	art.label("READ ROWS  "+str(p.cards[chosen-1]).replace("[","").replace("]",""),280,698,18,Art.PAPER)
	art.label("MINUS FLIPS THE LANDING ROW",1540,698,16,Art.GOLD,1)
	art.deck(p,p.start,true,chosen)
	art.label("ARROWS  BROWSE",55,969,14,Art.DIM)
	art.label("NO MOVES ARE APPLIED",800,969,14,Art.DIM,.5)
	art.label("1 - %d  INSPECT CARD"%p.cards.size(),1543,969,14,Art.DIM,1)
	still=art.frame()
	if _texture==null:
		_texture=ImageTexture.create_from_image(still)
	else:
		_texture.update(still)
	queue_redraw()

func _draw():
	draw_texture(_texture,Vector2.ZERO)

func _input(event:InputEvent):
	var action=""
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_LEFT: action="prev"
		if event.keycode==KEY_RIGHT: action="next"
		if event.keycode>=KEY_1 and event.keycode<=KEY_5:
			action="card"+str(event.keycode-KEY_0)
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		action=art.at(event.position)
	elif event is InputEventMouseMotion:
		var id=art.at(event.position)
		if id!=hover:
			hover=id
			refresh()
	if action.is_empty():
		return
	if action in ["next","prev"]:
		index=posmod(index+(1 if action=="next" else -1),Data.PATTERNS.size())
		chosen=1
	elif action.begins_with("card"):
		var num=int(action.trim_prefix("card"))
		if num>0 and num<=Data.PATTERNS[index].cards.size():
			chosen=num
	refresh()
	get_viewport().set_input_as_handled()
