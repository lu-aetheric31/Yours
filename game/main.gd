extends "res://game/view.gd"

const Sound = preload("res://game/sound.gd")
const Book = preload("res://game/logbook.gd")
const AIM_ROLL=8
var buffer=-1
var old_best=0
var stick=-1
var return_to="menu"
var session_test=false
var save_delay=0.0
var win_timer=0.0
var exiting=false
var replay_moves=""
var replay_wait=0.0
var replay_final=Vector3i.ZERO

func _ready():
	get_tree().auto_accept_quit=false
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	load_ink()
	session_test=OS.get_cmdline_user_args().has("--test")
	book=Book.new(session_test)
	sound=Sound.new()
	add_child(sound)
	get_window().min_size=Vector2i(640,360)
	configure()
	go("menu",6)
	if session_test and OS.get_cmdline_user_args().has("--check-delivery"):
		check_delivery()

# Also works in an exported build, where external test scripts are unavailable.
func check_delivery():
	await get_tree().create_timer(.35).timeout
	for mode in [6,7,8,9,10,11,13]:
		choose(mode)
		choose(0)
		for dir in ([0,4,0,3] if mode==11 else [0,4,0]):
			direction(dir)
			while not trail.is_empty(): await get_tree().process_frame
		while win_timer>0: await get_tree().process_frame
		if page!="complete" or (book.winter_page() if mode==13 else book.wing_gold(chart_start()))!=1:
			push_error("Delivery check failed")
			get_tree().quit(1)
			return
		await get_tree().create_timer(.3).timeout
		choose(2)
		escape()
	print("Floe Post delivery check passed for Paper Wings, Night Shift, Stamp Drift, Carbon Copy, Spool Swing, Pocket Coast and The Last Winter Post")
	choose(5)

func configure():
	dress(book.prefs[4])
	sound.mix_levels(book.prefs[0],book.prefs[1])
	if not session_test:
		var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		if full!=bool(book.prefs[2]):
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if book.prefs[2] else DisplayServer.WINDOW_MODE_WINDOWED)

func go(screen,selection=0):
	aiming=false
	page=screen
	if screen=="menu": episode=-1
	cursor=selection
	hits.clear()
	buffer=-1
	page_age=0
	if page!="play": notice=""
	queue_redraw()

func flight_page(step):
	var first=chart_start()/8
	chapter=first+posmod(chapter-first+step,chart_pages())

func open_wings(idx:int, resume=false):
	var start=Wings.chapter_start(idx)
	var continuing=book.chart_route(start)==idx and book.chart_path(start)
	if idx%8==0 and not book.wing_best[idx] and not (resume and continuing):
		chapter=idx/8
		number=idx
		wing_mode=true
		go("brief")
	else: level(idx,resume,true)

func open_story(which):
	episode=clampi(which,0,book.winter_page())
	chapter=Winter.SCENES[episode][0]
	var reply=Winter.SCENES[episode][4]
	go("winter",maxi(0,book.replies[reply]) if reply>=0 else 0)

func choose_story(id):
	if id==2: go("menu",13)
	elif id==3: open_story(episode-1)
	elif id==4: open_story(episode+1)
	elif id>=50: open_story(id-50)
	elif episode==Winter.ROUTES.size(): go("menu",13)
	else:
		var reply=Winter.SCENES[episode][4]
		if reply>=0:
			book.replies[reply]=id
			save()
		level(chapter*8,true,true,episode)

func level(idx:int, resume=false, wings=false, story=-1):
	episode=story
	wing_mode=wings
	daily=idx<0
	if wings:
		chapter=idx/8
		if episode>=0: ice=Wings.new(idx,true,true,true,Winter.ROUTES[episode])
		elif pocket_mode(): ice=Pocket.new(idx)
		elif swing_mode(): ice=Swing.new(idx)
		elif drift_mode(): ice=Stamps.new(idx)
		else: ice=Wings.new(idx)
	elif daily:
		day=Time.get_date_string_from_system()
		var serial=int(Time.get_unix_time_from_datetime_string(day+"T00:00:00")/86400)
		idx=40+posmod(serial*17,60)
		ice=Ice.new(idx,posmod(serial/60,4))
		chapter=posmod(serial,4)
	else:
		chapter=idx/10
		ice=Ice.new(idx)
	number=idx
	old_best=book.winter_best[episode] if episode>=0 else book.wing_best[idx] if wings else (int(book.daily.get(day,0)) if daily else book.best[idx])
	new_coat=false
	state=ice.start
	inputs=""
	past.clear()
	trail.clear()
	particles.clear()
	letters_in_flight.clear()
	resting=0
	landing_time=0
	notice=""
	win_timer=0
	facing=false
	hint=-1
	bump=0
	var route=book.chart_route(chart_start()) if wings else book.route
	if resume and not daily and (episode>=0 or route==idx):
		var saved=book.winter_paths[episode] if episode>=0 else book.chart_path(chart_start()) if wings else book.path
		for ch in saved:
			if ch not in ("01234567" if drift_mode() else ("01234" if wings else "0123")): break
			var next=ice.slide(state,int(ch))
			if state==next or ice.won(next): break
			past.append(state)
			state=next
			inputs+=ch
	remember()
	go("play")

