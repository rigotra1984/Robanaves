from fx import *
import k2
from mathutils import noise
def plate(pts,th,mt,bev=.07):
    import bmesh
    me=bpy.data.meshes.new('pl%d'%random.getrandbits(40)); bm=bmesh.new(); f=bm.faces.new([bm.verts.new((x,y,-th/2)) for x,y in pts])
    r=bmesh.ops.extrude_face_region(bm,geom=[f]); bmesh.ops.translate(bm,vec=(0,0,th),verts=[v for v in r['geom'] if isinstance(v,bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bmesh.ops.bevel(bm,geom=bm.edges[:],offset=min(bev,th*.45),segments=3,affect='EDGES'); bm.to_mesh(me); bm.free()
    return put(me,M.Identity(4),mt)
_a=[]
def rockm(i):
    if not _a:
        for k in range(5):
            P.primitive_ico_sphere_add(subdivisions=5,radius=1); o=bpy.context.object; me=o.data; bpy.data.objects.remove(o)
            for v in me.vertices:
                n=v.co.normalized(); d=noise.noise(n*1.3+V((k*7,0,0)))*.55+noise.noise(n*3+V((0,k*5,0)))*.16
                for c in range(9):
                    q=V((math.sin(c*2.4+k),math.cos(c*1.7+k*2),math.sin(c*3.1+k*3))).normalized(); a=(n-q).length; rr=.22+.05*(c%4)
                    if a<rr: d-=.13*(1-(a/rr)**2)
                    elif a<rr*1.25: d+=.035
                v.co=n*(1+d)
            for f in me.polygons: f.use_smooth=True
            _a.append(me)
    return _a[i%5]
def ast(p,k,c='#8d6fb0',i=None):
    i=random.randrange(5) if i is None else i
    put(rockm(i),M.Translation(p)@M.Rotation(random.uniform(0,6),4,'X')@M.Rotation(random.uniform(0,6),4,'Z')@M.Diagonal((k,k*random.uniform(.75,1),k*random.uniform(.75,1),1)),mat(c,.85))
def flame(p,r,L,c='#39c8ff',c2='#ffffff'):
    x,y,z=p; f=lambda q:[V((x,y-q*t/10,z)) for t in range(11)]
    loft(f(L),lambda t:r*1.15*(1-t)**.7*(1+.5*math.sin(t*3))+.004,mat(c,.2,4,.4)); loft(f(L*.65),lambda t:r*.7*(1-t)**.8+.004,mat(c2,.2,5)); sph((x,y,z),r*1.5,mat(c,.2,3,.3))
def ship(c='#ff4d3d',c2='#ffffff',c3='#ffc928',fl='#39c8ff',L=2.6,kind=0,on=True):
    b=mat(c);w=mat(c2);y=mat(c3,.25);d=mat('#2a2f4a')
    pr=((-1.7,.42),(-1.4,.62),(-.6,.78),(.3,.74),(1.1,.55),(1.9,.3),(2.35,.1),(2.42,.01)); ln=[V((0,a,0)) for a,_ in pr]
    loft(ln,lambda t:pr[round(t*7)][1],b,36); loft([V((0,1.45,0)),V((0,1.62,0))],lambda t:.47-.07*t,y,36); sph((0,2.38,0),.14,y)
    sph((0,.25,.52),(.5,.95,.5),mat('#7df3ff',.04,.35)); torus((0,.25,.42),.62,.07,w); sph((-.17,.45,.88),(.1,.25,.08),mat('#ffffff',.1,1))
    for s in (-1,1):
        P=[(s*.5,.7),(s*2.5,-.7),(s*2.75,-1.35),(s*2.3,-1.4),(s*.5,-1.0)] if kind==0 else [(s*.5,-.2),(s*1.9,1.0),(s*2.3,.9),(s*2.1,-1.2),(s*.5,-1.2)]
        if s<0: P=P[::-1]
        with at(0,0,-.05,0,1,0,-s*8): plate(P,.2,w); 
        Q=[(s*1.7,-.1),(s*2.5,-.68),(s*2.75,-1.34),(s*2.0,-1.38)] if kind==0 else [(s*1.6,.75),(s*1.95,1.04),(s*2.33,.93),(s*2.14,-1.22),(s*1.7,-1.22)]
        if s<0: Q=Q[::-1]
        with at(0,0,-.05,0,1,0,-s*8): plate(Q,.24,b)
        cap((s*2.2,-.9,.3),(s*2.2,.7,.3),.12,d); sph((s*2.2,.75,.3),.14,mat(fl,.2,4))
        cap((s*.95,-1.7,.1),(s*.95,-.5,.1),.36,d,False); sph((s*.95,-.5,.1),(.36,.5,.36),y)
        with at(s*.95,-1.7,.1,rx=90): torus((0,0,0),.36,.08,y)
        if on: flame((s*.95,-1.75,.1),.3,L,fl)
        with at(s*.45,-1.2,.55,0,1,0,s*18): box((0,-.15,.35),(.13,.9,.8),b,.06)
def foe(c='#7b3ff2',e='#ff3f6e',k=0):
    b=mat(c); d=mat('#2a1f45'); g=mat(e,.2,4)
    sph((0,0,0),(1.0,1.05,.82),b); torus((0,0,-.05),1.02,.16,d); eyes(.36,-.86,.2,.3,True,lid=K); sph((0,-.98,-.3),(.38,.1,.13),mat('#200a2c'))
    for s in (-1,1): sph((s*.15,-1.06,-.24),(.06,.05,.09),mat(W))
    for s in (-1,1):
        if k==0: pts=[(s*.8,.5),(s*2.0,.9),(s*2.5,-1.1),(s*1.6,-.1),(s*.8,-.4)]
        elif k==1: pts=[(s*.8,.6),(s*1.9,1.4),(s*2.1,.4),(s*2.7,-.2),(s*1.7,-.3),(s*.8,-.4)]
        else: pts=[(s*.8,.4),(s*1.7,.35),(s*2.1,-.9),(s*2.35,.5),(s*1.6,1.1),(s*.8,.8)]
        if s<0: pts=pts[::-1]
        with at(0,0,0,0,1,0,s*14): plate(pts,.2,mat(c)); 
        sph((s*1.35,-.15,.1),.2,g); bend([(s*.4,.1,.75),(s*.6,.2,1.1),(s*.5,.1,1.4)],.08,mat('#fff0c0'))
    sph((0,1.1,0),(.5,.3,.4),g)
def boom(p,k,c='#ff7a1a',ax=90,n=26):
    p=V(p); sph(p,.62*k,mat('#fff6c8',.3,6))
    for i in range(16):
        d=V([random.gauss(0,1) for _ in range(3)]).normalized(); q=p+d*k*random.uniform(.45,.8); sph(q,random.uniform(.3,.5)*k,mat(random.choice(('#ffd23b','#ff9a1f',c)),.4,3))
    for i in range(14):
        d=V([random.gauss(0,1) for _ in range(3)]).normalized(); q=p+d*k*random.uniform(1.0,1.4); sph(q,random.uniform(.2,.42)*k,mat(random.choice(('#6a3a5c','#4a2f58','#ff5b1a')),.8))
    st=k2.star; k2.star=lambda *a,**b:None
    with at(*p,rx=ax): torus((0,0,0),1.9*k,.05*k,mat('#ffe98a',.2,4)); torus((0,0,0),2.35*k,.025*k,mat(c,.2,4)); lathe(((1.5,0),(1.88,0)),mat(c,.3,3,.18),(0,0,0),k)
    for i in range(n):
        d=V([random.gauss(0,1) for _ in range(3)]).normalized(); a=p+d*k*random.uniform(1.2,1.6); b=a+d*k*random.uniform(.5,1.5); loft([a,(a+b)/2,b],lambda t:.07*k*(1-t)+.006,mat(random.choice(('#ffd23b','#ffffff',c)),.2,5),8)
        if i%2:
            with at(*(p+d*k*random.uniform(1.5,2.5)),random.uniform(0,90),random.uniform(.1,.28)*k,random.uniform(0,90),random.uniform(0,90)): box((0,0,0),(1,1.5,.4),mat('#4a4468'),.1)
    k2.star=st
def laser(a,b,c,r=.1): 
    a,b=V(a),V(b); loft([a.lerp(b,i/8) for i in range(9)],lambda t:r*2.6*math.sin(math.pi*(.04+.92*t))**.5,mat(c,.2,4,.4),10); loft([a.lerp(b,i/8) for i in range(9)],lambda t:r*1.1*math.sin(math.pi*(.04+.92*t))**.5,mat('#ffffff',.2,6),10)
def stars(cam,look,n=420,D=150):
    cam=V(cam); d=(V(look)-cam).normalized(); r=d.cross(V((0,0,1))).normalized(); u=r.cross(d)
    for _ in range(n):
        p=cam+d*D+r*random.uniform(-1,1)*D*.62+u*random.uniform(-1,1)*D*.38; sph(p,random.choice((.09,.12,.16,.3))*D/150*1.3,mat(random.choice(('#ffffff','#bfe8ff','#ffd9f2','#fff0b8')),.3,4))
def planet(p,r,c,c2,ringc=None,rx=70,ry=20):
    sph(p,r,mat(c,.8)); 
    for i in range(7): a=random.uniform(3.6,5.8); b=random.uniform(-.7,.9); q=V((math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b))); sph(V(p)+q*r*.93,r*random.uniform(.1,.26),mat(c2,.8))
    if ringc:
        with at(*p,rx=rx,ry=ry): lathe(((1.35,0),(1.7,.0)),mat(ringc,.6,1,.7),(0,0,0),r); lathe(((1.78,0),(2.05,0)),mat(c2,.6,1,.5),(0,0,0),r)
def finish(out,cam,look,neb,lens=36,sun=(50,0,35),samples=16,strength=2.6,amb=1.0,roll=0,col1='#fff0dd'):
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; nt=w.node_tree; N=nt.nodes; bg=next(n for n in N if n.type=='BACKGROUND')
    tc=N.new('ShaderNodeTexCoord'); no=N.new('ShaderNodeTexNoise'); cr=N.new('ShaderNodeValToRGB'); no.inputs['Scale'].default_value=2.6; no.inputs['Detail'].default_value=5; no.inputs['Distortion'].default_value=1.1
    nt.links.new(tc.outputs['Generated'],no.inputs['Vector']); nt.links.new(no.outputs[0],cr.inputs[0]); nt.links.new(cr.outputs[0],bg.inputs[0]); bg.inputs[1].default_value=amb
    e=cr.color_ramp.elements; e[0].position=neb[0][0]; e[0].color=lin(neb[0][1]); e[1].position=neb[-1][0]; e[1].color=lin(neb[-1][1])
    for p,h in neb[1:-1]: x=e.new(p); x.color=lin(h)
    for rot,en,c in ((sun,strength,col1),((60,0,sun[2]+150),1.3,'#8fb4ff')):
        l=bpy.data.lights.new('s','SUN'); l.energy=en; l.angle=.1; l.color=lin(c)[:3]; o=bpy.data.objects.new('s',l); o.rotation_euler=[math.radians(x) for x in rot]; col.objects.link(o)
    c=bpy.data.cameras.new('c'); c.lens=lens; c.clip_end=1000; o=bpy.data.objects.new('c',c); o.matrix_world=M.Translation(cam)@(V(look)-V(cam)).to_track_quat('-Z','Y').to_matrix().to_4x4()@M.Rotation(math.radians(roll),4,'Z'); col.objects.link(o); sc.camera=o
    dr=len(sys.argv)>1; y=sc.cycles; sc.render.engine='CYCLES'; y.samples=8 if dr else samples; y.use_denoising=True; y.max_bounces=3; y.diffuse_bounces=2; y.glossy_bounces=2; y.transparent_max_bounces=10
    sc.render.resolution_x,sc.render.resolution_y=(960,540) if dr else (1920,1080); sc.view_settings.view_transform='Standard'; sc.render.filepath=out; bpy.ops.render.render(write_still=True)
