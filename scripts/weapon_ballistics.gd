extends Node
## Weapon Ballistics, Holstering, Recoil & Scope System

var weapons_roster: Array = [
	{
		"id": "pistol_9mm",
		"nameAr": "مسدس 9 ملم",
		"slot": "sidearm_hip",
		"damage": 25,
		"fireRateRpm": 400,
		"magazineSize": 15,
		"recoil": 0.2,
		"hasScope": false
	},
	{
		"id": "carbine_rifle",
		"nameAr": "بندقية كاربين",
		"slot": "primary_back",
		"damage": 45,
		"fireRateRpm": 750,
		"magazineSize": 30,
		"recoil": 0.4,
		"hasScope": true
	}
]
var current_index: int = 0
var recoil_multiplier: float = 1.00

func fire_active_weapon(origin: Vector3, forward: Vector3, space_state: PhysicsDirectSpaceState3D) -> Dictionary:
	if weapons_roster.is_empty():
		return {}
	var w: Dictionary = weapons_roster[mini(current_index, weapons_roster.size() - 1)]
	var query := PhysicsRayQueryParameters3D.create(origin, origin + forward.normalized() * 320.0)
	var hit := space_state.intersect_ray(query)
	return {
		"weapon": w.get("id", "default"),
		"damage": w.get("damage", 25),
		"hit": not hit.is_empty(),
		"position": hit.get("position", origin + forward.normalized() * 320.0),
	}
