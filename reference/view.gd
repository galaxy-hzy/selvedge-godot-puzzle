extends "res://atlas.gd"
const Weaving = preload("res://loom.gd")
const CHAPTER = ["CROSSINGS", "TWO FACES", "GOLDEN PINS"]

func render(screen, engine, folio, focus_id, tip, cursor, page) -> Image:
	start(focus_id)
	match screen:
		"cover": cover(folio)
		"folio": book(folio,cursor)
		"guide": guide(page)
		"loom", "result", "inspect":
			loom(engine,folio,tip,screen=="inspect")
			if screen=="result":
				hits.clear()
				result(engine,folio)
	if folio.storage_warning:
		rect(500,1,600,26,4,BAD)
		label("SAVE UNAVAILABLE - SESSION ONLY",800,14,13,DARK,.5,1.4)
	return frame()

func brand():
	mark(79,70,1.07)
	label("SELVEDGE",132,68,25,PAPER,0,1.36,2.9)

func top(title):
	brand()
	label(title,800,68,30,PAPER,.5,1.23,2.6,690)
	line(52,117,1548,117,STEEL,2)

func cover(folio):
	rect(38,36,1524,928,25,"none",COPPER,1.5)
	rect(47,45,1506,910,18,"none",STEEL,1)
	for x in [70,1530]:
		for y in [68,932]:
			spark(x,y,13)
	mark(141,147,1.43)
	label("THE CLOCKWORK LOOM",211,148,17,GOLD,0,1.2,4.8)
	line(109,215,748,215,COPPER,2)
	spark(748,215,9)
	label("SELVEDGE",108,315,92,PAPER,0,1.42,2.22,637)
	label("A WEAVING PUZZLE",110,423,16,DIM,0,1.2,6.2,628)
	label("CROSS THE THREADS.",110,543,23,PAPER,0,1.25,2.3)
	label("MATCH THE PATTERN.",110,590,23,PAPER,0,1.25,2.3)
	var title = "WEAVE PATTERN %02d"%(folio.last+1) if folio.finished()>0 else "BEGIN WEAVING"
	button("start",108,667,628,85,title,"ENTER",true)
	button("folio",108,775,302,68,"PATTERN BOOK","M")
	button("guide",434,775,302,68,"HOW TO PLAY","I")
	label("%02d / 12 SEALED"%(folio.finished()),110,900,14,DIM,0,1.15,2.6)
	for i in 12:
		rect(355+i*32,893,23,12,4,GOLD if folio.medals[i] else STEEL)
	plaque(1147,500)

func plaque(x,y):
	group(x,y)
	# Inlaid brass bezel, two combs and six interlaced ribbons.
	box(-317,-401,634,802)
	rect(-279,-362,558,724,11,DARK,FAINT,1)
	for r in [101,157,226,241,255]:
		circle(0,0,r,"none",COPPER,1.3,.6)
	for i in 72:
		group(0,0,1,1,i*5)
		line(0,-244,0,-252 if i%3 else -262,COPPER,1.0 if i%3 else 2.2)
		close_group()
	for xx in [-246,246]:
		for yy in [-301,301]:
			spark(xx,yy,14)
		for yy in [-131,131]:
			spark(xx,yy,7,DIM)
		for yy in [-45,0,45]:
			spark(xx,yy,7 if yy else 16,GOLD)
	for yy in [-303,303]:
		rect(-214,yy-13,428,26,10,"url(#brass)",DARK,3)
		for xx in [-204,204]:
			bolt(xx,yy,45)
	var strand_order = [1,2,3,4,5,6]
	var cards = [[2,1,4,3,6,5],[1,3,2,5,4,6],[2,1,4,3,6,5],[1,3,2,5,4,6],[2,1,4,3,6,5],[1,3,2,5,4,6]]
	for k in cards.size():
		var after = []
		var y0 = -276+k*92
		for j in 6:
			var idx = cards[k][j]-1
			var t = strand_order[idx]
			after.append(t)
			var x0 = -180+idx*72
			var x1 = -180+j*72
			var pts = "M%d %d C%d %d %d %d %d %d"%[x0,y0,x0,y0+47,x1,y0+45,x1,y0+92]
			path(pts,"none","#070f17",38)
			path(pts,"none",thread(t),29)
			path(pts,"none",INK,19,.22)
			path(pts,"none",PAPER,2.7,.83,"5 7")
			if k>0:
				line(x0-10,y0,x0+10,y0,DARK,1.8,.36)
		strand_order = after
	for i in 6:
		var xx = -180+i*72
		for side in [-1,1]:
			var t = i+1 if side==-1 else strand_order[i]
			rect(xx-20,side*299-33,40,66,9,INK,COPPER,1.8)
			rect(xx-12,side*298-27,24,54,4,thread(t))
			for q in [-19,-12,-5,2,9,16]:
				line(xx-12,side*298+q+3,xx+12,side*298+q-3,DARK,1.5,.64)
			for off in [-28,28]:
				rect(xx-21,side*298+off-4,42,8,4,"url(#brass)")
	spark(-192,0,11)
	spark(192,0,11)
	close_group()

