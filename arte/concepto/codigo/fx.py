from k2 import *
import k2
def rune(p,R,c,rx=0,c2='#ffffff',disc=.2,seed=1):
    q=random.Random(seed); m=mat(c,.2,5); m2=mat(c2,.2,5)
    with at(*p,rx=rx):
        for r,w in ((1,.028),(.93,.012),(.70,.018),(.3,.015)): torus((0,0,0),R*r,R*w,m)
        if disc: lathe(((.001,0),(1,0)),mat(c,.3,3,disc),(0,0,-.02),R)
        t=[(R*.70*math.cos(math.pi/2+i*math.tau/7),R*.70*math.sin(math.pi/2+i*math.tau/7),0) for i in range(7)]
        for i in range(7): cap(t[i],t[(i+3)%7],R*.012,m2)
        for i in range(12):
            a=i*math.tau/12
            with at(R*.815*math.cos(a),R*.815*math.sin(a),0,math.degrees(a)+90,R*.075):
                pts=[(q.uniform(-.7,.7),y,0) for y in (-.9,-.3,.3,.9)]
                for u,v in zip(pts,pts[1:]): cap(u,v,.17,m2)
                cap((-.6,q.uniform(-.5,.5),0),(.6,q.uniform(-.5,.5),0),.15,m2)
def buff(p,R,c,c2,H=5,seed=1):
    q=random.Random(seed); rune((p[0],p[1],p[2]+.08),R,c,0,c2,.3,seed)
    with at(*p):
        for r,h,a in ((.92,H*.4,.07),(.8,H,.045)): lathe(((1,0),(.98,h/R)),mat(c,.3,2,a),(0,0,0),R*r)
        for i in range(16):
            a=q.uniform(0,math.tau); r=R*q.uniform(.7,1); z=q.uniform(.1,H*.6); h=q.uniform(.7,2)
            x,y=r*math.cos(a),r*math.sin(a); loft([V((x,y,z)),V((x,y+.001,z+h*.5)),V((x,y,z+h))],lambda t:.045*math.sin(math.pi*t)+.004,mat(q.choice((c,c2,'#ffffff')),.2,5),8)
        for k in (0,1):
            S=[V((R*(.95-.35*t/40)*math.cos(k*math.pi+t*.2),R*(.95-.35*t/40)*math.sin(k*math.pi+t*.2),.2+H*.72*t/40)) for t in range(41)]
            loft(S,lambda t:.075*math.sin(math.pi*min(1,t*1.02))+.004,mat(c2,.2,5),8)
        for i in range(26): a=q.uniform(0,math.tau); r=R*q.uniform(.2,1); sph((r*math.cos(a),r*math.sin(a),q.uniform(.2,H)),q.uniform(.03,.08),mat(q.choice((c,c2,'#ffffff')),.2,5))
def burst(p,c,c2,k=1,n=30):
    st=k2.star; k2.star=lambda *a,**b:None; k2.burst(p,c,c2,k,n); k2.star=st
    rune((p[0],p[1]-1.2*k,p[2]),1.35*k,c2,90,'#fff3c0',0,int(k*100))
def mage(c,c2,hat,orb='#7df3ff'):
    hero(c,c2,hat); h=mat(hat); g=mat('#ffc928',.2)
    lathe(((.6,.98),(.74,.6),(.86,.24),(.8,.2),(.5,.3)),mat(c)); lathe(((.845,.36),(.885,.24),(.83,.19)),g)
    lathe(((.5,1.78),(1.0,1.72),(1.04,1.77),(1.0,1.83),(.62,1.9)),h); torus((0,0,1.94),.62,.08,g)
    H=[V(p) for p in ((0,0,1.88),(0,.03,2.3),(.05,.08,2.75),(.22,.14,3.15),(.5,.18,3.35))]; loft(spline(H,8),lambda t:.6*(1-t)**.9+.05,h,24); sph((.52,.18,3.35),.13,mat(orb,.2,4))
    cap((-1.1,-.2,.15),(-1.05,-.2,2.35),.065,mat('#8a4b2a')); torus((-1.05,-.2,2.62),.27,.06,g,90); sph((-1.05,-.2,2.62),.2,mat(orb,.1,5)); sph((-1.05,-.2,2.62),.42,mat(orb,.1,2,.25))
