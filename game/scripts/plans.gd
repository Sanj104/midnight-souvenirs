extends RefCounted
## The floor plans of the great insides, and what stands in them. halls.gd builds them.
## rooms: [look, x0, z0, x1, z1, floor (or [floor in the north, floor in the south] for stairs), height, roof]
## doors: [x, z, width, height, "gate" or "out"]      north is -z, the traveller starts in the south
## Every fact people can read in here is true.
var h                            # the hall

const ALL := {
	"japan": {
		"title": "THE MOON PAGODA", "sub": "Every floor is a little closer to the moon", "door": [0.0, -143.4, 0.0], "tag": "The Moon Pagoda",
		"start": [0, 14.6], "light": "fff0dc", "glow": 0.60, "fog": "3a3040", "mist": 0.003,
		"look": {
			"room": {"low": [0.8, "planks", "b87a50", 0.45], "wall": ["shoji_lit", "ffffff", 0.36, 0.30], "high": [0.7, "redwood", "ffc8b8", 0.5], "floor": ["tatami", "ffffff", 0.5], "ceil": ["planks", "d8a878", 0.4], "trim": ["darkwood", "ffd8b0"], "frame": ["redwood", "ffb8a8"], "beam": ["darkwood", "ffd8b0"]},
			"way": {"low": [0.8, "planks", "b87a50", 0.45], "wall": ["planks", "e8b888", 0.4], "floor": ["planks", "d8a070", 0.4], "ceil": ["planks", "c89068", 0.4], "trim": ["darkwood", "ffd8b0"], "frame": ["redwood", "ffb8a8"]},
			"tea": {"low": [0.8, "planks", "b87a50", 0.45], "wall": ["plaster", "d8c89a", 0.3], "high": [0.5, "darkwood", "ffd8b0", 0.5], "floor": ["tatami", "ffffff", 0.5], "ceil": ["planks", "d8a878", 0.4], "trim": ["darkwood", "ffd8b0"], "frame": ["redwood", "ffb8a8"], "beam": ["darkwood", "ffd8b0"]},
			"moon": {"low": [0.8, "redwood", "ffc8b8", 0.45], "wall": ["goldscreen", "ffffff", -2.0, 0.08], "high": [0.8, "redwood", "ffc8b8", 0.5], "floor": ["tatami", "ffffff", 0.5], "ceil": ["planks", "c89068", 0.4], "trim": ["darkwood", "ffd8b0"], "frame": ["redwood", "ffb8a8"], "beam": ["redwood", "ffc8b8"]}},
		"rooms": [["room", -7, 3, 7, 17, 0, 4.6, "coffer"], ["way", -2, -8, 2, 2, [3.6, 0], 4], ["room", -7, -23, 7, -9, 3.6, 5.0, "coffer"], ["tea", -18, -21, -8, -11, 3.6, 4.2, "beams"], ["tea", 8, -21, 18, -11, 3.6, 4.2, "beams"], ["way", -2, -34, 2, -24, [7.2, 3.6], 4], ["moon", -7, -49, 7, -35, 7.2, 5.6, "coffer"]],
		"doors": [[0, 17.5, 2.8, 3.1, "out"], [0, 2.5, 2.8, 3.1], [0, -8.5, 2.8, 3.1], [-7.5, -16, 2.6, 3.0], [7.5, -16, 2.6, 3.0], [0, -23.5, 2.8, 3.2, "gate"], [0, -34.5, 2.8, 3.1]],
		"gate": ["shoji_lit", "ffe8d0", 1.0, 0.25], "leaf": ["redwood", "ffffff"],
		"riddle": {"kind": "order", "icon": "i_bell", "at": [[5.4, -11.0], [-5.4, -21.4], [-5.4, -11.0], [5.4, -21.4]], "colors": ["ff9ac8", "6ad06a", "ff8a3a", "f4f8ff"], "names": ["blossom", "green", "red leaf", "snow"], "order": [0, 1, 2, 3], "look": ["darkwood", "ffd8b0"], "tip": "ring at the %s tree", "goal": "Ring the four seasons", "short": "Seasons", "more": "A clear note. %d more.", "wrong": "The bells fall silent. Start with spring and follow the year.", "shut": "The paper door is shut. Four little trees seem to be waiting for something.", "opened": "Spring, summer, autumn, winter. The paper door glides away.", "help": "These four little trees are the seasons. Ring them as the year goes by: spring blossom, green summer, red autumn leaves, and white winter snow."},
		"chest": [-4.6, -46.6, 0.3], "back": [5.2, -47.2, 0.0],
		"coins": [[-4, 14], [4, 14], [-4, 6], [4, 6], [0, -1], [0, -5], [-3, -16], [3, -16], [-10, -12.4], [-16, -19.4], [10, -12.4], [16, -19.4], [0, -27], [0, -31], [4, -38]],
		"keeper": ["Grandmother Hana", "j1", 2.8, -13.4, ["Take your time on the stairs. The moon will wait.", "When the earth shakes, the pagoda sways like a tree. That is why it still stands.", "Listen after the bell. The best part of the sound comes when you think it is over."]]},
	"london": {
		"title": "THE OLD PARLIAMENT", "sub": "Please keep your voice down. Everybody else does not", "door": [104.0, -35.0, 0.0], "porch": [104.0, -38.2], "tag": "The Old Parliament",
		"start": [0, 25.6], "light": "f4ecdc", "glow": 0.54, "fog": "3a3a44", "mist": 0.003,
		"look": {
			"great": {"low": [1.5, "panel", "9a6440", -1.0], "wall": ["palestone", "f8ecd8", 0.32], "floor": ["greystone", "f0e8dc", 0.32], "ceil": ["planks", "b07a50", 0.4], "trim": ["darkwood", "f0c8a0"], "frame": ["palestone", "fff4e0"], "beam": ["darkwood", "ffd8b0"], "arch": "point", "rise": 5.0},
			"talk": {"low": [1.6, "panel", "a87048", -1.0], "wall": ["panel", "8a5838", 0.45], "high": [1.2, "damask", "a83a34", 0.6], "floor": ["damask", "2f7a52", 0.8], "ceil": ["planks", "c08a5c", 0.4], "trim": ["darkwood", "ffd8b0"], "frame": ["palestone", "fff4e0"], "beam": ["darkwood", "ffd8b0"], "arch": "point"},
			"read": {"low": [1.2, "panel", "9a6440", -1.0], "wall": ["damask", "4a8a68", 0.6], "high": [0.5, "darkwood", "ffd8b0", 0.5], "floor": ["floor", "ffffff", 0.4], "ceil": ["plaster", "fff4e0", 0.3], "trim": ["darkwood", "ffd8b0"], "frame": ["palestone", "fff4e0"], "beam": ["darkwood", "ffd8b0"], "arch": "point"},
			"way": {"wall": ["greystone", "e8e0d4", 0.38], "floor": ["greystone", "d8d0c4", 0.38], "ceil": ["greystone", "c0b8ac", 0.38], "trim": ["palestone", "ffffff"], "arch": "point"},
			"cellar": {"wall": ["brick", "f0c8b0", 0.4], "floor": ["cobble", "e0d8cc", 0.35], "ceil": ["brick", "d8a890", 0.4], "trim": ["palestone", "f0e0cc"], "beam": ["palestone", "f0e0cc"], "arch": "round"},
			"clock": {"low": [1.2, "panel", "9a6440", -1.0], "wall": ["brick", "f0c8b0", 0.4], "floor": ["floor", "ffffff", 0.4], "ceil": ["planks", "b07a50", 0.4], "trim": ["darkwood", "ffd8b0"], "beam": ["darkwood", "ffd8b0"], "arch": "round"}},
		"rooms": [["great", -7, 3, 7, 28, 4, 6.0, "gable"], ["talk", -24, 6, -8, 22, 4, 6.2, "coffer"], ["read", 8, 7, 21, 21, 4, 5.2, "coffer"], ["way", -2, -9, 2, 2, [0, 4], 4], ["cellar", -9, -27, 9, -10, 0, 3.4, "vault"], ["clock", -6, -41, 6, -28, 0, 5.4, "beams"]],
		"doors": [[0, 28.5, 3, 3.8, "out"], [-7.5, 14, 3, 3.6], [7.5, 14, 3, 3.6], [0, 2.5, 3, 3.6], [0, -9.5, 3, 3.1], [0, -27.5, 3, 3.1, "gate"]],
		"gate": ["win_book", "ffffff"], "leaf": ["darkwood", "ffffff"],
		"riddle": {"kind": "find", "icon": "i_scroll", "item": "i_mapbit", "size": 1.3, "glow": "ffe8a0", "at": [[-22.4, 14.0], [19.6, 8.4], [-7.4, -25.4]], "tip": "pick up the lost page", "goal": "Find the lost pages", "short": "Lost pages", "more": "A page of the speech! %d more to find.", "shut": "A bookcase in a cellar? It clicks, but it does not open yet.", "opened": "The three pages fit, and the bookcase swings away with a click.", "help": "The Speaker has lost three pages of a speech: one in the room with the green benches, one in the library, one down in the cellar. Something is hidden behind the bookcase there, too."},
		"chest": [0, -38.6, 0.0], "back": [4.4, -39.4, 0.0],
		"coins": [[0, 22], [0, 16], [0, 10], [-5, 6], [5, 6], [-11, 14], [-16, 14], [-19.4, 14], [11, 14], [15, 11], [18, 17], [0, -3], [-4, -14], [4, -20], [0, -32]],
		"keeper": ["Mr. Whitby", "l1", 3.0, 8.4, ["Big Ben is really the name of the big bell, not of the tower.", "The two rows of benches are said to be two sword lengths apart. Just in case.", "People have been arguing in this palace for more than 700 years. Politely, mostly."]]},
	"home": {
		"title": "YOUR OWN HOUSE", "sub": "It smells of pancakes", "door": [0.0, -47.4, 0.0], "tag": "Your house",
		"start": [0, 12.4], "light": "fff4e4", "glow": 0.68, "fog": "4a4050", "mist": 0.0,
		"look": {
			"hall": {"low": [1.0, "panel", "ffffff", -1.0], "wall": ["damask", "f8dca0", 0.7], "floor": ["floor", "ffffff", 0.4], "ceil": ["plaster", "fffaf0", 0.3], "trim": ["", "f8f2e6"], "frame": ["", "f8f2e6"]},
			"live": {"low": [1.0, "panel", "ffffff", -1.0], "wall": ["damask", "f0a890", 0.7], "floor": ["floor", "ffffff", 0.4], "ceil": ["plaster", "fffaf0", 0.3], "trim": ["", "f8f2e6"], "frame": ["", "f8f2e6"], "beam": ["", "f8f2e6"]},
			"cook": {"low": [1.2, "bluetile", "ffffff", 0.7], "wall": ["plaster", "e8f4e0", 0.3], "floor": ["checker", "e8f0ff", 0.4], "ceil": ["plaster", "fffaf0", 0.3], "trim": ["", "f8f2e6"], "frame": ["", "f8f2e6"], "beam": ["", "f8f2e6"]},
			"mine": {"low": [1.0, "panel", "ffffff", -1.0], "wall": ["damask", "a8d0f4", 0.7], "floor": ["planks", "f0d0a0", 0.4], "ceil": ["starceil", "ffffff", 0.25, 0.12], "trim": ["", "f8f2e6"], "frame": ["", "f8f2e6"]},
			"prize": {"low": [1.0, "panel", "b07848", -1.0], "wall": ["damask", "7a5ab0", 0.7], "floor": ["floor", "ffffff", 0.4], "ceil": ["planks", "d8a878", 0.4], "trim": ["darkwood", "ffd8b0"], "frame": ["darkwood", "ffd8b0"], "beam": ["darkwood", "ffd8b0"]}},
		"rooms": [["hall", -3.4, 3, 3.4, 15, 0, 3.8], ["live", -15, 3, -4.4, 15, 0, 3.8, "beams"], ["cook", 4.4, 3, 14, 15, 0, 3.8, "beams"], ["hall", -1.6, -7, 1.6, 2, [3.2, 0], 3.8], ["mine", -6.5, -20, 6.5, -8, 3.2, 3.8], ["prize", -8, -36, 8, -21, 3.2, 4.6, "coffer"]],
		"doors": [[0, 15.5, 1.8, 2.7, "out"], [-3.9, 9, 2.0, 2.7], [3.9, 9, 2.0, 2.7], [0, 2.5, 2.4, 2.9], [0, -7.5, 2.0, 2.7], [0, -20.5, 2.0, 2.7, "gate"]],
		"gate": ["door_red", "ffffff"], "leaf": ["bluewood", "ffffff"],
		"riddle": {"kind": "find", "icon": "i_mapbit", "item": "i_mapbit", "size": 1.3, "glow": "ffd76a", "at": [[-13.8, 13.8], [12.8, 13.6], [-5.6, -18.8]], "tip": "pick up the piece of the old map", "goal": "Find your old treasure map", "short": "Map pieces", "more": "You drew this when you were small! %d more pieces.", "shut": "Your secret room is locked. You hid the pieces of the treasure map all over the house, remember?", "opened": "The map is whole again. Of course! The key was behind it.", "help": "You tore your treasure map into three pieces so nobody could find your secret room. Try the living room, the kitchen, and your own room!"},
		"chest": [0, -33.6, 0.0], "back": [6.4, -34.4, 0.0],
		"coins": [[0, 8], [-2, 5], [-7, 6], [-12, 8], [-7, 13], [7, 6], [11, 12], [7, 13], [0, 0], [0, -4], [-3, -11], [4, -17], [-5, -25], [5, -25], [0, -29]],
		"keeper": ["Grandpa", "l3", -7.4, 9.6, ["Every shelf upstairs is waiting for something you bring home.", "I travelled too, when I was your age. Mostly to the kitchen.", "The attic? There is no attic. Why do you ask?"]]},
	"baghdad": {
		"title": "THE ROUND PALACE", "sub": "A garden, a library, and a thousand lamps", "door": [0.0, -129.6, 0.0], "tag": "The Round Palace",
		"start": [0, 28], "light": "ffe8d0", "glow": 0.56, "fog": "4a2f5a", "mist": 0.003,
		"look": {
			"gate": {"low": [1.7, "girih", "ffffff", -1.0], "wall": ["plaster", "f4e0b8", 0.3], "high": [0.7, "bluetile", "ffffff", -1.0], "floor": ["marble", "fff0dc", 0.3], "ceil": ["plaster", "fff0d8", 0.3], "trim": ["goldtile", "ffe8b0"], "frame": ["bluetile", "ffffff"], "arch": "point", "dome": ["girih", "ffffff", 3.0]},
			"yard": {"low": [1.7, "girih", "ffffff", -1.0], "wall": ["palestone", "fff0d0", 0.3], "high": [0.8, "bluetile", "ffffff", -1.0], "floor": ["palestone", "f4e4c8", 0.35], "ceil": ["plaster", "ffffff", 0.3], "trim": ["goldtile", "ffe8b0"], "frame": ["bluetile", "ffffff"], "arch": "point"},
			"wise": {"low": [1.2, "panel", "8a5a34", -1.0], "wall": ["plaster", "f0dcb0", 0.3], "high": [0.8, "girih", "ffffff", -1.0], "floor": ["carpetR", "ffffff", 0.35], "ceil": ["planks", "d8a870", 0.4], "trim": ["darkwood", "ffe0b0"], "frame": ["bluetile", "ffffff"], "beam": ["darkwood", "ffd8a8"], "arch": "point"},
			"lamps": {"low": [1.7, "bluetile", "ffffff", 0.6], "wall": ["plaster", "a85a78", 0.3], "high": [0.8, "girih", "ffffff", -1.0], "floor": ["carpetB", "ffffff", 0.35], "ceil": ["nightsky", "3a3a8a", 0.05], "trim": ["goldtile", "ffe8b0"], "frame": ["bluetile", "ffffff"], "arch": "point"}},
		"rooms": [["gate", -4, 23, 4, 30, 0, 5.4], ["yard", -11, 1, 11, 22, 0, 7, "sky"], ["wise", -25, 3, -12, 19, 0, 6.0, "beams"], ["lamps", 12, 4, 23, 18, 0, 5.2], ["gate", -9, -18, 9, 0, 0, 6.4, "dome"], ["gate", -5, -30, 5, -19, 0, 5.0, "point"]],
		"doors": [[0, 30.5, 3, 3.6, "out"], [0, 22.5, 3.4, 4.0], [-11.5, 11, 3, 3.6], [11.5, 11, 3, 3.6], [0, 0.5, 3.6, 4.2, "gate"], [0, -18.5, 2.6, 3.4]],
		"gate": ["goldtile", "ffe090"], "leaf": ["bluewood", "ffffff"],
		"riddle": {"kind": "order", "icon": "i_lamp", "at": [[-8.6, 4.0], [8.6, 4.0], [8.6, 19.0], [-8.6, 19.0]], "colors": ["ffc83a", "4ab0ff", "5ad07a", "ff6a3a"], "names": ["sun", "water", "garden", "fire"], "order": [1, 2, 0, 3], "look": ["bluetile", "ffffff"], "tip": "touch the %s lamp", "goal": "Light the four garden lamps", "short": "Garden lamps", "more": "The lamp shines. %d more.", "wrong": "All lamps go dark again. The right order stands in a book in the library.", "shut": "The golden door listens. It wants to see four lamps in the right order.", "opened": "Water, garden, sun and fire. The golden door slides away.", "help": "The old rhyme goes: first the water, then the garden drinks. Then comes the sun, and in the evening the fire. Light the lamps in that order!"},
		"chest": [0, -27.6, 0.0], "back": [3.6, -28.4, 0.0],
		"coins": [[0, 26], [-5, 7], [5, 7], [-6, 13.6], [6, 13.6], [0, 19], [-15, 5], [-22, 11], [-15, 17], [14, 6], [20, 11], [14, 16], [-5, -4], [5, -4], [0, -21]],
		"keeper": ["Master Harun", "d1", 2.6, 20.0, ["The old city was built in the shape of a perfect circle, with the palace in the middle.", "In the House of Wisdom people from many lands wrote down everything the world knew.", "Sit under the lamps for a while. Everybody needs a rest from being clever."]]},
	"florence": {
		"title": "THE CATHEDRAL", "sub": "Look up. Then look up again", "door": [0.0, -98.6, 0.0], "tag": "The Cathedral",
		"start": [0, 27.6], "light": "fff0dc", "glow": 0.56, "fog": "4a3428", "mist": 0.003,
		"look": {
			"nave": {"low": [1.3, "marble", "c8e4d4", 0.4], "wall": ["plaster", "fff0d8", 0.3], "high": [0.7, "marble", "f4b8a0", 0.4], "floor": ["checker", "ffffff", 0.25], "ceil": ["starceil", "ffffff", 0.36], "trim": ["marble", "ffffff"], "frame": ["marble", "f0fff4"], "beam": ["marble", "ffe8d0"], "arch": "round", "rise": 3.4},
			"cross": {"low": [1.3, "marble", "c8e4d4", 0.4], "wall": ["plaster", "fff0d8", 0.3], "high": [0.8, "marble", "f4b8a0", 0.4], "floor": ["marble", "fff4e8", 0.3], "ceil": ["plaster", "fff0d8", 0.3], "trim": ["marble", "ffffff"], "frame": ["marble", "f0fff4"], "arch": "round", "dome": ["fresco", "ffffff", 1.0, 0.25]},
			"work": {"wall": ["plaster", "f4cfa0", 0.3], "floor": ["planks", "e0b888", 0.4], "ceil": ["planks", "c89868", 0.4], "trim": ["darkwood", "ffe0b8"], "frame": ["marble", "f0fff4"], "beam": ["darkwood", "ffe0b8"], "arch": "round"},
			"gold": {"low": [1.1, "marble", "f4b8a0", 0.4], "wall": ["damask", "c0504a", 0.5], "floor": ["checker", "ffffff", 0.25], "ceil": ["goldtile", "ffe8a8", 0.4], "trim": ["goldtile", "ffe8b0"], "frame": ["marble", "f0fff4"], "arch": "round"}},
		"rooms": [["nave", -7, 2, 7, 30, 0, 6.6, "vault"], ["cross", -9, -17, 9, 1, 0, 6.8, "dome"], ["work", -21, -14, -10, -3, 0, 4.6, "beams"], ["work", 10, -14, 21, -3, 0, 4.6, "beams"], ["gold", -5, -29, 5, -18, 0, 5, "coffer"]],
		"doors": [[0, 30.5, 3, 3.8, "out"], [0, 1.5, 5, 5.6], [-9.5, -8.5, 2.8, 3.4], [9.5, -8.5, 2.8, 3.4], [0, -17.5, 3, 3.8, "gate"]],
		"gate": ["paintA", "ffffff"], "leaf": ["door_green", "ffffff"],
		"riddle": {"kind": "order", "icon": "i_palette", "at": [[-6.6, -15.0], [6.6, -1.4], [6.6, -15.0], [-6.6, -1.4]], "colors": ["ffd23a", "e8402f", "3f7ae0", "4fc070"], "names": ["yellow", "red", "blue", "green"], "order": [1, 0, 3, 2], "look": ["marble", "f0fff4"], "tip": "open the %s paint", "goal": "Open the paints like a rainbow", "short": "Rainbow paints", "more": "The colour climbs up into the dome. %d more.", "wrong": "The colours run together and turn brown. Think of a rainbow and start again.", "shut": "It is only a painting of a door. But it smells of fresh air. Perhaps the four paints can help?", "opened": "The painted hills open like a door.", "help": "The painter of this door was fond of rainbows. Open the four paints in the order of a rainbow, from the outside in: red, yellow, green, blue."},
		"chest": [0, -26.8, 0.0], "back": [3.6, -27.6, 0.0],
		"coins": [[0, 24], [0, 18], [0, 12], [0, 6], [-5.8, 14], [5.8, 14], [-4, -8], [4, -8], [0, -14], [-13, -5], [-18, -12], [13, -5], [18, -12], [-3, -21], [3, -21]],
		"keeper": ["Signora Bianca", "f1", 3.0, 3.4, ["The great dome was built without a wooden frame to hold it. Nobody believed it would work.", "Painters mixed their colours from stones, earth, plants, and even beetles.", "Walk to the middle and look straight up. Everybody says the same word: oh!"]]},
	"mexico": {
		"title": "INSIDE THE PYRAMID", "sub": "There is an older one hidden in it", "door": [9.6, -114.6, 0.0], "porch": [9.6, -118.6], "tag": "Inside the Pyramid",
		"start": [0, 27.6], "light": "e8f0d0", "glow": 0.50, "fog": "1f4034", "mist": 0.006,
		"look": {
			"way": {"wall": ["mossstone", "e8e0c0", 0.38], "floor": ["greystone", "d8d0b8", 0.35], "ceil": ["mossstone", "c0b898", 0.38], "trim": ["carving", "fff4d8"], "frame": ["carving", "fff4d8"], "arch": "step"},
			"hall": {"low": [1.3, "carving", "f0e8c8", -1.0], "wall": ["plaster", "d8785a", 0.3], "high": [1.3, "fret", "ffffff", -1.0], "floor": ["greystone", "d8d0b8", 0.35], "ceil": ["mossstone", "c8c0a0", 0.38], "trim": ["palestone", "ffe8c0"], "frame": ["carving", "fff4d8"], "beam": ["carving", "f0e8c8"], "arch": "step"},
			"red": {"low": [1.0, "carving", "f0e8c8", -1.0], "wall": ["fret", "ffffff", -1.0], "floor": ["greentile", "ffffff", 0.35], "ceil": ["plaster", "b8503a", 0.3], "trim": ["greentile", "c8ffe0"], "frame": ["greentile", "d8ffe8"], "beam": ["carving", "f0e8c8"], "arch": "step"},
			"cave": {"wall": ["rock", "f0e8d8", 0.2], "floor": ["rock", "d8ccb0", 0.2], "ceil": ["rock", "c8bca0", 0.2], "trim": ["rock", "ffffff"], "arch": "step"}},
		"rooms": [["way", -2.4, 20, 2.4, 30, 0, 4.0], ["hall", -8, 3, 8, 19, 0, 6.2, "beams"], ["hall", -20, 5, -9, 17, 0, 4.8], ["hall", 9, 5, 20, 17, 0, 4.8], ["way", -2, -11, 2, 2, [5, 0], 4], ["red", -7, -26, 7, -12, 5, 5.4, "beams"], ["cave", 8, -28, 22, -12, 5, 6.5, "sky"]],
		"doors": [[0, 30.5, 3, 3.2, "out"], [0, 19.5, 3, 3.3], [-8.5, 11, 2.8, 3.2], [8.5, 11, 2.8, 3.2], [0, 2.5, 3, 3.6, "gate"], [0, -11.5, 3, 3.4], [7.5, -20, 2.8, 3.2]],
		"gate": ["calendar", "ffffff"], "leaf": ["greenwood", "ffffff"],
		"riddle": {"kind": "fires", "icon": "i_jadekey", "at": [[-6.6, 4.6], [-18.6, 15.6], [18.6, 15.6]], "look": ["greentile", "c8ffe0"], "flame": "7affb0", "tip": "light the jade bowl", "goal": "Light the jade bowls", "short": "Jade bowls", "more": "Green light dances on the walls. %d more to light.", "shut": "The round stone will not roll. Three jade bowls must burn first.", "opened": "The great round stone sinks away. Cool air comes down the stairs.", "help": "Light the three jade bowls: here beside the round stone, in the room of the corn, and in the room of the ball game."},
		"chest": [-5.0, -23.6, 0.4], "back": [20.2, -26.2, 0.0],
		"coins": [[0, 25], [0, 21.5], [-4, 14], [4, 14], [-4, 8], [4, 8], [-13, 7], [-16, 13], [13, 8], [16, 13.4], [0, -2], [0, -7], [4.6, -14], [10, -14], [18.6, -25.6]],
		"keeper": ["Don Mateo", "x2", 3.0, 15.8, ["Every spring the evening sun paints a snake of shadow on the pyramid's stairs.", "Hot chocolate is an old Mexican idea. They drank it with chilli!", "Listen to the stones. People carried every one of them here without a single cart."]]},
	"maldives": {
		"title": "HOTEL TIDE", "sub": "The only hotel with a cellar in the sea", "door": [60.0, 112.9, 0.0], "tag": "Hotel Tide",
		"start": [0, 15.6], "light": "f0f8ff", "glow": 0.76, "fog": "2f8fc0", "mist": 0.004,
		"look": {
			"lobby": {"low": [1.1, "panel", "8fd4dc", -1.0], "wall": ["damask", "fdf2dc", 0.5], "high": [0.5, "seagold", "ffffff", -1.0], "floor": ["seagold", "ffffff", 0.28], "ceil": ["whitewood", "ffffff", 0.4], "trim": ["", "f8f2e6"], "frame": ["", "f8f2e6"], "arch": "round"},
			"rest": {"low": [1.0, "panel", "f4a890", -1.0], "wall": ["damask", "fff0d8", 0.5], "floor": ["planks", "f0d8b0", 0.4], "ceil": ["whitewood", "ffffff", 0.4], "trim": ["", "f8f2e6"], "frame": ["", "f8f2e6"], "arch": "round"},
			"way": {"wall": ["seagold", "a8dce4", 0.28], "floor": ["palestone", "d8ecec", 0.4], "ceil": ["whitewood", "bfe4ec", 0.4], "trim": ["", "f8f2e6"], "arch": "round"},
			"sea": {"low": [0.5, "seagold", "a8dce4", -1.0], "wall": ["reef", "ffffff", -2.0, 0.55], "floor": ["seagold", "8fc8d8", 0.28], "ceil": ["", "2f9fcc", 1, 0.55], "trim": ["whitewood", "d8f0f4"], "gable": ["", "2a86b8", 1, 0.5], "beam": ["", "f8f2e6"], "arch": "round", "dome": ["reef", "ffffff", 1.0, 0.45]}},
		"rooms": [["lobby", -8, 4, 8, 18, 5, 6, "coffer"], ["rest", -20, 6, -9, 16, 5, 4.6, "beams"], ["rest", 9, 6, 20, 16, 5, 4.6, "beams"], ["way", -2, -8, 2, 3, [0, 5], 4], ["sea", -2.2, -22, 2.2, -9, 0, 3.0, "vault"], ["sea", -8, -39, 8, -23, 0, 5.0, "dome"]],
		"doors": [[0, 18.5, 3, 3.4, "out"], [-8.5, 11, 2.8, 3.2], [8.5, 11, 2.8, 3.2], [0, 3.5, 3, 3.4], [0, -8.5, 2.8, 2.9], [0, -22.5, 2.8, 2.9, "gate"]],
		"gate": ["seagold", "7fd0dc"], "leaf": ["bluewood", "ffffff"],
		"riddle": {"kind": "find", "item": "i_crystal", "size": 0.9, "glow": "8fe8ff", "icon": "i_crystal", "at": [[-18.6, 14.6], [18.6, 7.4], [-1.2, -19.6]], "tip": "pick up the sea pearl", "goal": "Find the sea pearls", "short": "Sea pearls", "more": "A pearl! %d more to find.", "shut": "The shell door needs three sea pearls.", "opened": "The three pearls sing, and the shell door opens.", "help": "Our shell door lost its three pearls. One rolled into the dining room, one into the reading room, and one down into the glass tunnel!"},
		"chest": [0, -35.4, 0.0], "back": [6.0, -36.6, 0.0],
		"coins": [[-4, 14], [4, 14], [-6, 6], [6, 6], [-12, 8], [-16, 11], [12, 14], [17, 12], [0, 0], [0, -5], [0, -12], [0, -17], [-5, -28], [5, -28], [-5, -34]],
		"keeper": ["Mrs. Shell", "m3", 3.2, 9.4, ["Most of our islands rise less than two metres out of the sea.", "At night the plankton glows. Then the whole beach looks like a sky.", "A giant clam can live a hundred years. The one downstairs is very polite."]]},
	"norway": {
		"title": "THE OLD STAVE CHURCH", "sub": "And the hall nobody talks about, below it", "door": [-60.0, 16.5, 0.0], "tag": "The Old Stave Church",
		"start": [0, 17.6], "light": "ffecd8", "glow": 0.56, "fog": "3a2a20", "mist": 0.004,
		"look": {
			"nave": {"low": [1.0, "planks", "a87848", 0.45], "wall": ["greywood", "f0d4b0", 0.35], "high": [1.3, "knot", "ffffff", -2.0], "floor": ["greywood", "d8b890", 0.4], "ceil": ["planks", "b88858", 0.4], "trim": ["darkwood", "f0c090"], "frame": ["knot", "ffe0b8"], "beam": ["darkwood", "ffd0a0"], "arch": "round", "rise": 4.2},
			"side": {"low": [1.0, "planks", "a87848", 0.45], "wall": ["greywood", "f0d4b0", 0.35], "high": [0.9, "knot", "ffffff", -2.0], "floor": ["greywood", "d8b890", 0.4], "ceil": ["planks", "b88858", 0.4], "trim": ["darkwood", "f0c090"], "frame": ["knot", "ffe0b8"], "arch": "round"},
			"way": {"wall": ["greystone", "d8c8b8", 0.4], "floor": ["greystone", "c8b8a8", 0.4], "ceil": ["planks", "a87848", 0.4], "trim": ["darkwood", "f0c090"], "arch": "round"},
			"hall": {"low": [1.2, "greystone", "c8b8a8", 0.4], "wall": ["greywood", "e8ccac", 0.35], "high": [1.3, "knot", "ffffff", -2.0], "floor": ["darkstone", "e0d0c0", 0.35], "ceil": ["thatch", "e0c090", 0.35], "trim": ["darkwood", "f0c090"], "frame": ["knot", "ffe0b8"], "beam": ["darkwood", "ffd0a0"], "arch": "round", "rise": 3.6}},
		"rooms": [["nave", -6, 2, 6, 20, 5, 6.4, "gable"], ["side", -16, 6, -7, 15, 5, 4.8, "beams"], ["side", 7, 6, 16, 15, 5, 4.8, "beams"], ["way", -2, -10, 2, 1, [0, 5], 4], ["hall", -8, -33, 8, -11, 0, 5.0, "gable"], ["hall", -7, -52, 7, -34, 0, 6.0, "gable"]],
		"doors": [[0, 20.5, 2.8, 3.3, "out"], [-6.5, 10.5, 2.6, 3.2], [6.5, 10.5, 2.6, 3.2], [0, 1.5, 3, 3.4], [0, -10.5, 3, 3.4], [0, -33.5, 3.4, 3.6, "gate"]],
		"gate": ["knot", "ffd8a8"], "leaf": ["door_red", "ffffff"],
		"riddle": {"kind": "fires", "icon": "i_torch", "at": [[-14.6, 13.6], [14.6, 13.6], [-6.4, -31.4]], "look": ["", "5a5a62"], "tip": "light the iron fire bowl", "goal": "Light the iron bowls", "short": "Iron bowls", "more": "Warm light runs along the carvings. %d more to light.", "shut": "The carved dragons hold the door. Light the three iron bowls first.", "opened": "The dragons let go of the door. Something long and old lies behind it.", "help": "The dragons on the lower door only sleep when three iron bowls burn: in the bell room, in the weaving room, and at the end of the long hall."},
		"chest": [4.6, -50.0, 0.0], "back": [-5.0, -50.2, 0.0],
		"coins": [[-4.6, 17], [4.6, 17], [0, 7], [-9, 8], [-13, 8], [9, 8], [13, 9], [0, -3], [0, -7], [-5, -15], [5, -15], [-5, -24], [5, -24], [-5.4, -38], [5.4, -44]],
		"keeper": ["Old Sigrid", "n1", 3.4, 5.6, ["The great posts are called staves. That is how these churches got their name.", "Some stave churches have been standing for more than 800 years.", "The dragon heads on the roof are there to frighten bad things away. It works on cats, too."]]},
	"brazil": {
		"title": "INSIDE THE GREAT TREE", "sub": "It has been growing a house for a thousand years", "door": [108.0, 60.9, 0.0], "porch": [108.0, 58.4], "tag": "The Great Tree",
		"start": [0, 15.6], "light": "e4f4d0", "glow": 0.68, "fog": "1f4a34", "mist": 0.008,
		"look": {
			"root": {"wall": ["bark", "f0c090", 0.28], "floor": ["mud", "e0b080", 0.3], "ceil": ["bark", "b88858", 0.28], "trim": ["bark", "ffd8a8"], "arch": "round"},
			"tree": {"low": [0.9, "mossstone", "c0e0a0", 0.4], "wall": ["bark", "ffd0a0", 0.28], "floor": ["planks", "e0b080", 0.4], "ceil": ["bark", "c89868", 0.28], "trim": ["bark", "ffd8a8"], "beam": ["bark", "f0c090"], "arch": "round", "dome": ["rings", "ffe8c0", 1.0, 0.12]},
			"top": {"low": [1.0, "bark", "ffd8a8", 0.4], "wall": ["jungle", "c8e8a0", 0.3], "floor": ["planks", "e8c090", 0.4], "ceil": ["jungle", "b8e090", 0.3], "trim": ["bark", "ffd8a8"], "beam": ["bark", "ffd8a8"], "arch": "round"}},
		"rooms": [["root", -5, 8, 5, 18, 0, 3.4, "vault"], ["root", -2, -4, 2, 7, [4, 0], 4], ["tree", -8, -21, 8, -5, 4, 4.6, "dome"], ["tree", -19, -18, -9, -8, 4, 4.4, "vault"], ["tree", 9, -18, 19, -8, 4, 4.4, "vault"], ["root", -2, -33, 2, -22, [8, 4], 4], ["top", -7, -48, 7, -34, 8, 4.2, "vault"]],
		"doors": [[0, 18.5, 2.8, 3.0, "out"], [0, 7.5, 3, 3.0], [0, -4.5, 3, 3.3], [-8.5, -13, 2.6, 3.0], [8.5, -13, 2.6, 3.0], [0, -21.5, 3, 3.3, "gate"], [0, -33.5, 3, 3.3]],
		"gate": ["jungle", "d8ffb0"], "leaf": ["door_green", "ffffff"],
		"riddle": {"kind": "order", "icon": "i_seed", "at": [[-5.6, -8.0], [5.6, -18.4], [5.6, -8.0], [-5.6, -18.4]], "colors": ["ff8a4a", "ffd84a", "5ae0d0", "ff7ac0"], "sizes": [0.8, 1.35, 0.5, 1.75], "names": ["orange", "yellow", "blue", "pink"], "order": [2, 0, 1, 3], "look": ["bark", "ffd8a8"], "tip": "tap the %s mushroom", "goal": "Wake the singing mushrooms", "short": "Mushrooms", "more": "It sings! %d more.", "wrong": "Oh no. They all stop singing. Start again with the smallest one.", "shut": "The leaves are woven shut. They only open for a song.", "opened": "The song climbs up the trunk, and the leaves open.", "help": "Four mushrooms sing here. The smallest always starts, then the next bigger one, and the biggest comes last. Tap them in that order!"},
		"chest": [0, -45.6, 0.0], "back": [5.2, -46.0, 0.0],
		"coins": [[-3, 13], [3, 13], [0, 5], [0, 0], [-3, -13], [3, -13], [0, -18.4], [-12, -10], [-16, -15.6], [12, -15.6], [16, -10], [0, -26], [0, -30], [-4, -38], [4, -38]],
		"keeper": ["Professor Clara", "b2", 2.6, -10.6, ["The tallest rainforest trees grow as high as a house with twenty floors.", "Some mushrooms in Brazil really glow green at night. I have seen them!", "One single big tree can be home to dozens of kinds of ants. Mind your sandwich."]]},
	"egypt": {
		"title": "THE GREAT PYRAMID", "sub": "The tomb of a king who loved the stars", "door": [-160.0, -69.6, 0.0], "tag": "The Great Pyramid",
		"start": [0, 34], "light": "ffd9a0", "glow": 0.44, "fog": "6a4020", "mist": 0.006,
		"look": {
			"way": {"wall": ["sandstone", "f0d8ac", 0.4], "floor": ["palestone", "e2c48e", 0.4], "ceil": ["sandstone", "c9a878", 0.4], "trim": ["palestone", "f0d4a0"], "frame": ["palestone", "f6deb0"]},
			"hall": {"low": [1.1, "sandstone", "d8b27c", 0.4], "wall": ["tombwall", "ffffff", -2.0], "high": [1.1, "glyph", "ffffff", -1.0], "floor": ["palestone", "e8cc98", 0.35], "ceil": ["starceil", "ffffff", 0.36], "trim": ["palestone", "f0d4a0"], "frame": ["palestone", "f6deb0"], "beam": ["glyph", "ffffff"]},
			"side": {"low": [0.9, "sandstone", "d8b27c", 0.4], "wall": ["glyph", "fff4e0", -1.0], "floor": ["palestone", "dcbc88", 0.35], "ceil": ["sandstone", "c9a878", 0.4], "trim": ["palestone", "f0d4a0"], "frame": ["palestone", "f6deb0"]},
			"king": {"low": [1.0, "goldtile", "f0d080", 0.5], "wall": ["tombwall", "fff0d0", -2.0], "high": [0.8, "glyph", "ffffff", -1.0], "floor": ["darkstone", "b8a8a0", 0.35], "ceil": ["starceil", "ffffff", 0.36], "trim": ["goldtile", "ffe090"], "frame": ["goldtile", "ffe8a8"], "gable": ["starceil", "ffffff", 0.36], "beam": ["goldtile", "ffe090"], "rise": 2.6}},
		"rooms": [["way", -3, 30, 3, 36, 5, 4.2], ["way", -2, 19, 2, 29, [1, 5], 3.8], ["hall", -9, 0, 9, 18, 1, 7, "beams"], ["side", -21, 3, -10, 15, 1, 5.4], ["side", 10, 4, 20, 14, 1, 4.8], ["way", -2, -8, 2, -1, [0, 1], 4.0], ["king", -8, -24, 8, -9, 0, 5.4, "vault"], ["side", 9, -21, 18, -12, 0, 4.4]],
		"doors": [[0, 36.5, 3, 3.3, "out"], [0, 29.5, 3, 3.2], [0, 18.5, 3, 3.4], [-9.5, 9, 2.6, 3.2], [9.5, 9, 2.6, 3.2], [0, -0.5, 3.2, 3.6, "gate"], [0, -8.5, 3, 3.4], [8.5, -16.5, 2.4, 3.0]],
		"gate": ["scarabdoor", "ffffff"], "leaf": ["bluewood", "ffffff"],
		"riddle": {"kind": "fires", "at": [[-7.2, 1.8], [-19.6, 13.4], [18.6, 12.6]], "look": ["goldtile", "e8c070"], "tip": "light the fire bowl", "goal": "Light the fire bowls", "short": "Fire bowls", "icon": "i_torch", "more": "The flame wakes up. %d more to light.", "shut": "The winged door will not move. Three fire bowls must burn first.", "opened": "The winged door sinks into the ground. The king is waiting.", "help": "Three fire bowls stood here for the king: one beside the great door, one by the sun boat, one by the offerings. Light all three!"},
		"chest": [14.6, -19.4, 0.0], "back": [16.4, -13.4, 0.0],
		"coins": [[0, 26], [0, 22], [-6, 9], [6, 9], [0, 12], [0, 4], [-15, 13], [-12, 4.4], [12, 5.4], [18.4, 6], [0, -4.5], [-5.6, -11], [5.6, -11], [-5, -21.5], [11, -14]],
		"keeper": ["Dr. Nadia", "e2", 4.4, 15.2, ["The painters worked by the light of oil lamps. Imagine all those tiny lines!", "Look up! The ceiling is the night sky, so the king could always see the stars.", "The whole pyramid is made of more than two million blocks of stone."]]},
}

