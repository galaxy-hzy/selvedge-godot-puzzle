extends SceneTree
## Replay the actual game scene through its root Viewport. Inject an in-memory
## album, never unlock directly. Optionally write original textures in a new folder.
const Main = preload("res://main.tscn")
const Album = preload("res://folio.gd")
const ROUTES = ["12","212","1243","43234","321","43213","231434","4214123","413423","34213214","2211232143","323412313453"]
var game
var good := 0
var bad := 0
var plates := 0
var dir := ""
var key_events := 0
var mouse_events := 0
var optimal_turns := 0
var cases := 0
var journal := []

func _initialize():
	call_deferred("run")

func check(ok, label):
	if not ok:
		printerr("FAIL ",label)
		bad+=1
	else:
		good+=1

func report(section):
	cases+=1
	print("CASE ",section," checks_so_far=",good," cumulative_failures=",bad)

func key(code,echo=false,control=false):
	var e = InputEventKey.new()
	e.keycode=code
	e.pressed=true
	e.echo=echo
	e.ctrl_pressed=control
	root.push_input(e,true)
	key_events+=1

func click(x,y,right=false):
	var e=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.button_index=MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
	e.pressed=true
	root.push_input(e,true)
	mouse_events+=1

func hover(x,y):
	var e=InputEventMouseMotion.new()
	e.position=Vector2(x,y)
	root.push_input(e,true)
	mouse_events+=1

func enter_path(path):
	for ch in path:
		key(KEY_0+int(ch))

func plate(name):
	var im=game.still
	check(im.get_size()==Vector2i(1600,1000),name+" dimensions")
	check(im.get_pixel(400,300).a==1.0 and im.get_pixel(0,0)!=im.get_pixel(800,500),name+" opaque field")
	if dir!="":
		if im.save_png(dir.path_join(name+".png"))!=OK:
			printerr("FAIL capture ",name)
			bad+=1
	plates+=1

func menus():
	check(game.screen=="cover" and game.folio.finished()==0,"fresh title")
	plate("cover")
	click(565,808)
	check(game.screen=="guide" and game.page==0,"open guide")
	plate("guide01")
	key(KEY_RIGHT)
	check(game.page==1,"flip page")
	plate("guide02")
	click(1219,192)
	check(game.page==2,"pin page")
	plate("guide03")
	key(KEY_ENTER)
	check(game.screen=="cover","guide closes")
	key(KEY_M)
	plate("locked")
	check(game.screen=="folio" and game.folio.open_until()==0,"fresh folio")
	click(629,300)
	key(KEY_RIGHT)
	check(game.screen=="folio" and game.cursor==0,"locked pattern")
	key(KEY_ESCAPE)
	click(395,702)
	check(game.screen=="loom" and game.engine.level==0,"begin")
	plate("opening")
	report("navigation")

func controls():
	var model=game.engine
	key(KEY_4)
	key(KEY_1,true)
	key(KEY_1,false,true)
	click(40,630)
	check(model.moves==[],"ignore invalid/echo/modifier/background")
	hover(332,833)
	check(game.hover=="card1" and model.moves==[],"hover does not consume")
	plate("preview")
	key(KEY_RIGHT)
	check(game.hover=="card2","keyboard preview")
	key(KEY_LEFT)
	key(KEY_ENTER)
	check(model.moves==[1] and model.current()==[2,1,3,4],"confirm selected card")
	click(412,544,true)
	check(model.moves.is_empty(),"right button undo")
	key(KEY_KP_1)
	check(model.moves==[1],"numpad")
	key(KEY_I)
	check(game.screen=="guide" and game.page==0,"context guide")
	key(KEY_ESCAPE)
	key(KEY_M)
	key(KEY_M)
	check(game.screen=="loom" and model.moves==[1],"overlay preserves unsealed state")
	key(KEY_Z)
	check(model.current()==[1,2,3,4],"undo restores full warp")
	report("inputs")
	enter_path("333")
	check(model.status=="spent" and model.moves.size()==3 and model.awards()==0,"cap blocks")
	key(KEY_1)
	check(model.moves==[3,3,3],"spent board locked")
	plate("spent")
	click(1430,700)
	check(game.tip=={"undo":3,"card":1,"distance":2},"dead-end hint")
	plate("rewind_hint")
	click(514,221)
	check(model.moves.is_empty() and model.assisted,"jump back, assistance retained")
	key(KEY_H)
	check(game.tip.undo==0 and game.tip.card==1 and model.moves==[],"live hint")
	key(KEY_ENTER)
	key(KEY_2)
	check(game.screen=="result" and model.awards()==1 and game.folio.medals[0]==1,"hint score")
	key(KEY_R)
	check(not model.assisted and model.moves==[] and game.screen=="loom","fresh retry")
	report("limits_hint_and_rewind")

