extends RefCounted
## The complete visual toolkit, including a hand-drawn monoline alphabet.
## No font files, imported textures, WebViews or external SVG resources.
const DARK = "#0b1721"
const INK = "#12232e"
const PANEL = "#1a323e"
const STEEL = "#355362"
const FAINT = "#65818c"
const PAPER = "#fff0ce"
const GOLD = "#f0bd6b"
const COPPER = "#a1764a"
const DIM = "#a8bdbe"
const GOOD = "#6ae3b8"
const BAD = "#ff8778"
const PALETTE = ["#ff7863", "#ffca62", "#60dfc3", "#8eacff", "#f497c4", "#c6dc75"]
const MARKS = [
	"M0 -10 L10 8 H-10 Z",
	"M0 -10 A10 10 0 1 1 0 10 A10 10 0 1 1 0 -10 Z",
	"M0 -11 L10 0 L0 11 L-10 0 Z",
	"M-9 -9 H9 V9 H-9 Z",
	"M-3.6 -10 H3.6 V-3.6 H10 V3.6 H3.6 V10 H-3.6 V3.6 H-10 V-3.6 H-3.6 Z",
	"M-10 0 L-5 -9 H5 L10 0 L5 9 H-5 Z"
]
const TYPE = {
	"A":"M0 9 L3 0 L6 9 M1.1 6 H4.9",
	"B":"M0 0 H3.5 Q5.6 0 5.6 2.15 Q5.6 4.4 3.5 4.4 H0 M3.5 4.4 Q6 4.4 6 6.7 Q6 9 3.5 9 H0 V0",
	"C":"M5.9 1.5 Q5 .1 3 .1 Q0 .1 0 3 V6 Q0 9 3 9 Q5 9 5.9 7.5",
	"D":"M0 0 H2.5 Q6 0 6 3.5 V5.5 Q6 9 2.5 9 H0 Z",
	"E":"M6 0 H0 V9 H6 M0 4.5 H4.5",
	"F":"M6 0 H0 V9 M0 4.5 H4.5",
	"G":"M5.9 1.4 Q5 0 3 0 Q0 0 0 3 V6 Q0 9 3 9 Q6 9 6 6 V5 H3.6",
	"H":"M0 0 V9 M6 0 V9 M0 4.5 H6",
	"I":"M.8 0 H5.2 M3 0 V9 M.8 9 H5.2",
	"J":"M1 0 H6 V6 Q6 9 3 9 Q0 9 0 6.5",
	"K":"M0 0 V9 M6 0 L0 5.9 M2.6 3.4 L6 9",
	"L":"M0 0 V9 H6",
	"M":"M0 9 V0 L3 5.5 L6 0 V9",
	"N":"M0 9 V0 L6 9 V0",
	"O":"M3 0 Q6 0 6 3 V6 Q6 9 3 9 Q0 9 0 6 V3 Q0 0 3 0 Z",
	"P":"M0 9 V0 H3.5 Q6 0 6 2.5 Q6 5 3.5 5 H0",
	"Q":"M3 0 Q6 0 6 3 V6 Q6 9 3 9 Q0 9 0 6 V3 Q0 0 3 0 Z M3.6 6.6 L6.4 9.6",
	"R":"M0 9 V0 H3.5 Q6 0 6 2.4 Q6 4.8 3.5 4.8 H0 M3 4.8 L6 9",
	"S":"M5.9 1.5 Q5 0 3 0 Q.15 0 .15 2.2 Q.15 3.9 3 4.45 Q6 4.9 6 6.8 Q6 9 3 9 Q1 9 .05 7.5",
	"T":"M0 0 H6 M3 0 V9",
	"U":"M0 0 V6 Q0 9 3 9 Q6 9 6 6 V0",
	"V":"M0 0 L3 9 L6 0",
	"W":"M0 0 L1 9 L3 4 L5 9 L6 0",
	"X":"M0 0 L6 9 M0 9 L6 0",
	"Y":"M0 0 L3 4.8 L6 0 M3 4.8 V9",
	"Z":"M0 0 H6 L0 9 H6",
	"0":"M3 0 Q6 0 6 3 V6 Q6 9 3 9 Q0 9 0 6 V3 Q0 0 3 0 Z M.55 7.5 L5.45 1.5",
	"1":"M.8 2 L3.5 0 V9 M1 9 H6",
	"2":"M.2 2.4 Q.5 0 3 0 Q6 0 6 2.4 Q6 3.8 4.3 5 L0 9 H6",
	"3":"M0 0 H6 L2.5 4.1 H3.6 Q6 4.1 6 6.5 Q6 9 3 9 Q1 9 0 7.5",
	"4":"M4.6 9 V0 L0 6.3 H6",
	"5":"M5.7 0 H.6 L.2 4.4 Q1 4 3.2 4 Q6 4 6 6.4 Q6 9 3 9 Q1 9 .05 7.5",
	"6":"M5.6 .7 Q5 0 3.2 0 Q0 0 0 4.3 V6.5 Q0 9 3 9 Q6 9 6 6.5 Q6 4 3 4 Q0 4 0 6.5",
	"7":"M0 0 H6 L1.5 9",
	"8":"M3 4.3 Q.25 4.3 .25 2.15 Q.25 0 3 0 Q5.75 0 5.75 2.15 Q5.75 4.3 3 4.3 Q0 4.3 0 6.6 Q0 9 3 9 Q6 9 6 6.6 Q6 4.3 3 4.3 Z",
	"9":"M.5 8.4 Q1 9 3 9 Q6 9 6 4.7 V2.5 Q6 0 3 0 Q0 0 0 2.5 Q0 5 3 5 Q6 5 6 2.5",
	".":"M3 8.7 V9", ",":"M3 8.4 L2.6 10.6", ":":"M3 2 V2.4 M3 7 V7.4",
	"-":"M.5 4.5 H5.5", "+":"M0 4.5 H6 M3 1.5 V7.5", "/":"M0 9 L6 0",
	">":"M1 1 L5 4.5 L1 8", "<":"M5 1 L1 4.5 L5 8",
	"!":"M3 0 V5.5 M3 8.7 V9", "?":"M0 2.4 Q0 0 3 0 Q6 0 6 2.15 Q6 3.5 4.5 4.5 Q3 5.3 3 6.3 M3 8.7 V9",
	"=":"M0 3 H6 M0 6 H6", "'":"M3 .1 L2.5 2.3", " ":""
}