# ------------------------------------------------------------ Egypt

func egypt() -> void:
	var gold: String = h.key("goldtile", "ffe090")
	var shine: String = h.key("", "f0b83c", 0.18)
	var stone: String = h.key("palestone", "f0d4a0")
	var glyph: String = h.key("glyph")
	var blue: String = h.key("", "2f5f9a")
	for q in [[-2.94, 33, PI / 2], [2.94, 33, -PI / 2], [-1.94, 25, PI / 2], [1.94, 25, -PI / 2], [-1.94, 21, PI / 2], [1.94, 21, -PI / 2]]:
		h.torch(q[0], h.floor_of(h.room_at(q[0], q[1]), q[0], q[1]) + 1.9, q[1], q[2])
	# the hall of columns
	for z in [2.6, 6.6, 11.4, 15.4]:
		for x in [-4.3, 4.3]:
			h.pillar(glyph, x, 1, z, 6.7, 0.62, stone, "lotus")
	for q in [[-8.94, 4, PI / 2], [-8.94, 14, PI / 2], [8.94, 4, -PI / 2], [8.94, 14, -PI / 2]]:
		h.torch(q[0], 3.0, q[1], q[2], gold)
	h.carpet(h.key("headcloth", "ffffff"), 0, 1, 8.6, 1.9, 15.6, 0.32)
	for x in [-2.6, 2.6]:
		h.torch(x, 3.2, 0.06, 0.0, gold)
	h.note(2.9, 15.6, 0.0, "the Great Pyramid", "The Great Pyramid is about 4,500 years old. For more than 3,800 years no taller building stood anywhere in the world.")
	# the boat of the sun
	h.stage(stone, -15.5, 1, 9, 9.6, 3.0, 0.35)
	boat(Vector3(-15.5, 2.0, 9), 9.0, 1.9, h.key("planks", "e8b878"), h.key("", "2f6f86"))
	h.solid(-15.5, 9, 4.2, 0.9, 1, 3.2)
	for x in [-18.6, -12.4]:
		h.box(stone, Vector3(x, 1.6, 9), Vector3(0.5, 0.6, 1.6))
	h.box(h.key("planks", "d8a060"), Vector3(-15.5, 3.1, 9), Vector3(2.4, 1.3, 1.3), 0.6)
	h.box(shine, Vector3(-15.5, 3.8, 9), Vector3(2.7, 0.12, 1.6))
	for k in 4:
		h.rod(h.key("planks", "c89050"), Vector3(-18.0 + k * 1.6, 2.9, 9.9), Vector3(-18.6 + k * 1.6, 1.2, 10.9), 0.04)
	h.note(-11.2, 6.4, -PI / 2, "the sun boat", "Beside the real pyramid a whole ship of cedar wood lay hidden in a pit, taken apart into 1,224 pieces. It took years to put it together again.")
	h.torch(-20.94, 3.0, 9, PI / 2, gold)
	h.torch(-15.5, 3.0, 3.06, 0.0, gold)
	h.torch(-13.0, 3.0, 14.94, PI, gold)
	# gifts for the king
	for q in [[12.0, 13.2, 0.9, 0.30, "b5653f"], [12.9, 13.3, 1.2, 0.36, "d8a060"], [14.0, 13.2, 0.8, 0.30, "a8553a"], [19.2, 5.2, 1.3, 0.40, "c8784a"], [18.2, 4.8, 0.9, 0.32, "e0b070"], [11.0, 4.9, 1.1, 0.36, "b5653f"]]:
		h.jar(h.key("plaster", q[4]), q[0], 1, q[1], q[2], q[3], blue)
	h.stage(stone, 19.0, 1, 9, 1.6, 4.4, 0.9)
	for k in 5:
		var z := 7.4 + k * 0.8
		match k % 3:
			0: h.ball(h.key("", "c8502f"), Vector3(18.9, 2.05, z), Vector3(0.34, 0.30, 0.34))
			1: h.jar(shine, 18.9, 1.9, z, 0.45, 0.16)
			2: h.box(h.key("plaster", "e0b070"), Vector3(18.9, 2.0, z), Vector3(0.5, 0.2, 0.34))
	h.framed(h.key("scarabdoor"), Vector3(15, 3.7, 4.0), 0.0, 1.7, 2.3, gold)
	h.torch(12.6, 3.0, 4.06, 0.0, gold)
	h.torch(17.4, 3.0, 4.06, 0.0, gold)
	h.torch(15.0, 3.0, 13.94, PI, gold)
	h.note(11.6, 10.9, PI / 2, "the ankh", "The sign that looks like a cross with a loop is called ankh. In the old writing it means life.")
	# the king
	for z in [-3.2, -6.4]:
		h.torch(-1.94, h.floor_of(h.rooms[5], 0, z) + 1.9, z, PI / 2, gold)
		h.torch(1.94, h.floor_of(h.rooms[5], 0, z) + 1.9, z, -PI / 2, gold)
	h.stage(stone, 0, 0, -18, 7.0, 5.0, 0.3)
	h.stage(gold, 0, 0.3, -18, 5.4, 3.6, 0.3)
	coffin(Vector3(0, 0.6, -18), gold, shine, blue)
	for x in [-4.6, 4.6]:
		for z in [-14.0, -21.6]:
			h.pillar(gold, x, 0, z, 5.4, 0.42, stone, "lotus")
	for q in [[-2.0, -20.6], [-1.0, -21.0], [1.0, -21.0], [2.0, -20.6]]:
		h.jar(h.key("palestone", "fff0d0"), q[0], 0.3 if absf(q[0]) < 1.5 else 0.0, q[1], 0.9, 0.26, blue)
		h.ball(h.key("", "2a2420"), Vector3(q[0], (1.3 if absf(q[0]) < 1.5 else 1.0), q[1]), Vector3(0.28, 0.34, 0.30))
	h.framed(h.key("calendar", "ffd890", 0.12), Vector3(0, 3.5, -24.0), 0.0, 3.0, 3.0, gold, 0.2)
	for q in [[-7.94, -12, PI / 2], [-7.94, -17, PI / 2], [7.94, -12, -PI / 2], [7.94, -21, -PI / 2]]:
		h.torch(q[0], 2.6, q[1], q[2], gold)
	h.torch(-3.0, 2.8, -23.94, 0.0, gold)
	h.torch(3.0, 2.8, -23.94, 0.0, gold)
	h.note(3.4, -12.0, 0.0, "the stars on the ceiling", "In real tombs the ceilings are blue with rows of golden stars. The kings hoped to live among the stars that never set.")
	# the star door: it leads on to the hidden room
	var y := 0.0
	h.framed(h.key("nightsky", "ffffff", 0.5), Vector3(-7.96, 1.75, -21.6), PI / 2, 2.0, 3.2, shine, 0.22)
	h.lamp(Vector3(-6.6, 2.0, -21.6), "8fb0ff", 6.0, 1.6)
	h.use_spot(Vector3(-6.9, y, -21.6), 2.0, "step into the painted night sky", func(): h.star_door())
	# the treasure room
	heap(Vector3(11.0, 0, -20.0), 1.5, 0.8, shine)
	heap(Vector3(17.0, 0, -19.6), 1.1, 0.6, shine)
	h.post(11.0, -20.0, 1.0, 0, 0.7)
	for k in 3:
		h.box(gold, Vector3(10.0 + k * 0.9, 0.25, -12.7), Vector3(0.8, 0.5, 0.6))
	h.box(gold, Vector3(10.4, 0.75, -12.7), Vector3(0.8, 0.5, 0.6))
	h.solid(10.9, -12.7, 1.3, 0.35, 0, 1.0)
	h.framed(h.key("paintC"), Vector3(17.94, 2.3, -16.5), -PI / 2, 2.2, 1.6, gold)
	h.torch(13.5, 2.4, -20.94, 0.0, gold)
	h.torch(12.0, 2.4, -12.06, PI, gold)

