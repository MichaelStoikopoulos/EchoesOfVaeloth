extends RefCounted

enum Room { CELLAR, SLUICE, GALLERY, STORE, AQUEDUCT }
const NAMES = ["Cooper’s Cellar", "The Sluice", "Pump Gallery", "Smugglers’ Store", "Aqueduct"]
const ORDER = ["Fish", "Boat", "Lantern"]
const NORTH := Vector3(0,0,-6.8)
const WEST := Vector3(-6.8,0,0)
const EAST := Vector3(6,0,0)
const PLATES = [Vector3(-2,0,2), Vector3(2,0,-2), Vector3(-2,0,-2)]
const SPAWNS = [
	[Vector3(-4,0,-4),Vector3(4,0,-2),Vector3(-2,0,5)],
	[],
	[Vector3(-5,0,-3),Vector3(3,0,-4),Vector3(-3,0,1)],
	[Vector3(-4,0,3),Vector3(-2,0,-4),Vector3(3,0,-3)],
	[Vector3(-1,0,-2),Vector3(-5,0,-4),Vector3(4,0,-5)]
]
var room := Room.CELLAR
var mural := false
var crank := false
var step := 0
var finished := false
var notice := ""
var notice_left := 0.0

func solved() -> bool:
	return step == ORDER.size()

func objective() -> String:
	match room:
		Room.CELLAR: return "Clear the cellar and reach the shrine"
		Room.GALLERY: return "Defeat the guards and read the mural"
		Room.STORE: return "Defeat the guards and take the crank"
		Room.AQUEDUCT: return "Reach the Sanctuary gate"
	if solved():
		return "Channel drained  ·  Enter the Aqueduct"
	if mural and crank:
		return "From the bottom up  ·  Gates %d / 3\nMural   /   Fish below boat, lantern above" % step
	if mural:
		return "Find the brass crank in the Store"
	if crank:
		return "Read the mural in the Gallery"
	return "Explore both branches in any order"

# Only present valid interactions. Branch rewards are claimed on the way back.
func actions() -> Dictionary:
	if finished:
		return {}
	match room:
		Room.CELLAR: return {"Shrine  ·  Sluice": NORTH}
		Room.GALLERY: return {"Read mural  ·  Return": NORTH}
		Room.STORE: return {"Take crank  ·  Return": WEST}
		Room.AQUEDUCT: return {"Sanctuary gate": NORTH}
	if solved():
		return {"Aqueduct": EAST}
	var choices := {}
	if not mural:
		choices["Pump Gallery"] = WEST
	if not crank:
		choices["Smugglers’ Store"] = NORTH
	if mural and crank:
		for i in ORDER.size():
			choices[ORDER[i]] = PLATES[i]
	return choices

func announce(message: String) -> void:
	notice = message
	notice_left = 3.5

func interact(action: String) -> void:
	if not actions().has(action):
		return
	notice_left = 0
	match room:
		Room.CELLAR:
			room = Room.SLUICE
			announce("Shrine activated  ·  Checkpoint reached")
		Room.GALLERY:
			mural = true
			room = Room.SLUICE
			announce("Mural copied  ·  Fish below boat, lantern above")
		Room.STORE:
			crank = true
			room = Room.SLUICE
			announce("Brass crank recovered")
		Room.AQUEDUCT:
			finished = true
		Room.SLUICE:
			if action == "Pump Gallery":
				room = Room.GALLERY
			elif action == "Smugglers’ Store":
				room = Room.STORE
			elif action == "Aqueduct":
				room = Room.AQUEDUCT
			elif action == ORDER[step]:
				step += 1
				announce("The channel drains" if solved() else action + " gate open")
			else:
				step = 0
				announce("The sluice refills  ·  Try again")
