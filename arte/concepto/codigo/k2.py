import bpy,math,random,sys
from mathutils import Matrix as M,Vector as V
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene; col=sc.collection
def lin(h):
    h=h.lstrip('#'); c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c]+[1]
_m={}
def mat(h,rough=.38,em=0,alpha=1,coat=.25):
    k=(h,rough,em,alpha)
    if k in _m: return _m[k]
    m=bpy.data.materials.new(str(k)); m.use_nodes=True
    b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); i=b.inputs
    i['Base Color'].default_value=lin(h); i['Roughness'].default_value=rough; i['Coat Weight'].default_value=coat; i['Alpha'].default_value=alpha
    if em: i['Emission Color'].default_value=lin(h); i['Emission Strength'].default_value=em
    _m[k]=m; return m
def prim(op,**k):
    op(**k); o=bpy.context.object; me=o.data; bpy.data.objects.remove(o)
    for p in me.polygons: p.use_smooth=True
    return me
P=bpy.ops.mesh
SPH=prim(P.primitive_uv_sphere_add,segments=40,ring_count=24,radius=1)
CYL=prim(P.primitive_cylinder_add,vertices=40,radius=1,depth=1,end_fill_type='NOTHING')
_c={}
class T:
    s=[M.Identity(4)]
def wp(*p): return tuple(T.s[-1]@V(p))
class at:
    def __init__(s,x=0,y=0,z=0,h=0,k=1,rx=0,ry=0): s.m=M.Translation((x,y,z))@M.Rotation(math.radians(h),4,'Z')@M.Rotation(math.radians(ry),4,'Y')@M.Rotation(math.radians(rx),4,'X')@M.Scale(k,4)
    def __enter__(s): T.s.append(T.s[-1]@s.m)
    def __exit__(s,*a): T.s.pop()
def put(me,m,mt):
    key=(me.name,mt.name)
    if key not in _c:
        d=me.copy(); d.materials.clear(); d.materials.append(mt); _c[key]=d
    o=bpy.data.objects.new('o',_c[key]); o.matrix_world=T.s[-1]@m; col.objects.link(o); return o
def sph(p,s,mt,r=(0,0,0)):
    if not isinstance(s,tuple): s=(s,)*3
    R=M.Rotation(math.radians(r[2]),4,'Z')@M.Rotation(math.radians(r[1]),4,'Y')@M.Rotation(math.radians(r[0]),4,'X')
    return put(SPH,M.Translation(p)@R@M.Diagonal((*s,1)),mt)
def cap(a,b,r,mt,ends=True):
    a,b=V(a),V(b); d=b-a
    put(CYL,M.Translation((a+b)/2)@d.to_track_quat('Z','Y').to_matrix().to_4x4()@M.Diagonal((r,r,d.length,1)),mt)
    if ends: sph(a,r,mt); sph(b,r,mt)
def bend(ps,r,mt):
    for a,b in zip(ps,ps[1:]): cap(a,b,r,mt)
_b={}
def box(p,s,mt,bev=.1,r=0):
    k=(tuple(round(x,3) for x in s),bev)
    if k not in _b:
        P.primitive_cube_add(size=1); o=bpy.context.object; o.scale=s; bpy.ops.object.transform_apply(scale=True)
        q=o.modifiers.new('b','BEVEL'); q.width=bev; q.segments=5
        bpy.ops.object.modifier_apply(modifier='b'); me=o.data; bpy.data.objects.remove(o)
        for f in me.polygons: f.use_smooth=True
        me.set_sharp_from_angle(angle=math.radians(40)) if hasattr(me,'set_sharp_from_angle') else None
        _b[k]=me
    return put(_b[k],M.Translation(p)@M.Rotation(math.radians(r),4,'Z'),mt)
