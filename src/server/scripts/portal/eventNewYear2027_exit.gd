## Use the hill's forced return destination for the event exit.
extends PortalScript


func enter() -> void:
	warp(GameServer.get_forced_return(NewYearHill.MAP))


static func get_teleports(_from_map: int) -> Array[int]:
	return [GameServer.get_forced_return(NewYearHill.MAP)]
