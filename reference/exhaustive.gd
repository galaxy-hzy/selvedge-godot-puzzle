extends SceneTree
## Compare these signatures with checks/oracle.py. No scripts from outside this project run here.
const Rules = preload("res://loom.gd")
var errors:=0

func _initialize():
	for i in Rules.ALL.size():
		check_level(i)
	print("GRAPH levels=",Rules.ALL.size()," failures=",errors)
	quit(int(errors!=0))

func check_level(index):
	var game=Rules.new(index)
	var spec=game.spec
	var current={}
	current[spec.start]=true
	var states=0
	var live=0
	var continuable=0
	var jam_edges=0
	var edges=0
	var lines=PackedStringArray()
	var start=game.route(spec.start,0)
	if start.length()!=spec.par or start=="!": errors+=1
	for depth in range(spec.cap+1):
		var upcoming={}
		for state in current:
			states+=1
			var suffix=game.route(state,depth)
			var symbol=""
			for x in state:
				symbol+=String.chr(64+x if x>0 else 96-x)
			lines.append("%02d:%s:%s"%[depth,symbol,suffix])
			if game.done(state,depth):
				if suffix!="": errors+=1
				continue
			if depth==spec.cap:
				if suffix!="!": errors+=1
				continue
			live+=1
			if suffix!="!": continuable+=1
			for row in spec.cards:
				edges+=1
				var after=Rules.cross(state,row)
				if game.violations(after,depth+1).size():
					jam_edges+=1
				else:
					upcoming[after]=true
		current=upcoming
	lines.sort()
	var signature="\n".join(lines).sha256_text()
	print("LEVEL ",JSON.stringify({"level":index+1,"states":states,"live":live,"continuable":continuable,
		"edges":edges,"jam_edges":jam_edges,"path":start,"signature":signature}))