func boat(c: Vector3, L: float, W: float, wood: String, edge: String) -> void:
	var N := 16
	var sec := func(t: float, s: float) -> Vector3:          # s from -1 over the keel to 1
		var w := W * 0.5 * pow(maxf(0.0, sin(PI * t)), 0.6)
		var lift := pow(absf(2 * t - 1), 3.0) * 1.7
		return c + Vector3((t - 0.5) * L, lift + 0.95 * pow(absf(s), 2.2) * (0.35 + 0.65 * sin(PI * t)), s * w)
	for i in N:
		for j in 8:
			var a := float(i) / N
			var b := float(i + 1) / N
			var s0 := -1.0 + j * 0.25
			var s1 := s0 + 0.25
			var p := [sec.call(a, s0), sec.call(b, s0), sec.call(b, s1), sec.call(a, s1)]
			var n: Vector3 = (p[1] - p[0]).cross(p[3] - p[0]).normalized()
			if n.y > 0:
				n = -n
			var uv := [Vector2(a * L, s0) * 0.4, Vector2(b * L, s0) * 0.4, Vector2(b * L, s1) * 0.4, Vector2(a * L, s1) * 0.4]
			h.face(wood, p, [n], uv, [])
			h.face(wood, p.map(func(q): return q + Vector3(0, 0.03, 0)), [-n], uv, [])
		for s in [-1.0, 1.0]:
			h.bar(edge, sec.call(float(i) / N, s), sec.call(float(i + 1) / N, s), 0.10, 0.12)

func heap(c: Vector3, r: float, tall: float, k: String) -> void:
	var p := []
	for i in 7:
		var a := i / 6.0
		p.append([r * (1.0 - a) * (1.0 + 0.10 * (i % 2)), tall * (1 - pow(1 - a, 1.7))])
	h.lathe(k, c, p, 14, Vector2(3, 1), false)
	var R := RandomNumberGenerator.new()
	R.seed = int(c.x * 10 + c.z)
	for i in 26:
		var a := R.randf() * TAU
		var d := R.randf() * r * 1.15
		var y := tall * (1 - pow(minf(1, d / r), 1.5)) + 0.04
		h.lathe(k, c + Vector3(cos(a) * d, maxf(0.03, y), sin(a) * d), [[0.0, -0.02], [0.13, -0.02], [0.13, 0.02], [0.0, 0.02]], 9, Vector2.ONE, false, Basis(Vector3(cos(a), 0, sin(a)), R.randf_range(-0.7, 0.7)))
	for i in 5:
		var a := R.randf() * TAU
		h.ball(h.key("", ["c8302f", "2f8a5a", "2f5fb0", "f4f0e0", "8a4fb0"][i], 0.25), c + Vector3(cos(a) * r * 0.5, tall * 0.62, sin(a) * r * 0.5), Vector3.ONE * 0.18, 8)

func coffin(o: Vector3, gold: String, shine: String, blue: String) -> void:
	h.box(h.key("palestone", "fff0d0"), o + Vector3(0, 0.35, 0), Vector3(1.9, 0.7, 3.5))
	h.solid(o.x, o.z, 0.95, 1.75, o.y, o.y + 1.5)
	var stripe: String = h.key("headcloth")
	h.lathe(shine, o + Vector3(0, 0.78, 0), [[0.0, 0.0], [0.42, 0.10], [0.60, 0.7], [0.72, 1.6], [0.62, 2.15], [0.36, 2.35]], 20, Vector2(4, 1), true, Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 0.72, 0)) * Basis.IDENTITY)
	var B := Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 0.72, 0))
	for k in 5:
		h.lathe(blue if k % 2 == 0 else h.key("", "b9502c"), o + Vector3(0, 0.78, 0), [[0.52 + k * 0.045, 0.45 + k * 0.24], [0.54 + k * 0.045, 0.53 + k * 0.24]], 20, Vector2.ONE, false, Basis(B.x * 1.03, B.y, B.z * 1.03))
	h.ball(stripe, o + Vector3(0, 0.98, -0.98 - 0.9), Vector3(1.12, 0.92, 0.90))
	h.ball(shine, o + Vector3(0, 1.18, -1.84), Vector3(0.62, 0.62, 0.74))
	for s in [-1.0, 1.0]:
		h.box(stripe, o + Vector3(s * 0.44, 1.10, -1.28), Vector3(0.26, 0.26, 0.9), 1.0)
		h.ball(h.key("", "ffffff"), o + Vector3(s * 0.14, 1.46, -1.90), Vector3(0.16, 0.06, 0.10), 8)
		h.ball(h.key("", "14100e"), o + Vector3(s * 0.14, 1.485, -1.90), Vector3(0.07, 0.04, 0.08), 8)
	h.rod(shine, o + Vector3(0, 1.42, -1.62), o + Vector3(0, 1.50, -1.30), 0.06, 0.03)
	h.bar(blue, o + Vector3(-0.36, 1.42, -0.98), o + Vector3(0.28, 1.50, -0.42), 0.07, 0.05)
	h.bar(blue, o + Vector3(0.36, 1.42, -0.98), o + Vector3(-0.28, 1.50, -0.42), 0.07, 0.05)

# ------------------------------------------------------------ Maldives: the hotel with a cellar in the sea

func maldives() -> void:
	var white: String = h.key("", "fbf5ea")
	var blue: String = h.key("bluewood")
	var gold: String = h.key("", "e0b04c")
	var coral: String = h.key("", "f08a6a")
	var aqua: String = h.key("", "3f9fb0")
	h.chandelier(0, 9.4, 11, 1.7, 10, gold, 1.6)
	h.carpet(h.key("carpetB"), 0, 5, 10.6, 2.4, 12.6, 0.42)
	# the front desk
	h.box(h.key("panel", "6fc0cc"), Vector3(5.4, 5.55, 8.2), Vector3(0.7, 1.1, 4.6), 0.9)
	h.box(h.key("marble"), Vector3(5.4, 6.13, 8.2), Vector3(0.95, 0.08, 4.9))
	h.solid(5.4, 8.2, 0.45, 2.4, 5, 6.2)
	h.lathe(gold, Vector3(5.3, 6.17, 9.6), [[0.13, 0.0], [0.12, 0.05], [0.05, 0.12], [0.0, 0.13]], 14)
	h.box(h.key("", "7a2f2a"), Vector3(5.4, 6.2, 7.6), Vector3(0.36, 0.06, 0.5), 1.0, 0.2)
	h.box(h.key("darkwood"), Vector3(7.94, 7.3, 8.2), Vector3(0.12, 1.7, 3.0))
	for i in 5:
		for j in 3:
			h.box(h.key("planks"), Vector3(7.86, 6.75 + j * 0.52, 7.1 + i * 0.55), Vector3(0.10, 0.06, 0.42), 1.0)
			if (i + j) % 4 != 1:
				h.box(gold, Vector3(7.84, 6.62 + j * 0.52, 7.1 + i * 0.55), Vector3(0.03, 0.18, 0.06), 1.0)
	for q in [[-7.2, 17.2], [7.2, 17.2], [-7.2, 4.8], [7.3, 4.8]]:
		h.plant(q[0], 5, q[1], 1.5, "frond", "f4f0e4")
	h.sofa(coral, -5.8, 5, 14.6, PI / 2, 2.4)
	h.sofa(aqua, -5.8, 5, 7.6, PI / 2, 2.4)
	h.table(white, -4.2, 5, 14.6, 0.9, 1.3, 0.45)
	h.framed(h.key("paintA"), Vector3(-7.94, 8.0, 14.6), PI / 2, 1.9, 1.4, gold)
	h.framed(h.key("photo:maldives"), Vector3(-7.94, 8.0, 7.6), PI / 2, 1.9, 1.4, gold)
	for x in [-3.4, 3.4]:
		h.pillar(h.key("plaster", "fff6e6"), x, 5, 5.0, 5.7, 0.30, white)
		h.pillar(h.key("plaster", "fff6e6"), x, 5, 16.8, 5.7, 0.30, white)
	h.note(-2.6, 5.6, 0.0, "the flat country", "The Maldives are the flattest country on Earth. Even the highest natural hill is only about as high as a house wall: less than three metres.")
	# dining room
	for z in [8.0, 11.0, 14.0]:
		h.window("photo:maldives", -19.96, 7.0, z, PI / 2, 1.7, 2.0, white, 0.75, "fff0d0")
	for q in [[-16.6, 8.4], [-16.6, 13.4], [-12.2, 13.6]]:
		h.lathe(h.key("", "fffaf0"), Vector3(q[0], 5, q[1]), [[0.10, 0.0], [0.10, 0.72], [0.80, 0.74], [0.82, 0.50]], 18, Vector2(4, 1))
		h.lathe(h.key("", "fffaf0"), Vector3(q[0], 5, q[1]), [[0.82, 0.50], [0.80, 0.75], [0.0, 0.76]], 18, Vector2(4, 1))
		h.post(q[0], q[1], 0.8, 5, 5.76)
		for k in 3:
			var a: float = k * TAU / 3 + 0.5
			h.chair(white, q[0] + cos(a) * 1.2, 5, q[1] + sin(a) * 1.2, atan2(-cos(a), -sin(a)), coral)
		h.lathe(h.key("", "ffffff"), Vector3(q[0] + 0.3, 5.77, q[1]), [[0.0, 0.0], [0.12, 0.0], [0.22, 0.04], [0.0, 0.03]], 14)
		h.ball(h.key("", "f0a030"), Vector3(q[0] + 0.3, 5.86, q[1]), Vector3(0.16, 0.14, 0.16))
		h.candle(Vector3(q[0] - 0.1, 5.77, q[1] + 0.1), 0.2)
	h.lamp(Vector3(-14.4, 8.6, 11), "ffd8a0", 9, 1.3)
	h.box(h.key("panel", "f4a890"), Vector3(-10.6, 5.5, 6.6), Vector3(2.6, 1.0, 0.8), 0.9)
	h.solid(-10.6, 6.6, 1.3, 0.4, 5, 6.1)
	for k in 5:
		h.ball(h.key("", ["f0a030", "e8d040", "d04030", "70b040", "f08050"][k]), Vector3(-11.6 + k * 0.5, 6.14, 6.6), Vector3(0.3, 0.28, 0.3))
	# reading room
	h.shelf(12.0, 5, 6.02, 0.0, 3.6, 3.0, white)
	h.shelf(16.4, 5, 6.02, 0.0, 3.6, 3.0, white)
	h.window("photo:maldives", 19.96, 7.0, 11, -PI / 2, 2.6, 2.1, white, 0.75, "fff0d0")
	h.sofa(aqua, 17.6, 5, 14.6, PI, 2.4)
	h.sofa(coral, 11.6, 5, 14.8, PI, 2.2)
	h.rug(h.key("rug"), 14.6, 5, 11.4, 5.0, 3.2)
	h.table(h.key("darkwood"), 14.6, 5, 11.4, 1.2, 0.8, 0.46)
	h.lathe(h.key("", "3f8fc0"), Vector3(14.6, 5.75, 11.4), [[0.0, -0.24], [0.17, -0.17], [0.24, 0.0], [0.17, 0.17], [0.0, 0.24]], 16, Vector2.ONE, true)
	h.framed(h.key("paintB"), Vector3(14.6, 7.6, 15.95), PI, 2.0, 1.5, gold)
	h.lamp(Vector3(14.6, 8.4, 11.2), "ffd8a0", 9, 1.3)
	h.plant(19.0, 5, 15.0, 1.3, "frond", "3f9fb0")
	h.note(17.2, 9.4, -PI / 2, "pearls", "When something tiny slips into a shell, the animal wraps it in thin shiny layers, one over the other. After some years it is a pearl.")
	# down into the sea
	for z in [1.0, -3.0, -6.6]:
		var y: float = h.floor_of(h.rooms[3], 0, z)
		h.torch(-1.94, y + 2.0, z, PI / 2, gold, "bfe8ff", 0.9)
		h.torch(1.94, y + 2.0, z, -PI / 2, gold, "bfe8ff", 0.9)
	for z in [-11.5, -15.5, -19.5]:
		h.lamp(Vector3(0, 2.6, z), "7fd8ff", 7, 1.2)
	for z in [-23.6, -38.4]:
		for x in [-7.2, 7.2]:
			h.ball(h.key("", "ff8a7a"), Vector3(x, 0.4, z), Vector3(1.4, 1.1, 1.4))
			for k in 5:
				h.rod(h.key("", ["ffb04a", "e85a9a", "b070e0"][k % 3]), Vector3(x, 0.4, z), Vector3(x + 0.7 * cos(k * 1.3), 1.9 + 0.3 * sin(k * 2.0), z + 0.7 * sin(k * 1.3)), 0.12, 0.05)
			h.post(x, z, 0.8, 0, 1.4)
	# the giant clam keeps the treasure
	h.stage(h.key("seagold", "9fdce8"), 0, 0, -35.2, 6.4, 5.0, 0.4)
	var pearl: String = h.key("marble", "ffe0ec", 0.12)
	for i in 9:
		var a := -1.25 + i * 0.3125
		h.bar(pearl, Vector3(sin(a) * 0.5, 0.75, -36.6), Vector3(sin(a) * 2.3, 1.0 + cos(a) * 2.4, -37.6), 0.62, 0.22)
		h.bar(h.key("", "e88ab0"), Vector3(sin(a) * 0.5, 0.62, -36.4), Vector3(sin(a) * 2.2, 0.62, -35.0 + cos(a) * 1.0), 0.56, 0.22)
	h.solid(0, -37.2, 2.0, 0.6, 0, 3)
	h.lamp(Vector3(0, 3.0, -33.6), "ffd0e8", 8, 1.4)
	h.lamp(Vector3(-5, 3.2, -30), "7fd8ff", 9, 1.3)
	h.lamp(Vector3(5, 3.2, -30), "7fd8ff", 9, 1.3)
	h.lamp(Vector3(0, 5.6, -28), "9fe8ff", 10, 1.3)
	var C := ["ffd24a", "ff8a4a", "ff6a8a", "7ae0ff", "ffffff", "b08aff", "ffd24a", "ff8a4a"]
	for i in 8:
		h.loose(Vector3(0, 2.6 + 0.45 * i, -30.5), func(): h.fish(C[i], 0.9 + 0.15 * (i % 3)), "swim", i)
	h.note(-3.6, -26.4, 0.0, "the coral reef", "A reef looks like stone, but it is alive. It is built by millions of tiny animals, each one no bigger than a grain of rice.")