var body := PackedStringArray()
var hits: Array = []
var focus := ""
var missing_glyphs := ""
var overflow := []
var svg_errors := 0

func start(hover := ""):
	focus = hover
	hits.clear()
	body.clear()
	body.append('<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="1000" viewBox="0 0 1600 1000"><defs>')
	body.append('<linearGradient id="sky" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#223b47"/><stop offset=".48" stop-color="#11232f"/><stop offset="1" stop-color="#0a1620"/></linearGradient>')
	body.append('<linearGradient id="brass" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#ffe1a2"/><stop offset=".45" stop-color="#eeb568"/><stop offset="1" stop-color="#c68a4e"/></linearGradient>')
	body.append('<linearGradient id="ocean" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#264451"/><stop offset="1" stop-color="#142a35"/></linearGradient></defs>')
	rect(0,0,1600,1000,0,"url(#sky)")
	# Bound each segment to the plate. A single, oversized multi-path with
	# dozens of intersections made CPU tessellation dominate every hover.
	for k in range(-13,22):
		var x = k*76.0
		var y0 = maxf(0,-x)
		var y1 = minf(1000,1600-x)
		line(x+y0,y0,x+y1,y1,"#243d47",1.3,.37)
		line(1600-x-y0,y0,1600-x-y1,y1,"#243d47",1.3,.37)

func frame() -> Image:
	body.append("</svg>")
	var image := Image.new()
	var err := image.load_svg_from_string("".join(body))
	if err != OK:
		svg_errors += 1
		push_error("Vector scene failed: " + error_string(err))
	return image

func hit(id: String, x, y, w, h):
	hits.append([id,Rect2(x,y,w,h)])

func at(point: Vector2) -> String:
	for entry in hits:
		if entry[1].has_point(point):
			return entry[0]
	return ""

func group(x, y, sx=1.0, sy=1.0, angle=0.0, alpha=1.0):
	body.append('<g transform="translate(%.2f %.2f) rotate(%.2f) scale(%.4f %.4f)" opacity="%.2f">'%[x,y,angle,sx,sy,alpha])

func close_group():
	body.append("</g>")

func rect(x,y,w,h,r,fill,edge="none",sw=1.0,a=1.0):
	body.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s" stroke="%s" stroke-width="%.2f" opacity="%.2f"/>'%[x,y,w,h,r,fill,edge,sw,a])

func circle(x,y,r,fill,edge="none",sw=1.0,a=1.0):
	body.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="%s" stroke-width="%.2f" opacity="%.2f"/>'%[x,y,r,fill,edge,sw,a])

func path(d,fill,edge="none",sw=1.0,a=1.0,dash=""):
	var extra = ' stroke-dasharray="%s"'%dash if dash else ""
	body.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.3f" opacity="%.2f" stroke-linejoin="round" stroke-linecap="round"%s/>'%[d,fill,edge,sw,a,extra])

func line(x1,y1,x2,y2,c,w=1.0,a=1.0,dash=""):
	path("M%.1f %.1f L%.1f %.1f"%[x1,y1,x2,y2],"none",c,w,a,dash)

