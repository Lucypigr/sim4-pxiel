extends SceneTree
# Pass hunger, energy, hygiene, bladder, fun and game days after --.
func _init():
 var args = OS.get_cmdline_user_args()
 var sim = preload("res://life.gd").new()
 var days = 7
 if not args.is_empty():
  if args.size()!=6:
   print("Expected five starting values and day count")
   quit(1)
   return
  for i in 5: sim.needs[i] = clampf(float(args[i]),0,100)
  days = clampi(int(args[5]),1,30)
 sim.set_auto(true)
 for day in days:
  sim.tick(480)
  print("Day ",day+1," ",sim.needs.map(func(n): return roundi(n))," ",sim.uses)
 quit()
