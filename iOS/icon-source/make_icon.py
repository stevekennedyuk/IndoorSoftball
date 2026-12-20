import cairocffi as cairo, math
S=1024
NAVY=(0.07,0.13,0.27); NAVY2=(0.04,0.08,0.18)
BALL=(0.93,0.96,0.30); BALL_SH=(0.80,0.85,0.18); RED=(0.85,0.16,0.16)

def stopwatch(c, cx, cy, r, mode):
    body = {"light": NAVY, "dark": (0.69,0.82,0.93), "tinted": (0.85,0.85,0.85)}[mode]
    face = BALL if mode!="tinted" else (1,1,1)
    face2 = BALL_SH if mode!="tinted" else (0.88,0.88,0.88)
    stitch = RED if mode!="tinted" else (0.45,0.45,0.45)
    hand = NAVY2 if mode!="tinted" else (0.1,0.1,0.1)
    # crown and stem
    c.set_source_rgb(*body)
    c.rectangle(cx-34, cy-r-78, 68, 70); c.fill()
    rr=lambda x,y,w,h,rad: (c.new_sub_path(), c.arc(x+w-rad,y+rad,rad,-math.pi/2,0), c.arc(x+w-rad,y+h-rad,rad,0,math.pi/2), c.arc(x+rad,y+h-rad,rad,math.pi/2,math.pi), c.arc(x+rad,y+rad,rad,math.pi,3*math.pi/2), c.close_path())
    rr(cx-92, cy-r-126, 184, 60, 22); c.fill()
    # side button at 1 o'clock
    c.save(); c.translate(cx,cy); c.rotate(math.radians(45))
    rr(-26, -r-56, 52, 64, 14); c.fill(); c.restore()
    # case
    c.arc(cx,cy,r+34,0,2*math.pi); c.fill()
    # softball face with slight shading
    g=cairo.RadialGradient(cx-r*0.35,cy-r*0.4,r*0.1,cx,cy,r*1.05)
    g.add_color_stop_rgb(0,*face); g.add_color_stop_rgb(1,*face2)
    c.set_source(g); c.arc(cx,cy,r,0,2*math.pi); c.fill()
    # elapsed time wedge (12 o'clock to ~5 o'clock)
    c.save(); c.arc(cx,cy,r,0,2*math.pi); c.clip()
    c.set_source_rgba(*body, 0.16 if mode!="tinted" else 0.2)
    c.move_to(cx,cy); c.arc(cx,cy,r,-math.pi/2,-math.pi/2+math.radians(150)); c.close_path(); c.fill()
    # softball seams: two arcs with stitches
    c.set_source_rgb(*stitch); c.set_line_width(14); c.set_line_cap(cairo.LINE_CAP_ROUND)
    for side in (-1,1):
        ox = cx + side*r*1.32
        c.new_path(); c.arc(ox, cy, r*0.95, math.pi-0.62 if side>0 else -0.62, math.pi+0.62 if side>0 else 0.62); c.stroke()
        for k in range(-5,6):
            a = (math.pi if side>0 else 0) + k*0.115
            x0 = ox + math.cos(a)*r*0.95; y0 = cy + math.sin(a)*r*0.95
            nx, ny = math.cos(a), math.sin(a)
            tx, ty = -ny, nx
            c.set_line_width(9)
            c.move_to(x0 - nx*20 - tx*9*side, y0 - ny*20 - ty*9*side)
            c.line_to(x0 + nx*20 - tx*9*side, y0 + ny*20 - ty*9*side); c.stroke()
    c.restore()
    # tick marks (navy on the yellow face in every colour mode except tinted)
    c.set_source_rgb(*(NAVY if mode!="tinted" else (0.55,0.55,0.55)))
    for i in range(12):
        a=i*math.pi/6
        l = 46 if i%3==0 else 24
        c.set_line_width(16 if i%3==0 else 10)
        c.move_to(cx+math.sin(a)*(r-10), cy-math.cos(a)*(r-10))
        c.line_to(cx+math.sin(a)*(r-10-l), cy-math.cos(a)*(r-10-l)); c.stroke()
    # hand at the end of the wedge
    a=math.radians(150)
    c.set_source_rgb(*hand); c.set_line_width(20); c.set_line_cap(cairo.LINE_CAP_ROUND)
    c.move_to(cx,cy); c.line_to(cx+math.sin(a)*(r-70), cy-math.cos(a)*(r-70)); c.stroke()
    c.arc(cx,cy,30,0,2*math.pi); c.fill()
    c.set_source_rgb(*face); c.arc(cx,cy,11,0,2*math.pi); c.fill()

def draw(path, mode, watch=False):
    surf=cairo.ImageSurface(cairo.FORMAT_RGB24,S,S); c=cairo.Context(surf)
    if mode=="light":
        g=cairo.LinearGradient(0,0,0,S); g.add_color_stop_rgb(0,0.76,0.87,0.96); g.add_color_stop_rgb(1,0.56,0.72,0.89)
        roof=NAVY; ra=0.9
    elif mode=="dark":
        g=cairo.LinearGradient(0,0,0,S); g.add_color_stop_rgb(0,0.09,0.13,0.22); g.add_color_stop_rgb(1,0.02,0.03,0.07)
        roof=(0.69,0.82,0.93); ra=0.85
    else:
        g=cairo.SolidPattern(0,0,0); roof=(0.55,0.55,0.55); ra=1
    c.set_source(g); c.paint()
    cx, cy, r = 512, 612, 250
    if not watch:
        # indoor: an arched hall roof over the stopwatch, clear of it
        c.set_source_rgba(*roof, ra); c.set_line_width(38); c.set_line_cap(cairo.LINE_CAP_ROUND)
        c.move_to(96, 420); c.curve_to(200, -10, 824, -10, 928, 420); c.stroke()
        c.set_line_width(22)
        for x in (124, 900):
            c.move_to(x, 360); c.line_to(x, 940); c.stroke()
    else:
        cy=540; r=300
    stopwatch(c, cx, cy, r, mode)
    surf.write_to_png(path)

for m in ("light","dark","tinted"):
    draw(f"./is-{m}.png", m)
draw("./is-watch.png", "light", watch=True)
