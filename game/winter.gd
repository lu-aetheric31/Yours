## Authoritative story, including the browser edition. The route index is
## also the page number. The thirteenth page is a letter without a puzzle.
extends RefCounted

const ROUTES = [
	["The spare key", ["~~..~~..", "....~~..", ".SLP~~.M", "~...~~..", "~~..~~.~"], 3, 1],
	["Salt on the flap", ["..~~...", "..~~...", "..~~PLS", "M.~~...", "~.~~..~"], 4, 1],
	["One short ring", ["...~~.M", "SLP*~..", "...~~..", "..~~~#.", "~~~~~.."], 4, 1],
	["Two short rings", ["~..~~..", "..L~~..", "...~~.M", "S.P**..", "~..~~.."], 6, 1],
	["The torn edge", ["M..~~...", "...~~P.L", "~..~~..S", "~~.~~..~", "~~.~~..."], 6, 2],
	["Bo's socks", ["~....~..", ".S.P~*..", "...L~~.#", "..#~~~.M", "~~.~~~L."], 10, 2],
	["Carbon blue", ["..L~~.M.", "..P~~..L", "S..~~...", "...~~#..", ".#~~~..~"], 7, 2],
	["The night bell", ["~..~~..~", ".M.~~.L.", ".#.**P..", "...~~..S", "L..~~..."], 9, 2],
	["A lamp at sea", ["~...~~~.M", "....~~~..", "SL.PF~D..", "~...~~~.#", "~~~~~~~.."], 4, 1],
	["Return address", ["M..~~..S", "..L~~...", "..#DFP..", "...~~..~", "~~.~~..~"], 11, 2],
	["Passing the flame", ["~...~~~.M", ".L..~~~..", "S..PFDD..", "....~~~..", "~.#.~~~L."], 10, 1],
	["The long table", ["~...~~~.M", ".L..~*~..", "S..PFDD.L", "..#.~~~..", "....~~~..", "~.L.~~~.~"], 13, 2]
]

const CAST = [["Nell","Lamp keeper"],["Kit","Harbor cook"],["Bo","Petrel captain"],["Pip","Printmaker"],["Alba","Postmaster"]]