_l={}
def lathe(prof,mt,p=(0,0,0),k=1):
    key=tuple(prof)
    if key not in _l:
        import bmesh
        n=48; vs=[];fs=[]
        for r,z in prof:
            for i in range(n): vs.append((r*math.cos(i*math.tau/n),r*math.sin(i*math.tau/n),z))
        for j in range(len(prof)-1):
            for i in range(n): a=j*n+i;b=j*n+(i+1)%n; fs.append((a,b,b+n,a+n))
        me=bpy.data.meshes.new('l'); me.from_pydata(vs,[],fs)
        for f in me.polygons: f.use_smooth=True
        me.set_sharp_from_angle(angle=math.radians(50)); _l[key]=me
    return put(_l[key],M.Translation(p)@M.Scale(k,4),mt)
def drum(p,r,h,mt,b=.08): return lathe(((0.001,0),(r-b,0),(r-b*.3,b*.3),(r,b),(r,h-b),(r-b*.3,h-b*.3),(r-b,h),(0.001,h)),mt,p)
def torus(p,R,r,mt,rx=0):
    P.primitive_torus_add(major_radius=R,minor_radius=r,major_segments=96,minor_segments=14); o=bpy.context.object; me=o.data; bpy.data.objects.remove(o)
    for f in me.polygons: f.use_smooth=True
    return put(me,M.Translation(p)@M.Rotation(math.radians(rx),4,'X'),mt)
def spline(pts,n=14):
    q=[V(p) for p in pts]; q=[2*q[0]-q[1]]+q+[2*q[-1]-q[-2]]; out=[]
    for i in range(1,len(q)-2):
        a,b,c,d=q[i-1:i+3]
        for j in range(n):
            t=j/n; out.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return out+[q[-2]]
def ribbon(line,w,z,mt):
    vs=[];n=len(line)
    for i,p in enumerate(line):
        d=(line[min(i+1,n-1)]-line[max(i-1,0)]); d=V((d.x,d.y)).normalized(); no=V((-d.y,d.x))
        for s,zz in ((-1,z-.12),(-.97,z),(.97,z),(1,z-.12)): vs.append((p.x+no.x*s*w/2,p.y+no.y*s*w/2,zz))
    fs=[(i*4+j,i*4+j+1,i*4+j+5,i*4+j+4) for i in range(n-1) for j in range(3)]
    me=bpy.data.meshes.new('r'); me.from_pydata(vs,[],fs); return put(me,M.Identity(4),mt)
W='#ffffff';K='#1d1630'
def eyes(x,y,z,r,mad=False,look=0,lid='#000'):
    for s in (-1,1):
        sph((s*x,y,z),(r*.85,r*.45,r*1.1),mat(W,.15)); sph((s*x+look*r*.3-(s*r*.12),y-r*.36,z-r*.08),(r*.45,r*.2,r*.6),mat(K,.1)); sph((s*x+look*r*.3+r*.05,y-r*.54,z+r*.2),r*.13,mat(W,.1,1))
        if mad: cap((s*x*1.75,y-r*.3,z+r*1.35),(s*x*.35,y-r*.55,z+r*.72),r*.24,mat(lid))
def hero(c='#ff7a1a',c2='#2a6df5',hat='#ffd21f',pose='cast'):
    b=mat(c);d=mat(c2);g=mat(W);sk=mat('#ffd9b0')
    for s in (-1,1):
        f=.16*s if pose=='run' else 0
        cap((s*.24,0,.55),(s*.27,f,.2),.17,d); sph((s*.28,f-.08,.13),(.2,.32,.14),mat('#ffffff'))
    cap((0,0,.8),(0,0,1.45),.56,b); lathe(((.575,.62),(.6,.68),(.6,.88),(.575,.94)),d); sph((0,-.6,.78),(.13,.06,.13),mat('#ffd21f',.2))
    sph((0,-.2,1.42),(.46,.42,.4),sk); eyes(.18,-.58,1.46,.17,look=.2)
    bend([(-.13,-.61,1.2),(0,-.625,1.15),(.13,-.61,1.2)],.03,mat(K))
    h=mat(hat); lathe(((.64,1.66),(.68,1.7),(.66,1.78),(.6,1.95),(.42,2.14),(.2,2.22),(.001,2.24)),h); torus((0,0,1.7),.62,.09,d)
    cap((0,0,2.2),(0,0,2.45),.04,mat(K)); sph((0,0,2.55),.14,mat('#3df5ff',.2,3))
    box((0,.62,1.1),(.6,.35,.7),d,.12)
    if pose=='throw': A=[[(-.5,0,1.1),(-.85,-.1,.95),(-.95,-.35,1.1)],[(.5,0,1.2),(.85,-.05,1.55),(.95,-.2,1.95)]]
    elif pose=='run': A=[[(-.5,0,1.1),(-.85,.15,.95),(-.85,-.2,1.15)],[(.5,0,1.1),(.85,-.2,.95),(.8,.25,.85)]]
    else: A=[[(-.5,0,1.15),(-.9,-.05,1.3),(-1.05,-.15,1.7)],[(.5,0,1.15),(.9,-.05,1.3),(1.05,-.15,1.7)]]
    for a in A: bend(a,.13,b); sph(a[-1],.23,g)
