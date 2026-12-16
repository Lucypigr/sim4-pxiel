extends Node3D

var mats = {}
var walls = []
var objects = {}
var drops = []
var cube = BoxMesh.new()
var rng = RandomNumberGenerator.new()

func group(parent,x,y,z):
 var n = Node3D.new()
 parent.add_child(n)
 n.position = Vector3(x,y,z)
 return n

func box(parent,x,y,z,w,h,d,color):
 var n = MeshInstance3D.new()
 n.mesh = cube
 if not mats.has(color):
  var m = StandardMaterial3D.new()
  m.albedo_color = Color(color)
  m.roughness = 0.95
  mats[color] = m
 n.material_override = mats[color]
 parent.add_child(n)
 n.position = Vector3(x,y,z)
 n.scale = Vector3(w,h,d)
 return n

func model(parent,file,x,y,z,factor):
 var n = load("res://art/"+file+".gltf").instantiate()
 parent.add_child(n)
 n.position = Vector3(x,y,z)
 n.scale = Vector3.ONE*factor
 for mesh in n.find_children("*","MeshInstance3D",true,false):
  for i in mesh.mesh.get_surface_count():
   var mat = mesh.mesh.surface_get_material(i)
   if mat: mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
 return n

func wall(x,z,vertical,outer):
 var n = group(self,x,0,z)
 if vertical: n.rotation.y = PI/2
 var w = 1.01
 box(n,0,1,0,w,2,0.18,"ffebcc" if z>5 or x<6 else "bce4dc")
 box(n,0,2.04,0,w,0.1,0.22,"955b47")
 box(n,0,0.1,0,w,0.2,0.22,"ad7051")
 if outer and ((vertical and int(z) in [2,8]) or (not vertical and int(x) in [2,9])):
  for side in [-1,1]:
   box(n,0,1.29,0.10*side,1.64,1.22,0.08,"965f46")
   box(n,0,1.29,0.15*side,1.48,1.07,0.07,"9ddbea")
   box(n,0,1.29,0.19*side,0.06,1.13,0.04,"ffefc9")
   box(n,0,1.32,0.19*side,1.56,0.06,0.04,"ffefc9")
   box(n,0,0.69,0.19*side,1.78,0.08,0.24,"e09556")
 walls.append([n,vertical,outer])

func cutaway(direction):
 for data in walls:
  var n = data[0]
  var axis = 0 if data[1] else 2
  var front = n.position.x == 12 or (n.position[axis]-5.5)*direction[axis]>0
  n.scale.y = (0.12 if front else 1.0) if data[2] else 0.22