func loom(engine,folio,tip,inspection):
	var spec = engine.spec
	top("%02d   %s"%[engine.level+1,spec.name])
	button("folio",1202,42,167,52,"BOOK","M")
	button("guide",1384,42,165,52,"GUIDE","I")
	label("CH. %d  /  %s"%[floori(engine.level/4.0)+1,CHAPTER[floori(engine.level/4.0)]],57,152,16,GOLD,0,1.25,2.6)
	label("STEPS  %02d / %02d"%[engine.moves.size(),spec.cap],543,152,17,PAPER,.5,1.36)
	label("PAR  %02d"%spec.par,826,152,17,GOLD,.5)
	for i in 3:
		seal(940+i*31,152,17,folio.medals[engine.level]>i)
	if engine.assisted:
		label("HINT USED",1166,152,13,GOLD,.5,1.2,2.4)
	label("MATCH  %d / %d"%[engine.matches(),spec.start.size()],1543,152,17,GOOD if engine.matches()==spec.start.size() else PAPER,1)
	var preview = []
	var num = int(focus.trim_prefix("card")) if focus.begins_with("card") else 0
	if num:
		preview = engine.preview(num)
	weave(spec,engine.states,engine.moves,preview,engine.status!="won",engine.status=="live")
	var message = ""
	var color = PAPER
	if tip.size():
		color = GOOD
		if tip.undo:
			message = "REWIND %d. THEN PLAY CARD %d."%[tip.undo,tip.card]
		else:
			message = "TRY CARD %d.  %d %s TO FINISH."%[tip.card,tip.distance,"STEP" if tip.distance==1 else "STEPS"]
	elif engine.status=="won":
		message="SEALED.  EVERY STRAND MATCHES."
		color=GOOD
	elif engine.status=="jam":
		var pin0 = engine.broken[0]
		message = "MISSED PIN AT STEP %d, ROW %d. REWIND."%[pin0[0],pin0[1]]
		color = BAD
	elif engine.status=="spent":
		message="OUT OF STEPS. UNDO OR RESET TO RETRY."
		color=BAD
	elif focus.begins_with("back"):
		message="REWIND TO BEFORE STEP %d."%int(focus.trim_prefix("back"))
	elif preview.size():
		var bad = engine.violations(preview,engine.moves.size()+1)
		if bad.size():
			message = "CARD %d MISSES THE PIN IN ROW %d."%[num,bad[0][1]]
			color = BAD
		else:
			var matches_after = 0
			for i in preview.size():
				matches_after += int(preview[i]==spec.target[i])
			message="CARD %d PREVIEW  /  %d OF %d MATCH."%[num,matches_after,preview.size()]
	elif engine.level<4:
		message="MATCH NOW TO GOAL. PICK A CARD BELOW."
	elif engine.level<8:
		message="HALF DOTS FLIP FILLED AND HOLLOW MARKS."
	else:
		message="MATCH EVERY GOLD PIN ON ITS EXACT STEP."
	label(message,61,699,17.5,color,0,1.2,2.15,873)
	if inspection:
		button("result",1060,669,490,57,"BACK TO RESULTS","ENTER",true)
	else:
		button("undo",967,669,175,57,"UNDO","Z",false,engine.moves.size()>0)
		button("reset",1160,669,190,57,"RESET","R")
		button("hint",1368,669,182,57,"HINT","H")
	deck(spec,engine.current(),engine.status=="live",tip.card if tip.size() and tip.undo==0 else 0)
	if inspection:
		label("V  RESULTS",54,968,14,DIM)
		label("COMPLETED WEAVE",800,968,14,DIM,.5)
	else:
		label("1 - %d  WEAVE"%spec.cards.size() if engine.status=="live" else "Z  UNDO",54,968,14,DIM)
		label("SELECT A USED STEP TO REWIND",800,968,14,DIM,.5)
	label("ESC  BACK",1544,968,14,DIM,1)

func result(engine,folio):
	rect(0,0,1600,1000,0,"#050f19","none",1,.72)
	box(380,172,840,656)
	for i in 3:
		seal(686+i*114,298 if i!=1 else 268,56 if i!=1 else 75,i<engine.awards())
	for xx in [516,1084]:
		spark(xx,291,14)
		spark(xx+25,265,7,DIM)
	var last = engine.level==11
	label("FOLIO COMPLETE" if last else "PATTERN SEALED",800,411,43,PAPER,.5,1.32,2.43)
	label("%02d  /  %s"%[engine.level+1,engine.spec.name],800,484,19,GOLD,.5)
	line(474,532,1126,532,STEEL,1.8)
	label("%d STEPS  /  PAR %d"%[engine.moves.size(),engine.spec.par],635,579,17,DIM,.5)
	label("%d / 36 STARS"%folio.total(),966,579,17,DIM,.5)
	button("next",468,631,664,72,"PATTERN BOOK" if last else "NEXT PATTERN","ENTER",true)
	button("inspect",468,724,318,56,"VIEW WEAVE","V")
	button("reset",814,724,318,56,"REPLAY","R")