func label(what,x,y,h,c=PAPER,align=0.0,weight=1.19,spacing=2.4,max_w=1600.0):
	var word = str(what).to_upper()
	var raw_length = word.length()*(6+spacing)-spacing
	var scale_factor = minf(h/9.0,max_w/maxf(raw_length,1))
	var left = x-raw_length*scale_factor*align
	var top = y-4.5*scale_factor
	if left < -1 or top < -1 or left + raw_length*scale_factor > 1601 or top+9*scale_factor>1001:
		overflow.append(word)
	body.append('<g transform="translate(%.2f %.2f) scale(%.4f)" stroke="%s" stroke-width="%.3f" fill="none" stroke-linejoin="round" stroke-linecap="round">'%[left,top,scale_factor,c,weight])
	var t = 0.0
	for ch in word:
		if not TYPE.has(ch):
			missing_glyphs += ch
		elif ch != " ":
			body.append('<path transform="translate(%.2f 0)" d="%s"/>'%[t,TYPE[ch]])
		t += 6.0+spacing
	close_group()

func spark(x,y,r,c=GOLD):
	group(x,y,r/10.0,r/10.0)
	path("M0 -12 Q1 -1 9 0 Q1 1 0 12 Q-1 1 -9 0 Q-1 -1 0 -12Z",c)
	close_group()

func seal(x,y,r,level=0):
	group(x,y,r/24.0,r/24.0)
	var pts = ""
	for i in range(16):
		var a = i*PI/8
		var radius = 20 if i%2 else 11
		pts += ("L" if i else "M")+"%.1f %.1f "%[cos(a)*radius,sin(a)*radius]
	path(pts+"Z",GOLD if level else DARK,GOLD if level else FAINT,2.2)
	circle(0,0,5,INK if level else FAINT)
	close_group()

func thread(v) -> String:
	return PALETTE[absi(v)-1]

func token(x,y,v,r=13.0):
	var color = thread(v)
	group(x,y,r/10.0,r/10.0)
	path(MARKS[absi(v)-1],color if v>0 else DARK,color,2.6)
	close_group()

func badge(x,y,v,r=23.0,border=STEEL):
	circle(x,y+3,r+1,"#071018","none",1,.58)
	circle(x,y,r,DARK,border,2.5)
	token(x,y,v,r*.49)

func stitch(d,v,w,opacity=1.0):
	var color = thread(v)
	path(d,"none",DARK,w+5,opacity)
	path(d,"none",color,w,opacity)
	if v < 0:
		path(d,"none",DARK,w*.42,opacity*.92)
	elif w >= 9:
		path(d,"none",PAPER,1.8,opacity*.62,"4 6")

func bolt(x,y,angle=0):
	group(x,y,1,1,angle)
	circle(0,0,6.5,DARK,COPPER,1.5)
	circle(0,0,4.2,COPPER)
	line(-2.5,0,2.5,0,DARK,1.5)
	close_group()

func check(x,y,success,r=1.0):
	group(x,y,r,r)
	if success:
		path("M-7 0 L-2 5 L7 -6","none",GOOD,3.5)
	else:
		path("M-4 -4 L4 4 M4 -4 L-4 4","none",BAD,3)
	close_group()

func mark(x,y,size=1.0):
	group(x,y,size,size)
	for i in 3:
		group(0,0,1,1,i*120.0)
		path("M-21 6 L0 -30 L20 5 L13 17 L0 -5 L-13 17 Z",PALETTE[[1,2,0][i]],DARK,2.0)
		close_group()
	circle(0,0,5.2,DARK)
	close_group()

func button(id,x,y,w,h,title,key="",primary=false,enabled=true):
	if enabled:
		hit(id,x,y,w,h)
	var active = focus == id and enabled
	var fg = DARK if primary else (PAPER if enabled else FAINT)
	var bg = (PAPER if active else "url(#brass)") if primary else (STEEL if active else INK)
	var edge = GOLD if active or primary else (STEEL if enabled else PANEL)
	rect(x,y+4,w,h,11,DARK)
	rect(x,y,w,h,11,bg,edge,2.0 if active else 1.6)
	var inset = 0
	if key:
		var kw = 33 if key.length()==1 else 77
		rect(x+13,y+h/2.0-16,kw,32,6,DARK,FAINT if enabled else STEEL,1.2)
		label(key,x+13+kw*.5,y+h/2.0,14,GOLD if enabled else FAINT,.5,1.3)
		inset = kw+13
	label(title,x+w*.5+inset*.5,y+h/2.0,18 if h>60 else 15.5,fg,.5,1.32,2.3,w-inset-25)

func box(x,y,w,h):
	rect(x,y+9,w,h,22,DARK,"none",1,.7)
	rect(x,y,w,h,22,"url(#ocean)",STEEL,2)
	rect(x+9,y+9,w-18,h-18,15,"none",STEEL,1)
	for dx in [22,w-22]:
		for dy in [22,h-22]:
			bolt(x+dx,y+dy,dx+dy)
