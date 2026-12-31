extends "res://server/scripts/quest/q500030e.gd"


func talk() -> void:
	if await ask_accept(todo("Celebrate the New Year with a small firework and a big one?")) != 1:
		return
	if start_quest():
		await super.talk()