# ------------------------------------------------------------ Norway: the stave church and the long hall

func norway() -> void:
	var dark: String = h.key("darkwood", "f0c090")
	var pine: String = h.key("planks", "d8a870")
	var iron: String = h.key("", "4a4a52")
	var knot: String = h.key("knot", "ffe0b8")
	var red: String = h.key("", "a8342f")
	for z in [4.4, 8.4, 12.6, 16.8]:
		for x in [-4.6, 4.6]:
			h.pillar(pine, x, 5, z, 6.4, 0.26, dark, "mast")
			h.torch(x * 0.94, 7.6, z, -PI / 2 if x > 0 else PI / 2, iron)
	for z in [9.8, 11.6, 13.4, 15.2]:
		for x in [-2.7, 2.7]:
			h.pew(pine, x, 5, z, 2.6)
	h.carpet(h.key("carpetR"), 0, 5, 11, 1.8, 14, 0.42)
	h.chandelier(0, 10.2, 11, 1.4, 8, iron, 3.0)
	h.tall_window("stain", -3.6, 7.0, 2.0, 0.0, 1.3, 3.2, dark, "round", 0.8)
	h.tall_window("stain", 3.6, 7.0, 2.0, 0.0, 1.3, 3.2, dark, "round", 0.8)
	h.framed(h.key("rosewin", "ffffff", 0.7), Vector3(0, 10.9, 2.0), 0.0, 1.9, 1.9, dark, 0.2)
	h.lamp(Vector3(0, 10.4, 3.6), "ffd0c0", 8, 1.2)
	h.note(-2.8, 5.4, 0.0, "the stave church", "Stave churches were built from wood, almost without iron nails. A thousand of them once stood in Norway. Only 28 are left.")
	# bell room
	h.loose(Vector3(-11.5, 8.9, 10.4), func():
		h.lathe(h.key("", "b8863a"), Vector3.ZERO, [[0.95, -1.7], [0.86, -1.55], [0.62, -0.9], [0.52, -0.35], [0.34, -0.08], [0.0, 0.0]], 24, Vector2(4, 1), true)
		h.lathe(h.key("", "8a5f24"), Vector3.ZERO, [[0.99, -1.72], [0.99, -1.58]], 24)
		h.rod(iron, Vector3(0, -1.0, 0), Vector3(0, -1.95, 0), 0.05)
		h.ball(iron, Vector3(0, -1.95, 0), Vector3.ONE * 0.26), "swing", 1.0)
	h.bar(dark, Vector3(-14.5, 9.0, 10.4), Vector3(-8.5, 9.0, 10.4), 0.34, 0.34)
	h.rod(h.key("", "d8b679"), Vector3(-10.4, 9.0, 10.4), Vector3(-10.3, 6.0, 10.4), 0.03)
	h.use_spot(Vector3(-10.4, 5, 10.4), 1.8, "ring the old bell", func(): Game.play("chime", 0.45); g_shake(0.12))
	h.window("photo:norway", -15.96, 7.2, 10.4, PI / 2, 1.8, 1.8, dark, 0.8)
	h.torch(-11.5, 7.2, 6.06, 0.0, iron)
	h.torch(-11.5, 7.2, 14.94, PI, iron)
	for q in [[-9.0, 14.2], [-9.9, 14.3], [-15.2, 7.0]]:
		h.barrel(q[0], 5, q[1])
	# weaving room
	for x in [-1.0, 1.0]:
		h.box(dark, Vector3(11.5 + x, 6.2, 6.5), Vector3(0.12, 2.4, 0.12))
	h.bar(dark, Vector3(10.4, 7.3, 6.5), Vector3(12.6, 7.3, 6.5), 0.14, 0.14)
	for i in 6:
		h.box(h.key("", ["a8342f", "f0e8da", "2f4a6a", "f0e8da", "d8a84a", "a8342f"][i]), Vector3(11.5, 5.5 + i * 0.28, 6.5), Vector3(1.8, 0.28, 0.04), 1.0)
	h.solid(11.5, 6.5, 1.1, 0.3, 5, 7.3)
	h.fireplace(h.key("greystone"), 15.98, 5, 10.5, -PI / 2, 2.4, 4.8)
	h.rug(h.key("rug"), 11.8, 5, 10.8, 3.6, 2.4)
	h.chair(pine, 12.6, 5, 9.0, 0.4, red)
	for i in 5:
		h.ball(h.key("", ["a8342f", "f0e8da", "2f4a6a", "d8a84a", "3f6a4a"][i]), Vector3(8.0 + 0.35 * (i % 3), 5.2 + 0.24 * (i / 3), 14.2), Vector3.ONE * 0.36)
	h.torch(11.0, 7.2, 14.94, PI, iron)
	h.note(8.4, 7.0, 0.0, "the dragons", "Dragon heads look down from the roofs of the old churches. People hoped they would scare away everything evil.")
	# down
	for z in [-2.0, -7.0]:
		var y: float = h.floor_of(h.rooms[3], 0, z)
		h.torch(-1.94, y + 2.0, z, PI / 2, iron)
		h.torch(1.94, y + 2.0, z, -PI / 2, iron)
	# the long hall with the long fire
	for z in [-13.6, -18.6, -23.6, -28.6]:
		for x in [-5.2, 5.2]:
			h.pillar(pine, x, 0, z, 5.0, 0.30, knot, "mast")
	for s in [-1.0, 1.0]:
		h.box(h.key("greystone", "b0a8a0"), Vector3(s * 0.95, 0.14, -21), Vector3(0.3, 0.28, 9.4))
		h.box(h.key("greystone", "b0a8a0"), Vector3(0, 0.14, -21 + s * 4.7), Vector3(2.2, 0.28, 0.3))
		h.table(pine, s * 3.2, 0, -21, 1.1, 8.0, 0.78, dark)
		for z in [-24.0, -21.0, -18.0]:
			h.box(pine, Vector3(s * 4.2, 0.42, z), Vector3(0.44, 0.10, 2.4))
			h.box(dark, Vector3(s * 4.2, 0.2, z), Vector3(0.3, 0.4, 0.2))
			h.lathe(h.key("", "8a5a34"), Vector3(s * 3.2, 0.78, z), [[0.0, 0.0], [0.10, 0.0], [0.24, 0.10], [0.20, 0.10], [0.0, 0.04]], 12)
			h.lathe(h.key("", "f0e0c0"), Vector3(s * 3.0, 0.78, z + 0.8), [[0.10, 0.0], [0.13, 0.26], [0.09, 0.26], [0.0, 0.05]], 10)
			h.ball(h.key("", "c8803a"), Vector3(s * 3.4, 0.92, z - 0.8), Vector3(0.5, 0.26, 0.3))
	h.box(h.key("", "2a1a14"), Vector3(0, 0.05, -21), Vector3(1.7, 0.10, 9.2))
	for i in 9:
		h.rod(h.key("bark"), Vector3(-0.5, 0.16, -25 + i), Vector3(0.5, 0.2, -24.6 + i), 0.09)
		h.flame(Vector3(0.2 * (i % 3 - 1), 0.35, -25 + i), 1.9)
		if i % 3 == 1:
			h.lamp(Vector3(0, 1.5, -25 + i), "ffa860", 10, 1.6)
	h.solid(0, -21, 1.1, 4.8, 0, 0.7)
	for i in 6:
		var z := -14.0 - i * 3.2
		for s in [-1.0, 1.0]:
			shield(Vector3(s * 7.9, 2.6, z), -PI / 2 if s > 0 else PI / 2, ["a8342f", "2f4a6a", "d8a84a", "3f6a4a", "f0e8da", "7a3a2a"][i])
	h.stage(pine, 0, 0, -30.8, 6.0, 3.2, 0.3)
	h.box(knot, Vector3(4.6, 1.5, -32.4), Vector3(1.4, 2.4, 0.2), 0.7)
	h.box(pine, Vector3(4.6, 0.6, -31.9), Vector3(1.4, 0.7, 1.0))
	h.solid(4.6, -32.0, 0.8, 0.7, 0, 2.6)
	h.torch(-4.0, 2.6, -32.94, 0.0, iron)
	h.note(-3.4, -12.6, PI, "the word starboard", "Viking ships were steered with one big oar on the right side, the steering board. That is why sailors still call the right side starboard.")
	# the ship
	h.prop("longship", 0, 0.4, -43, PI / 2, 1.0)
	for z in [-39, -43, -47]:
		h.box(dark, Vector3(0, 0.25, z), Vector3(3.0, 0.5, 0.4))
	for z in [-36.0, -42.0, -48.0]:
		for s in [-1.0, 1.0]:
			h.torch(s * 6.94, 2.8, z, -PI / 2 if s > 0 else PI / 2, iron)
	for i in 4:
		shield(Vector3(-5.2 + i * 3.4, 4.0, -51.94), 0.0, ["a8342f", "d8a84a", "2f4a6a", "f0e8da"][i])
	h.lamp(Vector3(0, 5, -43), "ffd8a8", 14, 1.4)
	h.barrel(-5.8, 0, -36.0)
	h.barrel(-5.0, 0, -35.2, 0.8)
	h.barrel(6.2, 0, -47.4)

func g_shake(k: float) -> void:
	h.g.shake = maxf(h.g.shake, k)

func shield(c: Vector3, yaw: float, col: String) -> void:
	var n := Vector3(sin(yaw), 0, cos(yaw))
	var U := Vector3(cos(yaw), 0, -sin(yaw))
	var B := Basis(U, n, U.cross(n))
	h.lathe(h.key("planks", col), c, [[0.62, 0.0], [0.62, 0.05], [0.0, 0.10]], 20, Vector2(1, 0.7), false, B)
	h.lathe(h.key("", "8a8a90"), c, [[0.60, 0.0], [0.60, 0.10], [0.68, 0.10], [0.68, 0.0]], 20, Vector2.ONE, false, B)
	h.ball(h.key("", "a8a8b0"), c + n * 0.10, Vector3.ONE * 0.32)
	for k in 2:
		h.bar(h.key("", "f0e8da" if col != "f0e8da" else "a8342f"), c + n * 0.09 + U.rotated(n, k * PI / 2 + PI / 4) * 0.56, c + n * 0.09 - U.rotated(n, k * PI / 2 + PI / 4) * 0.56, 0.10, 0.03)

# ------------------------------------------------------------ Brazil: inside the great tree

func porch_brazil() -> void:
	var bark: String = h.key("bark", "ffd8a8")
	h.box(bark, Vector3(-1.55, 1.6, -0.6), Vector3(0.7, 3.4, 2.6), 0.3)
	h.box(bark, Vector3(1.55, 1.6, -0.6), Vector3(0.7, 3.4, 2.6), 0.3)
	h.box(bark, Vector3(0, 3.35, -0.6), Vector3(4.0, 0.6, 2.8), 0.3)
	for i in 6:
		var a := bow_at(i / 5.0)
		h.rod(bark, Vector3(a.x * 2.2, 0.2 + a.y * 3.6, 0.7), Vector3(a.x * 3.6, -0.3, 0.9 + 0.3 * (i % 2)), 0.26, 0.12)
	h.pic(h.key("door_green"), Vector3(0, 1.6, 0.35), 0.0, 2.4, 3.1)
	h.box(h.key("planks", "c89060"), Vector3(0, 0.05, 1.5), Vector3(3.0, 0.14, 1.6))
	h.solid(0, -0.7, 1.9, 1.2, -1, 4)
	for s in [-1.0, 1.0]:
		h.rod(h.key("", "4a3020"), Vector3(s * 1.7, 2.9, 0.7), Vector3(s * 1.7, 2.9, 1.3), 0.05)
		h.ball(h.key("", "ffd870", 1.2), Vector3(s * 1.7, 2.5, 1.25), Vector3(0.34, 0.44, 0.34))
		h.lamp(Vector3(s * 1.7, 2.5, 1.6), "ffd070", 7.0, 1.3)
		mushroom(Vector3(s * 2.6, -0.1, 1.4), 0.6, h.key("", "ff8a4a", 0.25))

func bow_at(t: float) -> Vector2:
	return Vector2(-cos(PI * t), sin(PI * t))

func mushroom(c: Vector3, s: float, k: String) -> void:
	h.lathe(h.key("plaster", "fff4e0"), c, [[0.16 * s, 0.0], [0.11 * s, 0.4 * s], [0.13 * s, 0.75 * s]], 12, Vector2(1, 1), true)
	h.lathe(k, c + Vector3(0, 0.62 * s, 0), [[0.12 * s, 0.10 * s], [0.50 * s, 0.0], [0.56 * s, 0.08 * s], [0.46 * s, 0.30 * s], [0.24 * s, 0.46 * s], [0.0, 0.50 * s]], 18, Vector2(2, 1), true)
	for i in 5:
		var a := i * 1.3
		h.ball(h.key("", "fffaf0"), c + Vector3(cos(a) * 0.36 * s, 1.0 * s, sin(a) * 0.36 * s), Vector3(0.12, 0.07, 0.12) * s, 8)

func part_brazil(_i: int, k: String, size: float) -> void:
	mushroom(Vector3.ZERO, size, k)

func brazil() -> void:
	var bark: String = h.key("bark", "ffd8a8")
	var plank: String = h.key("planks", "d8a870")
	var sap: String = h.key("", "ffc040", 0.9)
	var glow: String = h.key("", "7affc0", 0.8)
	# roots
	for q in [[-4.8, 9.0, -2.6, 16.6], [4.8, 9.4, 3.0, 17.0], [-4.9, 14.0, -3.4, 8.4]]:
		h.rod(bark, Vector3(q[0], 3.4, q[1]), Vector3(q[2], -0.1, q[3]), 0.30, 0.16)
	for i in 9:
		var a := i * 2.4
		mushroom(Vector3(-4.2 if i % 2 == 0 else 4.2, 0, 9.0 + i * 0.95), 0.35 + 0.12 * (i % 4), h.key("", ["5ae0d0", "ff8a4a", "ffd84a"][i % 3], 0.6))
	for q in [[-4.4, 10.5, "7affe0"], [4.4, 14.0, "ffb070"], [-4.2, 16.0, "ffd870"], [4.2, 9.4, "7affe0"]]:
		h.lamp(Vector3(q[0], 1.4, q[1]), q[2], 7, 1.4)
	h.note(2.6, 15.8, 0.0, "the giants of the forest", "The kapok tree can grow about sixty metres tall. Its roots stand out like walls, higher than a grown-up, to hold it up.")
	for z in [4.0, -1.0, -25.0, -30.0]:
		var y: float = h.floor_of(h.room_at(0, z), 0, z)
		for s in [-1.0, 1.0]:
			h.ball(sap, Vector3(s * 1.95, y + 2.1, z), Vector3(0.3, 0.42, 0.3))
			h.rod(bark, Vector3(s * 2.0, y + 2.6, z), Vector3(s * 1.9, y + 2.2, z), 0.05)
			h.lamp(Vector3(s * 1.5, y + 2.1, z), "ffc860", 6.5, 1.0)
	# the hollow
	h.lathe(h.key("mossstone", "c8e8a8"), Vector3(0, 4, -13), [[1.9, 0.0], [1.9, 0.36], [1.6, 0.42], [1.5, 0.30]], 24, Vector2(6, 1))
	h.disc(h.key("water", "7affd0", 0.35), Vector3(0, 4.28, -13), 1.55, 24)
	h.post(0, -13, 1.9, 4, 4.5)
	h.lamp(Vector3(0, 5.2, -13), "7affd8", 9, 1.7)
	h.lamp(Vector3(0, 8.6, -13), "ffe8a0", 12, 1.2)
	for i in 10:
		var a := TAU * i / 10 + 0.3
		var p := Vector3(cos(a) * 7.7, 4, -13 + sin(a) * 7.7)
		if absf(p.x) < 2.2 or absf(p.z + 13) < 2.0:
			continue
		h.rod(bark, Vector3(p.x, 4, p.z), Vector3(p.x * 0.96, 8.8, -13 + (p.z + 13) * 0.96), 0.34, 0.22)
		h.rod(sap, Vector3(p.x * 0.95, 4.2, -13 + (p.z + 13) * 0.95), Vector3(p.x * 0.93, 8.0, -13 + (p.z + 13) * 0.93), 0.05, 0.02)
	for q in [[-7.2, -5.8], [7.2, -5.8], [-7.2, -20.2], [7.2, -20.2]]:
		h.plant(q[0], 4, q[1], 1.6, "leaf_vine", "6a4a30")
	h.note(-2.4, -6.4, 0.0, "mushrooms that glow", "In Brazil there are mushrooms that shine green in the dark, bright enough to see them from far away. The light brings insects, and the insects carry the mushroom's seeds.")
	# the sleeping nest
	for q in [[-17.4, -16.0, -11.2, -16.4, "e0603a"], [-17.4, -10.0, -11.2, -9.6, "2f8a8a"]]:
		hammock(Vector3(q[0], 6.0, q[1]), Vector3(q[2], 6.0, q[3]), h.key("", q[4]), h.key("", "f4e4c0"))
	h.table(plank, -14.4, 4, -13, 1.6, 1.0, 0.7)
	h.lathe(h.key("", "e8a040", 0.5), Vector3(-14.4, 4.7, -13), [[0.14, 0.0], [0.18, 0.1], [0.18, 0.34], [0.10, 0.42]], 12)
	h.lamp(Vector3(-14.4, 5.8, -13), "ffc870", 9, 1.6)
	h.framed(h.key("photo:brazil", "ffffff", 0.7), Vector3(-18.96, 6.3, -13), PI / 2, 2.6, 1.9, bark, 0.22)
	h.lamp(Vector3(-17.4, 6.4, -13), "d8ffd0", 7, 1.0)
	h.plant(-18.2, 4, -9.0, 1.4, "leaf_mix", "8a5a34")
	h.barrel(-10.0, 4, -17.2)
	# the honey room
	for j in 4:
		for i in 6:
			var z := -17.0 + i * 0.86 + 0.43 * (j % 2)
			h.lathe(h.key("", "e0a030", 0.12), Vector3(18.9, 4.9 + j * 0.75, z), [[0.46, -0.1], [0.40, 0.1], [0.34, 0.1], [0.30, 0.0]], 6, Vector2.ONE, false, Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1)))
			h.lathe(h.key("", "ffc83a" if (i + j) % 3 else "ffb01a", 0.55), Vector3(18.86, 4.9 + j * 0.75, z), [[0.36, 0.0], [0.0, 0.03]], 6, Vector2.ONE, false, Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1)))
	h.lamp(Vector3(17.0, 6.2, -14.6), "ffc040", 9, 1.8)
	for q in [[10.2, -17.0, 0.9], [11.1, -17.2, 0.7], [12.0, -17.1, 1.0], [15.6, -8.8, 0.9], [16.6, -8.9, 0.7]]:
		h.jar(h.key("plaster", "c87a44"), q[0], 4, q[1], q[2], 0.32, h.key("", "ffc83a", 0.4))
	h.table(plank, 13.6, 4, -13, 1.8, 1.0, 0.76)
	h.jar(h.key("", "ffb42a", 0.35), 13.3, 4.76, -13.1, 0.4, 0.15)
	h.jar(h.key("", "ffb42a", 0.35), 13.9, 4.76, -12.8, 0.34, 0.13)
	h.lamp(Vector3(12.6, 6.6, -12), "ffd890", 8, 1.2)
	h.note(11.0, -9.6, PI / 4, "honey", "Many forest bees in Brazil have no sting at all. They build little pots of wax and fill them with honey.")
	# the crown
	for z in [-37.0, -41.0, -45.0]:
		h.window("photo:brazil", -6.96, 10.2, z, PI / 2, 2.4, 2.0, bark, 0.9, "e8ffd0", false)
		h.window("photo:brazil", 6.96, 10.2, z, -PI / 2, 2.4, 2.0, bark, 0.9, "e8ffd0", false)
	for i in 12:
		var a := i * 1.9
		h.ball(h.key("", "e8ff7a", 1.2), Vector3(sin(a) * 5.0, 10.6 + 0.8 * cos(a * 1.7), -41 + cos(a) * 5.4), Vector3.ONE * 0.12, 8)
	h.lamp(Vector3(-3, 11, -39), "e8ff9a", 9, 1.3)
	h.lamp(Vector3(3, 11, -43), "e8ff9a", 9, 1.3)
	h.lathe(bark, Vector3(0, 8, -41), [[1.1, 0.0], [0.9, 0.5], [0.95, 0.62], [0.0, 0.62]], 20, Vector2(4, 1))
	h.disc(h.key("rings"), Vector3(0, 8.63, -41), 0.94, 24, 0.5)
	h.post(0, -41, 1.0, 8, 8.7)
	for q in [[-6.0, -35.2], [6.0, -35.2], [-6.0, -47.0]]:
		h.plant(q[0], 8, q[1], 1.7, "leaf_mix", "8a5a34")
	h.note(-3.0, -44.6, 0.4, "the roof of the forest", "Most animals of the rainforest live up here in the treetops. Some of them never touch the ground in all their life.")

