# blender -b -t 2 -P model.py
import bpy as b, math, os, sys
from math import pi,cos,sin
from mathutils import Vector
root=os.path.dirname(os.path.abspath(__file__))
raw=os.environ.get('RAW','/tmp/raw')
os.makedirs(raw,exist_ok=True)
for tier,name in enumerate(['thunderhawk','point-breaker','mass-destruction']):
 b.ops.wm.read_factory_settings(use_empty=True)
 S=b.context.scene
 S.render.engine='CYCLES'
 S.cycles.samples=5
 S.cycles.max_bounces=1
 S.cycles.use_denoising=False
 S.render.film_transparent=True
 S.render.resolution_percentage=100
 S.view_settings.view_transform='AgX'
 S.view_settings.look='AgX - Medium High Contrast'
 S.world=b.data.worlds.new('Skylight')
 S.world.color=(.31,.35,.4)
 def aim(o,target):o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
 b.ops.object.camera_add(location=(0,-14,21))
 cam=S.camera=b.context.object
 cam.data.type='ORTHO';cam.data.ortho_scale=17
 aim(cam,(0,0,0))
 for p,e,c in [((-6,-5,10),4.6,(1,.84,.65)),((3,6,4),2.8,(.55,.74,1))]:
  b.ops.object.light_add(type='SUN',location=p)
  o=b.context.object;aim(o,(0,0,0));o.data.energy=e;o.data.color=c;o.data.angle=.13
 def mat(label,c,metal=.55,emit=0):
  m=b.data.materials.new(label);m.use_nodes=True
  f=m.node_tree.nodes.get('Principled BSDF').inputs
  f['Base Color'].default_value=(*c,1);f['Metallic'].default_value=metal;f['Roughness'].default_value=.36
  f['Emission Color'].default_value=(*c,1);f['Emission Strength'].default_value=emit
  if label in ('Plate','Gunmetal','Markings','Nickel'):
   nodes=m.node_tree.nodes;link=m.node_tree.links.new
   noise=nodes.new("ShaderNodeTexNoise");noise.location=(-680,300)
   noise.inputs["Scale"].default_value=32
   noise.inputs["Detail"].default_value=5
   ramp=nodes.new('ShaderNodeValToRGB');ramp.location=(-425,300)
   lo,hi=ramp.color_ramp.elements
   lo.position=.31;hi.position=.7
   lo.color=(.026,.014,.009,1);hi.color=(*(v*1.46 for v in c),1)
   link(noise.outputs[0],ramp.inputs[0]);link(ramp.outputs[0],f['Base Color'])
   link(noise.outputs[0],f['Roughness'])
  return m
 dark=mat('Gunmetal',(.046,.058,.073));black=mat('Ceramic',(.009,.013,.02),.22)
 steel=mat('Nickel',(.23,.235,.22));bolt=mat('Chrome',(.69,.71,.65))
 armor=mat('Plate',[(.142,.137,.103),(.125,.136,.14),(.083,.078,.074)][tier],.32)
 paint=mat('Markings',[(.63,.26,.018),(.54,.185,.032),(.51,.057,.019)][tier],.25)
 brass=mat('Heat sink',(.29,.102,.036))
 glow=mat('Field',[(.003,.51,1),(.48,.033,1),(1,.018,.003)][tier],.05,2.8)
 def build(label):
  global V,F,I,mats
  V=[];F=[];I=[];mats=[]
 def finish(label):
  me=b.data.meshes.new(label);me.from_pydata(V,[],F);me.update()
  for m in mats:me.materials.append(m)
  me.polygons.foreach_set('material_index',I)
  obj=b.data.objects.new(label,me);S.collection.objects.link(obj)
  return obj
 # Extruded, chamfered profiles with inset bevel rings
 def part(x,y,z,w,d,h,m,a=0,n=0,horiz=False,bev=.045):
  if m not in mats:mats.append(m)
  r=min(w,d)*.18
  pts=[(w*.5*cos(2*pi*j/n),d*.5*sin(2*pi*j/n)) for j in range(n)] if n else [(-w/2+r,-d/2),(w/2-r,-d/2),(w/2,-d/2+r),(w/2,d/2-r),(w/2-r,d/2),(-w/2+r,d/2),(-w/2,d/2-r),(-w/2,-d/2+r)]
  k=len(pts);start=len(V);q=min(bev,h*.24,w*.14,d*.14)
  for t,u in [(-h/2,q),(-h/2+q,0),(h/2-q,0),(h/2,q)]:
   for X,Y in pts:
    X*=1-2*u/w;Y*=1-2*u/d
    Y,Z=(t,-Y) if horiz else (Y,t)
    V.append((x+X*cos(a)-Y*sin(a),y+X*sin(a)+Y*cos(a),z+Z))
  F.extend([tuple(range(start+k-1,start-1,-1)),tuple(range(start+3*k,start+4*k))])
  for j in range(start,start+3*k):
   l=j+1 if (j-start+1)%k else j+1-k
   F.append((j,l,l+k,j+k))
  I.extend([mats.index(m)]*(3*k+2))
 def disc(x,y,z,r,h,m,n=32):part(x,y,z,2*r,2*r,h,m,n=n)
 def tube(x,y,z,r,h,m,n=20):part(x,y,z,2*r,2*r,h,m,n=n,horiz=True)
 def ring(count,r,z,w,d,h,m,off=0):
  for i in range(count):
   a=(i+off)*2*pi/count;part(r*cos(a),r*sin(a),z,w,d,h,m,a)
 build('base')
 for z,r,h,m in [(.25,4.93,.5,black),(.56,4.81,.33,dark),(.77,4.48,.16,steel),(.91,4.34,.25,black),(1.13,3.95,.34,armor),(1.36,3.69,.2,dark),(1.52,3.46,.2,brass),(1.7,3.25,.32,black),(1.91,2.95,.22,steel),(2.12,2.77,.23,dark)]:disc(0,0,z,r,h,m,48)
 ring(48,3.49,1.56,.49,.27,.3,steel)
 ring(32,2.94,1.99,.22,.18,.12,bolt)
 ring(24,3.94,1.25,.45,.64,.17,dark)
 ring(24,4.46,.86,.34,.58,.14,paint,.5)
 for i in range(4+tier*2):
  a=2*pi*i/(4+tier*2)+pi/4
  def local(r,t,z,w,d,h,m):part(r*cos(a)-t*sin(a),r*sin(a)+t*cos(a),z,w,d,h,m,a)
  for z,w,d,h,m in [(.48,2.9,2.15,.95,black),(1,2.72,1.99,.47,steel),(1.38,2.54,1.84,.54,armor),(1.66,1.66,1.31,.12,dark)]:local(4.09,0,z,w,d,h,m)
  for j in range(7):local(3.45+j*.21,0,1.76,.095,1.14,.14,brass if tier==1 else steel)
  for side in [-1,1]:
   local(4.15,.79*side,1.68,1.97,.12,.13,paint)
   local(5.19,.51*side,1.7,.24,.22,.16,bolt)
  local(3,0,1.7,.18,1.16,.16,glow)
 if tier==2:
  for x in [-4,4]:
   for y in [-4,4]:
    for z,r,h,m in [(.7,1,1.4,dark),(1.5,.9,.4,armor),(1.8,.76,.22,steel),(2,.66,.26,black),(2.2,.55,.14,paint),(2.33,.39,.19,dark),(2.47,.23,.1,glow)]:disc(x,y,z,r,h,m,8)
 for j in range(12):
  a=(j+.5)*pi/6
  for r,h,m in [(4.6,.48,dark),(4.6,.26,brass)]:
   part(r*cos(a),r*sin(a),.97+(m==brass)*.28,.54,.85,h,m,a)
  disc(4.6*cos(a),4.6*sin(a),1.44,.16,.24,bolt,6)
 base=finish('Foundation')
 build('rotor')
 Z=3.15
 disc(0,0,2.33,2.56,.35,dark);disc(0,0,2.55,2.41,.18,steel)
 part(0,-1,Z,3.91,4.95,1.58,dark)
 for side in [-1,1]:
  x=side*(1.95+tier*.33)
  tube(x,-1,Z,.79,4.7,black)
  for j in range(9):tube(x,-3.14+j*.24,Z,.82,.12,brass)
  for y in [-2.08,.42]:
   part(x,y,Z+.32,1.53,2.27,1.83,armor)
   part(x,y,Z+1.25,1.05,1.78,.1,dark)
   for j in range(6):part(x,y-.68+j*.255,Z+1.34,.83,.12,.1,steel if j else glow)
   part(x+side*.68,y,Z+1.13,.15,1.75,.25,paint)
  for j in range(3):
   tube(x+side*.76,-1.27,Z-.38+j*.32,.133,3.93,brass)
  tube(x,1.86,Z,.61,1.12,steel)
  tube(x,2.46,Z,.51,.14,black)
  tube(x,2.56,Z,.34,.1,glow)
  if tier==2:
   for j in range(3):
    X=side*(3.32+.28*j);Y=-2.7+j*1.42
    for z,r,h,m in [(2.84,.71,1.57,dark),(3.69,.64,.28,paint),(4,.59,.42,steel),(4.29,.48,.26,black),(4.44,.33,.1,glow)]:disc(X,Y,z,r,h,m,12)
 part(0,-1.69,Z+.64,2.58,3.79,1.37,armor)
 for j in range(8):
  part(0,-3.14+j*.39,Z+1.36,1.84,.26,.17,dark)
  part(0,-3.14+j*.39,Z+1.46,1.2,.105,.08,glow if j%2==0 else brass)
 for side in [-1,1]:
  for j in range(6):disc(side*1.06,-3+j*.53,Z+1.37,.084,.13,bolt,6)
 # Split accelerator rails on tier II, concentric containment rings on III
 for x in ([-1.17,1.17] if tier==1 else [0]):
  r=[1.03,.82,1.67][tier]
  tube(x,3.22,Z,r,6.67,black,32)
  for j in range(12):
   y=.42+j*.414
   tube(x,y,Z,r*1.1,.2,glow)
   tube(x,y+.2,Z,r*(1.42 if tier==2 and j%3==0 else 1.21),.163,steel if j%3 else brass)
  for side in [-1,1]:
   part(x+side*r,3.19,Z+.41*r,.29,5.98,.52,armor)
   part(x+side*r,3.23,Z+.69*r,.151,4.87,.11,paint)
  for y,rad,h,m in [(5.5,1.38,.52,dark),(5.84,1.29,.21,paint),(6.15,1.26,.43,armor),(6.44,1.13,.18,steel),(6.56,.94,.14,black),(6.65,.72,.08,glow),(6.71,.55,.08,black),(6.77,.33,.06,glow)]:tube(x,y,Z,r*rad,h,m,12)
 if tier==2:
  for side in [-1,1]:
   for j in range(3):
    part(side*2.46,1.42+j*1.69,Z,.62,1.54,2.0,armor)
    part(side*2.46,1.42+j*1.69,Z+1.03,.36,1.24,.152,paint)
 if tier==0:
  part(0,.4,Z+.84,2.69,1.39,.69,paint)
  for x in [-.8,0,.8]:disc(x,.4,Z+1.22,.195,.132,steel,8)
 # Armored breech, external recuperators and segmented flash suppressor
 for side in [-1,1]:
  X=side*[1.55,2.24,2.94][tier]
  tube(X,2.76,Z,.27,4.44,dark)
  tube(X,3.86,Z,.19,3.16,steel)
  for k in range(6):tube(X,1.36+.36*k,Z,.34,.21,brass if k%3 else steel)
  tube(X,5.16,Z,.36,.36,armor)
  for j in range(4):
   part(side*1.63,-3.44+j*.36,Z+1.43,.55,.18,.1,paint,-side*.42)
  for j in range(2+tier):
   Y=-2.95+j*.86;X=side*(2.88+tier*.49)
   part(X,Y,Z+.28,.82,.78,1.94,armor,side*.1)
   part(X,Y,Z+1.26,.67,.57,.12,black)
   for k in range(3):part(X,Y-.17+k*.17,Z+1.36,.46,.063,.08,steel)
   disc(X+side*.31,Y,Z+1.27,.095,.16,bolt,6)
 for x in ([-1.17,1.17] if tier==1 else [0]):
  r=[1.03,.82,1.67][tier]
  for j in range(12):
   a=j*pi/6;X=x+r*1.14*cos(a);z=Z+r*1.14*sin(a)
   tube(X,5.86,z,r*.176,1.18,dark,8)
   tube(X,6.41,z,r*.141,.19,brass if j%3 else paint,8)
   tube(X,6.54,z,r*.072,.12,bolt,6)
  for j in range(5):
   y=.88+j*.96
   part(x,y,Z+r*1.23,1.05*r,.56,.26,armor)
   for side in (-1,1):disc(x+side*.38*r,y,Z+r*1.23+.16,.085,.11,bolt,6)
 if tier==2:
  for side in (-1,1):
   for j in range(4):
    x=side*(2.95+.16*j);y=.32+1.18*j
    part(x,y,Z+.32,1.04,1.11,2.56,armor,side*.14)
    part(x,y,Z+1.61,.85,.94,.17,dark)
    for k in range(5):part(x,y-.32+.16*k,Z+1.72,.57,.086,.11,glow if k==2 else brass)
    tube(x, y+.55,Z,.25,.36,steel)
  for j in range(3):
   part(0,-2.88+j*.95,Z+1.62,2.95,.61,.34,dark)
   part(0,-2.88+j*.95,Z+1.83,1.96,.18,.14,glow)
 gun=finish('Azimuth assembly')
 def render(label,size):
  S.render.resolution_x=S.render.resolution_y=size
  S.render.filepath=os.path.join(raw,name+label+'.png')
  b.ops.render.render(write_still=True)
 gun.rotation_euler.z=-2.21
 b.ops.wm.save_as_mainfile(filepath=os.path.join(root,name+'.blend'),compress=True)
 S.cycles.samples=16
 render('-beauty',960)
 gun.hide_render=True
 S.cycles.samples=10
 render('-base',[512,768,1024][tier])
 base.hide_render=True;gun.hide_render=False
 cam.location.z+=Z
 S.cycles.samples=4
 S.render.use_persistent_data=True
 for j in range(64):
  gun.rotation_euler.z=-2*pi*j/64
  render(str(j),[288,448,672][tier])
