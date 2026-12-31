extends NpcScript


static func get_teleports(_from_map: int) -> Array[int]:
	return [NewYearHill.MAP]


func talk() -> void:
	if get_level() < 10:
		await say(todo("Come celebrate on New Year Hill once you reach Level 10!"))
		return
	if await ask_yes_no(todo("Would you like to visit #bNew Year Hill#k?")) == 1:
		warp(NewYearHill.MAP)
