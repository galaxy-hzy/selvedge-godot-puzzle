extends RefCounted

# Each output row reads the signed, one-based source row in a card.
# Pins contain [pick, one-based landing row, signed strand]. No solutions here.
const PATTERNS = [
	{"name": "First crossing", "cap": 3, "par": 2, "start": [1, 2, 3, 4], "target": [2, 3, 1, 4], "cards": [[2, 1, 3, 4], [1, 3, 2, 4], [1, 2, 4, 3]], "pins": []},
	{"name": "Twin shuttles", "cap": 4, "par": 3, "start": [1, 2, 3, 4], "target": [3, 4, 1, 2], "cards": [[2, 1, 4, 3], [1, 3, 2, 4], [2, 1, 3, 4]], "pins": []},
	{"name": "Five petals", "cap": 5, "par": 4, "start": [1, 2, 3, 4, 5], "target": [2, 4, 3, 5, 1], "cards": [[2, 1, 4, 3, 5], [1, 3, 2, 4, 5], [1, 2, 3, 5, 4], [1, 2, 4, 3, 5]], "pins": []},
	{"name": "The cascade", "cap": 6, "par": 5, "start": [1, 2, 3, 4, 5], "target": [5, 2, 4, 3, 1], "cards": [[2, 1, 3, 4, 5], [1, 3, 2, 5, 4], [2, 1, 4, 3, 5], [1, 2, 3, 5, 4]], "pins": []},
	{"name": "Other side", "cap": 4, "par": 3, "start": [1, 2, 3, 4], "target": [-4, 1, 2, -3], "cards": [[-2, 1, 3, 4], [1, 3, 2, 4], [1, 2, 4, -3]], "pins": []},
	{"name": "Folded iris", "cap": 6, "par": 5, "start": [1, 2, 3, 4, 5], "target": [5, -1, -4, -2, 3], "cards": [[2, 1, 3, -5, 4], [1, -3, -2, 4, 5], [-1, 2, 4, 3, 5], [1, 2, 3, 5, 4]], "pins": []},
	{"name": "Reversal", "cap": 7, "par": 6, "start": [1, 2, 3, 4, 5], "target": [-5, -4, 1, 3, -2], "cards": [[-2, -1, 3, 5, 4], [1, 3, 2, 5, -4], [2, 1, 4, -3, 5], [-1, 3, 2, 4, 5]], "pins": []},
	{"name": "Sixth spindle", "cap": 8, "par": 7, "start": [1, 2, 3, 4, 5, 6], "target": [4, 5, -6, -2, 3, -1], "cards": [[-2, 1, 3, 5, 4, 6], [1, 3, -2, 4, 6, -5], [1, 2, 4, 3, -5, 6], [2, 1, 4, -3, 6, 5]], "pins": []},
	{"name": "Golden pin", "cap": 7, "par": 6, "start": [1, 2, 3, 4, 5], "target": [2, -4, -5, -1, -3], "cards": [[2, -1, 3, 5, 4], [1, 3, 2, 4, -5], [-1, 2, -4, 3, 5], [1, 2, 3, -5, 4]], "pins": [[3, 5, -5]]},
	{"name": "Tension", "cap": 9, "par": 8, "start": [1, 2, 3, 4, 5, 6], "target": [-3, 5, 6, -2, -4, -1], "cards": [[2, -1, 3, 5, -4, 6], [1, -3, 2, 4, 6, 5], [-1, 2, 4, 3, 5, 6], [2, 1, 4, 3, 6, -5]], "pins": [[3, 1, 2], [5, 6, 6]]},
	{"name": "Lock stitch", "cap": 11, "par": 10, "start": [1, 2, 3, 4, 5, 6], "target": [3, -5, -6, -1, -4, 2], "cards": [[2, 1, 3, 4, -6, 5], [1, -3, 2, -5, 4, 6], [2, -1, 4, 3, 5, -6], [1, 2, 3, 5, -4, 6]], "pins": [[3, 3, -3], [6, 6, 6]]},
	{"name": "Royal brocade", "cap": 13, "par": 12, "start": [1, 2, 3, 4, 5, 6], "target": [6, 1, -5, -2, 4, -3], "cards": [[2, -1, 3, 5, 4, 6], [1, -3, 2, 4, -6, 5], [-2, 1, 4, 3, 6, -5], [1, 2, -4, -3, 5, 6], [-1, 3, 2, 5, 4, 6]], "pins": [[3, 5, 6], [6, 5, 5], [6, 2, 1], [9, 1, -1], [9, 6, 4]]},
]
