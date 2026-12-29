extends Node
## AI Game Balance & Difficulty Tuner

var enemy_speed_multiplier: float = 1.10
var loot_density: float = 0.80
var starting_currency: int = 500
var difficulty_label: String = "متوازن"
var weapons_table: Array = [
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