func build(s):
 rng.seed = 73
 box(self,8,-0.38,5,17.55,0.58,11.55,"995f49")
 box(self,8,-0.15,5,17.45,0.15,11.45,"73964e")
 box(self,5.8,-0.095,5,12.75,0.14,11.2,"98624a")
 for x in 17:
  for z in 11:
   var tint = ["edb47b","f6c48b","eeb880"][rng.randi_range(0,2)]
   if x>=13:
    tint = "e2c596" if z==7 and x<16 else ["98c965","abd779","97c969"][rng.randi_range(0,2)]
   elif x>6:
    tint = (["9cd4ce","d1eee4"] if z<5 else ["fff1c9","eac799"])[(x+z)%2]
   if x<=6:
    for j in 2: box(self,x,-0.051,z-0.25+j*0.5,0.994,0.1,0.488,tint)
   else: box(self,x,-0.051,z,0.996,0.1,0.996,tint)
 for x in 13:
  wall(x,-0.5,false,true)
  wall(x,10.5,false,true)
 for z in 11:
  wall(-0.5,z,true,true)
  # The garden wall is placed on the reserved grid line below.
 for p in s.walls:
  wall(p.x,p.y,p.x in [6,12],p.x==12)
 for i in 12:
  box(self,16.48,0.39,i-0.5,0.15,0.78,0.17,"fff0cc")
 for h in [0.25,0.57]: box(self,16.47,h,5,0.11,0.1,11.1,"ffefcf")
 for i in 36:
  var x = rng.randf_range(13,16.3)
  var z = rng.randf_range(0,10)
  if abs(z-7)<0.55: continue
  box(self,x,0.09,z,0.04,0.18,0.04,"588648")
  box(self,x,0.2,z,0.13,0.1,0.13,["fff0b0","ff9981","fffcec"][i%3])
 model(self,"rug_rectangle_A",2.2,0,8.6,1.13)
 model(self,"rug_rectangle_A",2,0,2.85,0.7)
 box(self,10.2,0.012,2.51,1.94,0.028,1.05,"378e91")
 for j in [-1,1]: box(self,10.2+j*0.78,0.029,2.51,0.09,0.012,1.04,"f9f5cc")
 for i in s.ITEMS.size():
  var data = s.ITEMS[i]
  var r = data[1]
  var c = Vector2(r.position)+(Vector2(r.size)-Vector2.ONE)*0.5
  var n = group(self,c.x,0,c.y)
  objects[i] = n
  n.rotation_degrees.y = data[5]
  n.scale *= data[4]
  match data[0]:
   "tree":
    box(n,0,1,0,0.35,2,0.36,"91513b")
    for j in 9:
     var a = j*TAU/9
     box(n,cos(a)*0.61,1.85+0.25*sin(3*a),sin(a)*0.61,1,1,1,["689848","79b54d","92be55"][j%3])
    box(n,0,2.58,0,1.54,1.05,1.54,"a4ce5b")
    for j in 4: box(n,cos(j*1.57)*1.13,1.9,sin(j*1.57)*1.13,0.23,0.25,0.22,"ff8254")
   "tv":
    for x in [-0.67,0.67]: box(n,x,0.21,0,0.13,0.42,0.61,"723f32")
    box(n,0,0.44,0,1.93,0.27,0.81,"b57247")
    box(n,0,0.73,0,0.42,0.38,0.16,"253348")
    box(n,0,1.24,0,1.84,1.1,0.19,"29334a")
    box(n,0,1.26,0.11,1.64,0.86,0.03,"69bdd1")
    box(n,0,0.96,0.14,1.64,0.24,0.03,"488378")
    box(n,-0.44,1.44,0.14,0.28,0.28,0.03,"ffcc64")
    for j in 5: box(n,0.37+j*0.15-0.3,1.09,0.15,0.15,0.54-abs(j-2)*0.15,0.04,"537387")
   "toilet":
    box(n,0,0.32,0,0.51,0.64,0.77,"d1e3e3")
    box(n,0,0.75,-0.38,0.83,0.89,0.28,"fffaf3")
    box(n,0,0.64,0.09,0.81,0.16,0.78,"fffaf3")
    box(n,0,0.74,0.09,0.54,0.04,0.53,"88beba")
    box(n,0,1.21,-0.38,0.13,0.04,0.13,"72909b")
   "shower":
    box(n,0,0.09,0,1.85,0.18,1.85,"fffaf0")
    for j in 5: box(n,0,0.195,j*0.27-0.54,1.48,0.04,0.24,"c3e4e0")
    box(n,0,1.24,-0.79,0.09,2.3,0.09,"43788a")
    box(n,0,2.36,-0.45,0.1,0.09,0.75,"43788a")
    box(n,0,2.3,-0.12,0.52,0.1,0.52,"62adbb")
    for j in 11:
     drops.append(box(n,cos(j*2.4)*0.42,1,sin(j*2.4)*0.42,0.045,0.21,0.045,"6dddfb"))
   "fridge":
    model(n,"restaurant/fridge_A",0,0,-0.1,0.83)
   "washer","bin":
    if i==24:
     box(n,0,0.66,0,0.99,1.32,0.9,"fbf1db")
     box(n,0,1.12,0.46,0.9,0.21,0.04,"487280")
     for j in 3: box(n,0.31-j*0.16,1.12,0.5,0.09,0.08,0.04,"f7b94c")
     for j in 4: box(n,0,0.57,0.47,0.67,0.67,0.06,"60899b").rotation.z = j*PI/8
     box(n,0,0.57,0.51,0.49,0.49,0.05,"244162")
    else:
     box(n,0,0.5,0,0.78,1,0.78,"446964")
     box(n,0,1,0,0.92,0.13,0.92,"30464e")
     box(n,0,1.1,0,0.71,0.08,0.71,"58786b")
     box(n,0,0.48,0.4,0.4,0.31,0.04,"e1c27c")
   "sink","kitchen","basin","stove":
    if i!=13: n.rotation.y = PI
    var count = 1 if i==22 else 2
    for j in count:
     var x = j-(count-1)*0.5
     box(n,x,0.47,0,0.98,0.94,0.88,"42867b")
     box(n,x,0.48,0.45,0.88,0.77,0.06,"74b6a0")
     box(n,x,0.71,0.51,0.3,0.06,0.07,"ffce72")
    box(n,0,1,0,count,0.14,1,"fff0ce")
    if i==12:
     model(n,"restaurant/cuttingboard",0.22,1.07,0,0.78)
     model(n,"cactus_medium_A",-0.68,1.07,0,0.57)
    elif i==21:
     model(n,"restaurant/stove_multi_countertop",0,0.53,0,0.58)
    else:
     box(n,0,1.08,0,0.9,0.05,0.65,"7fa9ac")
     box(n,0,1.26,-0.35,0.1,0.41,0.1,"425865")
     box(n,0,1.46,-0.23,0.1,0.1,0.35,"425865")
     if i==13: box(n,0,1.82,-0.41,1.25,1.1,0.07,"88cdd9")
   "bench":
    for x in [-0.7,0.7]: box(n,x,0.3,0,0.13,0.6,0.7,"695045")
    for j in 3: box(n,0,0.61,j*0.29-0.3,2,0.12,0.25,"d59054")
    box(n,0,0.99,-0.39,2,0.48,0.12,"df9c5c")
   _:
    model(n,data[0],0,0,0,1)
    if i==9: model(n,"book_set",0,0.43,0,0.5)
    if i==1:
     box(n,-0.52,0.54,1.53,0.8,0.12,0.7,"995c3f")
     for side in [-0.29,0.29]: box(n,-0.52+side,0.26,1.53,0.1,0.52,0.58,"734e3c")

# Static props share one draw per material. Keep rotating cutaway walls,
# water and the subsequently created character independently animated.
func batch_static():
 var batches = {}
 var fixed = objects.values()
 fixed.append(self)
 for node in fixed:
  for part in node.get_children():
   if not part is MeshInstance3D or part.mesh!=cube or part in drops: continue
   var material = part.material_override
   if not batches.has(material): batches[material] = []
   batches[material].append(part.global_transform)
   part.queue_free()
 for material in batches:
  var mesh = MultiMesh.new()
  mesh.transform_format = MultiMesh.TRANSFORM_3D
  mesh.mesh = cube
  mesh.instance_count = batches[material].size()
  for i in mesh.instance_count:
   mesh.set_instance_transform(i,batches[material][i])
  var batch = MultiMeshInstance3D.new()
  batch.multimesh = mesh
  batch.material_override = material
  add_child(batch)
