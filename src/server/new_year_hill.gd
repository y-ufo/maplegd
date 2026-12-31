## New Year's Celebration (Nexon news/49578). The shop limits are per character, kept in the event's quest record.
class_name NewYearHill
extends RefCounted

const MAP: int = 92000000
const QUEST: int = 500030
const SHOP: int = 900030
const PRICES: Dictionary[int, int] = { 2430072: 100000, 2023003: 2000, Fireworks.SMALL: 1000, Fireworks.BIG: 2500 }
const LIMITS: Dictionary[int, int] = { 2430072: 1, 2023003: 10 }


static func goods() -> Array[ShopItemData]:
	var rows: Array[ShopItemData] = []
	for id: int in PRICES:
		var row := ShopItemData.new()
		row.item_id = id
		row.price = PRICES[id]
		rows.append(row)
	return rows


## The shop has checked price and quantity. Record a purchase only after the timed stack fits.
static func purchase(session: ClientSession, id: int, count: int) -> int:
	if session.field == null or session.field.map_id != MAP or session.character.stats.level < 10:
		return ShopPackets.UNKNOWN_ERROR
	var records: QuestRecords = session.character.quests
	var bought: Dictionary = QuestRecords.parse_ex(records.ex.get(QUEST, ""))
	var previous: int = int(bought.get(str(id), 0))
	var total: int = previous + count
	if LIMITS.has(id) and total > LIMITS[id]:
		return ShopPackets.LIMIT_REACHED if previous >= LIMITS[id] else ShopPackets.NO_STOCK
	if ServerAurora.give_expiring(session, id, count, 7) == 0:
		return ShopPackets.INVENTORY_FULL
	if LIMITS.has(id):
		bought[str(id)] = str(total)
		records.ex[QUEST] = QuestRecords.format_ex(bought)
		session.send_to_client(QuestPackets.quest_ex(QUEST, records.ex[QUEST]))
	return ShopPackets.OK
