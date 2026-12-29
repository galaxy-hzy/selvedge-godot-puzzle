extends SceneTree
## Optional desktop-independent timing of the artwork used by the game.
const UI = preload("res://view.gd")
const Rules = preload("res://loom.gd")
const Album = preload("res://folio.gd")

func _initialize():
	var ui=UI.new()
	var eng=Rules.new(11)
	var folio=Album.new(true)
	var errors=0
	for scene in ["cover","loom","guide","folio"]:
		var times=[]
		for i in 12:
			var start=Time.get_ticks_usec()
			var img=ui.render(scene,eng,folio,"card"+str(1+i%5),{},0,i%3)
			times.append((Time.get_ticks_usec()-start)*.001)
			if img.get_size()!=Vector2i(1600,1000): errors+=1
		times.sort()
		print("RENDER ",scene," frames=12 median_ms=%.3f max_ms=%.3f"%[(times[5]+times[6])*.5,times.back()])
	print("RENDER_CHECK failures=",errors)
	quit(int(errors!=0))