func remember():
	if daily: return
	if episode>=0: book.winter_paths[episode]=inputs
	elif wing_mode:
		book.record_chart(number,inputs)
	else:
		book.route=number
		book.path=inputs
	save_delay=.24

func save():
	save_delay=0
	book.save()

func _notification(what):
	if not is_node_ready() or not book: return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		leave()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		if not session_test and page=="replay": end_replay()
		if not session_test and page=="play" and win_timer==0: go("pause")
		if save_delay>0: save()

func leave():
	if exiting: return
	exiting=true
	save()
	sound.quiet()
	# Give the audio thread time to release active stream playbacks.
	await get_tree().create_timer(.1).timeout
	get_tree().quit()

func note(msg):
	notice=msg
	note_time=4.5

func toggle_roll():
	if win_timer>0: return
	if not trail.is_empty():
		buffer=-1 if buffer==AIM_ROLL else AIM_ROLL
		return
	if not aiming and not ice.can_print(state):
		note("Skate off a stamp to collect it." if not ice.roll(state) else "Move next to open water to unroll.")
		sound.play("deny")
		return
	aiming=not aiming
	notice=""
	sound.play("tick")

func send_or_aim():
	if drift_mode(): toggle_roll()
	elif wing_mode: push(4)

func push(d):
	if win_timer>0: return
	if not trail.is_empty():
		buffer=d
		return
	notice=""
	var after=ice.slide(state,d,trail)
	if after==state:
		if drift_mode() and d>=4: note("Choose a highlighted direction or cancel.")
		elif d==4: note(ice.reason(state))
		trail.clear()
		bump=.12
		sound.play("deny")
		return
	hint=-1
	aiming=false
	if d in [0,2]: facing=d==2
	heading=d
	inputs+=str(d)
	if page!="replay":
		past.append(state)
		remember()
	step_time=0
	if pocket_mode() and d==4:
		sound.play("zip")
	elif swing_mode() and d==4:
		sound.play("swing",1.12-.06*ice.radius(state))
		burst(center(state.x),SUN,7)
	elif drift_mode() and d>=4:
		sound.play("fold")
	elif d==4:
		sound.play("fold")
		for p in ice.perches: burst(center(p),SUN,8)
	else:
		sound.play("slide",randf_range(.93,1.06))

func backstep():
	if aiming:
		toggle_roll()
		return
	if win_timer>0: return
	if past.is_empty():
		sound.play("deny")
		return
	state=past.pop_back()
	inputs=inputs.left(inputs.length()-1)
	trail.clear()
	particles.clear()
	letters_in_flight.clear()
	resting=0
	landing_time=0
	notice=""
	buffer=-1
	hint=-1
	bump=0
	remember()
	sound.play("undo")

func suggest():
	if not trail.is_empty() or win_timer>0: return
	var answer=ice.route_from(state)
	if answer=="":
		note("No path left. Undo a move or restart.")
		sound.play("deny")
	else:
		hint=int(answer[0])
		var tip=["Slide right","Slide down","Slide left","Slide up","Send the bird"][mini(hint,4)]
		if pocket_mode() and hint==4: tip="Swap your row with the bag"
		elif swing_mode() and hint==4: tip="Swing around the spool"
		elif drift_mode():
			if hint>=4:
				tip=("Unroll " if aiming else ("A then " if pad else "Space then "))+["right","down","left","up"][hint-4]
			else: aiming=false
		note(tip+". "+str(answer.length())+(" moves to finish." if answer.length()>1 else " move to finish!"))
		sound.play("tick")

