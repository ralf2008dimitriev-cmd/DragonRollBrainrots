# throwaway spike: smoother voxel toast with bigger features
import bpy, bmesh, random
random.seed(5)
def lin(c): return c/12.92 if c<=0.04045 else ((c+0.055)/1.055)**2.4
def rgb(r,g,b): return (r/255,g/255,b/255)
def ell(cx,cy,cz,rx,ry,rz): return lambda x,y,z: ((x-cx)/rx)**2+((y-cy)/ry)**2+((z-cz)/rz)**2<=1
def cap(a,b,r):
    ax,ay,az=a; bx,by,bz=b; dx,dy,dz=bx-ax,by-ay,bz-az; L=dx*dx+dy*dy+dz*dz
    def f(x,y,z):
        t=max(0,min(1,((x-ax)*dx+(y-ay)*dy+(z-az)*dz)/L))
        return (x-ax-t*dx)**2+(y-ay-t*dy)**2+(z-az-t*dz)**2<=r*r
    return f
def body(x,y,z):
    if not (0<=y<=4): return False
    if 0<=x<=14 and 4<=z<=14:
        if z<5.5 and (x<1.5 or x>12.5):
            cx=1.5 if x<1.5 else 12.5
            return (x-cx)**2+(z-5.5)**2<=1.5**2
        return True
    return any((x-cx)**2+(z-14)**2<=3.9**2 for cx in (3.6,10.4)) or (3.6<=x<=10.4 and 14<=z<=16.2)
crust,crustd,bread,butter=rgb(205,112,34),rgb(150,72,20),rgb(255,215,125),rgb(255,236,80)
white,black,pink,red,brow,shoe,sole=rgb(255,255,255),rgb(18,18,24),rgb(255,105,150),rgb(230,60,80),rgb(90,45,15),rgb(30,110,255),rgb(245,245,245)
parts=[(body,"BODY"),(ell(10.2,2,17.4,2.6,1.6,1.0),butter),(ell(11.8,1.2,16.6,0.7,0.6,1.2),butter)]
for ex in (4.3,9.7):
    parts.append((ell(ex,-0.2,12.8,2.3,1.3,2.6),white))
    px=ex+0.7 if ex<7 else ex-0.7
    parts.append((ell(px,-1.0,12.4,1.15,0.7,1.4),black))
    parts.append((ell(px+0.35,-1.55,13.0,0.4,0.3,0.45),white))
    s=1 if ex<7 else -1
    parts.append((cap((ex-1.8*s,-0.9,15.9),(ex+1.6*s,-0.9,16.6),0.55),brow))
def mouth(x,y,z): return ((x-7)/4.6)**2+((z-9.2)/2.6)**2<=1 and z<=9.6 and -1.2<=y<=0.2
parts.append((mouth,black))
parts.append((lambda x,y,z: mouth(x,y,z) and z>=8.4 and y<=-0.4 and 3.2<=x<=10.8 and int(x*2)%3!=2, white))
parts.append((lambda x,y,z: mouth(x,y,z) and z<=7.6 and abs(x-7)<=2 and y<=-0.2, red))
for cx in (1.6,12.4): parts.append((ell(cx,-0.3,9.9,1.1,0.7,0.8),pink))
for s,sx in ((-1,0.2),(1,13.8)):
    parts.append((cap((sx,2,9),(sx+2.6*s,2,11.6),0.75),crust))
    parts.append((ell(sx+3.0*s,2,12.2,1.1,1.1,1.1),white))
for lx in (4.5,9.5):
    parts.append((cap((lx,2,4.5),(lx,2,1.6),0.85),crust))
    shoe_t=ell(lx,1.2,1.1,1.7,2.3,1.1)
    parts.append((shoe_t,shoe))
    parts.append(((lambda t: lambda x,y,z: t(x,y,z) and z<=0.5)(shoe_t),sole))
R=0.5
V={}
for i in range(-12,42):
  for j in range(-6,12):
    for k in range(0,42):
      X,Y,Z=(i+.5)*R,(j+.5)*R,(k+.5)*R
      c=None
      for t,col in parts:
        if t(X,Y,Z): c=col
      if c is None: continue
      if c=="BODY":
        edge=not all(body(X+dx,Y,Z+dz) for dx,dz in ((-1.2,0),(1.2,0),(0,1.2),(0,-1.2)))
        c=crustd if edge and Y>3.4 else crust if edge or Y>3.4 else bread
      m=1+random.uniform(-0.05,0.05); V[(i,j,k)]=tuple(lin(min(1,ch*m)) for ch in c)
ob=bpy.data.objects["VoxelToast"]; old=ob.data
bm=bmesh.new(); s=0.25*R; colL=bm.loops.layers.float_color.new("Col")
dirs=[((1,0,0),[(1,0,0),(1,1,0),(1,1,1),(1,0,1)]),((-1,0,0),[(0,0,0),(0,0,1),(0,1,1),(0,1,0)]),((0,1,0),[(0,1,0),(0,1,1),(1,1,1),(1,1,0)]),((0,-1,0),[(0,0,0),(1,0,0),(1,0,1),(0,0,1)]),((0,0,1),[(0,0,1),(1,0,1),(1,1,1),(0,1,1)]),((0,0,-1),[(0,0,0),(0,1,0),(1,1,0),(1,0,0)])]
for (x,y,z),c in V.items():
    for n,q in dirs:
        if (x+n[0],y+n[1],z+n[2]) in V: continue
        f=bm.faces.new([bm.verts.new(((x+a)*s,(y+b)*s,(z+cc)*s)) for a,b,cc in q])
        for l in f.loops: l[colL]=(*c,1)
me=bpy.data.meshes.new("VoxelToast"); bm.to_mesh(me); bm.free(); me.materials.append(bpy.data.materials["VoxelMat"])
ob.data=me; bpy.data.meshes.remove(old); ob.location=(-14*0.25/2,0,0)
print(len(V),"voxels",len(me.polygons),"faces")
