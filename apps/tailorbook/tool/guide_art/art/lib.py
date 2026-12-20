import math, os
O="#1F3A5F"; F="#F3F5F9"; F2="#DCE3EE"; ACC="#E9D7B4"; ST="#6B7A90"; B="#B8873B"; FIG="#E3E8F0"; W="#FFFFFF"
OUT="T:/apps/tailorbook/assets/guide/art"
CAP={}   # (lesson, n) -> (en, ur); n=0 cover

def p(d, fill=F, sw=2.5, stroke=O, extra=""):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round"{extra}/>'
def ln(d, sw=2.5, stroke=O): return p(d, "none", sw, stroke)
def stitch(d): return f'<path d="{d}" fill="none" stroke="{ST}" stroke-width="1.4" stroke-dasharray="5 4" stroke-linecap="round"/>'
def fold(d): return f'<path d="{d}" fill="none" stroke="{ST}" stroke-width="1.2" stroke-dasharray="10 4 2 4"/>'
def guide(d): return f'<path d="{d}" fill="none" stroke="{ST}" stroke-width="1" stroke-dasharray="2 4"/>'
def sa(d): return f'<path d="{d}" fill="none" stroke="{ST}" stroke-width="1.3" stroke-dasharray="2 3" stroke-linecap="round"/>'
def fig(d): return f'<path d="{d}" fill="{FIG}" stroke="none"/>'
def head(x1,y1,x2,y2,c=B,s=8):
    a=math.atan2(y2-y1,x2-x1)
    p1=(x2-s*math.cos(a)+s*0.5*math.sin(a), y2-s*math.sin(a)-s*0.5*math.cos(a))
    p2=(x2-s*math.cos(a)-s*0.5*math.sin(a), y2-s*math.sin(a)+s*0.5*math.cos(a))
    return f'<path d="M{x2:.1f} {y2:.1f} L{p1[0]:.1f} {p1[1]:.1f} L{p2[0]:.1f} {p2[1]:.1f} Z" fill="{c}"/>'
def dim(x1,y1,x2,y2,both=True,c=B,sw=2):
    s=f'<path d="M{x1} {y1} L{x2} {y2}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linecap="round"/>'
    s+=head(x1,y1,x2,y2,c)
    if both: s+=head(x2,y2,x1,y1,c)
    return s
def arrow(x1,y1,x2,y2,c=O,sw=2): return dim(x1,y1,x2,y2,False,c,sw)
def carrow(d, x1,y1,x2,y2, c=O, sw=2):
    """curved path d ending at x2,y2 coming from x1,y1 direction"""
    return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linecap="round"/>'+head(x1,y1,x2,y2,c)
def tape(d,sw=3): return f'<path d="{d}" fill="none" stroke="{B}" stroke-width="{sw}" stroke-linecap="round"/>'
def tapeback(d): return f'<path d="{d}" fill="none" stroke="{B}" stroke-width="2" stroke-dasharray="4 4" stroke-linecap="round"/>'
def badge(x,y,t):
    return (f'<circle cx="{x}" cy="{y}" r="11" fill="{B}"/>'
            f'<text x="{x}" y="{y+5}" font-family="Roboto, Arial, sans-serif" font-size="13" font-weight="700" fill="#FFFFFF" text-anchor="middle">{t}</text>')
def dbadge(x,y,t):
    """dark badge for points (letters)"""
    return (f'<circle cx="{x}" cy="{y}" r="10" fill="{O}"/>'
            f'<text x="{x}" y="{y+4.5}" font-family="Roboto, Arial, sans-serif" font-size="12" font-weight="700" fill="#FFFFFF" text-anchor="middle">{t}</text>')
def btn(x,y,r=4): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="#FFFFFF" stroke="{O}" stroke-width="1.5"/>'
def dot(x,y,r=3.5,c=O): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>'
def grain(x,y1,y2):
    return (f'<path d="M{x} {y1} L{x} {y2}" fill="none" stroke="{O}" stroke-width="1.6"/>'
            + head(x,y2,x,y1,O,7)+head(x,y1,x,y2,O,7))
def hgrain(y,x1,x2):
    return (f'<path d="M{x1} {y} L{x2} {y}" fill="none" stroke="{O}" stroke-width="1.6"/>'
            + head(x2,y,x1,y,O,7)+head(x1,y,x2,y,O,7))
def rect(x,y,w,h,fill=F,sw=2.5,rx=0):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{O}" stroke-width="{sw}" stroke-linejoin="round"/>'
def ell(cx,cy,rx,ry,stroke=B,sw=3,fill="none",dash=None):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{ds}/>'
def cross(x,y,s=5,c=O): return ln(f"M{x-s} {y-s} L{x+s} {y+s} M{x-s} {y+s} L{x+s} {y-s}",2,c)
def check(x,y,c="#2E7D4F"): return f'<circle cx="{x}" cy="{y}" r="12" fill="{c}"/>'+ln(f"M{x-5} {y} L{x-1} {y+4} L{x+6} {y-4}",2.5,"#FFFFFF")
def bad(x,y,c="#B3261E"): return f'<circle cx="{x}" cy="{y}" r="12" fill="{c}"/>'+ln(f"M{x-4} {y-4} L{x+4} {y+4} M{x-4} {y+4} L{x+4} {y-4}",2.5,"#FFFFFF")
def g(body, tx=0, ty=0, sc=1, mirror=False):
    t=f"translate({tx} {ty})"+(f" scale({sc})" if sc!=1 else "")
    if mirror: t=f"translate({tx} {ty}) scale(-{sc} {sc})"
    return f'<g transform="{t}">{body}</g>'
def write(name, body, vb="0 0 400 300"):
    s=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}">\n{body}\n</svg>\n'
    with open(os.path.join(OUT,name),"w",encoding="utf-8",newline="\n") as f: f.write(s)
def cap(lesson,n,en,ur): CAP[(lesson,n)]=(en,ur)
def mirror_x(d, cx):
    """mirror simple absolute path 'M x y L x y C ...' around x=cx"""
    import re
    toks=re.findall(r'[A-Za-z]|-?\d+\.?\d*',d)
    out=[];nums=[]
    i=0;res=[];cmd=None;coord_idx=0
    for t in toks:
        if t.isalpha():
            res.append(t);cmd=t;coord_idx=0
        else:
            v=float(t)
            if cmd in 'MLCQST' and coord_idx%2==0: v=2*cx-v
            if cmd=='H': v=2*cx-v
            res.append(f"{v:g}");coord_idx+=1
    return " ".join(res)