func finish():
	previous_stage=-1 if daily or episode>=0 else World.info(book,region_id()).stage
	var before=book.unlocked_coats()
	var steps=inputs.length()
	var best=mini(steps,old_best) if old_best>0 else steps
	if episode>=0:
		book.winter_best[episode]=best
		book.winter_paths[episode]=""
	elif wing_mode:
		book.wing_best[number]=best
		var last=Wings.last_chart(chart_start())
		var next=book.wing_unlocked(chart_start()) if not book.wing_best[last] else mini(last,number+1)
		book.record_chart(next,"")
	elif daily:
		book.daily[day]=best
	else:
		book.best[number]=best
		book.route=book.unlocked() if not book.best[39] else mini(number+1,39)
		book.path=""
	new_coat=book.unlocked_coats()>before
	save()
	win_timer=.58
	buffer=-1
	sound.play("stamp")
	burst(center(state.x),GOLD,24,1.8)

# Play back this delivery using the very same moves and flight timing.
# Leave records, unlocks and the next saved route untouched.
func watch():
	replay_moves=inputs
	replay_final=state
	replay_wait=.55
	inputs=""
	state=ice.start
	facing=false
	particles.clear()
	letters_in_flight.clear()
	resting=0
	landing_time=0
	go("replay")

func end_replay():
	inputs=replay_moves
	state=replay_final
	trail.clear()
	particles.clear()
	letters_in_flight.clear()
	resting=0
	landing_time=0
	go("complete")

func advance_replay(delta):
	replay_wait-=delta
	if replay_wait>0: return
	if inputs.length()==replay_moves.length():
		end_replay()
		return
	push(int(replay_moves[inputs.length()]))

func _process(delta):
	if exiting: return
	delta=minf(delta,.08)
	clock+=delta
	page_age+=delta
	greeting=maxf(0,greeting-delta)
	if page in ["play","replay"]:
		resting=resting+delta if not trail else 0.0
		landing_time=maxf(0,landing_time-delta)
		for j in range(letters_in_flight.size()-1,-1,-1):
			letters_in_flight[j][1]+=delta
			if letters_in_flight[j][1]>=.42: letters_in_flight.remove_at(j)
	if save_delay>0:
		save_delay-=delta
		if save_delay<=0: save()
	if page in ["play","replay"]:
		note_time-=delta
		if note_time<=0: notice=""
		bump=maxf(0,bump-delta)
		if win_timer>0:
			win_timer-=delta
			if win_timer<=0:
				win_timer=0
				go("complete")
		elif not trail.is_empty():
			step_time+=delta
			while not trail.is_empty() and step_time>=duration():
				step_time-=duration()
				arrive()
		elif page=="replay": advance_replay(delta)
	update_particles(delta)
	queue_redraw()

