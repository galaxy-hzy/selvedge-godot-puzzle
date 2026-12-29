extends "res://ink.gd"
## The plate, spindles, weaving diagram and live punch-card previews.
## Shared with the blank workbench. These drawing routines never change a puzzle.
const X0 = 132.0
const X1 = 1276.0
const READ = 1355
const TARGET = 1470
const Y0 = 284.0
const Y1 = 574.0

func curve(x,y,xx,yy):
	var gap = (xx-x)*.47
	return "M%.1f %.1f C%.1f %.1f %.1f %.1f %.1f %.1f"%[x,y,x+gap,y,xx-gap,yy,xx,yy]

func flip(x,y,r=1.0):
	group(x,y,r,r)
	circle(0,0,10,DARK,GOLD,1.5)
	path("M0 -6 A6 6 0 1 1 0 6Z",GOLD)
	circle(0,0,6,"none",GOLD,1)
	close_group()

func pin(x,y,v,state="due"):
	var edge = GOLD if state=="due" else (GOOD if state=="ok" else BAD)
	group(x,y)
	path("M-21 -23 H21 V13 L0 27 L-21 13 Z",DARK,edge,3)
	token(0,-2,v,11.3)
	if state!="due":
		circle(17,-16,11,DARK,edge,1.5)
		check(17,-16,state=="ok",.8)
	close_group()

func card(id,num,x,y,w,h,strands,card_rows,enabled=true,tip=false):
	if enabled:
		hit(id,x,y,w,h)
	var active = enabled and focus==id
	var border = GOLD if active else (GOOD if tip else STEEL)
	var interior = "#254450" if active else "#1a313e"
	rect(x,y+7,w,h,16,DARK)
	rect(x,y,w,h,16,interior,border,3 if (active or tip) else 1.8)
	rect(x+6,y+6,w-12,h-12,11,"none",STEEL,1)
	var cy = y+h*.5
	rect(x+20,cy-24,45,48,9,("url(#brass)" if active else (GOOD if tip else INK)),border,2)
	label(num,x+42.5,cy,22,DARK if active or tip else PAPER,.5,1.5)
	line(x+80,y+20,x+80,y+h-20,STEEL,1.5)
	var left = x+105
	var right = x+w-30
	var height = h-54.0
	var gap = height/(strands.size()-1.0)
	for i in strands.size():
		var origin = absi(card_rows[i])-1
		var sy = y+27+origin*gap
		var ey = y+27+i*gap
		var v = strands[origin]
		var pathdata = curve(left+6,sy,right-14,ey)
		stitch(pathdata,v,7.5)
		token(left,sy,v,6)
		token(right,ey,v if card_rows[i]>0 else -v,7.5)
	for i in strands.size():
		if card_rows[i]<0:
			flip(right-32,y+27+i*gap,.94)
	if not enabled:
		rect(x,y,w,h,16,DARK,"none",1,.52)

