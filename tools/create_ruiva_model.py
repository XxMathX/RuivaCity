import bpy, math
from mathutils import Vector, Matrix
from math import sin, cos, pi
bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
def mat(n,c,rough=.72,metal=0):
 m=bpy.data.materials.new(n); m.diffuse_color=(*c,1); m.use_nodes=True
 p=m.node_tree.nodes.get("Principled BSDF"); p.inputs["Base Color"].default_value=(*c,1); p.inputs["Roughness"].default_value=rough; p.inputs["Metallic"].default_value=metal
 return m
skin=mat("Warm peach skin",(.72,.37,.29)); highlight=mat("Skin highlight",(.92,.59,.49)); shade=mat("Warm contour",(.25,.065,.05))
hair=mat("Auburn copper",(.32,.045,.018)); copper=mat("Curl highlights",(.68,.12,.035)); hairdark=mat("Deep hair shadow",(.12,.018,.014))
red=mat("Deep red sweater",(.42,.008,.035)); stripe=mat("Dark red stripes",(.19,.003,.018)); ivory=mat("Ivory bandeau",(.88,.82,.78)); black=mat("Black fabric",(.018,.012,.02)); silver=mat("Silver rings",(.55,.58,.62),.25,.8)
eye=mat("Eye ivory",(.96,.88,.81)); iris=mat("Hazel iris",(.12,.055,.028)); pupil=mat("Pupil",(.012,.008,.01)); lip=mat("Rose lips",(.48,.13,.14)); freckles=mat("Freckles",(.34,.095,.06))
def uv(n,loc,sc,ma,seg=32,rings=20):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=seg,ring_count=rings,location=loc); o=bpy.context.object; o.name=n; o.scale=sc; o.data.materials.append(ma)
 for f in o.data.polygons:f.use_smooth=True
 return o
def link(n,a,b,r,ma):
 d=Vector(b)-Vector(a); bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=r,depth=d.length,location=(Vector(a)+Vector(b))/2)
 o=bpy.context.object; o.name=n; o.rotation_mode="QUATERNION"; o.rotation_quaternion=d.to_track_quat("Z","Y"); o.data.materials.append(ma)
 be=o.modifiers.new("Soft edges","BEVEL"); be.width=r*.35; be.segments=3; o.modifiers.new("Normals","WEIGHTED_NORMAL")
 return o
def loft(n,rs,ma,N=40):
 v=[]; f=[]
 for row in rs:
  y,rx,rz,zc = row[:4]
  xc = row[4] if len(row) > 4 else 0.0
  for i in range(N):
   t=2*pi*i/N; v.append((xc+rx*cos(t),y,zc+rz*sin(t)))
 for j in range(len(rs)-1):
  for i in range(N):
   a=j*N+i; b=j*N+(i+1)%N; f.append((a,a+N,b+N,b))
 f.extend([tuple(range(N-1,-1,-1)),tuple((len(rs)-1)*N+i for i in range(N))])
 me=bpy.data.meshes.new(n); me.from_pydata(v,[],f); me.materials.append(ma); me.update(); o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o)
 for p in me.polygons:p.use_smooth=True
 su=o.modifiers.new("Smooth silhouette","SUBSURF"); su.levels=2
 return o
def tube(n,pts,r,ma,cyclic=False):
 cu=bpy.data.curves.new(n,"CURVE"); cu.dimensions="3D"; cu.resolution_u=12; cu.bevel_depth=r; cu.bevel_resolution=3
 sp=cu.splines.new("BEZIER"); sp.bezier_points.add(len(pts)-1)
 for bp,co in zip(sp.bezier_points,pts): bp.co=co; bp.handle_left_type="AUTO"; bp.handle_right_type="AUTO"
 sp.use_cyclic_u=cyclic; o=bpy.data.objects.new(n,cu); bpy.context.collection.objects.link(o); o.data.materials.append(ma); return o
# Adult human proportions, front is -Z, total height around 1.8m.
for s,k in [(-1,"L"),(1,"R")]:
 uv("Foot "+k,(s*.13,.105,-.055),(.105,.09,.22),black)
 # Each leg is centered on its own X coordinate. Previously the side offset
 # was accidentally applied to depth (Z), causing the legs to overlap.
 loft("Leg "+k,[(.18,.075,.085,0,s*.13),(.25,.085,.095,0,s*.13),(.34,.095,.105,0,s*.13),(.48,.105,.115,0,s*.13),(.59,.112,.12,0,s*.13),(.68,.105,.115,0,s*.13),(.75,.09,.105,0,s*.13),(.80,.085,.10,0,s*.13)],skin,36)
 uv("Knee "+k,(s*.13,.67,0),(.095,.105,.105),skin)
 # Calf definition adds a subtle inward ankle taper and rounded calf volume.
 uv("Calf "+k,(s*.13,.39,.005),(.088,.17,.105),skin,36,24)
