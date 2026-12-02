extends Node

# Autoload: the scene reloads on every zone change, so inventory state lives here.
signal changed

const SLOTS := 20 # 5x4 grid in the UI
const NATURE := "res://assets/starter_village/16x16/nature/%s.png"
const PROPS := "res://assets/starter_village/16x16/props/%s.png"
# Placeholder items. stack = max per slot, icon = sprite path (UI scales it later).
const ITEMS := {
	"wood":     {"name": "Wood", "stack": 99, "icon": NATURE % "log_pile"},
	"stone":    {"name": "Stone", "stack": 99, "icon": NATURE % "rock_small"},
	"mushroom": {"name": "Mushroom", "stack": 20, "icon": NATURE % "mushrooms_red"},
	"grain":    {"name": "Grain", "stack": 50, "icon": PROPS % "sack_grain"},
}

# Each slot is null or {id, count}.
var slots: Array = []

func _init() -> void:
	slots.resize(SLOTS)

# Add n of id: tops up existing stacks first, then empty slots. Returns the leftover that didn't fit.
func add(id: String, n: int) -> int:
	var cap: int = ITEMS[id].stack
	for s: Variant in slots:
		if n == 0:
			break
		if s != null and s.id == id:
			var take := mini(n, cap - s.count)
			s.count += take
			n -= take
	for i in SLOTS:
		if n == 0:
			break
		if slots[i] == null:
			var take := mini(n, cap)
			slots[i] = {"id": id, "count": take}
			n -= take
	changed.emit()
	return n

# All or nothing: returns false and changes nothing if there are fewer than n.
func remove(id: String, n: int) -> bool:
	if count(id) < n:
		return false
	for i in SLOTS:
		if n == 0:
			break
		var s: Variant = slots[i]
		if s != null and s.id == id:
			var take := mini(n, s.count)
			s.count -= take
			n -= take
			if s.count == 0:
				slots[i] = null
	changed.emit()
	return true

func count(id: String) -> int:
	var total := 0
	for s: Variant in slots:
		if s != null and s.id == id:
			total += s.count
	return total