def gob(c='#8b45e6',v=0):
    b=mat(c); 
    for s in (-1,1): sph((s*.22,-.05,.1),(.17,.24,.1),mat(K)); bend([(s*.45,0,.5),(s*.66,-.2,.55),(s*.62,-.42,.72)],.09,b)
    sph((0,0,.55),(.52,.47,.52),b); eyes(.18,-.4,.68,.16,True,lid=K)
    sph((0,-.43,.36),(.2,.08,.1),mat('#4a0d2b'))
    for s in (-1,1): sph((s*.09,-.5,.42),(.035,.03,.06),mat(W))
    if v==0:
        for s in (-1,1): bend([(s*.3,0,.92),(s*.45,0,1.1),(s*.42,-.03,1.27)],.07,mat('#fff0c0'))
    elif v==1: lathe(((.001,.85),(.62,.88),(.7,.96),(.6,1.15),(.35,1.33),(.001,1.4)),mat('#ff4d6d')); [sph((.5*math.cos(a),.5*math.sin(a),1.17),(.11,.11,.07),mat(W)) for a in (3.6,4.7,5.8)]
    else: 
        for i in range(4): sph((0,-.15+i*.17,1.07-.05*i),(.06,.09,.17),mat('#ffe14d'))
def boss(c='#e0344b',belly='#ffb37a',crown=True):
    b=mat(c)
    for s in (-1,1):
        sph((s*.95,-.1,.35),(.6,.75,.38),b); [sph((s*.95+j*.28,-.75,.22),(.13,.17,.14),mat('#fff0c0')) for j in (-1,0,1)]
        bend([(s*1.5,0,2.1),(s*2.25,-.3,1.7),(s*2.3,-1,1.9)],.38,b); sph((s*2.3,-1.15,1.95),.58,b)
        torus((s*2.27,-.75,1.83),.42,.13,mat('#ffc928',.2),75)
        bend([(s*.85,0,3.45),(s*1.4,0,3.75),(s*1.55,-.1,4.3)],.2,mat('#fff0c0')); sph((s*1.55,-.1,4.45),(.13,.13,.25),mat('#fff0c0'))
    sph((0,0,1.95),(1.75,1.5,1.85),b); sph((0,-.55,1.35),(1.2,1.08,1.1),mat(belly))
    eyes(.55,-1.22,2.75,.42,True,lid=K)
    sph((0,-1.45,1.85),(.85,.25,.38),mat('#4a0d2b')); 
    for s in (-1,1): sph((s*.5,-1.62,1.68),(.13,.1,.28),mat(W)); sph((s*.18,-1.68,2.08),(.1,.07,.13),mat(W))
    if crown:
        lathe(((.7,3.6),(.75,3.65),(.78,4.0),(.72,4.0),(.68,3.6)),mat('#ffc928',.2))
        for i in range(7): a=i*math.tau/7; sph((.76*math.cos(a),.76*math.sin(a),4.12),(.12,.12,.26),mat('#ffc928',.2))
