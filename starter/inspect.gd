extends SceneTree
const Workbench=preload("res://main.tscn")
const Patterns=preload("res://patterns.gd")
var errors:=0
var passed:=0

func _initialize():
	call_deferred("run")

func expect(condition,what):
	if condition:
		passed+=1
	else:
		printerr("FAIL ",what)
		errors+=1

func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	root.push_input(e,true)

func click(x,y):
	var e=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	root.push_input(e,true)

func run():
	var app=Workbench.instantiate()
	root.add_child(app)
	current_scene=app
	await process_frame
	var original=JSON.stringify(Patterns.PATTERNS)
	var n=0
	for i in Patterns.PATTERNS.size():
		expect(app.index==i,"browse "+str(i))
		expect(app.still.get_size()==Vector2i(1600,1000),"plate dimensions")
		for j in Patterns.PATTERNS[i].cards.size():
			key(KEY_1+j)
			expect(app.chosen==j+1,"select "+str(j+1))
			n+=1
		key(KEY_RIGHT)
	expect(app.index==0,"wrap first")
	click(1273,69)
	expect(app.index==11,"pointer previous")
	click(826,837)
	expect(app.chosen==3,"pointer inspect")
	var args=OS.get_cmdline_user_args()
	if args.size():
		var err=app.still.save_png(args[0].path_join("starter.png"))
		if err!=OK: errors+=1
	click(1431,69)
	expect(app.index==0,"pointer next")
	expect(original==JSON.stringify(Patterns.PATTERNS),"data intact")
	expect(app.art.overflow.is_empty() and app.art.missing_glyphs.is_empty() and app.art.svg_errors==0,"art integrity")
	print("STARTER patterns=12 cards=",n," checks=",passed," failures=",errors)
	quit(int(errors!=0))
