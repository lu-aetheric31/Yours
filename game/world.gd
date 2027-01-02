## The map reads the existing route records. History, travel and milestones
## all derive from the same unique deliveries, including pre-map saves.
extends RefCounted
const Wings=preload("res://game/wings.gd")
const Ice=preload("res://game/ice.gd")
const CAMPAIGNS=["Paper Wings","Night Shift","Stamp Drift","Carbon Copy","Spool Swing","Pocket Coast","Coast Route"]
const STARTS=[0,4,6,8,10,13,16]
const POINTS=[[46,86],[119,73],[193,87],[274,74],[352,85],[345,151],[267,140],[193,154],[116,140],[45,154],[51,221],[128,209],[204,222],[276,207],[353,222],[345,283],[271,274],[194,287],[117,274],[43,286]]
const NOTES=[
 ["The post office roof is gone.","A crate of red shingles arrives.","Pip puts up a new roof.","The first flock takes flight!"],
 ["The fog has swallowed the pier.","A bell rope washes ashore.","Nell hangs a brass bell.","The harbor rings at dawn."],
 ["The island mill stands still.","A sailcloth parcel arrives.","A new wheel catches the wind.","Kit mills flour for the fleet."],
 ["Two banks face an empty gap.","The bridge plans arrive.","The twins lay the first span.","Two villages share one road."],
 ["The light has gone out.","A fresh wick arrives by sea.","Nell repairs the lantern.","The beam guides boats home."],
 ["The fishing boats are overdue.","A net arrives for the crew.","Bo rigs a new fishing boat.","The fleet brings home supper."],
 ["The print shop lost its type.","A parcel of type lands.","Pip opens a whale stamp shop.","The presses run all night."],
 ["The old mine cart is missing.","A brass axle arrives.","The foundry starts up again.","Every pier has a brass post."],
 ["The ink has frozen solid.","A box of coal reaches shore.","The ink vats start to bubble.","Pip prints the town paper."],
 ["The last orchid is asleep.","A packet of seeds arrives.","A glasshouse warms the soil.","The whole island blooms."],
 ["The ropewalk needs new tools.","A bundle of flax arrives.","Moss winds a new spool.","Balloons lift above the pier."],
 ["No one can reach the cliffs.","A parcel holds a tiny burner.","Moss builds a balloon.","The sky fills with couriers."],
 ["The wax works has gone cold.","A sack of candles arrives.","A furnace melts red wax.","A wax seal for every letter!"],
 ["The tailor has no workshop.","A bag of needles arrives.","Mina opens her sewing room.","Quilts hang across the quay."],
 ["The town has no address.","A red flag arrives by post.","Kit puts up a giant mailbox.","The first invitation arrives."],
 ["The looms have fallen silent.","A skein of wool arrives.","Mina sets the mill turning.","Scarves fly from every roof."],
 ["A storm took the old jetty.","The tide brings fresh planks.","Bo builds a landing stage.","The ferry comes back to port."],
 ["The soup kitchen is empty.","Kit gets a family recipe.","A warm stove fills the room.","The whole coast comes to eat."],
 ["The chart room is dark.","A glass lens arrives intact.","The keeper fits the lens.","Blue light marks the channel."],
 ["The sky watch is deserted.","A star chart reaches shore.","Bo opens the observatory.","All the islands see one sky."]
]

static func campaign(i:int)->int:
	for c in range(6,-1,-1):
		if i>=STARTS[c]: return c
	return 0

static func name_of(i:int)->String:
	return Wings.REGIONS[i] if i<16 else Ice.DISTRICTS[i-16]

static func stage(count:int,total:int)->int:
	return 3 if count>=total else (2 if count>=total/2 else (1 if count else 0))

static func info(book,i:int)->Dictionary:
	var c=campaign(i)
	var air=i<16
	var total=8 if air else 10
	var first=i*8 if air else (i-16)*10
	var scores=book.wing_best if air else book.best
	var count=total-scores.slice(first,first+total).count(0)
	var limit=book.wing_unlocked(STARTS[c]*8) if air else book.unlocked()
	var target=first
	while target<first+total-1 and scores[target]: target+=1
	return {"count":count,"total":total,"stage":stage(count,total),"first":first,
		"locked":first>limit,"target":mini(target,limit),"campaign":c}

static func neighbor(i:int,d:int)->int:
	var row=i/5
	var col=i%5 if row%2==0 else 4-i%5
	row=posmod(row+Ice.DIR[d].y,4)
	col=posmod(col+Ice.DIR[d].x,5)
	return row*5+(col if row%2==0 else 4-col)
