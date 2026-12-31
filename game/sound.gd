## The score is a loop. Tiny filtered noise bursts and resonances provide
## positional feedback, so repeated slides never retrigger the music.
extends Node
const RATE = 24000
var score: AudioStreamPlayer
var clips = {}
var pool = []
var cursor = 0
var level = 3
var rng = RandomNumberGenerator.new()

func _ready():
	rng.seed = 44
	score = AudioStreamPlayer.new()
	add_child(score)
	score.stream = preload("res://art/winter.ogg")
	score.play()
	for i in 10:
		var player = AudioStreamPlayer.new()
		add_child(player)
		pool.append(player)
	for key in ["tick","slide","pickup","land","break","warp","stamp","deny","undo","fold","chime","peel","print","swing","zip"]:
		clips[key] = effect(key)

func mix_levels(music,fx):
	score.volume_db = linear_to_db(music*.16) if music else -80
	level = fx

func play(key, pitch=1.0):
	if level==0 or not clips.has(key): return
	cursor=(cursor+1)%pool.size()
	var p=pool[cursor]
	p.stream=clips[key]
	p.volume_db=linear_to_db(level*.16)
	p.pitch_scale=pitch
	p.play()

func effect(key):
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=RATE
	var seconds={"zip":.54,"swing":.59,"print":.23,"peel":.17,"fold":.44,"chime":.7,"tick":.065,"slide":.26,"pickup":.36,"land":.12,"break":.23,"warp":.38,"stamp":.39,"deny":.14,"undo":.23}[key]
	var n=int(seconds*RATE)
	var buf=PackedByteArray()
	buf.resize(n*2)
	var low=0.0
	var last=0.0
	var phase=0.0
	for i in n:
		var t=float(i)/RATE
		var f=float(i)/n
		var noise=rng.randf_range(-1,1)
		low=lerpf(low,noise,.27)
		var a=0.0
		match key:
			"zip":
				var teeth=exp(-6.0*fmod(f*24,1))
				var whoosh=sin(PI*f)
				a=(low*.38+teeth*(noise*.6+sin(t*TAU*(370+440*f))*.48))*whoosh
			"swing":
				# A spinning wooden ratchet with a brief rush of air.
				phase+=TAU*(8+35*sin(PI*f))/RATE
				var ratchet=exp(-6.5*fmod(phase,TAU))
				a=(low*.52+ratchet*(noise*.56+sin(1350*t)*.38))*sin(PI*f)
			"print":
				var pulse=fmod(t,.115)
				a=(noise*.28+sin(TAU*pulse*(200-510*pulse))*.37)*exp(-pulse*42)
			"peel":
				a=(noise-low)*.27*sin(PI*f)+.14*sin(TAU*t*(340+720*f))
			"fold":
				var rustle=exp(-32*absf(f-.19))+.65*exp(-18*absf(f-.50))
				a=(noise-low)*.22*rustle+(low-last*.6)*.42*sin(PI*f)
			"chime":
				a=.16*sin(TAU*890*t)+.1*sin(TAU*1794*t)*exp(-3*t)+.04*sin(TAU*3211*t)*exp(-10*t)
			"tick": a=sin(TAU*(810-270*f)*t)*.24+noise*.04
			"land": a=low*.5+sin(TAU*(156-53*f)*t)*.34
			"deny": a=sin(TAU*(144-47*f)*t)*.34+low*.2
			"pickup": a=(sin(TAU*1110*t)+.41*sin(TAU*2487*t))*.24
			"slide": a=(low-last*.68)*sin(PI*sqrt(f))*.74
			"break": a=(noise-low)*.52*pow(absf(sin(71*f+sin(49*f))),8)+low*.31
			"warp","undo":
				phase+=TAU*(200+660*(f if key=="warp" else 1-f))/RATE
				a=(sin(phase)*.28+low*.23)*sin(PI*f)
			"stamp":
				var tap=fmod(t,.097)
				a=(sin(TAU*113*t)*.4+noise*.23)*exp(-tap*62)
				if t>.1: a+=.18*sin(TAU*1320*t)*exp(-(t-.1)*10)
		last=low
		a*=minf(1,t*450)*(1-f)*(1-f)
		buf.encode_s16(i*2,int(clampf(a,-1,1)*32766))
	stream.data=buf
	return stream

func quiet():
	score.stop()
	for p in pool: p.stop()
