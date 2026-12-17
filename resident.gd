extends Node3D
var arms = []
var legs = []
var body
var book
var gem
var time = 0.0

func build(h):
 body = h.group(self,0,0,0)
 var skin = "ffc495"
 var hair = "573234"
 h.box(body,0,0.88,0,0.54,0.56,0.4,"e45a39")
 h.box(body,0,1.13,0,0.61,0.14,0.48,"ff9353")
 h.box(body,0,0.85,0.21,0.27,0.19,0.03,"ffac56")
 h.box(body,0,1.5,0,0.7,0.65,0.61,skin)
 h.box(body,0,1.83,-0.04,0.82,0.28,0.8,hair)
 h.box(body,0,1.53,-0.24,0.8,0.53,0.34,hair)
 h.box(body,-0.19,1.69,0.33,0.34,0.18,0.11,hair)
 h.box(body,0,1.99,-0.08,0.78,0.16,0.71,"008a85")
 h.box(body,0,2.09,-0.08,0.61,0.09,0.57,"14b8a2")
 h.box(body,0,1.94,0.37,0.77,0.09,0.33,"20c7ad")
 for d in [-1,1]:
  h.box(body,d*0.15,1.48,0.314,0.078,0.124,0.04,"332336")
  h.box(body,d*0.25,1.38,0.312,0.11,0.055,0.04,"ef8566")
  h.box(body,d*0.36,1.49,0.04,0.103,0.19,0.14,skin)
  var arm = h.group(body,d*0.355,1.06,0)
  h.box(arm,0,-0.14,0,0.2,0.38,0.34,"ff773d")
  h.box(arm,0,-0.39,0,0.18,0.17,0.24,skin)
  arms.append(arm)
  var leg = h.group(body,d*0.14,0.61,0)
  h.box(leg,0,-0.21,0,0.235,0.5,0.32,"264361")
  h.box(leg,0,-0.52,0.045,0.25,0.18,0.46,"fff0c9")
  legs.append(leg)
 book = h.group(body,0,0.98,0.44)
 h.box(book,0,0,0,0.65,0.35,0.09,"3d806e")
 h.box(book,0,0.03,-0.04,0.59,0.32,0.07,"fff1c8")
 gem = h.box(h,0,2.6,0,0.26,0.26,0.26,"ffb521")
 gem.rotation.z = PI/4
 scale *= 0.89

func animate(s,h,delta):
 time += delta*s.speed
 var a = s.action()
 var p = Vector2(s.cell)
 var moving = not s.path.is_empty()
 var dir = s.face
 if moving:
  p = p.lerp(Vector2(s.path[0]),s.fraction)
  dir = s.path[0]-s.cell
 position = Vector3(p.x,0.015,p.y)
 rotation.y = atan2(dir.x,dir.y)
 body.rotation.x = 0
 body.position.y = sin(time*3)*0.025+0.026
 var swing = sin(time*13)*0.62 if moving else 0.0
 if moving: body.position.y += abs(swing)*0.15
 for j in 2:
  legs[j].rotation.x = swing*(1-j*2)
  arms[j].rotation.x = -legs[j].rotation.x
 book.visible = a==5
 if a>=0:
  var center = h.objects[s.target].position
  rotation.y = 0
  match a:
   0,18:
    position = center+Vector3(0,0.98,1.04)
    body.rotation.x = -PI/2
   1,11:
    position = center+Vector3(-0.49,0.1,1.4)
    rotation.y = PI
    for leg in legs: leg.rotation.x = -PI/2
    arms[1].rotation.x = -1.8+sin(time*5)*0.65
   2:
    position = center+Vector3(0,0.23,0.14)
    for arm in arms: arm.rotation.x = -2.4+sin(time*6)*0.4
   4:
    position = center+Vector3(0,0.18,-0.15)
    rotation.y = PI
    for leg in legs: leg.rotation.x = -PI/2
   5:
    book.rotation.x = -0.32+sin(time*2)*0.09
    for arm in arms: arm.rotation.x = -1.32
   6:
    if s.plot.role(s.target)==3:
     position = center+Vector3(0,0.11,0.28)
     rotation.y = 1.45
     for leg in legs: leg.rotation.x = -PI/2
    else: rotation.y = PI+0.14*sin(time*1.8)
    arms[0].rotation.x = -0.5+0.3*sin(time*2)
   7,8,9,10,12,13,14,15,16,17,19,20:
    var dir_to = center-position
    rotation.y = atan2(dir_to.x,dir_to.z)
    if a==15: rotation.y = 1.1+sin(time*4)*0.56
    if a in [8,12,13,16,17]: body.rotation.x = 0.18+sin(time*5)*0.08
    for j in 2: arms[j].rotation.x = -1.48+sin(time*(9 if a==8 else 5)+j)*0.34
   3:
    position = center+Vector3(0,0.11,0.28)
    for leg in legs: leg.rotation.x = -PI/2
  var turn = s.plot.state.pieces[s.target][3]*PI/2
  if a in [0,1,2,3,4,6,11,18] and not (a==6 and s.plot.role(s.target)!=3):
   position = center+(position-center).rotated(Vector3.UP,turn)
   rotation.y += turn
  if a in [3,6] and s.ITEMS[s.target][3]==3:
   rotation.y = h.objects[s.target].rotation.y if a==3 else rotation.y
   if s.plot.state.pieces[s.target][0] in [11,28]: position = center+Vector3(0,0.03,0)
 for j in h.drops.size():
  h.drops[j].visible = a==2
  h.drops[j].position.y = 2.2-fmod(time*3+j*0.37,1.92)
 gem.position = position+Vector3(0,(1.05 if a in [0,18] else 2.35)+0.1*sin(time*3),-0.9 if a in [0,18] else 0.0)
 gem.rotation.y = time*2