# Region, speaker, letter, first-move prompt, optional reply index.
const SCENES = [
	[0,0,[
		"So you found the key in the fish tin. Good.",
		"Mind the door. The roof went out with the tide.",
		"Last winter the ice split between our islands.",
		"Alba, our postmaster, went missing that night.",
		"You're the first penguin to get across since.",
		"See that sack of old mail? Start with mine."
	],"Slide right, send your bird, then skate across.",-1],
	[0,1,[
		"Nell's letter! She wanted my chowder recipe.",
		"I'd send it, but the page is stuck to the pot.",
		"Look what was tucked inside. A tiny envelope",
		"in Alba's hand. No address. Just a fish stain.",
		"I'll steam it open. While you're here, what",
		"shall we put on the stove for her return?"
	],"The bird copies your last slide from the green perch.",0],
	[1,2,[
		"That stain is a chart of Bellwater. See the fin?",
		"That's the sandbank I ran the Petrel into.",
		"Strictly speaking, the bank ran into me.",
		"There's a little cross where my bell went down.",
		"Get a bird to ring it, will you? If something",
		"rings back, count the beats."
	],"Fly across the brass bell on the way to the mailbox.",-1],
	[1,0,[
		"One short ring came back. Could be an echo.",
		"Alba and I used to talk across the fog in bells.",
		"One meant awake. Two meant put the kettle on.",
		"Three meant I can't find the way.",
		"Try two this time. I'll be up in the tower",
		"with my ear against the glass."
	],"Ring both bells and bring the letter down from the top.",-1],
	[2,3,[
		"Three rings! Nell nearly fell out of the tower.",
		"I printed a search notice. Then I turned over",
		"Alba's envelope. The torn edge fits my old roll",
		"of address labels. She took that roll aboard.",
		"Pick a mark for the search party. I'll cut it",
		"into a stamp so we all know what to follow."
	],"Now your bird traces two slides in order. Fill both slots.",1],
	[2,2,[
		"Found the roll! And a bit of my washing line.",
		"One sock, still wet. One sock, full of letters.",
		"Every label has the same address crossed out.",
		"East Pier. East Pier. East Pier.",
		"The ice took that whole street out to sea.",
		"We looked for the postmaster. Who looked for them?"
	],"A new flight replaces the old bridge. Keep the bell ringing.",-1],
	[3,3,[
		"Hold this sheet up to a lamp. It's a carbon.",
		"Look at the names pressed into the blue.",
		"Every family from East Pier has signed for mail.",
		"Alba got to them. She's been there all winter.",
		"@1",
		"Send the other half of the chart to Bo."
	],"The green perch stays put even when you skate away.",-1],
	[3,1,[
		"@0",
		"Bo's chart says the pier is still moving.",
		"A boat can't get through that belt of ice.",
		"But if a bird can lay a path out there, we",
		"can walk them home. I'll pack the kitchen.",
		"Could you take the bells off my oven first?"
	],"Ring both bells, then skate across the paper bridge.",-1],
	[4,0,[
		"Three rings again. Closer this time.",
		"We can send a spark down the old lamp line.",
		"There's a note tied to the first wick.",
		"'If I can't bring the street home, will you",
		"still have me?' Oh, Alba. Little courier,",
		"there's room on the back for a few words."
	],"Fly over the lit lamp, then the dark lamp, in one flight.",2],
	[4,4,[
		"@2",
		"I kept waiting to get every last parcel home",
		"before I came back. Then the children asked",
		"if I could deliver a snowball to the mainland.",
		"I said it would melt. They said that was fine.",
		"There's a small, damp letter coming your way."
	],"Bank a turn and a slide to carry a spark from right to left.",-1],
	[5,2,[
		"The snowball arrived in a teacup.",
		"My first mate drank it. Apologies all round.",
		"We found East Pier by the glow of your lamp.",
		"Everyone's on the ice. Alba's at the back,",
		"carrying a mailbag that keeps sneezing.",
		"Light the second lamp and I'll go meet her."
	],"Send twice. The lamp you light becomes a source of sparks.",-1],
	[5,1,[
		"The bag was full of chicks. All accounted for.",
		"East Pier is moored outside my kitchen now.",
		"We've laid a table from the door to the quay.",
		"Just one envelope left in that old sack.",
		"It's addressed to whoever found the key.",
		"Deliver it, then ring the bell for supper."
	],"Light both lamps, ring the supper bell and collect all three letters.",-1],
	[0,4,[
		"Dear courier, I left that key for a whole crew.",
		"@3",
		"@4",
		"@5",
		"It took me till supper to see the crew was here.",
		"Tomorrow you sleep in. I'll take the first round.",
		"With love, Alba"
	],"",-1]
]

# Reply labels, then the lines unlocked in the letters and the ending.
const REPLIES = [["Fish chowder","Plum dumplings"],["A red whale","A gold star"],["We saved your seat","I'll meet you halfway"]]
const ANSWERS = [
	["Chowder's ready. Nell sent back a bigger pot.","The dumplings rose. So did the lid. Duck."],
	["I put your red whale on every piece of the chart.","I put your gold star on every piece of the chart."],
	["You saved my seat? Even with that wobbly leg?","Halfway sounds lovely. I'll wear my good boots."],
	["Kit brought chowder in a pot meant for laundry.","Kit's still finding dumplings in the rafters."],
	["Pip's red whales led us through the fog.","Pip's gold stars shone all the way to the quay."],
	["You even fixed the leg on my old chair.","You came halfway. Then one step more."]
]

# Pip's red whale and gold star are printed on the corners of paper bridges.
const MARKS = [
	["    # #    ","     #     ","          #","  ###### ##"," ######## #","##.####### "," ########  ","  #####    "],
	["     #     ","    ###    ","    ###    "," ######### ","  #######  ","   #####   ","  ### ###  ","  #     #  "]
]

# Short dispatches arrive as soon as each route is complete.
const DISPATCHES = [
	["A letter under","my door!"],
	["I'll get the","big pot."],
	["One ring","came back."],
	["Three rings!","She's out there."],
	["The first stamp","is yours."],
	["That's my","good sock."],
	["The two halves","fit!"],
	["There goes","my oven timer."],
	["A light on","the horizon!"],
	["Handle with","mittens."],
	["All across.","Even the bag."],
	["Supper's on!","Open your mail."]
]