func hammock(a: Vector3, b: Vector3, k: String, k2: String) -> void:
	var d := (b - a).normalized()
	var side := d.cross(Vector3.UP).normalized()
	for s in [a, b]:
		h.rod(h.key("bark", "ffd8a8"), Vector3(s.x, s.y - 2.0, s.z), Vector3(s.x, s.y + 1.4, s.z), 0.16, 0.14)
		h.post(s.x, s.z, 0.2, s.y - 2, s.y + 1)
	var N := 12
	for i in N:
		for j in 4:
			var P := func(u: float, v: float) -> Vector3:
				var w := 0.62 * sin(PI * clampf(u, 0.03, 0.97))
				return a.lerp(b, u) + Vector3(0, -1.1 * sin(PI * u) + 0.28 * v * v * sin(PI * u), 0) + side * v * w
			var p := [P.call(float(i) / N, -1.0 + j * 0.5), P.call(float(i + 1) / N, -1.0 + j * 0.5), P.call(float(i + 1) / N, -0.5 + j * 0.5), P.call(float(i) / N, -0.5 + j * 0.5)]
			var n: Vector3 = (p[1] - p[0]).cross(p[3] - p[0]).normalized()
			for q in [n, -n]:
				h.face(k if j % 2 == 0 else k2, p.map(func(v): return v + q * 0.01), [q], [Vector2.ZERO, Vector2.ONE, Vector2.ONE, Vector2.ZERO], [])

# ------------------------------------------------------------ Baghdad: the round palace

func part_baghdad(i: int, k: String, _s: float) -> void:
	h.lathe(h.key("", "e0b04c"), Vector3.ZERO, [[0.22, 0.0], [0.26, 0.06], [0.10, 0.12]], 12)
	h.ball(h.key(k.split("|")[0], k.split("|")[1], 0.5), Vector3(0, 0.42, 0), Vector3(0.52, 0.60, 0.52))
	for q in 6:
		var a := TAU * q / 6
		h.rod(h.key("", "e0b04c"), Vector3(cos(a) * 0.20, 0.1, sin(a) * 0.20), Vector3(cos(a) * 0.29, 0.42, sin(a) * 0.29), 0.02)
		h.rod(h.key("", "e0b04c"), Vector3(cos(a) * 0.29, 0.42, sin(a) * 0.29), Vector3(cos(a) * 0.08, 0.76, sin(a) * 0.08), 0.02)
	h.lathe(h.key("", "e0b04c"), Vector3(0, 0.74, 0), [[0.12, 0.0], [0.05, 0.1], [0.0, 0.22]], 10)

func hang_lamp(p: Vector3, drop: float, col: String, s := 1.0, light := false) -> void:
	h.rod(h.key("", "8a6a34"), p, p - Vector3(0, drop, 0), 0.012)
	var c := p - Vector3(0, drop + 0.28 * s, 0)
	h.lathe(h.key("", "e0b04c"), c, [[0.05 * s, -0.30 * s], [0.13 * s, -0.24 * s]], 10)
	h.ball(h.key("", col, 0.75), c, Vector3(0.40, 0.50, 0.40) * s, 12)
	h.lathe(h.key("", "e0b04c"), c, [[0.13 * s, 0.20 * s], [0.03 * s, 0.32 * s]], 10)
	if light:
		h.lamp(c - Vector3(0, 0.3, 0), col, 7.5, 1.3)

func baghdad() -> void:
	var gold: String = h.key("goldtile", "ffe090")
	var brass: String = h.key("", "e0b04c")
	var white: String = h.key("marble", "fff4e4")
	var tile: String = h.key("bluetile")
	h.carpet(h.key("carpetR"), 0, 0, 26.5, 2.2, 6.6, 0.42)
	hang_lamp(Vector3(0, 5.4, 26.5), 1.6, "ffd070", 1.8, true)
	for x in [-3.0, 3.0]:
		h.plant(x, 0, 29.2, 1.5, "frond", "3f8fa0")
	# the garden court
	h.lathe(tile, Vector3(0, 0, 11), [[2.7, 0.0], [2.7, 0.52], [2.35, 0.58], [2.3, 0.40]], 8, Vector2(8, 1))
	h.disc(h.key("water", "ffffff", 0.2), Vector3(0, 0.42, 11), 2.35, 16)
	h.lathe(white, Vector3(0, 0.3, 11), [[0.36, 0.0], [0.16, 0.5], [0.16, 0.9], [1.0, 1.2], [1.05, 1.32], [0.9, 1.32], [0.0, 1.2]], 18, Vector2(3, 1))
	h.disc(h.key("water", "ffffff", 0.2), Vector3(0, 1.6, 11), 0.9, 16)
	h.lathe(white, Vector3(0, 1.5, 11), [[0.12, 0.0], [0.08, 0.6], [0.3, 0.8], [0.0, 0.75]], 14)
	for k in 8:
		var a := TAU * k / 8
		for j in 4:
			var u := j / 4.0
			var f := func(v: float) -> Vector3: return Vector3(cos(a) * (1.0 + v * 0.9), 1.58 + 0.25 * v - 1.35 * v * v, 11 + sin(a) * (1.0 + v * 0.9))
			h.rod(h.key("", "c8f4ff", 0.4), f.call(u), f.call(u + 0.25), 0.03)
	h.post(0, 11, 2.7, 0, 1.6)
	for z in [3.0, 7.0, 15.0, 19.6]:
		for x in [-9.4, 9.4]:
			h.pillar(white, x, 0, z, 5.2, 0.24, gold)
	for x in [-9.4, 9.4]:
		h.box(h.key("palestone", "fff0d0"), Vector3(x, 5.5, 11.3), Vector3(0.7, 0.6, 17.4), 0.4)
		h.box(tile, Vector3(x, 5.86, 11.3), Vector3(0.8, 0.12, 17.6), 0.6)
		h.box(h.key("planks", "d8a870"), Vector3(x + signf(x) * 0.8, 5.9, 11.3), Vector3(1.8, 0.12, 20.6), 0.5)
		for z in [5.0, 11.0, 17.2]:
			hang_lamp(Vector3(x + signf(x) * 0.7, 5.8, z), 1.2, "ffb040", 0.9, true)
	for q in [[-4.8, 5.4], [4.8, 5.4], [-4.8, 16.6], [4.8, 16.6]]:
		h.box(tile, Vector3(q[0], 0.2, q[1]), Vector3(2.6, 0.4, 2.0), 0.6)
		h.box(h.key("jungle", "d8f0a0"), Vector3(q[0], 0.42, q[1]), Vector3(2.3, 0.1, 1.7), 0.5)
		h.solid(q[0], q[1], 1.3, 1.0, 0, 0.5)
		h.plant(q[0], 0.42, q[1], 1.9, "leaf_dark", "3f8fa0")
		for k in 7:
			h.ball(h.key("", ["ff7a5a", "ffd84a", "ffffff", "e85a9a"][k % 4], 0.15), Vector3(q[0] - 1.0 + (k * 0.63) - floorf(k * 0.63 / 2.0) * 2.0, 0.56, q[1] + 0.7 * sin(k * 2.1)), Vector3.ONE * 0.2, 8)
	h.note(2.9, 13.6, 0.0, "the round city", "About 1,260 years ago a new city was built here in the shape of a perfect circle. It had four gates, and soon it was one of the biggest cities in the world.")
	# the House of Wisdom
	for q in [[-24.98, 6.2, PI / 2], [-24.98, 15.8, PI / 2]]:
		h.shelf(q[0], 0, q[1], q[2], 5.4, 4.0)
	for q in [[-21.6, 3.02, 0.0], [-15.6, 3.02, 0.0], [-21.6, 18.98, PI], [-15.6, 18.98, PI]]:
		h.shelf(q[0], 0, q[1], q[2], 4.8, 4.0)
	h.table(h.key("planks", "c89058"), -18.0, 0, 8.0, 3.4, 1.4, 0.78)
	h.table(h.key("planks", "c89058"), -18.0, 0, 14.4, 3.4, 1.4, 0.78)
	for q in [[-19.0, 8.0], [-17.4, 7.8], [-18.6, 14.6], [-17.0, 14.2]]:
		h.box(h.key("", "f4e6c4"), Vector3(q[0], 0.80, q[1]), Vector3(0.7, 0.03, 0.46), 1.0, 0.3 * sin(q[0] * 5))
		h.candle(Vector3(q[0] + 0.5, 0.78, q[1] - 0.3), 0.2)
	for z in [8.0, 14.4]:
		hang_lamp(Vector3(-18.0, 5.8, z), 2.0, "ffc860", 1.3, true)
	# a model of the sky: rings that turn
	h.lathe(brass, Vector3(-22.6, 0, 11), [[0.6, 0.0], [0.5, 0.1], [0.12, 0.3], [0.10, 1.1]], 14)
	h.post(-22.6, 11, 0.7, 0, 1.4)
	for k in 3:
		h.loose(Vector3(-22.6, 2.1, 11), func():
			h.lathe(brass, Vector3.ZERO, [[0.92 - k * 0.17, -0.04], [0.98 - k * 0.17, -0.04], [0.98 - k * 0.17, 0.04], [0.92 - k * 0.17, 0.04], [0.92 - k * 0.17, -0.04]], 30, Vector2.ONE, false, Basis(Vector3(1, 0.2 * k, 0.3).normalized(), 0.5 + k * 0.7))
			if k == 0:
				h.ball(h.key("", "3f8fc0"), Vector3.ZERO, Vector3.ONE * 0.5)
			h.ball(h.key("", "ffd84a", 0.5), Vector3(0.95 - k * 0.17, 0, 0), Vector3.ONE * 0.13, 8), "spin", 0.5 + 0.35 * k)
	h.note(-14.0, 11.4, PI / 2, "a word from Baghdad", "The word algebra comes from the title of a book that was written in Baghdad about 1,200 years ago. So does a great deal of your maths homework.")
	# the lamp room
	var L := ["ffb040", "ff6a4a", "5ac8ff", "7ae07a", "d08aff", "ffd84a", "ff8ac0"]
	for i in 28:
		hang_lamp(Vector3(13.2 + 1.5 * (i % 7), 5.2, 5.4 + 3.4 * (i / 7) + 0.7 * (i % 2)), 0.5 + 0.55 * fmod(i * 1.7, 2.6), L[(i * 3) % 7], 0.7 + 0.25 * (i % 3), i % 5 == 0)
	h.stage(h.key("panel", "8a5a34"), 21.4, 0, 11, 3.0, 9.0, 0.35, 0.8)
	h.carpet(h.key("carpetR"), 21.4, 0.35, 11, 2.8, 8.8, 0.4)
	for k in 7:
		h.ball(h.key("", ["b8402f", "2f7f96", "d8a02f", "8a4fb0"][k % 4]), Vector3(22.3, 0.62, 7.2 + k * 1.25), Vector3(0.5, 0.62, 0.9))
	h.lathe(brass, Vector3(20.8, 0.35, 11), [[0.3, 0.0], [0.08, 0.06], [0.08, 0.34], [0.6, 0.38], [0.6, 0.42], [0.0, 0.42]], 18)
	h.jar(brass, 20.7, 0.77, 10.9, 0.4, 0.15)
	h.lamp(Vector3(17.5, 3.0, 11), "ffb0a0", 11, 1.3)
	h.note(13.4, 7.6, PI / 2, "stories for a thousand nights", "Ali Baba, Aladdin and Sindbad the sailor belong to a huge book of stories, the Thousand and One Nights. Many of its tales are set right here in Baghdad.")
	# the throne under the dome
	h.carpet(h.key("carpetR"), 0, 0, -7.0, 3.0, 13.0, 0.42)
	h.stage(white, 0, 0, -14.6, 8.0, 4.6, 0.3)
	h.stage(gold, 0, 0.3, -15.0, 5.0, 3.0, 0.3)
	h.box(h.key("panel", "a8402f"), Vector3(1.9, 1.2, -16.4), Vector3(0.24, 1.2, 0.24))
	h.sofa(h.key("", "b8302f"), -2.6, 0.6, -15.4, PI / 2, 1.8)
	h.sofa(h.key("", "b8302f"), 2.6, 0.6, -15.4, -PI / 2, 1.8)
	for x in [-6.9, 6.9]:
		for z in [-2.2, -15.8]:
			h.pillar(white, x, 0, z, 6.2, 0.36, gold)
	for k in 8:
		var a := TAU * k / 8 + 0.4
		hang_lamp(Vector3(cos(a) * 4.6, 9.0, -9 + sin(a) * 4.6), 3.4, L[k % 7], 1.1, k % 2 == 0)
	h.lamp(Vector3(0, 8.0, -9), "ffe8c0", 14, 1.5)
	h.note(4.4, -4.4, 0.0, "patterns without end", "These star patterns are drawn with only a ruler and a compass. They can go on for ever: every wall could be as big as the world.")
	# the treasury
	var shine: String = h.key("", "f0b83c", 0.18)
	heap(Vector3(-3.4, 0, -27.4), 1.3, 0.8, shine)
	h.post(-3.4, -27.4, 0.9, 0, 0.7)
	for q in [[-4.3, -20.4], [4.3, -20.4], [-4.3, -23.6], [4.3, -23.8]]:
		h.jar(brass, q[0], 0, q[1], 1.0, 0.34, tile)
	hang_lamp(Vector3(0, 6.2, -24.5), 2.0, "ffd070", 1.7, true)
	h.lamp(Vector3(-3, 2.6, -26), "ffd890", 7, 1.2)

# ------------------------------------------------------------ Florence: the cathedral

func part_florence(_i: int, k: String, _s: float) -> void:
	h.lathe(h.key("plaster", "f4ead8"), Vector3.ZERO, [[0.24, 0.0], [0.34, 0.12], [0.34, 0.40], [0.28, 0.46], [0.26, 0.40]], 16, Vector2(2, 1))
	h.lathe(h.key("", k.split("|")[1], 0.3), Vector3(0, 0.02, 0), [[0.35, 0.16], [0.35, 0.34]], 16)
	h.disc(h.key("", k.split("|")[1], 0.5), Vector3(0, 0.42, 0), 0.27, 16)
	h.rod(h.key("planks", "c89058"), Vector3(0.05, 0.3, 0), Vector3(0.36, 1.0, 0.1), 0.03)
	h.ball(h.key("", k.split("|")[1], 0.4), Vector3(0.38, 1.05, 0.11), Vector3(0.12, 0.22, 0.12), 8)

func easel(x: float, y: float, z: float, yaw: float, art: String, w := 1.2, hh := 0.9) -> void:
	var B := Basis(Vector3.UP, yaw)
	var o := Vector3(x, y, z)
	var m: String = h.key("planks", "c89058")
	for s in [-1.0, 1.0]:
		h.bar(m, o + B * Vector3(s * 0.55, 0, 0.12), o + B * Vector3(s * 0.12, 2.1, -0.18), 0.07, 0.07)
	h.bar(m, o + B * Vector3(0, 0, -0.75), o + B * Vector3(0, 2.0, -0.2), 0.07, 0.07)
	h.box(m, o + B * Vector3(0, 0.82, 0.04), Vector3(1.2, 0.07, 0.12), 0.8, yaw)
	h.box(h.key("", "f4ead8"), o + B * Vector3(0, 0.88 + hh / 2, 0.0), Vector3(w + 0.06, hh + 0.06, 0.05), 0.8, yaw)
	h.pic(h.key(art), o + B * Vector3(0, 0.88 + hh / 2, 0.035), yaw, w, hh)
	h.post(x, z, 0.45, y, y + 1.6)

