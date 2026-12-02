extends SceneTree

# Run: Godot_console.exe --headless --path . -s res://tests/inventory_test.gd
# Prints "inventory ok" on success; any failed assert stops with an error.

func _init() -> void:
	var inv: Node = load("res://inventory.gd").new()
	var fired := [0]
	inv.changed.connect(func(): fired[0] += 1)

	assert(inv.add("wood", 150) == 0) # 99 + 51 -> two slots
	assert(inv.count("wood") == 150)
	assert(inv.slots[0].count == 99 and inv.slots[1].count == 51)
	assert(inv.add("wood", 10) == 0) # tops up slot 1, not a new slot
	assert(inv.slots[1].count == 61 and inv.slots[2] == null)

	assert(not inv.remove("wood", 999)) # too many: nothing changes
	assert(inv.count("wood") == 160)
	assert(inv.remove("wood", 61)) # takes from the first slots first
	assert(inv.slots[0].count == 38 and inv.slots[1].count == 61)
	assert(inv.remove("wood", 99)) # empties both slots
	assert(inv.slots[0] == null and inv.slots[1] == null and inv.count("wood") == 0)

	for i in range(inv.SLOTS): # fill everything with mushrooms (20 per stack)
		assert(inv.add("mushroom", 20) == 0)
	assert(inv.add("mushroom", 5) == 5) # full: leftover returned
	assert(fired[0] > 0)

	inv.free()
	print("inventory ok")
	quit()