def tower(kind,on=True):
    st=mat('#e9e2f5' if on else '#8f8ca3'); 
    c={'can':'#2a8cff','ice':'#37d8f0','zap':'#ffd21f','fire':'#ff5b2e'}[kind] if on else '#6d6a82'
    drum((0,0,0),1.05,.35,mat('#7a5cc9' if on else '#5e5b73')); lathe(((.82,.3),(.7,.9),(.68,1.5),(.85,1.75),(.95,1.8),(.95,2.05),(.88,2.1),(.001,2.1)),st)
    for i in range(6): a=i*math.tau/6+.3; box((.86*math.cos(a),.86*math.sin(a),2.2),(.32,.28,.32),st,.07,math.degrees(a))
    if kind=='can':
        sph((0,0,2.55),.62,mat(c)); cap((0,-.2,2.6),(0,-1.15,2.75),.34,mat(c),False); torus((0,-1.15,2.75),.34,.11,mat('#ffd21f' if on else '#77748a'),85); sph((0,-1.1,2.74),(.32,.05,.32),mat(K))
    else:
        sph((0,0,2.95),(.42,.42,.62),mat(c,.12,2.2 if on else 0)); torus((0,0,2.7),.6,.08,mat('#ffc928' if on else '#77748a')); torus((0,0,3.2),.5,.06,mat('#ffc928' if on else '#77748a'))
    box((0,-.76,.85),(.5,.14,.7),mat(c),.06)
def tree(c='#2fb457',k=0):
    cap((0,0,0),(0,0,.9),.18,mat('#9a5a34'))
    if k: [lathe(((.001,0),(1-.2*i,0.02),(1.02-.2*i,.12),(.5-.1*i,.65),(.001,1.0)),mat(c),(0,0,.7+.55*i)) for i in range(3)]
    else: sph((0,0,1.55),(.85,.85,.8),mat(c)); sph((.5,-.2,1.3),.5,mat(c)); sph((-.45,-.25,1.8),.52,mat(c))
def rock(k,c='#a9a4bd'): sph((0,0,.2*k),(.6*k,.5*k,.42*k),mat(c,.7)); sph((.45*k,-.15*k,.12*k),(.35*k,.3*k,.25*k),mat(c,.7))
def coin(): 
    with at(rx=70): drum((0,0,0),.22,.09,mat('#ffc928',.15,.3),.03)
def cloud(p,k):
    with at(*p,k=k): [sph(q,s,mat(W,.9,.25)) for q,s in (((0,0,0),1),((1.1,0,-.1),.8),((-1.1,0,-.15),.75),((.4,.2,.6),.75))]
def aura(R,c='#29e6ff'):
    torus((0,0,.14),R,.085,mat(c,.2,5)); torus((0,0,.12),R*.8,.03,mat(c,.2,3))
    m=mat(c,.3,.7,.17); drum((0,0,.09),R*.99,.03,m,.01)
    for i in range(5):
        a=i*math.tau/5+.35
        with at(R*math.cos(a),R*math.sin(a),.75): sph((0,0,0),.27,mat('#c8fbff',.1,6)); torus((0,0,0),.4,.035,mat(c,.2,4),60)
def beam(a,b,c,r=.09): cap(a,b,r,mat('#ffffff',.2,5)); cap(a,b,r*2,mat(c,.2,3,.35)); sph(b,r*4.5,mat(c,.2,4,.6))
def spark(p,c,n=9,R=.9):
    for i in range(n):
        d=V((random.uniform(-1,1),random.uniform(-1,1),random.uniform(-.1,1))).normalized(); q=V(p)+d*R*random.uniform(.6,1.1); sph(q,random.uniform(.05,.13),mat(c,.2,4))