func florence() -> void:
	var white: String = h.key("marble", "fffaf0")
	var green: String = h.key("marble", "9fd0b8")
	var gold: String = h.key("", "e0b45a")
	var wood: String = h.key("darkwood", "ffe0b8")
	for z in [5.0, 10.0, 15.0, 20.0, 25.0]:
		for x in [-4.6, 4.6]:
			h.pillar(white, x, 0, z, 6.5, 0.42, green, "stripe")
	for z in [7.5, 12.5, 17.5, 22.5]:
		h.tall_window("stain", -7.0, 2.1, z, PI / 2, 1.7, 3.7, white, "point", 1.0, "ffd8c0")
		h.tall_window("stain", 7.0, 2.1, z, -PI / 2, 1.7, 3.7, white, "point", 1.0, "c8d8ff")
	for z in [10.5, 12.3, 14.1, 15.9, 17.7, 19.5]:
		for x in [-2.6, 2.6]:
			h.pew(h.key("planks", "b87a48"), x, 0, z, 2.6)
	h.framed(h.key("rosewin", "ffffff", 0.9), Vector3(0, 7.2, 29.98), PI, 3.4, 3.4, white, 0.25)
	h.lamp(Vector3(0, 6.6, 27.6), "ffd0d8", 9, 1.3)
	for z in [8.0, 15.0, 22.0]:
		h.chandelier(0, 6.4, z, 1.1, 8, gold, 3.4)
	h.note(-3.0, 26.6, 0.0, "the coloured windows", "Few people could read when the cathedral was new. So the windows and paintings told the stories, like a comic made of light.")
	# below the dome
	h.lathe(h.key("marble", "f4b8a0"), Vector3(0, 0, -8), [[2.6, 0.0], [2.6, 0.02], [0.0, 0.02]], 32, Vector2(8, 0.4))
	h.disc(h.key("calendar", "ffffff"), Vector3(0, 0.03, -8), 1.9, 32, 0.26)
	h.lamp(Vector3(0, 9.5, -8), "fff0c8", 15, 1.9)
	h.lamp(Vector3(-5, 3.6, -13), "ffd8a8", 9, 1.2)
	h.lamp(Vector3(5, 3.6, -3), "ffd8a8", 9, 1.2)
	h.tall_window("stain", -5.8, 2.4, -17.0, 0.0, 1.6, 3.6, white, "point", 1.0, "ffd8c0")
	h.tall_window("stain", 5.8, 2.4, -17.0, 0.0, 1.6, 3.6, white, "point", 1.0, "c8d8ff")
	h.note(3.2, -10.6, 0.6, "the great dome", "The dome of Florence is made of more than four million bricks. It is about 600 years old and still the largest brick dome in the world.")
	# the painter's workshop
	easel(-17.6, 0, -12.4, 0.5, "paintB")
	easel(-14.6, 0, -12.6, -0.2, "paintC")
	easel(-12.0, 0, -12.2, -0.6, "paintA")
	h.framed(h.key("goldscreen"), Vector3(-15.5, 3.0, -3.02), PI, 3.6, 1.8, gold)
	h.framed(h.key("photo:florence"), Vector3(-20.96, 2.5, -6.4), PI / 2, 2.4, 1.7, gold)
	h.framed(h.key("photo:norway"), Vector3(-20.96, 2.5, -10.6), PI / 2, 2.4, 1.7, gold)
	h.table(h.key("planks", "c89058"), -18.6, 0, -8.4, 1.3, 3.0, 0.8)
	for k in 6:
		h.lathe(h.key("", ["e8402f", "ffd23a", "3f7ae0", "4fc070", "f4f0e0", "8a4fb0"][k]), Vector3(-18.6 + 0.3 * (k % 2), 0.8, -9.6 + k * 0.46), [[0.10, 0.0], [0.13, 0.16], [0.10, 0.16], [0.0, 0.10]], 10)
	h.lamp(Vector3(-15.5, 3.4, -8.5), "ffe0b0", 10, 1.7)
	h.note(-11.6, -5.4, PI / 2, "the bluest blue", "The best blue paint was made from a stone that came all the way from the mountains of Afghanistan. It was as precious as gold.")
	# the inventor's room
	var wing: String = h.key("plaster", "f4e8cc")
	h.loose(Vector3(15.5, 3.2, -8.5), func():
		h.rod(h.key("planks", "c89058"), Vector3(0, 0, -1.4), Vector3(0, 0.1, 1.5), 0.09, 0.05)
		for s in [-1.0, 1.0]:
			for i in 6:
				var u := i / 6.0
				var v := (i + 1) / 6.0
				var f := func(t: float, d: float) -> Vector3: return Vector3(s * (0.1 + t * 3.0), 0.55 * sin(t * 2.6), -0.5 + t * t * 0.5 + d * (1.5 - 1.1 * t) * (1.0 + 0.12 * (i % 2)))
				for q in [1.0, -1.0]:
					h.face(wing, [f.call(u, 0.0), f.call(v, 0.0), f.call(v, 1.0), f.call(u, 1.0)], [Vector3(0, q, 0)], [Vector2(u, 0), Vector2(v, 0), Vector2(v, 1), Vector2(u, 1)], [])
				h.rod(h.key("planks", "a87040"), f.call(u, 0.0), f.call(v, 0.0), 0.05, 0.04)
				h.rod(h.key("planks", "a87040"), f.call(v, 0.0), f.call(v, 1.0), 0.025, 0.015)
		h.rod(h.key("", "8a6a34"), Vector3(0, 0, 0), Vector3(0, 1.4, 0), 0.015), "swing", 0.7)
	h.table(h.key("planks", "c89058"), 15.5, 0, -12.6, 4.0, 1.1, 0.8)
	for k in 4:
		h.box(h.key("", "f4e6c4"), Vector3(14.1 + k * 0.95, 0.82, -12.6), Vector3(0.7, 0.02, 0.5), 1.0, 0.25 * sin(k * 4.0))
	h.loose(Vector3(20.8, 2.2, -8.5), func(): h.gear(h.key("planks", "c89058"), 1.1, 14, 0.14), "wheel", 0.4).rotation.y = PI / 2
	h.loose(Vector3(20.8, 3.45, -6.95), func(): h.gear(h.key("", "b8863a"), 0.72, 9, 0.14), "wheel", -0.62).rotation.y = PI / 2
	h.shelf(12.6, 0, -13.98, 0.0, 3.2, 3.0)
	h.barrel(19.8, 0, -4.2)
	h.lamp(Vector3(15.5, 2.4, -6.0), "ffe0b0", 10, 1.6)
	h.note(11.6, -5.4, -PI / 2, "the flying machine", "The inventor Leonardo da Vinci drew flying machines 400 years before the first aeroplane. He wrote his notes from right to left, so you need a mirror to read them.")
	# behind the picture
	heap(Vector3(-3.2, 0, -26.8), 1.2, 0.7, h.key("", "f0b83c", 0.18))
	h.post(-3.2, -26.8, 0.8, 0, 0.6)
	h.framed(h.key("paintB"), Vector3(-4.96, 2.6, -22.5), PI / 2, 2.6, 1.9, gold)
	h.framed(h.key("paintC"), Vector3(4.96, 2.6, -22.5), -PI / 2, 2.6, 1.9, gold)
	h.chandelier(0, 3.6, -23.0, 1.0, 8, gold, 1.3)

# ------------------------------------------------------------ Mexico: inside the pyramid

func porch_mexico() -> void:
	var stone: String = h.key("carving", "fff4d8")
	var plain: String = h.key("mossstone", "f0e8c8")
	h.box(plain, Vector3(-1.75, 1.6, -0.6), Vector3(1.3, 3.6, 3.4), 0.4)
	h.box(plain, Vector3(1.75, 1.6, -0.6), Vector3(1.3, 3.6, 3.4), 0.4)
	h.box(stone, Vector3(0, 3.75, -0.5), Vector3(5.2, 0.9, 3.8), 0.5)
	h.box(plain, Vector3(0, 4.35, -0.5), Vector3(4.6, 0.4, 3.4), 0.4)
	h.box(h.key("", "14100c"), Vector3(0, 1.7, -0.4), Vector3(2.3, 3.4, 0.2))
	h.pic(h.key("calendar"), Vector3(0, 4.5, 1.42), 0.0, 1.7, 1.7)
	h.pic(h.key("greenwood"), Vector3(0, 1.6, 0.2), 0.0, 2.2, 3.2, Vector2(0, 1.6), Vector2(1.1, 0))
	h.box(stone, Vector3(0, 0.02, 1.9), Vector3(4.0, 0.16, 1.8), 0.5)
	h.solid(0, -0.7, 2.6, 1.7, -1, 4.4)
	for s in [-1.0, 1.0]:
		h.torch(s * 1.75, 2.0, 1.1, 0.0, h.key("greentile", "c8ffe0"), "ffc88a", 1.3)

func mexico() -> void:
	var stone: String = h.key("carving", "fff4d8")
	var jade: String = h.key("greentile", "c8ffe0")
	var green: String = h.key("", "3fb88a", 0.12)
	var red: String = h.key("plaster", "c8382a")
	for z in [28.0, 23.0]:
		h.torch(-2.34, 1.9, z, PI / 2, jade)
		h.torch(2.34, 1.9, z, -PI / 2, jade)
	for z in [6.0, 11.0, 16.0]:
		for x in [-4.8, 4.8]:
			h.pillar(stone, x, 0, z, 5.9, 0.50, jade, "square")
			h.torch(x + (0.44 if x < 0 else -0.44), 2.6, z, PI / 2 if x < 0 else -PI / 2, jade)
	h.prop("jaguar_s", -3.2, 0, 4.4, 0.0, 0.9)
	h.prop("jaguar_s", 3.2, 0, 4.4, 0.0, 0.9)
	h.framed(h.key("calendar"), Vector3(0, 4.9, 3.02), 0.0, 1.9, 1.9, stone, 0.14)
	h.note(-3.0, 17.4, 0.0, "the pyramid in the pyramid", "Inside the great pyramid of Chichen Itza there is a smaller, older one, and inside that one an even smaller one, like dolls that fit into each other.")
	# corn
	for i in 9:
		var x := -19.2 + 0.62 * (i % 3)
		var z := 6.0 + 0.7 * (i / 3)
		h.rod(h.key("", "5a9a3a"), Vector3(x, 0, z), Vector3(x + 0.06, 2.2, z), 0.05, 0.03)
		for k in 3:
			h.rod(h.key("", "6ab04a"), Vector3(x, 0.6 + k * 0.5, z), Vector3(x + 0.5 * cos(k * 2.2 + i), 0.9 + k * 0.5, z + 0.5 * sin(k * 2.2 + i)), 0.05, 0.01)
		h.ball(h.key("", "ffd23a"), Vector3(x + 0.1, 1.4, z + 0.06), Vector3(0.16, 0.42, 0.16), 8)
	h.solid(-18.6, 6.7, 1.0, 1.1, 0, 2)
	for q in [[-10.0, 16.0, 1.0], [-10.9, 16.2, 0.8], [-11.8, 16.0, 1.1], [-19.0, 11.0, 0.9]]:
		h.jar(h.key("plaster", "c87a44"), q[0], 0, q[1], q[2], 0.36, h.key("", "f0e0b8"))
	h.table(stone, -14.6, 0, 11, 2.2, 1.3, 0.7)
	for k in 6:
		h.ball(h.key("", ["ffd23a", "c8402f", "8a4f2a"][k % 3]), Vector3(-15.4 + k * 0.32, 0.78, 11 + 0.24 * (k % 2)), Vector3(0.24, 0.2, 0.24), 8)
	h.torch(-14.5, 2.4, 5.06, 0.0, jade)
	h.torch(-14.5, 2.4, 16.94, PI, jade)
	h.torch(-19.94, 2.4, 11.5, PI / 2, jade)
	h.note(-11.0, 7.2, PI / 2, "money that grows on trees", "Cocoa beans were so precious in old Mexico that people paid with them. Money really did grow on trees!")
	# the ball game
	for s in [-1.0, 1.0]:
		h.box(stone, Vector3(14.2, 0.5, 11 + s * 5.4), Vector3(7.0, 1.0, 1.2), 0.5)
		h.solid(14.2, 11 + s * 5.4, 3.5, 0.6, 0, 1.0)
		h.lathe(stone, Vector3(14.2, 3.2, 11 + s * 5.2), [[0.42, -0.16], [0.78, -0.16], [0.78, 0.16], [0.42, 0.16], [0.42, -0.16]], 22, Vector2(4, 1), false, Basis(Vector3.BACK, PI / 2))
	var ball_: Node3D = h.loose(Vector3(14.5, 0.36, 10), func():
		h.ball(h.key("", "3a2a24"), Vector3.ZERO, Vector3.ONE * 0.72)
		h.lathe(h.key("", "c8402f"), Vector3.ZERO, [[0.355, -0.05], [0.365, 0.0], [0.355, 0.05]], 18))
	h.use_spot(Vector3(14.5, 0, 10), 1.6, "bounce the rubber ball", func(): bounce(ball_))
	h.torch(11.6, 2.4, 5.06, 0.0, jade)
	h.torch(16.8, 2.4, 16.94, PI, jade)
	h.torch(16.8, 2.4, 5.06, 0.0, jade)
	h.note(11.0, 14.4, PI / 2, "the oldest ball game", "The ball game of old Mexico is more than 3,000 years old. The ball was solid rubber, and players were not allowed to use their hands. They hit it with their hips!")
	for z in [-2.0, -7.0]:
		var y: float = h.floor_of(h.rooms[4], 0, z)
		h.torch(-1.94, y + 2.0, z, PI / 2, jade)
		h.torch(1.94, y + 2.0, z, -PI / 2, jade)
	# the red jaguar
	h.stage(stone, 0, 5, -23.2, 5.0, 3.6, 0.35)
	jaguar(Vector3(0, 5.35, -23.0), red, green)
	for x in [-5.2, 5.2]:
		h.pillar(stone, x, 5, -15.0, 5.2, 0.46, jade, "square")
	h.framed(h.key("calendar", "ffffff", 0.1), Vector3(0, 8.4, -25.98), 0.0, 2.8, 2.8, jade, 0.2)
	for q in [[-3.2, 0.0], [3.2, 0.0]]:
		h.torch(q[0], 7.2, -25.94, 0.0, jade)
	h.torch(-6.94, 7.0, -18, PI / 2, jade)
	h.torch(6.94, 7.0, -14, -PI / 2, jade)
	h.lamp(Vector3(0, 8.0, -20.4), "ffd8b0", 9, 1.4)
	h.note(2.8, -18.6, 0.3, "the red jaguar", "Deep inside the real pyramid stands a throne in the shape of a red jaguar. Its spots and its eyes are made of green jade.")
	# the cave with the pool
	h.lathe(h.key("rock", "f0e8d8"), Vector3(15.4, 5, -20), [[4.5, 0.0], [4.3, 0.30], [3.8, 0.34], [3.7, 0.14]], 22, Vector2(7, 1), true)
	h.disc(h.key("water", "a8fff0", 0.18), Vector3(15.4, 5.2, -20), 3.8, 28)
	h.post(15.4, -20, 4.3, 5, 5.5)
	h.lamp(Vector3(15.4, 7.0, -20), "8ffff0", 12, 1.8)
	h.lamp(Vector3(15.4, 10.5, -20), "fff4d0", 14, 1.3)
	for i in 16:
		var a := TAU * i / 16
		var x := 15.0 + clampf(cos(a) * 9.0, -6.8, 6.8)
		var z := -20.0 + clampf(sin(a) * 10.0, -7.8, 7.8)
		var l := 1.6 + 1.3 * fmod(i * 1.7, 2.0)
		h.rod(h.key("", "4a7a34"), Vector3(x, 11.6, z), Vector3(x * 0.99 + 0.15, 11.6 - l, z), 0.03, 0.02)
		for k in 5:
			h.ball(h.key("", ["5a9a3a", "6ab04a"][k % 2]), Vector3(x + 0.1 * sin(k * 2.0), 11.4 - l * k / 5.0, z), Vector3(0.36, 0.16, 0.36), 8)
	for q in [[9.4, -13.4], [20.8, -13.4], [9.4, -26.6]]:
		h.plant(q[0], 5, q[1], 1.6, "leaf_mix", "8a7a5a")
	h.note(10.2, -16.8, PI / 2, "the holy pools", "There are thousands of deep natural pools in this part of Mexico. They are called cenotes, and some are linked by the longest underwater caves in the world.")

func bounce(b: Node3D) -> void:
	Game.play("jump", 0.8)
	var y: float = b.position.y
	var tw: Tween = h.create_tween()
	for k in 3:
		tw.tween_property(b, "position:y", y + 2.4 / (k + 1), 0.34 / sqrt(k + 1)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "position:y", y, 0.34 / sqrt(k + 1)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func jaguar(o: Vector3, red: String, green: String) -> void:
	h.box(red, o + Vector3(0, 0.82, 0.1), Vector3(0.9, 0.5, 1.7), 0.6)
	h.ball(red, o + Vector3(0, 0.80, -0.7), Vector3(1.0, 0.8, 0.8))
	h.ball(red, o + Vector3(0, 0.86, 0.9), Vector3(0.96, 0.8, 0.8))
	for s in [-1.0, 1.0]:
		for z in [-0.7, 0.8]:
			h.rod(red, o + Vector3(s * 0.34, 0.75, z), o + Vector3(s * 0.36, 0.0, z + 0.06), 0.17, 0.15)
			h.ball(red, o + Vector3(s * 0.36, 0.10, z + 0.16), Vector3(0.34, 0.22, 0.46))
	h.ball(red, o + Vector3(0, 1.26, 1.28), Vector3(0.76, 0.66, 0.72))
	h.ball(h.key("", "f4e4c8"), o + Vector3(0, 1.12, 1.60), Vector3(0.44, 0.32, 0.30))
	h.ball(h.key("", "2a1a16"), o + Vector3(0, 1.22, 1.74), Vector3(0.14, 0.10, 0.10), 8)
	for s in [-1.0, 1.0]:
		h.ball(red, o + Vector3(s * 0.28, 1.58, 1.14), Vector3(0.24, 0.26, 0.12), 10)
		h.ball(h.key("", "5affb0", 0.7), o + Vector3(s * 0.18, 1.36, 1.58), Vector3(0.15, 0.15, 0.10), 10)
		h.box(h.key("", "ffffff"), o + Vector3(s * 0.10, 0.99, 1.70), Vector3(0.05, 0.11, 0.05), 1.0)
	h.rod(red, o + Vector3(0, 0.95, -1.0), o + Vector3(0.2, 1.75, -1.35), 0.09, 0.06)
	for i in 16:
		var z := -0.62 + 0.2 * (i / 2)
		var s := 1.0 if i % 2 == 0 else -1.0
		h.ball(green, o + Vector3(s * 0.45, 0.84 + 0.13 * sin(i * 2.4), z), Vector3(0.06, 0.15, 0.15), 8)
	for i in 5:
		h.ball(green, o + Vector3(0.24 * sin(i * 2.6), 1.07, -0.5 + i * 0.28), Vector3(0.15, 0.06, 0.15), 8)
	h.solid(o.x, o.z + 0.2, 0.6, 1.4, o.y, o.y + 1.4)

# ------------------------------------------------------------ Japan: the moon pagoda

func part_japan(i: int, k: String, _s: float) -> void:
	h.box(h.key("", "3a6a7a"), Vector3(0, 0.10, 0), Vector3(0.62, 0.18, 0.44), 1.0)
	h.rod(h.key("bark"), Vector3(0, 0.18, 0), Vector3(0.10, 0.46, 0.02), 0.06, 0.045)
	h.rod(h.key("bark"), Vector3(0.10, 0.46, 0.02), Vector3(-0.06, 0.76, 0), 0.045, 0.03)
	h.rod(h.key("bark"), Vector3(0.08, 0.44, 0.02), Vector3(0.28, 0.62, 0.04), 0.03, 0.02)
	var col := k.split("|")[1]
	for q in [[-0.10, 0.82, 0.0, 0.46], [0.10, 0.92, 0.06, 0.36], [0.32, 0.68, 0.04, 0.32], [-0.26, 0.68, -0.05, 0.30]]:
		h.ball(h.key("jungle" if i == 1 else "plaster", col, 0.22), Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.62, q[3]), 10)

func paper_lamp(x: float, y: float, z: float, light := true) -> void:
	h.box(h.key("shoji_lit", "ffe8c0", 0.9), Vector3(x, y + 0.55, z), Vector3(0.40, 0.86, 0.40), 0.8)
	for s in [-1.0, 1.0]:
		for q in [-1.0, 1.0]:
			h.box(h.key("darkwood"), Vector3(x + s * 0.21, y + 0.55, z + q * 0.21), Vector3(0.05, 1.1, 0.05), 1.0)
	h.box(h.key("darkwood"), Vector3(x, y + 1.02, z), Vector3(0.50, 0.06, 0.50), 1.0)
	h.post(x, z, 0.3, y, y + 1.0)
	if light:
		h.lamp(Vector3(x, y + 1.5, z), "ffd8a0", 8.0, 1.2)

