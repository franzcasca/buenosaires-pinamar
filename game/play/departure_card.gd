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


## A card from a row of content/salidas.csv (texto, corre, peso), or null
## (with the reason in problem[0]) when it is wrong
static func from_row(row: Dictionary, problem: Array[String] = []) -> DepartureCard:
	var row_text := str(row.get("texto", ""))
	var row_shift := CsvTable.to_number(str(row.get("corre", "")))
	var row_weight := CsvTable.to_number(str(row.get("peso", "")), 1.0)
	if row_text.is_empty():
		problem.append("needs a 'texto'")
	elif is_nan(row_shift) or is_nan(row_weight) or row_shift != roundf(row_shift):
		problem.append("'corre' must be a whole number and 'peso' a number")
	if not problem.is_empty():
		return null
	var card := DepartureCard.new()
	card.text = row_text
	card.shift = roundi(row_shift)
	card.weight = maxf(row_weight, 0.0)
	return card