func weave(spec,states,moves,preview=[],interactive=true,show_next=true):
	var now = states.back()
	var n = now.size()
	var dx = (X1-X0)/spec.cap
	var dy = (Y1-Y0)/(n-1)
	var depth = moves.size()
	var active_x = X0+dx*depth
	var alpha = .22 if preview.size() else .37
	box(50,188,1500,460)
	rect(82,249,1239,361,18,DARK,STEEL,1.6)
	rect(1330,249,177,361,18,INK,STEEL,1.5)
	label("WARP",X0,220,13.5,DIM,.5)
	label("NOW",READ,220,13.5,DIM,.5)
	label("GOAL",TARGET,220,13.5,GOLD,.5)
	for d in range(1,spec.cap+1):
		var x = X0+dx*d
		var is_pin = false
		for flag in spec.pins:
			if flag[0]==d:
				is_pin = true
		line(x,255,x,602,COPPER if is_pin else STEEL,2 if is_pin else 1,.95 if is_pin else .55,"4 6" if is_pin else "")
		if d<=depth:
			var hot = focus=="back"+str(d)
			if interactive:
				hit("back"+str(d),x-23,201,46,40)
			rect(x-18,202,36,36,8,GOLD if hot else INK,GOLD if is_pin or hot else FAINT,1.8)
			label(moves[d-1],x,220,16,DARK if hot else PAPER,.5,1.35)
		elif d==depth+1 and show_next:
			rect(x-19,201,38,38,9,GOLD)
			label("%02d"%d,x,220,14,DARK,.5,1.4)
		else:
			label("%02d"%d,x,220,14,GOLD if is_pin else FAINT,.5)
		if is_pin and d>depth:
			path("M%.1f 242 l5 6 h-10Z"%x,GOLD)
	for row in n:
		var y = Y0+dy*row
		line(98,y,1312,y,STEEL,1,.6)
		for off in [-15,15]:
			line(100,y+off,1305,y+off,STEEL,1,.4,"3 10")
		var feed = now[row]
		# A light running thread spans the unwoven length. It is not a completed move.
		line(active_x,y,1315,y,thread(feed),13,alpha)
		if feed<0:
			line(active_x,y,1315,y,DARK,5,.85)
		else:
			line(active_x,y,1315,y,thread(feed),2.2,.9,"5 10")
		badge(READ,y,feed,21,thread(feed))
		check(1411,y,feed==spec.target[row],1.2)
		badge(TARGET,y,spec.target[row],23,COPPER)
	for d in depth:
		var card_rows = spec.cards[moves[d]-1]
		for row in n:
			var before = absi(card_rows[row])-1
			var v = states[d][before]
			var sx = X0+dx*d
			var ex = sx+dx
			var ey = Y0+dy*row
			var end_x = ex-10 if card_rows[row]<0 else ex
			stitch(curve(sx,Y0+dy*before,end_x,ey),v,17)
			if card_rows[row]<0:
				line(end_x,ey,ex,ey,thread(v),17)
				if v>0:
					line(end_x,ey,ex,ey,DARK,6)
		for row in n:
			if card_rows[row]<0:
				flip(X0+dx*(d+1)-10,Y0+dy*row,.88)
	for row in n:
		var y = Y0+dy*row
		badge(X0,y,states[0][row],22,thread(states[0][row]))
	if preview.size():
		for row in n:
			var before = now.find(preview[row])
			if before<0:
				before = now.find(-preview[row])
			var y = Y0+dy*row
			var ex = active_x+dx
			stitch(curve(active_x,Y0+dy*before,ex,y),now[before],13,.78)
			badge(ex,y,preview[row],18,thread(preview[row]))
	line(active_x,256,active_x,601,GOLD,3,.96)
	for row in n:
		badge(active_x,Y0+dy*row,now[row],22,GOLD)
	for flag in spec.pins:
		var d = flag[0]
		var row = flag[1]-1
		var verdict = "due"
		if d<=depth:
			verdict = "ok" if states[d][row]==flag[2] else "miss"
		elif preview.size() and d==depth+1:
			verdict = "ok" if preview[row]==flag[2] else "miss"
		pin(X0+dx*d,Y0+dy*row,flag[2],verdict)
	if preview.size():
		label("PREVIEW",active_x+dx,626,12,GOLD,.5,1.34)
	else:
		for x in [530,1070]:
			line(x-50,627,x+50,627,FAINT,1)
		label("LEFT TO RIGHT",800,627,11.5,FAINT,.5,1.05,4.1)

func deck(spec,now,enabled,tip_number=0):
	var count = spec.cards.size()
	var w = minf(393,(1500.0-(count-1)*18.0)/count)
	var left = (1600.0-count*w-(count-1)*18.0)*.5
	for i in count:
		card("card"+str(i+1),i+1,left+(w+18)*i,751,w,178,now,spec.cards[i],enabled,tip_number==i+1)
