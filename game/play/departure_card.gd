## A departure card: what happened when leaving, and how much it moved the
## departure (days or hours, negative is earlier).
class_name DepartureCard
extends RefCounted

## Text shown when it comes up
var text: String
## Days or hours it moves the departure; negative is earlier
var shift: int
## Relative chance of this card
var weight := 1.0


## A card from one entry of content/salidas.json, or null if it is wrong
static func from_data(data: Variant) -> DepartureCard:
	if not data is Dictionary or str((data as Dictionary).get("text", "")).is_empty():
		return null
	var entry := data as Dictionary
	var card := DepartureCard.new()
	card.text = str(entry["text"])
	card.shift = int(entry.get("shift", 0))
	card.weight = maxf(float(entry.get("weight", 1.0)), 0.0)
	return card
