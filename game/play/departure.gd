## One family's departure: the day and hour they planned, the cards that came
## up, the real day and hour and the traffic they found.
class_name Departure
extends RefCounted

## Day of the month they planned, from 1
var planned_day := 1
## Hour they planned, 0 to 23
var planned_hour := 8
## Card of the day roll
var day_card: DepartureCard
## Card of the hour roll
var hour_card: DepartureCard
## Real day of the month, from 1
var day := 1
## Real hour, 0 to 23
var hour := 8
## Traffic level, one of DepartureRules.LEVELS
var level := DepartureRules.NORMAL


## Whether they left on the day and hour they planned
func on_time() -> bool:
	return day == planned_day and hour == planned_hour