def finish(out,cam,look,lens=42,sky='#8fdcff',sun=(50,0,35),samples=28,strength=2.7):
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True
    bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=lin(sky); bg.inputs[1].default_value=.62
    l=bpy.data.lights.new('s','SUN'); l.energy=strength; l.angle=.12; l.color=(1,.93,.82); o=bpy.data.objects.new('s',l); o.rotation_euler=[math.radians(x) for x in sun]; col.objects.link(o)
    c=bpy.data.cameras.new('c'); c.lens=lens; o=bpy.data.objects.new('c',c); o.location=cam; o.rotation_euler=(V(look)-V(cam)).to_track_quat('-Z','Y').to_euler(); col.objects.link(o); sc.camera=o
    dr=len(sys.argv)>1 and sys.argv[1]=='draft'
    sc.render.engine='CYCLES'; sc.cycles.samples=10 if dr else samples; sc.cycles.use_denoising=True; sc.cycles.max_bounces=5; sc.cycles.transparent_max_bounces=12
    sc.render.resolution_x,sc.render.resolution_y=(960,540) if dr else (1920,1080)
    sc.view_settings.view_transform='Standard'; sc.render.filepath=out; sc.render.image_settings.file_format='PNG'; bpy.ops.render.render(write_still=True)
def horde(line,i0,i1,n,w,seed=1,colors=('#8b45e6','#2fc46b','#ff8a2b'),avoid=()):
    random.seed(seed); pl=[]
    for _ in range(4000):
        if len(pl)>=n: break
        i=random.randint(i0,i1); p=line[i]; q=V((p.x+random.uniform(-w,w),p.y+random.uniform(-w,w)))
        if any((q-V(a[:2])).length<a[2] for a in avoid) or any((q-r).length<.98 for r in pl): continue
        pl.append(q); d=line[max(i-3,0)]-line[min(i+3,len(line)-1)]
        v=random.randrange(3)
        with at(q.x,q.y,.08+random.choice((0,0,.18)),math.degrees(math.atan2(d.y,d.x))+90+random.uniform(-15,15),random.uniform(.78,1.0)): gob(colors[v],v)
_mat=mat
def mat(h,rough=.38,em=0,alpha=1,coat=.25):
    if em>=1: em=.75+em*.09 if h.lower()!='#ffffff' else 1.0
    m=_mat(h,rough,em,alpha,coat)
    if em>=.75:
        b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(0,0,0,1); b.inputs['Coat Weight'].default_value=0
    return m
def loft(line,rf,mt,n=14):
    vs=[];N=len(line);up=V((0,1,0))
    for i,p in enumerate(line):
        d=(line[min(i+1,N-1)]-line[max(i-1,0)]).normalized(); a=d.cross(up)
        if a.length<.1: a=d.cross(V((0,0,1)))
        a.normalize(); b=d.cross(a); r=rf(i/(N-1))
        for j in range(n): t=j*math.tau/n; vs.append(tuple(p+a*r*math.cos(t)+b*r*math.sin(t)))
    fs=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(N-1) for j in range(n)]
    me=bpy.data.meshes.new('t%d'%random.getrandbits(40)); me.from_pydata(vs,[],fs)
    for f in me.polygons: f.use_smooth=True
    return put(me,M.Identity(4),mt)
def helix(line,R,turns,ph,r,mt):
    line=[line[i].lerp(line[i+1],k/6) for i in range(len(line)-1) for k in range(6)]+[line[-1]]
    N=len(line);out=[]
    for i,p in enumerate(line):
        d=(line[min(i+1,N-1)]-line[max(i-1,0)]).normalized(); a=d.cross(V((0,1,0))); a.normalize(); b=d.cross(a); t=i/(N-1); w=ph+turns*math.tau*t; q=R(t)
        out.append(p+a*q*math.cos(w)+b*q*math.sin(w))
    return loft(out,r,mt,8)
def star(p,k,c,em=4):
    # estrella plana mirando a camara (-y)
    vs=[(0,-.18*k,0)]+[((k if i%2 else .45*k)*math.sin(i*math.tau/10+.3),0,(k if i%2 else .45*k)*math.cos(i*math.tau/10+.3)) for i in range(10)]
    me=bpy.data.meshes.new('s%d'%random.getrandbits(40)); me.from_pydata(vs,[],[(0,i+1,(i+1)%10+1) for i in range(10)]); put(me,M.Translation(p),mat(c,.3,em))