func detours(i):
	var model=game.engine
	if i==3:
		enter_path("121323")
		check(model.status=="won" and model.moves.size()==6 and model.awards()==2,"win outranks exhaustion at cap")
		plate("over_par")
		key(KEY_R)
		report("two_stars")
	if i==4:
		key(KEY_3)
		check(model.current()==[1,2,4,-3],"cross then flip")
		plate("flips")
		key(KEY_BACKSPACE)
		check(model.current()==model.spec.start,"undo a flip")
		key(KEY_I)
		check(game.page==1,"chapter two help")
		key(KEY_I)
		report("signed_rows")
	if i==5:
		enter_path("132123")
		check(model.current()==[-5,1,-4,2,3] and model.matches()==2,"right order, three wrong faces")
		check(model.status=="spent" and game.folio.medals[i]==0,"signs required")
		plate("wrong_faces")
		click(1240,695)
		report("face_guard")
	if i==8:
		enter_path("113")
		check(model.status=="jam" and model.broken==[[3,5,-5]],"single pin rejected")
		key(KEY_Z)
		check(model.status=="live" and model.moves==[1,1] and model.broken.is_empty(),"undo unjams")
		key(KEY_R)
		report("first_pin")
	if i==11:
		key(KEY_I)
		check(game.page==2,"chapter three help")
		key(KEY_ESCAPE)
		plate("final_start")
		enter_path("14")
		hover(172,842)
		check(model.moves.size()==2 and model.preview(1)[4]==-3,"pin warning is a preview")
		plate("pin_preview")
		enter_path("125423")
		check(model.moves==[1,4,1] and model.status=="jam" and model.broken==[[3,5,6]],"eight-move false shortcut rejected at three")
		check(game.folio.medals[11]==0 and model.awards()==0,"no seal on jam")
		plate("miss")
		key(KEY_H)
		check(game.tip=={"undo":3,"card":3,"distance":12},"shortest repair after jam")
		key(KEY_R)
		key(KEY_H)
		check(game.tip=={"undo":0,"card":3,"distance":12},"minimum continuation")
		plate("final_hint")
		key(KEY_R)
		report("terminal_trap")