func arrive():
	var old=state
	state=trail.pop_front()
	if not book.prefs[3] and state.y!=old.y:
		for bit in ice.letters.values():
			if state.y & bit and not old.y & bit:
				letters_in_flight.append([center(state.x),0.0])
	if trail.is_empty(): landing_time=.14
	if pocket_mode() and heading==4:
		burst(center(state.x),FOAM,9)
		sound.play("pickup" if old.y!=state.y else "land")
	elif swing_mode() and heading==4:
		var wax=ice.seals.get(old.x,0) & ~old.y
		burst(center(old.x),GOLD if wax else CYAN,12)
		burst(center(state.x),SNOW,9)
		sound.play("stamp" if wax else "land")
		if ice.letters.get(state.x,0) & ~old.y: sound.play("pickup")
	elif drift_mode() and heading>=4:
		var cell=ice.print_origin(old,state,heading-4)
		if ice.partners.has(cell):
			burst(center(ice.partners[cell]),CYAN,16)
			sound.play("print")
		var fixed=ice.cells[cell]=="A"
		burst(center(cell),GOLD if fixed else FOAM,12)
		sound.play("chime" if fixed else "stamp",1.1)
	elif drift_mode() and old.z!=state.z:
		burst(center(old.x),GOLD,7)
		if ice.roll(old)==ice.roll(state):
			burst(center(ice.partners[old.x]),SUN,8)
			sound.play("tick",.8)
		else: sound.play("peel",.9+.12*ice.roll(state))
	elif wing_mode and heading==4:
		for i in ice.bells:
			if (old.y ^ state.y) & ice.bells[i]: burst(center(i),GOLD,14)
		sound.play("chime" if old.y!=state.y else "land")
		for pos in ice.lanterns:
			if (old.y ^ state.y) & ice.lanterns[pos]: burst(center(pos),SUN,18)
		for path in ice.flight(old.z,old.y).paths: burst(center(path.back()),FOAM,7)
	elif old.y!=state.y:
		burst(center(state.x),GOLD,10)
		sound.play("pickup",.94+count_mail()*.08)
	if not wing_mode and old.z!=state.z:
		sound.play("break")
		burst(center(old.x),CYAN,9)
	if ice.cells[state.x]=="O":
		sound.play("warp")
		burst(center(state.x),Color("ffc0ff"),10)
	if trail.is_empty():
		if page=="replay":
			if ice.won(state):
				replay_wait=1.0
				burst(center(state.x),GOLD,20)
				sound.play("stamp")
			else:
				replay_wait=.88 if int(replay_moves[inputs.length()])>=4 else .38
			return
		if ice.won(state):
			finish()
			return
		if ice.route_from(state)=="":
			note("No path left. Undo a move or restart.")
			note_time=INF
		elif pocket_mode():
			if ice.at_post(state): note("Collect the other letters first.")
		elif wing_mode and state.x==ice.post:
			if swing_mode(): note("Launch from every wax seal and pick up the mail." if ice.seals else "Pick up the letters first.")
			elif drift_mode(): note("Cover every brass post and collect the mail." if ice.pins else "Pick up the letters first.")
			elif night_shift() and ice.bells: note("Light the lamps, ring the bell and collect the mail.")
			elif night_shift(): note("Light every lantern and collect the mail.")
			else: note("Ring every bell and collect the mail." if ice.bells else "Collect the mail before delivering.")
		elif state.x==ice.post: note("Pick up every letter before delivering.")
		if heading<4:
			sound.play("land")
			burst(center(state.x)+Vector2(0,9),SNOW,6)
		if buffer>=0:
			var d=buffer
			buffer=-1
			if d==AIM_ROLL: toggle_roll()
			else: push(d)

func open_world():
	if episode>=0: return
	if page not in ["menu","pause","complete"]: return
	map_return=page
	map_cursor=cursor if cursor<40 else 0
	if page!="menu" and not daily: island=region_id()
	elif page=="menu" and cursor in range(6,12): island=book.chart_route(CAMPAIGN_STARTS[cursor-6])/8
	elif page=="menu" and cursor in [0,1]: island=16+book.route/10
	history_step=0
	go("world",island)

func choose_island(id):
	if id==23:
		go(map_return,map_cursor)
		return
	if id<20 and island!=id:
		island=id
		cursor=id
		history_step=0
		return
	var r=World.info(book,island)
	if id==22:
		history_step=(history_step+1)%(r.stage+1)
		return
	if r.locked and id!=21:
		sound.play("deny")
		return
	wing_mode=island<16
	chapter=island if wing_mode else island-16
	if id==21 or r.stage==3:
		go("flights" if wing_mode else "map",0 if r.locked or r.stage==3 else r.target-r.first)
	elif wing_mode: open_wings(r.target,true)
	else: level(r.target,true)