def ring(p,R,c,r=.07,rx=90,em=5):
    torus(p,R,r,mat(c,.2,em),rx)
def burst(p,c,c2,k=1,n=26):
    p=V(p); sph(p,.42*k,mat('#ffffff',.2,7)); sph(p,.72*k,mat('#fff3a0',.3,3,.5)); sph(p,1.05*k,mat(c,.3,3,.55)); sph(p,1.5*k,mat(c2,.3,1.5,.16)); star(p+V((0,-1.1*k,0)),.95*k,'#fff3a0',5); ring(p,1.75*k,c2,.05*k); 
    for i in range(n):
        a=random.uniform(0,math.tau); d=V((math.cos(a),random.uniform(-.5,.4),math.sin(a))); q=p+d*k*random.uniform(1.0,1.5); e=q+d*k*random.uniform(.3,1.1)
        if i%2: loft([q,(q+e)/2,e],lambda t,k=k:.07*k*(1-t)+.006,mat(random.choice((c,c2,'#ffffff')),.2,5),8)
        else: sph(e,random.uniform(.05,.15)*k,mat(random.choice((c,c2,'#fff3a0')),.2,4))
    for i in range(9): a=i*math.tau/9+random.random()*.5; sph(p+V((math.cos(a)*1.25*k,.9,math.sin(a)*1.25*k)),random.uniform(.25,.42)*k,mat('#ffe9f4',.9,.12))
def bolt(a,b,c,r=.07,j=.45,seg=9):
    a,b=V(a),V(b); L=[a.lerp(b,i/seg)+(V((random.uniform(-j,j),random.uniform(-j,j)*.4,random.uniform(-j,j))) if 0<i<seg else V((0,0,0))) for i in range(seg+1)]
    loft(L,lambda t:r,mat('#ffffff',.2,8),8); loft(L,lambda t:r*2.8,mat(c,.2,4,.3),8)
def dust(n,box_,cs,s=(.025,.07)):
    for _ in range(n): sph(tuple(random.uniform(a,b) for a,b in box_),random.uniform(*s),mat(random.choice(cs),.2,4))
def island(x,y,z,w,d,top='#63cf4b',rock_='#b0703f',h=2.6):
    with at(x,y,z):
        s=[]
        for k,q in ((1,0),(1.04,-.18),(1.0,-.45),(.93,-.6)): s.append((k,q))
        o=lathe(((.001,.05),(.9,.04),)+tuple(s)+((.8,-.6),),mat(top,.7)); o.matrix_world=T.s[-1]@M.Diagonal((w,d,1,1))
        o=lathe(((.9,-.4),(.86,-h*.35),(.62,-h*.65),(.3,-h*.92),(.001,-h)),mat(rock_,.85)); o.matrix_world=T.s[-1]@M.Diagonal((w,d,1,1))
        random.seed(int(x*7+z*3)); 
        for i in range(int(w*3)): a=random.uniform(math.pi,math.tau); sph((w*.97*math.cos(a),d*.97*math.sin(a),-.45),(.3,.2,random.uniform(.25,.55)),mat(top,.7))
        for i in range(4): a=random.uniform(3.5,5.9); sph((w*.75*math.cos(a),d*.75*math.sin(a),-h*random.uniform(.35,.5)),random.uniform(.2,.42),mat('#c98a55',.85))
def flyer(p,c,v,k=1,h=0):
    with at(*p,h=h,k=k):
        gob(c,v)
        for s in (-1,1): sph((s*.85,.15,.85),(.55,.08,.26),mat('#fff3dd'),(0,-s*30,0)); sph((s*.75,.12,.65),(.4,.07,.18),mat('#ffe0b0'),(0,-s*10,0))
def hero2(c,c2,hat,mode='fly'):
    n0=len(col.objects); hero(c,c2,hat,'cast')