func cushion(x: float, y: float, z: float, col: String) -> void:
	h.ball(h.key("", col), Vector3(x, y + 0.07, z), Vector3(0.78, 0.18, 0.78))

func japan() -> void:
	var red: String = h.key("redwood", "ffb8a8")
	var dark: String = h.key("darkwood", "ffd8b0")
	var gold: String = h.key("", "e0b45a")
	# the great pillar goes through every floor
	h.pillar(red, 0, 0, 10, 4.5, 0.60, gold, "mast")
	for x in [-6.4, 6.4]:
		for z in [3.6, 16.4]:
			h.pillar(red, x, 0, z, 4.5, 0.24, dark, "mast")
	for q in [[-5.8, 10.0], [5.8, 10.0], [-3.4, 15.8], [3.4, 15.8]]:
		paper_lamp(q[0], 0, q[1])
	h.framed(h.key("goldscreen"), Vector3(-4.6, 2.3, 3.0), 0.0, 3.4, 1.7, dark)
	h.framed(h.key("goldscreen"), Vector3(4.6, 2.3, 3.0), 0.0, 3.4, 1.7, dark)
	h.lamp(Vector3(0, 3.6, 7), "ffe0b0", 9, 1.2)
	h.note(2.6, 12.2, 0.0, "the pillar in the middle", "Many pagodas have one giant pillar in the middle. In an earthquake it helps the whole tower to sway, and not to fall.")
	for z in [0.0, -5.0, -26.0, -31.0]:
		var y: float = h.floor_of(h.room_at(0, z), 0, z)
		for s in [-1.0, 1.0]:
			h.ball(h.key("", "ff7a5a", 0.8), Vector3(s * 1.66, y + 2.3, z), Vector3(0.40, 0.52, 0.40), 12)
			h.rod(dark, Vector3(s * 2.0, y + 2.62, z), Vector3(s * 1.66, y + 2.6, z), 0.03)
			h.lamp(Vector3(s * 1.3, y + 2.2, z), "ff9a70", 6.0, 0.9)
	# the bell floor
	h.pillar(red, 0, 3.6, -16, 4.9, 0.52, gold, "mast")
	for q in [[-6.2, -13.2], [6.2, -13.2], [-2.4, -22.0], [2.4, -22.0]]:
		paper_lamp(q[0], 3.6, q[1])
	h.lamp(Vector3(0, 7.4, -13), "ffe8c8", 10, 1.3)
	h.note(2.6, -10.6, 0.0, "the bells of New Year", "On the last night of the year, temple bells in Japan are rung 108 times. The last stroke rings when the new year has begun.")
	# the tea room
	h.table(dark, -13, 3.6, -16, 2.2, 1.4, 0.38)
	for q in [[-14.8, -16.0, "b8402f"], [-11.2, -16.0, "2f5a8a"], [-13.0, -14.4, "3f7a5a"], [-13.0, -17.6, "d8a84a"]]:
		cushion(q[0], 3.6, q[1], q[2])
	h.jar(h.key("", "3a3a3e"), -13.3, 3.98, -16.0, 0.34, 0.20)
	for q in [[-12.7, -15.7], [-12.5, -16.3], [-13.6, -15.6]]:
		h.lathe(h.key("plaster", "9ac0a8"), Vector3(q[0], 3.98, q[1]), [[0.05, 0.0], [0.10, 0.05], [0.11, 0.14], [0.09, 0.14], [0.0, 0.05]], 12)
	h.box(dark, Vector3(-17.4, 3.75, -16), Vector3(1.2, 0.3, 3.6), 0.6)
	h.framed(h.key("nightsky", "fff0d8"), Vector3(-17.96, 6.0, -16), PI / 2, 1.2, 2.2, dark)
	h.plant(-17.3, 3.9, -17.2, 0.9, "sakura", "3a6a7a")
	h.solid(-17.4, -16, 0.6, 1.8, 3.6, 4.0)
	h.window("photo:japan", -13, 5.9, -20.96, 0.0, 3.0, 1.9, dark, 0.8, "ffe8f0")
	paper_lamp(-9.0, 3.6, -20.0)
	paper_lamp(-9.0, 3.6, -12.0)
	h.note(-9.4, -13.6, PI / 2, "the tiny door", "Old tea rooms have a door so small that everybody has to bow and crawl in. So inside, a lord and a farmer are the same size.")
	# the armour room
	armour(Vector3(13, 4.0, -19.6))
	h.stage(dark, 13, 3.6, -19.6, 2.4, 1.8, 0.4)
	h.framed(h.key("goldscreen"), Vector3(13, 6.0, -20.96), 0.0, 5.6, 2.8, dark)
	for i in 3:
		h.bar(h.key("", "20242c"), Vector3(17.7, 5.0 + i * 0.4, -18.0), Vector3(17.7, 5.12 + i * 0.4, -15.4), 0.08, 0.08)
		h.bar(gold, Vector3(17.7, 5.06 + i * 0.4, -16.4), Vector3(17.7, 5.075 + i * 0.4, -16.2), 0.16, 0.16)
	h.box(dark, Vector3(17.86, 5.4, -16.7), Vector3(0.14, 1.7, 0.3))
	for q in [[9.2, -20.0], [17.0, -12.2]]:
		paper_lamp(q[0], 3.6, q[1])
	h.lamp(Vector3(13, 6.4, -17.0), "ffe0b8", 9, 1.4)
	h.window("photo:japan", 13, 5.9, -11.04, PI, 3.0, 1.9, dark, 0.8, "ffe8f0")
	h.note(9.6, -13.4, -PI / 2, "the folding helmet", "A samurai's armour was sewn together from hundreds of little plates with coloured silk. It could be folded into one box and carried on the back.")
	# under the moon
	h.lathe(dark, Vector3(0, 10.0, -48.9), [[1.75, -0.1], [2.05, -0.1], [2.05, 0.12], [1.75, 0.12]], 40, Vector2(8, 1), false, Basis(Vector3.RIGHT, PI / 2))
	for i in 40:
		var a := TAU * i / 40
		var b := TAU * (i + 1) / 40
		var P := func(v: float, r: float) -> Vector3: return Vector3(cos(v) * r, 10.0 + sin(v) * r, -48.86)
		var U := func(v: float, r: float) -> Vector2: return Vector2(0.5 + cos(v) * r * 0.27, 0.44 - sin(v) * r * 0.27)
		h.face(h.key("nightsky", "ffffff", 1.1), [Vector3(0, 10.0, -48.86), P.call(a, 1.8), P.call(b, 1.8), Vector3(0, 10.0, -48.86)], [Vector3.BACK], [Vector2(0.5, 0.44), U.call(a, 1.8), U.call(b, 1.8), Vector2(0.5, 0.44)], [])
	h.bar(dark, Vector3(-1.8, 10.0, -48.8), Vector3(1.8, 10.0, -48.8), 0.08, 0.08)
	h.bar(dark, Vector3(0, 8.2, -48.8), Vector3(0, 11.8, -48.8), 0.08, 0.08)
	h.lamp(Vector3(0, 10.0, -46.6), "d8e4ff", 13, 2.0)
	h.stage(dark, 0, 7.2, -47.2, 5.0, 2.6, 0.25)
	h.loose(Vector3(0, 8.75, -47.0), func():
		var B := Basis(Vector3.RIGHT, PI / 2)
		h.lathe(red, Vector3.ZERO, [[0.62, -0.62], [0.82, 0.0], [0.62, 0.62]], 24, Vector2(6, 0.5), true, B)
		for s in [-1.0, 1.0]:
			h.lathe(h.key("plaster", "fff0d8"), Vector3(0, 0, s * 0.62), [[0.62, 0.0], [0.0, 0.02 * s]] if s > 0 else [[0.0, -0.02], [0.62, 0.0]], 24, Vector2.ONE, false, B)
			h.lathe(gold, Vector3(0, 0, s * 0.56), [[0.66, -0.05], [0.70, 0.0], [0.66, 0.05]], 24, Vector2.ONE, false, B))
	for s in [-1.0, 1.0]:
		h.bar(dark, Vector3(s * 0.7, 7.45, -47.0), Vector3(s * 0.5, 8.3, -47.0), 0.14, 0.3)
	h.solid(0, -47.0, 0.9, 0.7, 7.2, 9.4)
	h.use_spot(Vector3(0, 7.45, -45.6), 1.8, "beat the great drum", func(): Game.play("thud", 0.6); g_shake(0.15))
	for q in [[-6.2, -36.0], [6.2, -36.0], [-6.2, -42.0], [6.2, -42.0]]:
		paper_lamp(q[0], 7.2, q[1])
	h.note(2.8, -41.0, 0.3, "looking at the moon", "In autumn, families in Japan sit together and look at the full moon. They see a rabbit in it, pounding rice cakes.")

func armour(o: Vector3) -> void:
	var red: String = h.key("", "a8302a")
	var black: String = h.key("", "24262e")
	var gold: String = h.key("", "e0b45a")
	h.rod(black, o, o + Vector3(0, 0.6, 0), 0.1)
	for i in 4:
		h.lathe(red if i % 2 == 0 else black, o + Vector3(0, 0.62 + i * 0.13, 0), [[0.52 - i * 0.05, 0.0], [0.44 - i * 0.05, 0.16]], 8, Vector2(4, 1), false, Basis.from_scale(Vector3(1, 1, 0.7)))
	h.ball(black, o + Vector3(0, 1.36, 0), Vector3(0.74, 0.74, 0.5))
	for i in 3:
		h.bar(red, o + Vector3(-0.30, 1.22 + i * 0.13, 0.24), o + Vector3(0.30, 1.22 + i * 0.13, 0.24), 0.05, 0.05)
	for s in [-1.0, 1.0]:
		for i in 4:
			h.box(red if i % 2 == 0 else black, o + Vector3(s * (0.47 + i * 0.035), 1.56 - i * 0.13, 0), Vector3(0.10, 0.14, 0.44), 1.0)
		h.rod(gold, o + Vector3(s * 0.12, 2.06, 0.2), o + Vector3(s * 0.42, 2.46, 0.16), 0.045, 0.015)
	h.ball(h.key("", "3a2a24"), o + Vector3(0, 1.84, 0.02), Vector3(0.36, 0.40, 0.36))
	h.lathe(black, o + Vector3(0, 1.90, 0), [[0.36, 0.0], [0.26, 0.10], [0.24, 0.20], [0.14, 0.30], [0.0, 0.34]], 16, Vector2.ONE, true)
	h.box(red, o + Vector3(0, 1.74, 0.17), Vector3(0.26, 0.16, 0.06), 1.0)
	h.post(o.x, o.z, 0.5, o.y, o.y + 2)

# ------------------------------------------------------------ London: the old parliament

func porch_london() -> void:
	var stone: String = h.key("palestone", "fff4e0")
	h.box(stone, Vector3(-1.7, 1.9, 0.1), Vector3(0.7, 4.2, 1.8), 0.4)
	h.box(stone, Vector3(1.7, 1.9, 0.1), Vector3(0.7, 4.2, 1.8), 0.4)
	for s in [-1.0, 1.0]:
		h.bar(stone, Vector3(s * 2.1, 3.9, 0.1), Vector3(0, 5.7, 0.1), 1.8, 0.4, 0.4)
		h.lathe(stone, Vector3(s * 1.7, 4.0, 0.7), [[0.34, 0.0], [0.30, 0.5], [0.0, 1.5]], 8)
		h.torch(s * 1.7, 2.3, 1.02, 0.0, h.key("", "2a2a30"), "ffd8a0", 1.3)
	h.box(h.key("", "15110e"), Vector3(0, 2.0, 0.0), Vector3(2.8, 4.2, 0.2))
	h.face(stone, [Vector3(-1.9, 3.7, 0.2), Vector3(1.9, 3.7, 0.2), Vector3(0, 5.5, 0.2), Vector3(0, 5.5, 0.2)], [Vector3.BACK], [Vector2(0, 0), Vector2(1.5, 0), Vector2(0.75, -0.8), Vector2(0.75, -0.8)], [])
	h.framed(h.key("clock"), Vector3(0, 4.35, 0.24), 0.0, 0.9, 0.9, h.key("", "e0b45a"), 0.06)
	for s in [-1.0, 1.0]:
		h.pic(h.key("darkwood", "ffd8b0"), Vector3(s * 0.69, 1.8, 0.3), 0.0, 1.36, 3.6, Vector2(0, 1.8), Vector2(0.7, 0))
		h.ball(h.key("", "d8b050"), Vector3(s * 0.16, 1.3, 0.36), Vector3.ONE * 0.13)
		for y in [0.7, 2.9]:
			h.box(h.key("", "2a2a30"), Vector3(s * 0.75, y, 0.34), Vector3(1.0, 0.10, 0.04), 1.0)
	h.box(stone, Vector3(0, 0.02, 1.7), Vector3(4.2, 0.16, 1.6), 0.4)
	h.solid(0, 0, 2.1, 0.9, -1, 5)

func london() -> void:
	var stone: String = h.key("palestone", "fff4e0")
	var wood: String = h.key("darkwood", "ffd8b0")
	var brass: String = h.key("", "d8a84a")
	var iron: String = h.key("", "3a3a42")
	h.carpet(h.key("carpetR"), 0, 4, 15.5, 2.4, 23, 0.42)
	for z in [6.0, 11.0, 19.0, 24.0]:
		h.tall_window("stain", -7.0, 6.2, z, PI / 2, 1.5, 3.4, stone, "point", 0.95, "ffd8c0")
		h.tall_window("stain", 7.0, 6.2, z, -PI / 2, 1.5, 3.4, stone, "point", 0.95, "c8d8ff")
	for z in [8.5, 21.5]:
		for s in [-1.0, 1.0]:
			knight(Vector3(s * 6.0, 4, z), -PI / 2 if s > 0 else PI / 2)
		h.chandelier(0, 8.8, z, 1.5, 10, iron, 4.0)
	for z in [16.5, 26.0]:
		h.banner(h.key("carpetR"), -6.98, 9.4, z, PI / 2, 1.3, 2.6, brass)
		h.banner(h.key("carpetB"), 6.98, 9.4, z, -PI / 2, 1.3, 2.6, brass)
	h.framed(h.key("clock", "ffffff", 0.2), Vector3(0, 9.6, 3.04), 0.0, 2.2, 2.2, brass, 0.14)
	h.tall_window("stain", -4.4, 6.4, 3.0, 0.0, 1.6, 4.0, stone, "point", 1.0, "ffe0c8")
	h.tall_window("stain", 4.4, 6.4, 3.0, 0.0, 1.6, 4.0, stone, "point", 1.0, "ffe0c8")
	h.note(-2.8, 24.6, 0.0, "the great hall", "The oldest hall of the real palace is more than 900 years old. Its huge wooden roof is held up without a single pillar in the middle.")
	# the green benches
	for s in [-1.0, 1.0]:
		for i in 3:
			var z: float = 14.0 + s * (3.0 + i * 1.5)
			if i > 0:
				h.box(wood, Vector3(-15.2, 4 + 0.2 * i, z), Vector3(12.0, 0.4 * i, 1.5), 0.5)
				h.plat(-15.2, z, 6.0, 0.75, 0, 4 + 0.4 * i, 4 + 0.4 * i)
			h.box(h.key("", "2f7a4a"), Vector3(-15.2, 4.42 + 0.4 * i, z), Vector3(11.4, 0.24, 0.66), 0.8)
			h.box(h.key("", "2a6e42"), Vector3(-15.2, 4.86 + 0.4 * i, z + s * 0.36), Vector3(11.4, 0.70, 0.16), 0.8)
			h.box(wood, Vector3(-15.2, 4.16 + 0.4 * i, z), Vector3(11.4, 0.34, 0.5), 0.5)
			for k in 8:
				h.box(wood, Vector3(-20.9 + k * 1.63, 4.6 + 0.4 * i, z + s * 0.1), Vector3(0.08, 0.60, 0.76), 0.8)
			h.solid(-15.2, z + s * 0.1, 5.75, 0.42, 4, 4.6 + 0.4 * i)
	h.table(wood, -17.4, 4, 14.0, 2.6, 1.2, 0.84)
	h.box(h.key("", "7a2f2a"), Vector3(-17.8, 4.9, 14.0), Vector3(0.5, 0.12, 0.36), 1.0, 0.2)
	h.box(h.key("", "2f4a6a"), Vector3(-17.0, 4.9, 13.9), Vector3(0.44, 0.10, 0.34), 1.0, -0.3)
	h.box(wood, Vector3(-23.3, 5.7, 14.0), Vector3(0.5, 3.4, 1.9), 0.5)
	h.box(wood, Vector3(-22.7, 7.5, 14.0), Vector3(1.6, 0.24, 2.3), 0.5)
	h.box(h.key("", "2f7a4a"), Vector3(-22.9, 5.0, 14.0), Vector3(0.7, 0.3, 1.1), 0.8)
	h.solid(-23.4, 14.0, 0.5, 1.0, 4, 7.5)
	for x in [-20.0, -15.0, -10.6]:
		h.chandelier(x, 7.9, 14.0, 0.9, 6, brass, 2.2)
	h.note(-10.0, 11.6, PI / 2, "green and red", "In the real parliament the members sit on green benches in one house and on red benches in the other. If you follow the colour of the carpet, you never get lost.")
	# the library
	for x in [10.6, 14.6, 18.6]:
		h.shelf(x, 4, 7.02, 0.0, 3.6, 4.0, wood)
		h.shelf(x, 4, 20.98, PI, 3.6, 4.0, wood)
	h.fireplace(h.key("marble", "e8e0d8"), 20.98, 4, 14.0, -PI / 2, 2.8, 5.0)
	h.shelf(20.98, 4, 18.0, -PI / 2, 3.0, 4.0, wood)
	h.rug(h.key("rug"), 15.0, 4, 14.0, 5.6, 3.6)
	h.sofa(h.key("", "7a2f34"), 16.8, 4, 11.6, 0.0, 2.2)
	h.sofa(h.key("", "7a2f34"), 16.8, 4, 16.6, PI, 2.2)
	h.table(wood, 13.4, 4, 14.0, 1.0, 2.2, 0.76)
	h.lathe(h.key("", "3f8fc0"), Vector3(13.4, 5.16, 14.5), [[0.0, -0.32], [0.23, -0.23], [0.32, 0.0], [0.23, 0.23], [0.0, 0.32]], 18, Vector2.ONE, true)
	h.lathe(brass, Vector3(13.4, 4.76, 13.5), [[0.12, 0.0], [0.03, 0.04], [0.03, 0.3]], 12)
	h.lathe(h.key("", "3faa6a", 0.6), Vector3(13.4, 5.04, 13.5), [[0.24, 0.0], [0.10, 0.16]], 14)
	h.lamp(Vector3(13.4, 5.7, 13.6), "d8ffd0", 6, 1.0)
	h.chandelier(14.5, 7.2, 14.0, 1.2, 8, brass, 2.0)
	for s in [-1.0, 1.0]:
		h.bar(h.key("planks", "c89058"), Vector3(12.6 + s * 0.26, 4, 8.5), Vector3(12.6 + s * 0.26, 7.6, 7.5), 0.07, 0.07)
	for i in 8:
		h.bar(h.key("planks", "c89058"), Vector3(12.34, 4.4 + i * 0.42, 8.38 - i * 0.116), Vector3(12.86, 4.4 + i * 0.42, 8.38 - i * 0.116), 0.05, 0.05)
	h.note(10.2, 11.2, PI / 2, "the great bell", "The real bell called Big Ben weighs more than 13 tonnes, as much as two big elephants. It first rang in 1859.")
	# the cellar
	for z in [0.0, -6.0]:
		var y: float = h.floor_of(h.rooms[3], 0, z)
		h.torch(-1.94, y + 2.0, z, PI / 2, iron)
		h.torch(1.94, y + 2.0, z, -PI / 2, iron)
	for z in [-13.5, -18.5, -23.5]:
		for x in [-4.4, 4.4]:
			h.pillar(h.key("brick", "f0c8b0"), x, 0, z, 5.6, 0.42, stone, "square")
			h.torch(x + (0.36 if x < 0 else -0.36), 2.2, z, PI / 2 if x < 0 else -PI / 2, iron)
	for i in 12:
		h.barrel(6.6 + 0.92 * (i % 3), 0, -12.4 - 0.95 * (i / 3), 0.95)
	for i in 4:
		h.barrel(7.0 + 0.92 * (i % 2), 0.95, -12.8 - 0.95 * (i / 2), 0.9)
	for i in 6:
		h.barrel(-8.2 + 0.92 * (i % 2), 0, -13.0 - 0.95 * (i / 2), 0.95)
	h.prop("crate", -7.6, 0, -20.0, 0.3, 1.0)
	h.prop("crate", 7.6, 0, -24.8, 0.8, 1.1)
	h.note(3.0, -14.6, 0.4, "the gunpowder plot", "In 1605 a man called Guy Fawkes hid 36 barrels of gunpowder in the cellar below the parliament. He was caught just in time. Children in England still remember it every fifth of November.")
	# the clock maker's den
	h.framed(h.key("clock", "ffffff", 0.35), Vector3(0, 3.4, -40.94), 0.0, 2.6, 2.6, brass, 0.2)
	h.lamp(Vector3(0, 3.6, -39.2), "ffe8b8", 8, 1.3)
	for q in [[-3.8, 3.4, 1.2, 14, 0.5], [-2.0, 4.5, 0.62, 8, -0.95], [3.8, 3.6, 1.0, 12, -0.5], [2.4, 2.4, 0.62, 8, 0.82]]:
		h.loose(Vector3(q[0], q[1], -40.7), func(): h.gear(brass if q[3] > 8 else h.key("", "a85a34"), q[2], int(q[3]), 0.16), "wheel", q[4])
	for q in [[-5.94, -31.0, 1.0], [-5.94, -33.6, 0.7], [-5.94, -36.0, 1.2]]:
		h.framed(h.key("clock"), Vector3(q[0], 2.9, q[1]), PI / 2, 1.2 * q[2], 1.2 * q[2], wood, 0.1)
	h.table(wood, 4.8, 0, -32.6, 1.4, 4.0, 0.84)
	for i in 6:
		h.lathe(brass, Vector3(4.6 + 0.3 * (i % 2), 0.85, -34.0 + i * 0.55), [[0.18, 0.0], [0.18, 0.05], [0.05, 0.05], [0.05, 0.12], [0.0, 0.12]], 12)
	h.lamp(Vector3(3.6, 3.0, -32.6), "ffe0a8", 9, 1.6)
	h.lamp(Vector3(-3.6, 3.0, -34.0), "ffe0a8", 9, 1.4)
	h.shelf(5.98, 0, -36.8, -PI / 2, 2.6, 3.0, wood)