func campaign():
	var model=game.engine
	for i in ROUTES.size():
		check(game.screen=="loom" and model.level==i and model.moves.is_empty(),"level "+str(i+1))
		detours(i)
		var route=ROUTES[i]
		for j in route.length():
			var id=int(route[j])
			var before=model.current().duplicate()
			var expected=model.preview(id)
			check(before==model.current() and expected.size()==before.size(),"preview pure")
			if i==0:
				click(320 if j==0 else 783,856)
			elif i%2:
				key(KEY_0+id)
			else:
				var region=Rect2()
				for item in game.painter.hits:
					if item[0]=="card"+str(id): region=item[1]
				var p=region.get_center()
				click(p.x,p.y)
			optimal_turns+=1
			check(model.current()==expected and model.moves.size()==j+1,"applied preview")
			check(model.status==("won" if j==route.length()-1 else "live"),"no early/late win")
			if i==0 and j==0:
				plate("first_move")
				await process_frame
			if i==11 and j==5:
				check(model.current()[4]==5 and model.current()[1]==1,"double pin")
				plate("paired_pins")
			if i==11 and j==7: plate("weave")
			journal.append({"level":i+1,"step":j+1,"card":id,"now":model.current().duplicate(),"status":model.status})
		check(model.current()==model.spec.target and game.screen=="result","target and overlay")
		check(model.awards()==3 and game.folio.medals[i]==3,"par perfect")
		check(game.folio.open_until()==mini(11,i+1),"next available")
		await process_frame
		if i==0:
			plate("sealed")
			click(561,757)
			check(game.screen=="inspect","view sealed work")
			key(KEY_1)
			check(model.moves==[1,2],"sealed weave immutable")
			key(KEY_ENTER)
			check(game.screen=="result","return to seal")
		if i==11:
			plate("complete")
			key(KEY_V)
			plate("brocade")
			key(KEY_ESCAPE)
		key(KEY_ENTER)
	check(campaign_complete(),"all twelve")
	plate("all_patterns")
	print("CAMPAIGN optimal_steps=",optimal_turns," best_stars=",game.folio.total()," sealed=",game.folio.finished())
	report("campaign")

func campaign_complete():
	return game.screen=="folio" and game.folio.finished()==12 and game.folio.total()==36 and optimal_turns==71

func profile():
	key(KEY_UP)
	key(KEY_LEFT)
	check(game.cursor==6,"folio cursor")
	key(KEY_ENTER)
	check(game.screen=="loom" and game.engine.level==6 and game.engine.moves.is_empty(),"replay unlocked")
	key(KEY_H)
	enter_path(ROUTES[6])
	check(game.engine.awards()==1 and game.folio.medals[6]==3,"best retained")
	var raw=game.folio.dump()
	var loaded=Album.new(true)
	check(loaded.restore(raw) and loaded.total()==36 and loaded.last==7,"profile round trip")
	for invalid in ["", "{", "[2,", "{}", "42", "null", '{"v":1,"last":0,"medals":[3]}',
		'{"v":1,"last":0,"medals":[0,3,0,0,0,0,0,0,0,0,0,0]}',
		'{"v":1,"last":0,"medals":[4,0,0,0,0,0,0,0,0,0,0,0]}',
		'{"v":1,"last":5,"medals":[0,0,0,0,0,0,0,0,0,0,0,0]}',
		'{"v":1,"last":0,"medals":[0.2,0,0,0,0,0,0,0,0,0,0,0]}']:
		check(not loaded.restore(invalid) and loaded.dump()==raw,"invalid record rejected atomically")
	if dir!="":
		var fixture=dir.path_join("progress-fixture.json")
		if FileAccess.file_exists(fixture):
			printerr("Choose a new capture directory.")
			bad+=1
		else:
			var storage=Album.new(false,fixture)
			var parsed=storage.restore(raw)
			storage.commit()
			var reopened=Album.new(false,fixture)
			if not parsed or storage.storage_warning or reopened.storage_warning or reopened.dump()!=raw:
				printerr("FAIL progress disk round trip")
				bad+=1
			else:
				print("DISK synthetic_profile=roundtrip_ok")
		var stream=FileAccess.open(dir.path_join("turns.json"),FileAccess.WRITE)
		if stream:
			stream.store_string(JSON.stringify(journal,"  ")+"\n")
			stream.close()
		else:
			printerr("FAIL turn journal")
			bad+=1
	report("progress")

func run():
	var args=OS.get_cmdline_user_args()
	if args.size():
		dir=args[0]
	game=Main.instantiate()
	game.folio=Album.new(true)
	root.add_child(game)
	current_scene=game
	await process_frame
	menus()
	controls()
	await campaign()
	profile()
	check(game.painter.overflow.is_empty() and game.painter.missing_glyphs.is_empty() and game.painter.svg_errors==0,"text/geometry/raster")
	print("REPLAY cases=",cases," keys=",key_events," pointer=",mouse_events," plates=",plates," checks=",good," failures=",bad)
	quit(int(bad!=0))