def flyhero(c='#ff4d6d',c2='#2a2f7a',hat='#ffd21f'):
    b=mat(c);d=mat(c2);g=mat(W);sk=mat('#ffd9b0')
    bend([(-.24,0,.6),(-.35,.1,.15),(-.3,.25,-.3)],.17,d); sph((-.3,.25,-.45),(.2,.2,.3),g); bend([(.24,0,.6),(.42,-.15,.35),(.3,.1,-.05)],.17,d); sph((.3,.12,-.2),(.2,.2,.3),g)
    cap((0,0,.8),(0,0,1.45),.56,b); lathe(((.575,.62),(.6,.68),(.6,.88),(.575,.94)),d); sph((0,-.6,.78),(.13,.06,.13),mat('#ffd21f',.2))
    sph((0,-.2,1.42),(.46,.42,.4),sk); eyes(.18,-.58,1.46,.17,look=.2); sph((0,-.6,1.17),(.14,.06,.1),mat('#7a1030'))
    h=mat(hat); lathe(((.64,1.66),(.68,1.7),(.66,1.78),(.6,1.95),(.42,2.14),(.2,2.22),(.001,2.24)),h); torus((0,0,1.7),.62,.09,d)
    bend([(.45,-.1,1.2),(.8,-.2,1.7),(.62,-.25,2.45)],.14,b); sph((.6,-.25,2.65),.34,g)
    bend([(-.45,0,1.15),(-.85,.05,.85),(-.95,.1,.4)],.13,b); sph((-.96,.1,.25),.23,g)
def ramp(stops):
    global _ramp; _ramp=stops
_ramp=None
_f=finish
def finish(out,cam,look,lens=40,sun=(50,0,35),samples=16,strength=2.7,amb=.7,dof=None):
    dr=len(sys.argv)>1
    _r=bpy.ops.render.render
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; nt=w.node_tree; bg=next(n for n in nt.nodes if n.type=='BACKGROUND')
    tc=nt.nodes.new('ShaderNodeTexCoord'); se=nt.nodes.new('ShaderNodeSeparateXYZ'); cr=nt.nodes.new('ShaderNodeValToRGB'); mp=nt.nodes.new('ShaderNodeMapRange')
    mp.inputs[1].default_value=-.45; mp.inputs[2].default_value=.45
    nt.links.new(tc.outputs['Generated'],se.inputs[0]); nt.links.new(se.outputs[2],mp.inputs[0]); nt.links.new(mp.outputs[0],cr.inputs[0]); nt.links.new(cr.outputs[0],bg.inputs[0]); bg.inputs[1].default_value=amb
    e=cr.color_ramp.elements; e[0].position=_ramp[0][0]; e[0].color=lin(_ramp[0][1]); e[1].position=_ramp[-1][0]; e[1].color=lin(_ramp[-1][1])
    for p,h in _ramp[1:-1]: x=e.new(p); x.color=lin(h)
    l=bpy.data.lights.new('s','SUN'); l.energy=strength; l.angle=.12; l.color=(1,.92,.8); o=bpy.data.objects.new('s',l); o.rotation_euler=[math.radians(x) for x in sun]; col.objects.link(o)
    c=bpy.data.cameras.new('c'); c.lens=lens; o=bpy.data.objects.new('c',c); o.location=cam; o.rotation_euler=(V(look)-V(cam)).to_track_quat('-Z','Y').to_euler(); col.objects.link(o); sc.camera=o
    y=sc.cycles; sc.render.engine='CYCLES'; y.samples=8 if dr else samples; y.use_denoising=True; y.max_bounces=3; y.diffuse_bounces=2; y.glossy_bounces=2; y.transparent_max_bounces=10; y.caustics_reflective=False
    sc.render.resolution_x,sc.render.resolution_y=(960,540) if dr else (1920,1080)
    sc.view_settings.view_transform='Standard'; sc.render.filepath=out; bpy.ops.render.render(write_still=True)
def light(p,c,e,s=1):
    l=bpy.data.lights.new('p','POINT'); l.energy=e; l.color=lin(c)[:3]; l.shadow_soft_size=s; o=bpy.data.objects.new('p',l); o.location=p; col.objects.link(o)