func book(folio,cursor):
	top("PATTERN BOOK")
	button("back",1334,43,214,52,"BACK","ESC")
	label("%02d / 12 SEALED"%folio.finished(),60,163,18,GOLD)
	label("CHOOSE A PATTERN TO START FRESH",800,163,15,DIM,.5)
	label("%02d / 36 STARS"%folio.total(),1542,163,18,GOLD,1)
	for i in 12:
		var col = i%4
		var row = floori(i/4.0)
		var x = 55+col*378
		var y = 206+row*230
		var spec = Weaving.ALL[i]
		var key = "pattern"+str(i)
		var available = i<=folio.open_until()
		if available:
			hit(key,x,y,356,209)
		var selected = focus==key or (not focus.begins_with("pattern") and i==cursor)
		var edge = GOLD if selected else STEEL
		rect(x,y+6,356,209,17,DARK)
		rect(x,y,356,209,17,"url(#ocean)" if available else INK,edge,3 if selected else 1.6)
		var color = PAPER if available else DIM
		label("%02d"%(i+1),x+26,y+37,22,GOLD if available else FAINT,0,1.4)
		label(CHAPTER[row],x+329,y+37,13.5,GOLD if available else FAINT,1,1.28)
		line(x+24,y+70,x+330,y+70,STEEL,1)
		for j in spec.target.size():
			token(x+36+33*j,y+98,spec.target[j],9)
		if not available:
			rect(x+20,y+77,222,44,0,INK,"none",1,.62)
			group(x+309,y+99)
			path("M-9 0 V-7 Q-9 -18 0 -18 Q9 -18 9 -7 V0","none",FAINT,3)
			rect(-13,-5,26,21,4,FAINT)
			circle(0,3,3,INK)
			line(0,5,0,9,INK,2)
			close_group()
		else:
			for j in 3:
				seal(x+252+32*j,y+98,17,j<folio.medals[i])
		label(spec.name,x+26,y+144,19.5,color,0,1.3,2.32,310)
		label("PAR %02d   /   LIMIT %02d"%[spec.par,spec.cap],x+26,y+181,13,FAINT if not available else DIM)
	label("ARROWS  MOVE     ENTER  SELECT",57,945,15.5,DIM)
	button("cover",1245,915,300,59,"TITLE SCREEN","T")

func guide(page):
	top("LOOM GUIDE")
	button("back",1334,43,214,52,"BACK","ESC")
	var titles = ["CROSS THE THREADS","TURN A THREAD","CATCH THE PINS"]
	for i in 3:
		var x = 90+482*i
		button("page"+str(i),x,157,454,64,titles[i],str(i+1),i==page)
	box(86,262,1428,528)
	var lines = [
		["MATCH EVERY ROW OF NOW TO GOAL.","A CARD MOVES ALL THREADS AT ONCE.","TRACE EACH LINE FROM LEFT TO RIGHT.","HOVER TO PREVIEW. CLICK TO WEAVE.","USE A CARD AS OFTEN AS YOU NEED."],
		["A HALF DOT TURNS A THREAD OVER.","READ IT AFTER THE CROSSING.","SOLID BECOMES HOLLOW OR BACK AGAIN.","MATCH BOTH THE SHAPE AND ITS FACE.","FLIPS FIRST APPEAR IN PATTERN 05."],
		["GOLD SHIELDS MARK REQUIRED STOPS.","LAND THE RIGHT MARK ON THAT STEP.","THE FIRST PIN APPEARS IN PATTERN 09.","A MISSED PIN OR EMPTY BUDGET STOPS PLAY.","UNDO A STEP OR RESTART TO CONTINUE."]
	]
	label(titles[page],166,350,29,GOLD,0,1.35,2.45,690)
	for j in 5:
		label(lines[page][j],167,440+j*55,17.5,PAPER,0,1.16,2.25,740)
	line(939,321,939,728,STEEL,1.8)
	if page==0:
		card("example",1,1015,400,405,244,[1,2,3,4],[2,1,3,4],true)
		hits.pop_back()
		label("ROWS 1 AND 2 CROSS",1216,700,15.5,DIM,.5)
	elif page==1:
		badge(1053,518,1,43,FAINT)
		stitch("M1100 518 H1216",1,23)
		stitch("M1216 518 H1332",-1,23)
		flip(1216,518,2.1)
		badge(1380,518,-1,43,FAINT)
		label("SOLID",1053,613,16,DIM,.5)
		label("HOLLOW",1380,613,16,DIM,.5)
	else:
		for i in 3:
			var x = 1060+i*150
			group(x,505,1.85,1.85)
			pin(0,0,-5,["due","ok","miss"][i])
			close_group()
			label(["DUE","HIT","MISS"][i],x,621,16,DIM,.5)
	label("3 STARS AT PAR   /   2 OVER PAR   /   1 WITH HINT",88,850,15.5,GOLD)
	label("Z UNDO    R RESET    H HINT    M BOOK    I GUIDE",88,912,15.5,DIM)
	button("page_next",1155,838,355,76,"DONE" if page==2 else "NEXT PAGE","ENTER",true)
