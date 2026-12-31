## Exercise real player inputs. No player saves are changed by this test.
extends SceneTree
var g
var failures=0
var moves=0

func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		push_error("Pass -- --test to use an in-memory profile.")
		quit(1)
	else: call_deferred("run")

func check(ok:bool,message:String):
	if not ok:
		failures+=1
		push_error(message)

func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	g._input(e)

func pad(button):
	var e=InputEventJoypadButton.new()
	e.pressed=true
	e.button_index=button
	g._input(e)

func settle():
	for i in 70:
		if g.trail.is_empty() and g.win_timer<=0: return
		g._process(.05)
	check(false,"Slide did not settle")

func play_route():
	var answer=g.ice.route_from(g.state)
	for k in answer:
		if g.drift_mode() and int(k)>=4:
			key(KEY_SPACE)
			check(g.aiming,"Unroll unavailable "+str(g.number))
			key([KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_UP][int(k)-4])
		else: key([KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_UP,KEY_SPACE][int(k)])
		moves+=1
		settle()
	check(g.page=="complete" and g.inputs.length()==g.ice.par,"Receipt "+str(g.number))

func test_wings():
	var coast=[g.book.best.duplicate(),g.book.route,g.book.path,g.book.daily.duplicate()]
	g.go("menu",6)
	key(KEY_ENTER)
	check(g.page=="brief","New flight briefing")
	key(KEY_ENTER)
	key(KEY_SPACE)
	check(g.inputs.is_empty() and g.notice!="","Prevent empty flight")
	key(KEY_RIGHT)
	settle()
	key(KEY_H)
	check(g.hint==4,"Flight hint")
	var before=g.state
	pad(JOY_BUTTON_A)
	g._process(.045)
	check(g.sending(),"Flight animation")
	key(KEY_Z)
	check(g.state==before and g.trail.is_empty() and g.inputs=="0","Undo in midair")
	pad(JOY_BUTTON_A)
	settle()
	var landed=g.state
	check(g.ice.bridge(landed.z)!=0 and g.book.wing_path=="04","Save a bridge")
	key(KEY_ESCAPE)
	g.choose(5)
	check(g.page=="how","Flight school")
	key(KEY_ESCAPE)
	g.choose(4)
	key(KEY_ENTER)
	check(g.page=="play" and g.ice.bridge(g.state.z)!=0 and g.inputs=="04","Resume bridge")
	pad(JOY_BUTTON_X)
	pad(JOY_BUTTON_X)
	check(g.state==g.ice.start and g.inputs.is_empty(),"Undo after resuming")
	key(KEY_ESCAPE)
	g.choose(3)
	key(KEY_E)
	key(KEY_ENTER)
	check(g.page=="flights" and g.chapter==1,"Locked flight")
	key(KEY_Q)
	key(KEY_ENTER)
	for n in 104:
		if n==32:
			check(g.page=="menu" and g.book.wing_gold()==32,"Paper Wings finale")
			key(KEY_DOWN)
			key(KEY_ENTER)
			check(g.page=="brief" and g.night_shift(),"Night Shift intro")
			key(KEY_ENTER)
			key(KEY_RIGHT)
			settle()
			key(KEY_H)
			check(g.hint==4,"Spark hint")
			key(KEY_SPACE)
			settle()
			check(g.state.y & g.ice.goals !=0,"Spark applied")
			key(KEY_ESCAPE)
			g.choose(4)
			key(KEY_ENTER)
			check(g.inputs=="04" and g.night_shift() and g.state.y==g.ice.all_mail,"Resume lantern")
			key(KEY_Z)
			check(g.state.y & g.ice.goals ==0,"Undo lantern")
			key(KEY_Z)
			key(KEY_ESCAPE)
			g.choose(3)
			key(KEY_Q)
			key(KEY_ENTER)
			check(g.page=="flights" and g.chapter==5,"Night chapter lock")
			key(KEY_E)
			key(KEY_ENTER)
		if n==48:
			check(g.page=="menu" and g.book.wing_gold(32)==16,"Night finale")
			key(KEY_DOWN)
			key(KEY_ENTER)
			check(g.page=="brief" and g.drift_mode(),"Stamp Drift intro")
			key(KEY_ENTER)
			key(KEY_SPACE)
			check(not g.aiming and g.inputs=="","Empty roll")
			key(KEY_RIGHT)
			key(KEY_SPACE)
			key(KEY_RIGHT)
			settle()
			check(g.inputs=="04" and g.ice.roll(g.state)==0,"Early unroll")
			key(KEY_R)
			key(KEY_RIGHT)
			settle()
			check(g.ice.roll(g.state)==1,"Collected stamp")
			key(KEY_H)
			check(g.hint==4,"Unroll hint")
			pad(JOY_BUTTON_A)
			pad(JOY_BUTTON_B)
			check(g.page=="play" and not g.aiming and g.inputs=="0","Cancel aim")
			pad(JOY_BUTTON_A)
			pad(JOY_BUTTON_DPAD_RIGHT)
			g._process(.045)
			key(KEY_Z)
			check(g.ice.roll(g.state)==1 and g.inputs=="0","Undo printing")
			g.choose(20)
			settle()
			key(KEY_ESCAPE)
			g.choose(4)
			key(KEY_ENTER)
			check(g.drift_mode() and g.inputs=="04" and g.ice.roll(g.state)==0,"Resume strip")
			key(KEY_Z)
			key(KEY_Z)
			key(KEY_ESCAPE)
			g.choose(3)
			key(KEY_Q)
			key(KEY_ENTER)
			check(g.page=="flights" and g.chapter==7,"Copper Keys lock")
			key(KEY_E)
			key(KEY_ENTER)
		if n==64:
			check(g.page=="menu" and g.book.wing_gold(48)==16,"Stamp finale")
			key(KEY_DOWN)
			key(KEY_ENTER)
			check(g.page=="brief" and g.carbon(),"Carbon intro")
			key(KEY_ENTER)
			key(KEY_RIGHT)
			key(KEY_SPACE)
			key(KEY_RIGHT)
			settle()
			check(g.inputs=="04" and g.ice.roll(g.state)==0 and g.ice.count(g.state.z)==2,"Both prints cost one stamp")
			key(KEY_ESCAPE)
			g.choose(4)
			key(KEY_ENTER)
			check(g.carbon() and g.inputs=="04" and g.ice.count(g.state.z)==2,"Resume two prints")
			key(KEY_Z)
			check(g.ice.roll(g.state)==1 and not g.state.z,"Undo restored both pads")
			key(KEY_Z)
			key(KEY_ESCAPE)
			g.choose(3)
			key(KEY_Q)
			key(KEY_ENTER)
			check(g.page=="flights" and g.chapter==9,"Orchid Sound lock")
			key(KEY_E)
			key(KEY_ENTER)
		if n==80:
			check(g.page=="menu" and g.book.wing_gold(64)==16,"Copy finale")
			key(KEY_DOWN)
			key(KEY_ENTER)
			check(g.page=="brief" and g.swing_mode(),"Swing intro")
			key(KEY_ENTER)
			key(KEY_SPACE)
			check(g.notice!="" and g.inputs.is_empty(),"Blocked swing")
			key(KEY_RIGHT)
			settle()
			key(KEY_H)
			check(g.hint==4 and g.ice.landing(g.state)==11,"Quarter turn hint")
			var origin=g.state
			pad(JOY_BUTTON_A)
			g._process(.06)
			check(g.sending() and g.swing_courier()!=g.center(origin.x),"Swing motion")
			pad(JOY_BUTTON_X)
			check(not g.trail and g.state==origin,"Undo airborne")
			g.choose(5)
			settle()
			key(KEY_ESCAPE)
			g.choose(4)
			key(KEY_ENTER)
			check(g.swing_mode() and g.inputs=="04" and g.ice.pivot(g.state)==origin.x,"Resume swing")
			key(KEY_R)
			key(KEY_ESCAPE)
			g.choose(3)
			key(KEY_Q)
			key(KEY_ENTER)
			check(g.page=="flights" and g.chapter==12,"Sealing Cove locked")
			key(KEY_E)
			key(KEY_ENTER)
		if n%8==0:
			check(g.page=="brief","Briefing "+str(n))
			key(KEY_ENTER)
		if n==67:
			key(KEY_RIGHT)
			key(KEY_SPACE)
			key(KEY_RIGHT)
			settle()
			key(KEY_RIGHT)
			settle()
			var half=g.state
			check(g.ice.count(half.z)==1 and g.ice.roll(half)==0,"Waiting for second impression")
			key(KEY_ESCAPE)
			g.choose(4)
			key(KEY_ENTER)
			check(g.state==half and g.inputs=="040","Resume spent pad")
			key(KEY_R)
		check(g.page=="play" and g.wing_mode and g.number==n,"Flight "+str(n))
		play_route()
		var end=[g.inputs,g.state,g.book.wing_route,g.book.wing_path,g.book.night_route,g.book.night_path,g.book.drift_route,g.book.drift_path,g.book.copy_route,g.book.copy_path,g.book.swing_route,g.book.swing_path,g.book.wing_best.duplicate()]
		key(KEY_UP)
		key(KEY_ENTER)
		check(g.page=="replay" and g.state==g.ice.start,"Open replay")
		var saw_delivery=false
		for frame in 800:
			g._process(.05)
			if g.page!="replay": break
			if g.ice.won(g.state): saw_delivery=true
		check(saw_delivery and g.page=="complete","Replay finished on "+str(n))
		check(end==[g.inputs,g.state,g.book.wing_route,g.book.wing_path,g.book.night_route,g.book.night_path,g.book.drift_route,g.book.drift_path,g.book.copy_route,g.book.copy_path,g.book.swing_route,g.book.swing_path,g.book.wing_best],"Replay changed progress")
		if n==0:
			g.choose(3)
			for frame in 13: g._process(.05)
			key(KEY_ESCAPE)
			check(g.page=="complete" and g.state==end[1] and g.trail.is_empty(),"Stop a replay")
		key(KEY_ENTER)
		if (n+1)%8==0:
			check(g.page=="airletter","Reply after flight "+str(n))
			key(KEY_ENTER)
	check(g.page=="menu" and g.book.wing_gold()==32 and g.book.wing_gold(32)==16 and g.book.wing_gold(48)==16 and g.book.wing_gold(64)==16 and g.book.wing_gold(80)==24,"Final delivery")
	for region in 13:
		g.chapter=region
		g.go("flights",8)
		key(KEY_RIGHT)
		key(KEY_ENTER)
		check(g.page=="reread","Reopen letter "+str(region))
		key(KEY_ESCAPE)
		check(g.page=="flights" and g.cursor==11 and g.chapter==region,"Reply changed chapter")
	key(KEY_ESCAPE)
	check(coast==[g.book.best,g.book.route,g.book.path,g.book.daily],"Coast records changed")