func choose(id):
	if page=="play" and win_timer>0: return
	sound.play("tick")
	if id==40 and page in ["pause","complete"]:
		open_world()
		return
	match page:
		"winter": choose_story(id)
		"world": choose_island(id)
		"menu":
			match id:
				0: level(book.route,true)
				1:
					chapter=book.route/10
					go("map",book.route%10)
				2: level(-1)
				3:
					return_to="menu"
					go("settings")
				4: go("guide")
				5: leave()
				6: open_wings(book.wing_route,true)
				7: open_wings(book.night_route,true)
				8: open_wings(book.drift_route,true)
				9: open_wings(book.copy_route,true)
				10: open_wings(book.swing_route,true)
				11: open_wings(book.pocket_route,true)
				12: open_world()
				13: open_story(book.winter_page())
		"brief":
			if id==1: go("flights",number%8)
			else: level(number,false,true)
		"flights":
			if id==8: go("menu",chart_menu())
			elif id in [9,10]:
				flight_page(1 if id==10 else -1)
				cursor=0
			elif id==11:
				if book.wing_best[chapter*8+7]: go("reread")
			elif chapter*8+id<=book.wing_unlocked(chart_start()):
				var idx=chapter*8+id
				open_wings(idx,idx==book.chart_route(chart_start()))
			else: sound.play("deny")
		"how":
			go("pause",5)
		"replay": end_replay()
		"reread": go("flights",11)
		"airletter":
			if number==Wings.last_chart(chart_start()): go("menu",chart_menu())
			else: open_wings(number+1)
		"play":
			match id:
				0: backstep()
				1: level(-1 if daily else number,false,wing_mode,episode)
				2: suggest()
				3: go("pause")
				4: escape()
				5,6: send_or_aim()
				20,21,22,23: if drift_mode() and trail.is_empty(): push(id-16)
		"map":
			if id==10: go("menu",1)
			elif id==11 or id==12:
				chapter=posmod(chapter+(1 if id==12 else -1),4)
				cursor=0
			elif id==13:
				if book.best[chapter*10+9]: go("letter")
			elif id+chapter*10<=book.unlocked():
				level(id+chapter*10,id+chapter*10==book.route)
			else:
				sound.play("deny")
		"settings":
			if id==5: go(return_to,3 if return_to=="menu" else 2)
			else: adjust(id,1)
		"pause":
			match id:
				0: go("play")
				1: level(-1 if daily else number,false,wing_mode,episode)
				2:
					return_to="pause"
					go("settings")
				3:
					if episode>=0: open_story(episode)
					elif wing_mode:
						chapter=number/8
						go("flights",number%8)
					else:
						chapter=book.route/10
						go("map",book.route%10)
				4: go("menu",13 if episode>=0 else chart_menu() if wing_mode else 0)
				5: if wing_mode: go("how")
		"guide":
			if id==0: go("credits")
			else: go("menu",4)
		"credits": go("guide")
		"complete":
			if id==1: level(-1 if daily else number,false,wing_mode,episode)
			elif episode>=0:
				if id==3: watch()
				else: open_story(episode+1 if id==0 else episode)
			elif wing_mode:
				if id==2: go("flights",number%8)
				elif id==3: watch()
				elif number%8==7: go("airletter")
				else: open_wings(number+1)
			elif daily: go("menu",2)
			elif id==2: go("map",number%10)
			elif number%10==9: go("postcard")
			else: level(number+1)
		"letter": go("map",9)
		"postcard":
			if number==39: go("menu",1)
			else: level(number+1)
	queue_redraw()

func adjust(id,d):
	if id>=5: return
	var limit=[6,6,2,2,book.unlocked_coats()+1][id]
	book.prefs[id]=posmod(book.prefs[id]+d,limit)
	configure()
	save()
	sound.play("tick")

func escape():
	match page:
		"winter": choose(2)
		"world": choose(23)
		"menu": cursor=5
		"play":
			if aiming or buffer==AIM_ROLL: toggle_roll()
			elif win_timer<=0: go("pause")
		"map": go("menu",1)
		"brief": choose(1)
		"flights": go("menu",chart_menu())
		"how": go("pause",5)
		"airletter": go("flights",number%8)
		"settings": choose(5)
		"pause": go("play")
		"guide": choose(1)
		"complete": choose(2)
		_: choose(0)

func direction(d):
	if page=="play":
		# Keep Space + direction together even during the preceding slide.
		push(d+4 if aiming or buffer==AIM_ROLL else d)
	else:
		var diff=1 if d<=1 else -1
		if page=="winter":
			if Winter.SCENES[episode][4]>=0: cursor=1 if cursor==0 else 0
			else: open_story(episode+diff)
		elif page=="world":
			island=World.neighbor(island,d)
			cursor=island
			history_step=0
		elif page=="settings" and d%2==0: adjust(cursor,diff)
		elif page=="menu":
			var order=MENU_ORDER
			var j=order.find(cursor)
			var split=order.size()-4
			if cursor==13: cursor=12 if d==0 else (1 if diff>0 else 2)
			elif cursor==12: cursor=13 if d==2 else (1 if diff>0 else 2)
			elif cursor==2 and d==1: cursor=13
			elif cursor in [1,3] and d==3: cursor=12
			elif j>=split and d%2==0: cursor=order[j^1]
			elif j>=split and d%2: cursor=order[clampi(j+diff*2,split-1,order.size())%order.size()]
			else: cursor=order[posmod(j+diff,order.size())]
		elif page=="flights":
			if d%2:
				if cursor>=8: cursor=0 if d==1 else 4
				elif (cursor<4)==(d==1): cursor+=diff*4
				else: cursor=8
			elif cursor<8:
				if cursor%4==0 and diff<0:
					flight_page(-1)
					cursor+=3
				elif cursor%4==3 and diff>0:
					flight_page(1)
					cursor-=3
				else: cursor+=diff
			elif book.wing_best[chapter*8+7]: cursor=11 if cursor==8 else 8
		elif page=="map":
			if d%2:
				if cursor>=10: cursor=0 if d==1 else 5
				elif (cursor<5)==(d==1): cursor+=diff*5
				else: cursor=10
			elif cursor<10:
				if cursor%5==0 and d==2:
					chapter=posmod(chapter-1,4)
					cursor+=4
				elif cursor%5==4 and d==0:
					chapter=(chapter+1)%4
					cursor-=4
				else: cursor+=diff
			elif book.best[chapter*10+9]: cursor=13 if cursor==10 else 10
		else:
			var count={"brief":2,"guide":2,"settings":6,"pause":6 if wing_mode else 5,"complete":4 if wing_mode else (2 if daily else 3)}.get(page,1)
			cursor=posmod(cursor+diff,count)
		sound.play("tick",.85)