func knight(o: Vector3, yaw: float) -> void:
	var B := Basis(Vector3.UP, yaw)
	var s1: String = h.key("", "a8b0bc")
	var s2: String = h.key("", "7a828e")
	h.lathe(h.key("palestone", "fff4e0"), o, [[0.62, 0.0], [0.62, 0.24], [0.54, 0.34], [0.0, 0.34]], 8, Vector2(4, 1))
	var p := o + Vector3(0, 0.34, 0)
	for s in [-1.0, 1.0]:
		h.rod(s1, p + B * Vector3(s * 0.15, 0.08, 0), p + B * Vector3(s * 0.13, 0.86, 0), 0.10, 0.12)
		h.ball(s2, p + B * Vector3(s * 0.15, 0.48, 0.03), Vector3(0.26, 0.20, 0.26), 10)
		h.ball(s2, p + B * Vector3(s * 0.16, 0.06, 0.08), Vector3(0.22, 0.16, 0.40), 10, yaw)
		h.ball(s2, p + B * Vector3(s * 0.36, 1.42, 0), Vector3(0.34, 0.28, 0.34), 12)
		h.rod(s1, p + B * Vector3(s * 0.40, 1.36, 0), p + B * Vector3(s * 0.40, 0.96, 0.10), 0.08, 0.07)
		h.rod(s1, p + B * Vector3(s * 0.40, 0.96, 0.10), p + B * Vector3(s * 0.10, 1.04, 0.34), 0.07, 0.06)
	h.lathe(s1, p + Vector3(0, 0.82, 0), [[0.27, 0.0], [0.22, 0.16], [0.32, 0.5], [0.24, 0.72], [0.0, 0.76]], 14, Vector2.ONE, true, Basis.from_scale(Vector3(1, 1, 0.9)))
	h.ball(s1, p + Vector3(0, 1.72, 0), Vector3(0.36, 0.42, 0.38))
	h.box(h.key("", "15161a"), p + B * Vector3(0, 1.74, 0.17), Vector3(0.26, 0.04, 0.06), 1.0, yaw)
	h.rod(h.key("", "c8382a"), p + Vector3(0, 1.88, 0), p + B * Vector3(0, 2.16, -0.24), 0.05, 0.10)
	h.bar(h.key("", "c8d0d8"), p + B * Vector3(0, 0.0, 0.38), p + B * Vector3(0, 1.10, 0.36), 0.08, 0.03)
	h.bar(h.key("", "d8a84a"), p + B * Vector3(-0.2, 1.10, 0.36), p + B * Vector3(0.2, 1.10, 0.36), 0.06, 0.06)
	h.post(o.x, o.z, 0.6, o.y, o.y + 2.2)

# ------------------------------------------------------------ home: your own house

func home() -> void:
	var white: String = h.key("", "fbf5ea")
	var wood: String = h.key("planks", "d8a068")
	var dark: String = h.key("darkwood", "ffd8b0")
	var brass: String = h.key("", "d8a84a")
	# the hallway
	h.rug(h.key("rug"), 0, 0, 10.6, 2.2, 4.0)
	h.lamp(Vector3(0, 3.0, 9), "ffe0b0", 8, 1.4)
	h.lathe(h.key("", "ffe8c0", 1.0), Vector3(0, 3.2, 9), [[0.26, 0.0], [0.16, 0.24], [0.04, 0.26]], 16, Vector2.ONE, true)
	h.rod(brass, Vector3(0, 3.4, 9), Vector3(0, 3.8, 9), 0.02)
	h.box(wood, Vector3(-3.34, 1.7, 12.6), Vector3(0.08, 0.16, 1.9), 0.8)
	for i in 4:
		var z := 11.9 + i * 0.46
		h.ball(brass, Vector3(-3.24, 1.66, z), Vector3.ONE * 0.09, 8)
		h.ball(h.key("", ["c8402f", "2f6a9a", "e8b83a", "4f8a5a"][i]), Vector3(-3.16, 1.26, z), Vector3(0.24, 0.86, 0.36))
	for i in 3:
		for s in [0.0, 0.18]:
			h.ball(h.key("", ["c8402f", "3a3a42", "e8b83a"][i]), Vector3(-3.05, 0.08, 11.9 + i * 0.5 + s), Vector3(0.36, 0.16, 0.15), 10)
	h.table(white, 2.98, 0, 5.2, 0.6, 1.3, 0.8)
	h.lathe(h.key("plaster", "6aa8c8"), Vector3(2.98, 0.8, 5.2), [[0.08, 0.0], [0.14, 0.12], [0.06, 0.3], [0.08, 0.34], [0.05, 0.3]], 12, Vector2.ONE, true)
	for i in 5:
		var a := i * 1.3
		h.rod(h.key("", "4a8a3a"), Vector3(2.98, 1.1, 5.2), Vector3(2.98 + 0.13 * cos(a), 1.42, 5.2 + 0.13 * sin(a)), 0.012)
		h.ball(h.key("", ["ff8a7a", "ffd84a", "ffffff"][i % 3]), Vector3(2.98 + 0.14 * cos(a), 1.46, 5.2 + 0.14 * sin(a)), Vector3.ONE * 0.13, 8)
	h.framed(h.key("photo:home"), Vector3(3.36, 2.3, 12.8), -PI / 2, 1.4, 1.0, dark, 0.08)
	h.framed(h.key("paintA"), Vector3(-3.36, 2.3, 5.2), PI / 2, 1.2, 0.9, dark, 0.08)
	# the living room
	h.fireplace(h.key("brick"), -14.98, 0, 9.0, PI / 2, 2.6, 3.8)
	h.rug(h.key("rug"), -10.8, 0, 9.0, 5.0, 3.4, PI / 2)
	h.sofa(h.key("", "4a8ab0"), -8.0, 0, 5.6, 0.0, 2.6)
	h.sofa(h.key("", "4a8ab0"), -6.4, 0, 12.4, -PI / 2, 2.2)
	h.table(wood, -10.6, 0, 9.0, 1.0, 1.4, 0.44)
	h.box(h.key("", "e8e0d0"), Vector3(-10.6, 0.46, 9.2), Vector3(0.42, 0.04, 0.3), 1.0, 0.4)
	h.lathe(h.key("", "e8f4ff"), Vector3(-10.5, 0.44, 8.6), [[0.06, 0.0], [0.08, 0.14], [0.06, 0.14], [0.0, 0.04]], 12)
	h.shelf(-11.6, 0, 3.02, 0.0, 2.6, 3.0, white)
	h.window("photo:home", -7.2, 1.95, 3.04, 0.0, 2.0, 1.5, white, 0.85, "fff4d8")
	h.window("photo:home", -11.0, 1.95, 14.96, PI, 2.6, 1.6, white, 0.85, "fff4d8")
	h.plant(-14.2, 0, 4.0, 1.4)
	h.lamp(Vector3(-9.0, 3.0, 9.0), "ffe0b0", 9, 1.3)
	h.lathe(h.key("", "ffe8c0", 0.9), Vector3(-5.2, 1.5, 14.2), [[0.26, 0.0], [0.16, 0.34]], 16, Vector2.ONE, true)
	h.rod(brass, Vector3(-5.2, 0, 14.2), Vector3(-5.2, 1.6, 14.2), 0.03)
	h.lamp(Vector3(-5.6, 1.9, 13.8), "ffd8a0", 6, 1.2)
	# the kitchen
	var cup: String = h.key("panel", "8ac8b8")
	for q in [[13.66, 5.0, 3.4], [13.66, 11.6, 5.8]]:
		h.box(cup, Vector3(q[0], 0.44, q[1]), Vector3(0.66, 0.88, q[2]), 1.0)
		h.box(h.key("marble"), Vector3(q[0] - 0.02, 0.92, q[1]), Vector3(0.74, 0.07, q[2] + 0.04), 0.7)
		h.solid(q[0], q[1], 0.36, q[2] / 2, 0, 1.0)
	h.box(cup, Vector3(13.78, 2.6, 5.0), Vector3(0.42, 0.9, 3.4), 1.0)
	h.box(h.key("", "e8ecf0"), Vector3(13.6, 0.50, 7.7), Vector3(0.76, 1.0, 1.5), 1.0)
	h.box(h.key("", "20242c"), Vector3(13.21, 0.46, 7.7), Vector3(0.04, 0.5, 1.0), 1.0)
	h.solid(13.6, 7.7, 0.4, 0.8, 0, 1.0)
	for i in 4:
		h.lathe(h.key("", "20242c"), Vector3(13.42 + 0.34 * (i % 2), 1.0, 7.38 + 0.62 * (i / 2)), [[0.14, 0.0], [0.14, 0.02], [0.0, 0.02]], 14)
	h.lathe(h.key("", "c8402f"), Vector3(13.42, 1.02, 8.0), [[0.17, 0.0], [0.17, 0.20], [0.0, 0.22]], 16)
	h.lathe(h.key("", "3a3a42"), Vector3(13.44, 1.02, 7.38), [[0.13, 0.0], [0.20, 0.05], [0.18, 0.05], [0.0, 0.02]], 16)
	h.lathe(h.key("", "f0c070"), Vector3(13.44, 1.05, 7.38), [[0.15, 0.0], [0.15, 0.02], [0.0, 0.02]], 14)
	h.window("photo:home", 13.96, 2.1, 11.4, -PI / 2, 2.4, 1.4, white, 0.85, "fff4d8")
	h.box(h.key("", "f4f0e4"), Vector3(5.2, 1.0, 14.4), Vector3(1.1, 2.0, 0.9), 1.0)
	h.box(h.key("", "b8b4a8"), Vector3(5.2, 1.3, 13.94), Vector3(1.1, 0.03, 0.03), 1.0)
	h.box(brass, Vector3(4.86, 1.5, 13.92), Vector3(0.05, 0.3, 0.05), 1.0)
	h.solid(5.2, 14.4, 0.55, 0.45, 0, 2.0)
	h.pic(h.key("paintC"), Vector3(5.4, 1.65, 13.93), PI, 0.36, 0.28)
	h.table(wood, 8.6, 0, 9.0, 1.7, 2.6, 0.78)
	for q in [[7.3, 8.4, PI / 2], [7.3, 9.6, PI / 2], [9.9, 8.4, -PI / 2], [9.9, 9.6, -PI / 2]]:
		h.chair(white, q[0], 0, q[1], q[2], h.key("", "e8b83a"))
	for z in [8.3, 9.6]:
		h.lathe(h.key("", "ffffff"), Vector3(8.2, 0.78, z), [[0.16, 0.0], [0.24, 0.03], [0.0, 0.02]], 14)
		for k in 4:
			h.lathe(h.key("", "e0a050"), Vector3(8.2, 0.81 + k * 0.035, z), [[0.17, 0.0], [0.17, 0.03], [0.0, 0.03]], 14)
		h.ball(h.key("", "c8302f"), Vector3(8.2, 0.99, z), Vector3.ONE * 0.08, 8)
	h.lamp(Vector3(9.0, 3.0, 9.0), "ffe8c8", 9, 1.5)
	h.lathe(h.key("", "e8b83a", 0.5), Vector3(8.6, 2.6, 9.0), [[0.36, 0.0], [0.22, 0.18], [0.04, 0.30]], 18, Vector2.ONE, true)
	h.rod(brass, Vector3(8.6, 2.9, 9.0), Vector3(8.6, 3.8, 9.0), 0.015)
	h.use_spot(Vector3(10.4, 0, 6.6), 1.6, "smell the pancakes", func(): h.g.hud.say("Pancakes! Your tummy rumbles. Take one? Better take two.", 4.0))
	# the stairs, with pictures of every journey
	for i in 4:
		var z := 0.4 - i * 2.0
		var y: float = h.floor_of(h.rooms[3], 0, z) + 2.0
		h.framed(h.key("photo:" + ["maldives", "norway", "egypt", "japan"][i]), Vector3(-1.56, y, z), PI / 2, 1.0, 0.74, dark, 0.07)
		h.framed(h.key("photo:" + ["brazil", "florence", "mexico", "london"][i]), Vector3(1.56, y, z), -PI / 2, 1.0, 0.74, dark, 0.07)
	h.lamp(Vector3(0, 3.4, -0.6), "ffe0b0", 7, 1.0)
	h.lamp(Vector3(0, 5.6, -5.4), "ffe0b0", 7, 1.0)
	# your room
	h.box(wood, Vector3(5.4, 3.5, -10.4), Vector3(1.6, 0.36, 2.9), 0.7)
	h.box(wood, Vector3(5.4, 3.95, -8.98), Vector3(1.7, 1.4, 0.12), 0.7)
	h.box(h.key("", "fbf8f0"), Vector3(5.4, 3.76, -10.4), Vector3(1.5, 0.26, 2.7), 1.0)
	h.box(h.key("starceil", "ffffff"), Vector3(5.4, 3.86, -10.9), Vector3(1.58, 0.16, 1.9), 0.4)
	h.ball(h.key("", "ffffff"), Vector3(5.4, 4.0, -9.5), Vector3(1.1, 0.30, 0.6))
	h.solid(5.4, -10.4, 0.85, 1.5, 3.2, 4.0)
	h.use_spot(Vector3(4.2, 3.2, -11.0), 1.6, "look at your bed", func(): h.g.hud.say("Your bed, still warm. When all three souvenirs are packed, go to bed at your front door.", 5.0))
	h.table(wood, -5.6, 3.2, -11.0, 1.1, 2.2, 0.76)
	h.chair(white, -4.6, 3.2, -11.0, -PI / 2, h.key("", "c8402f"))
	for i in 3:
		h.box(h.key("", ["f4f0e4", "c8e0f4", "f4e0c8"][i]), Vector3(-5.6, 3.97 + i * 0.006, -11.5 + i * 0.4), Vector3(0.4, 0.01, 0.3), 1.0, 0.5 * i - 0.4)
	for i in 5:
		h.rod(h.key("", ["e8402f", "ffd23a", "3f7ae0", "4fc070", "8a4fb0"][i]), Vector3(-5.9, 3.96, -10.4), Vector3(-5.9 + 0.10 * cos(i * 1.3), 4.24, -10.4 + 0.10 * sin(i * 1.3)), 0.014)
	h.window("photo:home", -6.46, 5.2, -11.0, PI / 2, 2.0, 1.4, white, 0.85, "dce8ff")
	h.window("photo:home", 6.46, 5.2, -14.8, -PI / 2, 2.0, 1.4, white, 0.85, "dce8ff")
	h.rug(h.key("rug"), 0, 3.2, -13.6, 4.4, 3.0)
	h.prop("toys", 3.6, 3.2, -18.6, 0.2, 0.9)
	h.shelf(-3.4, 3.2, -19.98, 0.0, 2.6, 2.6, white)
	for i in 6:
		h.box(h.key("", ["e8402f", "ffd23a", "3f7ae0", "4fc070", "f08a3a", "8a4fb0"][i]), Vector3(-0.8 + 0.42 * (i % 3), 3.38 + 0.34 * (i / 3), -12.6 + 0.10 * (i % 2)), Vector3.ONE * 0.34, 1.0, 0.3 * i)
	h.lamp(Vector3(0, 6.2, -14), "ffe4c0", 10, 1.4)
	h.loose(Vector3(0, 6.3, -13.6), func():
		for i in 5:
			var a := TAU * i / 5
			h.rod(white, Vector3(0, 0.3, 0), Vector3(cos(a) * 0.9, 0.2, sin(a) * 0.9), 0.014)
			h.rod(white, Vector3(cos(a) * 0.9, 0.2, sin(a) * 0.9), Vector3(cos(a) * 0.9, -0.3 - 0.1 * (i % 2), sin(a) * 0.9), 0.006)
			h.ball(h.key("", ["ffd84a", "ff8a6a", "7ac8f0", "ffffff", "b08ae0"][i], 0.3), Vector3(cos(a) * 0.9, -0.42 - 0.1 * (i % 2), sin(a) * 0.9), Vector3.ONE * 0.26, 10), "spin", 0.4)
	# the room of souvenirs: one shelf for every place
	var order: Array = h.g.Lore.ORDER
	var got: Array = Game.data.rewards
	for i in 10:
		var s := -1.0 if i < 5 else 1.0
		var z := -23.2 - (i % 5) * 2.4
		h.lathe(dark, Vector3(s * 6.7, 3.2, z), [[0.5, 0.0], [0.5, 0.12], [0.34, 0.22], [0.30, 0.86], [0.46, 0.98], [0.46, 1.06], [0.0, 1.06]], 16, Vector2(3, 1))
		h.post(s * 6.7, z, 0.5, 3.2, 4.3)
		h.framed(h.key("photo:" + order[i]), Vector3(s * 7.96, 5.6, z), -PI / 2 * s, 1.5, 1.1, brass, 0.08)
		var gift: String = h.g.Lore.BOSS[boss_of(order[i])].reward[0]
		if gift in got:
			var m: MeshInstance3D = h.g.thing(h.g.item_name(gift), h.AT + Vector3(s * 6.7, 4.85, z), 1.2)
			h.g.shine(m, Color("ffd76a"), 0.7)
			h.movers.append([m, "turn", m.position, 1.0])
		else:
			h.ball(h.key("", "4a4a66"), Vector3(s * 6.7, 4.5, z), Vector3.ONE * 0.34)
	h.carpet(h.key("carpetB"), 0, 3.2, -28.5, 2.6, 13.0, 0.42)
	h.chandelier(0, 6.2, -25.0, 1.1, 8, brass, 1.5)
	h.chandelier(0, 6.2, -31.0, 1.1, 8, brass, 1.5)
	h.note(-2.2, -23.0, 0.2, "your ten shelves", "One shelf for every place in the world where something strange has happened. Bring a treasure home from each night, and this room will shine.")
	h.framed(h.key("paintB"), Vector3(0, 6.0, -35.96), 0.0, 3.0, 2.1, brass, 0.14)

func boss_of(place: String) -> String:
	return JSON.parse_string(FileAccess.get_file_as_string("res://world/%s/place.json" % place)).boss