func run():
	g=load("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	check(g.book.read_only,"Wrong profile")
	g.book.prefs[0]=0
	g.book.prefs[1]=0
	g.configure()
	key(KEY_DOWN) # Night Shift
	key(KEY_DOWN) # Stamp Drift
	key(KEY_DOWN) # Carbon Copy
	key(KEY_DOWN) # Spool Swing
	key(KEY_DOWN) # Coast Route
	key(KEY_ENTER)
	check(g.page=="play","Startup")
	key(KEY_H)
	check(g.hint==0,"Hint")
	key(KEY_LEFT)
	check(g.inputs.is_empty(),"Blocked slide")
	pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_DPAD_UP)
	settle()
	check(g.inputs=="03" and g.state.y==g.ice.all_mail,"Buffered slide")
	pad(JOY_BUTTON_X)
	check(g.inputs=="0" and g.count_mail()==1,"Undo")
	key(KEY_ESCAPE)
	check(g.page=="pause","Pause")
	g.choose(4)
	key(KEY_ENTER)
	check(g.inputs=="0" and g.count_mail()==1,"Resume mid-route")
	key(KEY_R)
	var e=InputEventMouseButton.new()
	e.position=g.center(g.state.x)+Vector2(78,0)
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._input(e)
	settle()
	check(g.inputs=="0","Mouse navigation")
	key(KEY_Z)
	for n in 40:
		check(g.page=="play" and g.number==n, "Advance "+str(n))
		play_route()
		key(KEY_ENTER)
		if (n+1)%10==0:
			check(g.page=="postcard","Letter after route "+str(n))
			key(KEY_ENTER)
	check(g.page=="menu" and g.book.gold()==40 and g.book.unlocked_coats()==4,"Campaign finale")
	g.choose(2)
	play_route()
	check(g.book.daily.has(g.day),"Daily results")
	key(KEY_ENTER)
	g.choose(1)
	key(KEY_Q)
	key(KEY_E)
	check(g.page=="map","Map navigation")
	key(KEY_ESCAPE)
	g.choose(3)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	check(g.book.prefs[1]==1,"Options")
	key(KEY_ESCAPE)
	check(g.page=="menu","Back from settings")
	test_wings()
	print("Six campaigns and daily played in ",moves," moves. Failures: ",failures)
	g.sound.quiet()
	await create_timer(.15).timeout
	quit(1 if failures>0 else 0)
