extends "res://test/fixtures/cw_test.gd"

const Helpers = preload("res://test/integration/field/field_helpers.gd")
const Harness = preload("res://test/fixtures/server_harness.gd")
const HILL: int = 92000000
const TOWN: int = 10001000
const ADMIN: int = 9010000

var harness: Harness
var player: ClientSession


func before_each() -> void:
	harness = Harness.new()
	player = harness.join("Visitor", TOWN, Helpers.make_stats("Visitor", 10, 0, 300000))


func send(packet: Dictionary) -> Array[Dictionary]:
	harness.send(player, packet)
	return harness.step(player)


func test_celebrate_and_leave() -> void:
	var at: Vector2i = Helpers.npc_position(TOWN, ADMIN)
	var start: Dictionary = QuestPackets.quest_action(QuestPackets.START_SCRIPT, 500030, ADMIN, at.x, at.y)
	send(start)
	send(NpcPackets.npc_dialog_reply(NpcDialogs.ACCEPT, 1))
	assert_true(player.character.quests.completed.has(500030))
	for id: int in [2430073, 2430074]:
		assert_eq(player.character.inventory.count_item(id), 1)
	send(NpcPackets.npc_dialog_reply(NpcDialogs.YES_NO, 1))
	send(TransferPackets.enter_field(HILL))
	assert_eq(player.field.map_id, HILL)
	var exit: PortalData = Assets.map(HILL).find_portal("out00")
	send(TransferPackets.script_portal("out00", exit.x, exit.y))
	send(TransferPackets.enter_field(TOWN))
	assert_eq(player.field.map_id, TOWN)
	send(start)
	assert_null(player.character.conversation)


func test_limits_survive_reopening_the_shop() -> void:
	send(Helpers.talk(TOWN, ADMIN))
	send(NpcPackets.npc_dialog_reply(NpcDialogs.YES_NO, 1))
	send(TransferPackets.enter_field(HILL))
	assert_eq(player.field.map_id, HILL)
	send(Helpers.talk(HILL, 900030))
	assert_eq(player.character.shop_npc, 900030)
	send(ShopPackets.shop_buy(0, 2430072, 1))
	send(ShopPackets.shop_buy(1, 2023003, 9))
	ServerShops.close(player)
	send(Helpers.talk(HILL, 900030))
	assert_has(send(ShopPackets.shop_buy(0, 2430072, 1)), ShopPackets.shop_result(23))
	assert_has(send(ShopPackets.shop_buy(1, 2023003, 2)), ShopPackets.shop_result(ShopPackets.NO_STOCK))
	assert_eq(player.character.stats.meso, 182000)
	send(ShopPackets.shop_buy(1, 2023003, 1))
	send(ShopPackets.shop_buy(2, 2430073, 2))
	send(ShopPackets.shop_buy(3, 2430074, 2))
	assert_eq(player.character.stats.meso, 173000)
	assert_eq(player.character.inventory.count_item(2430072), 1)
	assert_eq(player.character.inventory.count_item(2023003), 10)
	for entry: Array in player.character.inventory.tabs[ItemData.Tab.USE].values():
		var left: int = int(entry[2][CashShopRules.EXPIRE_KEY]) - int(Time.get_unix_time_from_system() * 1000)
		assert_between(left, 604790000, 604800000)


func test_one_free_slot_keeps_both_rewards_pending() -> void:
	var slots: Dictionary = player.character.inventory.tabs[ItemData.Tab.USE]
	for slot: int in range(1, player.character.inventory.get_slot_count(ItemData.Tab.USE)):
		slots[slot] = [2000000, 1]
	var at: Vector2i = Helpers.npc_position(TOWN, ADMIN)
	send(QuestPackets.quest_action(QuestPackets.START_SCRIPT, 500030, ADMIN, at.x, at.y))
	send(NpcPackets.npc_dialog_reply(NpcDialogs.ACCEPT, 1))
	assert_true(player.character.quests.started.has(500030))
	assert_eq(player.character.inventory.count_item(2430073), 0)
	assert_eq(player.character.inventory.count_item(2430074), 0)
	send(NpcPackets.npc_dialog_reply(NpcDialogs.SAY, 1))
	slots.erase(1)
	send(QuestPackets.quest_action(QuestPackets.END_SCRIPT, 500030, ADMIN, at.x, at.y))
	assert_true(player.character.quests.completed.has(500030))
	assert_eq(player.character.inventory.count_item(2430073), 1)
	assert_eq(player.character.inventory.count_item(2430074), 1)
	send(NpcPackets.npc_dialog_reply(NpcDialogs.YES_NO, 0))
	assert_eq(player.field.map_id, TOWN)


func test_level_nine_cannot_enter_or_start() -> void:
	player.character.stats.level = 9
	var at: Vector2i = Helpers.npc_position(TOWN, ADMIN)
	send(QuestPackets.quest_action(QuestPackets.START_SCRIPT, 500030, ADMIN, at.x, at.y))
	assert_null(player.character.conversation)
	send(Helpers.talk(TOWN, ADMIN))
	send(NpcPackets.npc_dialog_reply(NpcDialogs.SAY, 1))
	assert_ne(player.pending_map_id, HILL)
