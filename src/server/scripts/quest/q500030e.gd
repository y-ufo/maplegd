extends QuestScript


## A full Use tab leaves the quest in progress so the reward can be claimed later.
func talk() -> void:
	var inventory: Inventory = get_character().inventory
	var slot: int = inventory.get_free_slot(ItemData.Tab.USE)
	if slot == 0 or inventory.get_free_slot(ItemData.Tab.USE, [slot]) == 0:
		await say(todo("Please make room for two fireworks in your Use tab."))
		return
	if complete_quest():
		ServerAurora.give_expiring(session, Fireworks.SMALL, 1, 7)
		ServerAurora.give_expiring(session, Fireworks.BIG, 1, 7)
		if await ask_yes_no(todo("Happy New Year! Would you like to visit New Year Hill?")) == 1:
			warp(NewYearHill.MAP)