func _input(e):
	if exiting: return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		var target=-1
		for id in hits:
			if hits[id].has_point(e.position): target=id
		if e is InputEventMouseMotion:
			if target>=0 and target!=cursor and page not in ["play","world"] and target!=40 and not (page=="winter" and target>=2) and not (page=="map" and target in [11,12]) and not (page=="flights" and target in [9,10]):
				cursor=target
				sound.play("tick",.85)
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if target>=0 else Input.CURSOR_ARROW)
		elif e.pressed:
			if e.button_index==MOUSE_BUTTON_RIGHT:
				if page=="play": backstep()
				else: escape()
			elif e.button_index==MOUSE_BUTTON_LEFT:
				if page=="menu" and Rect2(380,146,104,148).has_point(e.position):
					greeting=1.1
					sound.play("pickup",1.25)
				elif target>=0:
					if page=="settings" and target<5 and e.position.x<320: adjust(target,-1)
					else: choose(target)
				elif page=="play" and e.position.y>41 and e.position.y<304 and (not wing_mode or e.position.x<478) and trail.is_empty():
					var v=e.position-center(state.x)
					if v.length()>9:
						direction((0 if v.x>0 else 2) if abs(v.x)>abs(v.y) else (1 if v.y>0 else 3))
		return
	if e is InputEventJoypadMotion:
		if e.axis not in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]: return
		var v=Vector2(Input.get_joy_axis(e.device,JOY_AXIS_LEFT_X),Input.get_joy_axis(e.device,JOY_AXIS_LEFT_Y))
		if v.length()<.4: stick=-1
		if v.length()>.68 and stick<0:
			pad=true
			stick=posmod(roundi(v.angle()/(PI/2)),4)
			direction(stick)
		return
	if not (e is InputEventKey or e is InputEventJoypadButton) or not e.pressed or e.is_echo(): return
	pad=e is InputEventJoypadButton
	var key=0
	if pad:
		key={JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
			JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
			JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_X:KEY_Z,
			JOY_BUTTON_Y:KEY_H,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_R,
			JOY_BUTTON_LEFT_SHOULDER:KEY_Q,JOY_BUTTON_RIGHT_SHOULDER:KEY_E}.get(e.button_index,0)
	else: key=e.keycode
	if page=="menu" and (key==KEY_T or (pad and key==KEY_Z)):
		choose(13)
		return
	if page=="winter":
		if key==KEY_Q: choose(3); return
		if key==KEY_E: choose(4); return
	if page=="world":
		match key:
			KEY_M,KEY_ESCAPE: escape(); return
			KEY_Q: choose(21); return
			KEY_Z: choose(22); return
			KEY_SPACE,KEY_ENTER,KEY_KP_ENTER: choose(20); return
	if key==KEY_M or (pad and key==KEY_H and page!="play"):
		open_world()
		return
	match key:
		KEY_LEFT,KEY_A: direction(2)
		KEY_RIGHT,KEY_D: direction(0)
		KEY_UP,KEY_W: direction(3)
		KEY_DOWN,KEY_S: direction(1)
		KEY_ESCAPE,KEY_P: escape()
		KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:
			if page!="play": choose(cursor)
			else: send_or_aim()
		KEY_Z,KEY_BACKSPACE:
			if page=="play": backstep()
		KEY_H:
			if page=="play": suggest()
		KEY_R:
			if page=="play": choose(1)
		KEY_Q,KEY_E:
			if page=="map": choose(11 if key==KEY_Q else 12)
			elif page=="flights": choose(9 if key==KEY_Q else 10)
		KEY_F11: adjust(2,1)
