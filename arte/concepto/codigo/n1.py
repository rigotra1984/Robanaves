from sp import *
random.seed(11)
cam=(.8,-16.5,5.6); look=(.4,14,4.0)
stars(cam,look); planet((-52,100,30),15,'#ff8a5c','#d95f4a','#ffd9a0',72,22); planet((52,110,30),7,'#6fd6c9','#3fa79c')
# nave propia con gancho
with at(-2.5,.6,.5,-8,1.05,-6,-16): ship('#ff5a2b','#fff3e0','#ffc928','#39c8ff',3.4); O=wp(0,2.4,0); G=[wp(s*2.2,.8,.3) for s in (-1,1)]
E1=V((5.4,8.2,2.6))
with at(*E1,10,1.45,-8,12): foe('#1fae7a','#7dff5a',1)
H=[V(O).lerp(E1+V((-.7,-1.0,-.2)),t/40)+V((0,0,1.5*math.sin(math.pi*t/40))) for t in range(41)]
loft(H,lambda t:.09,mat('#ffffff',.2,6)); loft(H,lambda t:.24,mat('#39e6ff',.2,4,.35))
for ph in (0,3.14): helix(H,lambda t:.32+.15*math.sin(math.pi*t),6,ph,lambda t:.04,mat('#8ff4ff',.2,5))
for i in range(2):
    with at(*(E1+V((-.2,-1.7,0))),rx=80): torus((0,0,.3*i),2.9+.4*i,.035,mat('#39e6ff',.2,4))
# otros enemigos
for p,c,k,h,q,r in (((-11.5,16,5.4),'#7b3ff2',0,-18,1.5,-14),((14.5,24,3.2),'#e8436b',2,20,1.5,10),((11.5,20,-1.6),'#7b3ff2',0,22,1.5,18),((-13,27,-1.5),'#e8436b',2,-20,1.5,-10),((13.5,30,9),'#3b6ff0',1,14,1.5,12)):
    with at(*p,h,q,-6,r): foe(c,'#ff3f6e',k)
boom((-9.0,13,.6),1.7,'#ff5b1a',80); boom((6.5,30,11.5),1.5,'#ff3f9a',80)
for g in G: 
    for t in (0,1): a=V(g).lerp(V((-9.0,13,.6)),.12+.36*t); b=V(g).lerp(V((-9.0,13,.6)),.36+.36*t); laser(a,b,'#ff5a2b',.09)
for a,b in (((-11.2,14.4,5.0),(-8.6,8,3.4)),((11,18,-1.4),(8.2,10,-1.2)),((14,22,3),(10,14,1.6)),((13,28,8.4),(10.5,17,6))): laser(a,b,'#ff2f7a',.11)
# jefe: tiburon nodriza
with at(-3.5,58,11.5,-4,6.0):
    b=mat('#4b3aa8'); d=mat('#2a1f55'); g=mat('#ff3fd0',.2,4)
    sph((0,.6,0),(2.1,2.6,1.6),b); sph((0,-.4,-.35),(1.75,1.9,1.2),mat('#8f84e0')); eyes(.85,-1.35,.72,.36,True,lid=K)
    sph((0,-2.0,-.45),(1.05,.45,.62),mat('#1a0628'))
    for i in range(6): 
        x=-.8+i*.32
        for z,s in ((.05,-1),(-.98,1)):
            with at(x,-2.33+abs(x)*.25,z,0,1,0 if s>0 else 180): lathe(((.14,0),(.001,.36)),mat(W))
    sph((0,-2.5,-.45),.34,mat('#ffffff',.2,6)); sph((0,-2.5,-.45),.58,mat('#ff3fd0',.2,4,.45))
    with at(0,.9,1.3): plate([(-.08,.0),(.08,0),(.08,1.2),(-.08,1.2)],.1,d); box((0,.3,.7),(.22,1.5,1.5),b,.1)
    for s in (-1,1):
        q=[(s*1.6,.9),(s*4.4,1.5),(s*4.9,-1.0),(s*3.4,-.2),(s*1.6,-.7)]; q=q[::-1] if s<0 else q
        with at(0,0,-.1,0,1,0,s*10): plate(q,.35,b,.1)
        for x in (2.4,3.5): cap((s*x,.2,-.1-x*.17),(s*x,-1.3,-.1-x*.17),.24,d); sph((s*x,-1.35,-.1-x*.17),.23,g)
        bend([(s*.9,.2,1.3),(s*1.4,.3,1.9),(s*1.2,.1,2.5)],.16,mat('#fff0c0'))
    for i in range(12): a=i*math.tau/12; loft([V((1.05*math.cos(a),-2.9,-.45+1.05*math.sin(a))),V((.8*math.cos(a+.5),-2.75,-.45+.8*math.sin(a+.5))),V((.3*math.cos(a+1),-2.6,-.45+.3*math.sin(a+1)))],lambda t:.012+.03*t,mat('#ff9af0',.2,5),8)
for p,k in (((-15,14,-5),3.4),((-22,24,6),3.6),((15,12,-6.5),3.6),((21,26,3),4.6),((-9,40,-9),4.6),((11,44,-10),4.2),((-26,44,17),5.5),((29,46,18),5),((-7.6,5,-5),1.2),((7.4,2,-3.7),1.0),((-10.5,6,1),.8),((1.5,34,-8),2.2),((10.2,7,-4.6),1.5),((-24,52,-6),5),((30,50,-7),5)): ast(p,k,random.choice(('#8d6fb0','#a5708f','#74629c')))
for _ in range(45):
    a=random.uniform(0,math.tau); r=random.uniform(6,15); y=random.uniform(-6,26); x,z=r*math.cos(a),1.5+r*.6*math.sin(a); L=random.uniform(2,5); loft([V((x,y,z)),V((x,y+L/2,z)),V((x,y+L,z))],lambda t:.03*math.sin(math.pi*t)+.002,mat('#bfe8ff',.2,4,.6),6)
light((-3,-4,3),'#fff0dd',250); light(E1+V((0,-3,2)),'#39e6ff',400)
finish('/tmp/art/f1.png',cam,look,((.3,'#0b0b3a'),(.46,'#2a1470'),(.58,'#7a2aa8'),(.7,'#e0488f')),30,sun=(48,0,-30),roll=-5)
