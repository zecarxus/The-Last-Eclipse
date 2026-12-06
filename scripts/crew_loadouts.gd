extends RefCounted
class_name CrewLoadouts
## Character-specific starting kits for the six members of the expedition.
## Items are authored data; pickup, transfer, durability and use systems are future work.

const CREW: Array[Dictionary] = [
	{
		"id": "organiser",
		"name": "The Organiser",
		"role": "Field organiser",
		"inventory": [
			{"name": "Folded route map", "quantity": 1, "description": "A hand-marked map of the route to Edrath, with several uncertain forest paths."},
			{"name": "Charcoal sticks", "quantity": 3, "description": "For marking turns, leaving signs and copying symbols."},
			{"name": "Ration tin", "quantity": 2, "description": "A compact meal packed for the journey."},
			{"name": "Flint striker", "quantity": 1, "description": "A dependable way to make a small campfire."},
			{"name": "Whisper-link communicator", "quantity": 1, "description": "A personal crew handset tuned to the shared expedition band. Voice functions are not connected yet."}
		]
	},
	{
		"id": "pilot",
		"name": "The Pilot",
		"role": "Flight systems and navigation",
		"inventory": [
			{"name": "Brass bearing compass", "quantity": 1, "description": "A finely marked instrument used to check heading when the lighthouse instruments disagree."},
			{"name": "Rotor spanner", "quantity": 1, "description": "A compact tool sized for the flying lighthouse's copied mechanisms."},
			{"name": "Spare gauge glass", "quantity": 2, "description": "Replacement glass for cracked pressure and fuel instruments."},
			{"name": "Signal pennant", "quantity": 1, "description": "A bright cloth marker for communicating simple directions at a distance."},
			{"name": "Whisper-link communicator", "quantity": 1, "description": "A personal crew handset tuned to the shared expedition band. Voice functions are not connected yet."}
		]
	},
	{
		"id": "negotiator",
		"name": "The Negotiator",
		"role": "Contracts and diplomacy",
		"inventory": [
			{"name": "Contract folio", "quantity": 1, "description": "The expedition's sealed instructions and a record of the agreed terms."},
			{"name": "Wax seal kit", "quantity": 1, "description": "Wax and a small stamp for keeping documents closed and identifiable."},
			{"name": "Trade tokens", "quantity": 8, "description": "A modest set of local exchange tokens collected before departure."},
			{"name": "Pocket ledger", "quantity": 1, "description": "Names, debts and promises that should not be trusted to memory alone."},
			{"name": "Whisper-link communicator", "quantity": 1, "description": "A personal crew handset tuned to the shared expedition band. Voice functions are not connected yet."}
		]
	},
	{
		"id": "veteran",
		"name": "The Veteran",
		"role": "Fieldcraft and survival",
		"inventory": [
			{"name": "Bandage roll", "quantity": 2, "description": "Clean cloth for ordinary field first aid."},
			{"name": "Climbing hook", "quantity": 1, "description": "A small iron hook for securing a rope to suitable old masonry or timber."},
			{"name": "Oil flask", "quantity": 1, "description": "Fuel for a sheltered hand lantern."},
			{"name": "Whetstone", "quantity": 1, "description": "A personal maintenance stone, worn smooth at the edges."},
			{"name": "Whisper-link communicator", "quantity": 1, "description": "A personal crew handset tuned to the shared expedition band. Voice functions are not connected yet."}
		]
	},
	{
		"id": "researcher",
		"name": "The Researcher",
		"role": "History and observation",
		"inventory": [
			{"name": "Hand lens", "quantity": 1, "description": "For inspecting fine marks, inscriptions and unusual materials."},
			{"name": "Rubbing paper", "quantity": 6, "description": "Thin sheets for copying carved symbols without damaging them."},
			{"name": "Graphite sticks", "quantity": 2, "description": "For notes, sketches and transferring impressions."},
			{"name": "Fold-out plate camera", "quantity": 1, "description": "A compact field camera with a small supply of glass plates for recording discoveries."},
			{"name": "Whisper-link communicator", "quantity": 1, "description": "A personal crew handset tuned to the shared expedition band. Voice functions are not connected yet."}
		]
	},
	{
		"id": "unpredictable",
		"name": "The Unpredictable One",
		"role": "Improvisation and lateral thinking",
		"inventory": [
			{"name": "Pocket mirror", "quantity": 1, "description": "A scratched mirror that can redirect light around corners."},
			{"name": "Fine cord spool", "quantity": 1, "description": "A length of strong cord for improvised measuring and simple mechanisms."},
			{"name": "Puzzle coin", "quantity": 1, "description": "An old coin with a rotating inner face and an unfamiliar mark."},
			{"name": "Chalk nub", "quantity": 2, "description": "For leaving quick marks on stone and timber."},
			{"name": "Whisper-link communicator", "quantity": 1, "description": "A personal crew handset tuned to the shared expedition band. Voice functions are not connected yet."}
		]
	}
]

static func get_profiles() -> Array:
	return CREW.duplicate(true)

static func get_profile(index: int) -> Dictionary:
	if index < 0 or index >= CREW.size():
		return {}
	return CREW[index].duplicate(true)

static func get_profile_count() -> int:
	return CREW.size()
