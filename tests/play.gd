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
		key([KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_UP][int(k)])
		moves+=1
		settle()
	check(g.page=="complete" and g.inputs.length()==g.ice.par,"Receipt "+str(g.number))

func run():
	g=load("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	check(g.book.read_only,"Wrong profile")
	g.book.prefs[0]=0
	g.book.prefs[1]=0
	g.configure()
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
	print("Campaign and daily played in ",moves," moves. Failures: ",failures)
	g.sound.quiet()
	await create_timer(.15).timeout
	quit(1 if failures>0 else 0)