loft("Hips",[(.68,.20,.14,0),(.75,.27,.17,0),(.83,.30,.17,0),(.92,.27,.15,0),(1,.21,.13,0)],skin)
loft("Torso",[(.91,.23,.14,0),(1.02,.20,.13,0),(1.14,.19,.125,0),(1.27,.22,.14,0),(1.39,.26,.15,0),(1.47,.24,.14,0)],skin)
link("Neck",(0,1.39,0),(0,1.53,0),.075,skin)
uv("Head",(0,1.66,-.005),(.205,.245,.175),skin,48,32)
for s in (-1,1):
 uv("Ear",(s*.202,1.65,-.005),(.045,.075,.035),skin)
 x=s*.082
 uv("Eye socket",(x,1.685,-.155),(.071,.047,.024),shade); uv("Eye",(x,1.686,-.174),(.063,.033,.018),eye)
 uv("Iris",(x,1.682,-.19),(.027,.029,.012),iris); uv("Pupil",(x,1.682,-.199),(.014,.022,.007),pupil)
 uv("Eye glint",(x-.009,1.696,-.205),(.008,.009,.004),eye,16,12)
 tube("Eyelash",[(x-.066,1.697,-.183),(x,1.724,-.185),(x+.066,1.697,-.183)],.006,hairdark)
 tube("Eyebrow",[(x-.055,1.75,-.166),(x,1.762,-.175),(x+.05,1.75,-.166)],.009,hairdark)
 uv("Cheek",(s*.12,1.61,-.143),(.052,.033,.018),highlight)
 for k in range(5): uv("Freckle",(s*(.09+.018*(k%3)),1.625-.018*(k//3),-.165),(.004,.004,.003),freckles,12,8)
uv("Nose bridge",(0,1.65,-.175),(.022,.045,.025),highlight); uv("Nose tip",(0,1.632,-.196),(.027,.018,.018),skin)
uv("Upper lip",(0,1.585,-.176),(.043,.012,.012),lip); uv("Lower lip",(0,1.572,-.177),(.039,.012,.012),lip)
# Dense voluminous curls, not a cap-only hairstyle.
uv("Hair cap",(0,1.82,.015),(.255,.205,.225),hair,48,32); uv("Hair back",(0,1.68,.125),(.235,.27,.16),hairdark,40,28)
for layer,(rx,rz,y0,count) in enumerate([(.19,.16,1.88,28),(.245,.19,1.80,34),(.235,.18,1.70,30)]):
 for i in range(count):
  t=2*pi*i/count+layer*.13; cx=rx*cos(t); cz=.015+rz*sin(t); y=y0+.025*sin(3*t+layer); pts=[]
  for q in range(9):
   u=q/8*2*pi; pts.append((cx+.035*cos(u)*cos(t),y+.034*sin(u)+.012*sin(2*u),cz+.035*cos(u)*sin(t)))
  tube("Ringlet curl",pts,.014 if i%4 else .018,copper if (i+layer)%5==0 else hair,True)
for i in range(7):
 x=-.17+i*.055; y=1.79+.018*sin(i*1.4)
 tube("Fringe curl",[(x,y,-.17),(x-.025,y-.045,-.205),(x+.012,y-.09,-.19),(x+.035,y-.12,-.15)],.018,copper if i%3==0 else hair)
# Arms and sleeves.
for s,k in [(-1,"L"),(1,"R")]:
 uv("Shoulder "+k,(s*.245,1.36,0),(.105,.12,.12),skin); link("Upper arm "+k,(s*.25,1.37,0),(s*.34,1.12,-.005),.073,skin)
 uv("Elbow "+k,(s*.34,1.12,-.005),(.074,.075,.075),skin); link("Forearm "+k,(s*.34,1.12,-.005),(s*.38,.91,-.02),.061,skin); uv("Hand "+k,(s*.38,.87,-.025),(.065,.075,.045),skin)
loft("Cropped striped sweater",[(1.12,.215,.145,-.004),(1.17,.225,.15,-.004),(1.28,.245,.158,-.004),(1.39,.272,.168,-.004),(1.45,.245,.15,-.004)],red,48)
for y in [1.17,1.205,1.245,1.285,1.325,1.365,1.405]:
 tube("Sweater stripe",[(-.22,y,-.11),(-.13,y,-.151),(0,y,-.166),(.13,y,-.151),(.22,y,-.11)],.008,stripe)
for s,k in [(-1,"L"),(1,"R")]:
 link("Red sleeve upper "+k,(s*.25,1.38,0),(s*.34,1.12,0),.094,red); link("Red sleeve lower "+k,(s*.34,1.12,0),(s*.38,.93,-.015),.078,red)
 uv("Sleeve cuff "+k,(s*.38,.93,-.015),(.078,.045,.078),red)
loft("White strapless bandeau",[(1.285,.235,.157,-.012),(1.31,.245,.165,-.012),(1.37,.245,.162,-.012),(1.405,.23,.15,-.012)],ivory,48)
# Black briefs, side straps and visible metal rings from the supplied outfit reference.
uv("Black front garment panel",(0,.79,-.157),(.155,.085,.018),black,40,24)
for s in (-1,1):
 tube("Brief side strap",[(s*.20,.83,-.08),(s*.26,.88,-.02),(s*.28,.91,.015)],.014,black)
 bpy.ops.mesh.primitive_torus_add(major_radius=.027,minor_radius=.006,major_segments=24,minor_segments=8,location=(s*.265,.88,-.025),rotation=(pi/2,0,0))
 bpy.context.object.name="Metal hip ring"; bpy.context.object.data.materials.append(silver)
# The mesh was authored with Y as vertical, while Blender's glTF exporter
# converts Blender Z-up to glTF Y-up. Rotate the entire assembled character
# as one hierarchy before export so the final GLB is upright in Godot.
bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0,0,0))
character_root = bpy.context.object
character_root.name = "Ruiva_Character_Root"
for obj in list(bpy.context.scene.objects):
 if obj == character_root:
  continue
 world_matrix = obj.matrix_world.copy()
 obj.parent = character_root
 obj.matrix_world = world_matrix
character_root.rotation_euler[0] = math.radians(90)
bpy.context.scene.unit_settings.system="METRIC"
bpy.ops.object.select_all(action="DESELECT")
character_root.select_set(True)
bpy.context.view_layer.objects.active = character_root
bpy.ops.export_scene.gltf(filepath=bpy.path.abspath("//ruiva_character.glb"),export_format="GLB",export_apply=True)
