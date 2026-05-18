extends Node

#Dieses Script is Global. Alle anderen scripts haben zugriff hierauf

 
#region Variablen

var Coins:    float = 0  
var mult:     float = 1
var Tickets:  int   = 0
var Cooldown: float = 0.75

var Ticket_earn_value:  int   = 1
var Jackpot_value:      float = 10
var Drei_Zeichen_value: float = 3
var Zwei_Zeichen_value: float = 1
var Ein_Zeichen_value:  float = 0

var ticket_chance: int = 15
var double_chance: int = 15
var triple_chance: int = 7

var Riglow: int = 1
var Rigmax: int = 7

var Total_Spins: int = 0

var Gamble1: int = 1
var Gamble2: int = 1
var Gamble3: int = 1

var num1_last_state_color: Color = Color(0,0,0)
var num2_last_state_color: Color = Color(0,0,0)
var num3_last_state_color: Color = Color(0,0,0)
var EG_last_state:      String = "Result"
var EG_last_state_color: Color = Color(1.0, 1.0, 1.0)
var current_shop_tab: int = 0


enum Stat_types {
	coins_stat,
	mult_stat,
	ticket_stat,
	one_symbol,
	two_symbol,
	three_symbol,
	jackpot,
	highest_num,
	lowest_num,
}

var Stat_colors: Dictionary = {
	
	Stat_types.coins_stat   : Color("e3c712ff"),
	Stat_types.mult_stat    : Color("cf3dffff"),
	Stat_types.ticket_stat  : Color("ff9800"),
	
	Stat_types.one_symbol   : Color("eb3325"),
	Stat_types.two_symbol   : Color("d9ab2d"),
	Stat_types.three_symbol : Color("4ae309"),
	Stat_types.jackpot      : Color("00e6de"),
	
	Stat_types.highest_num  : Color("00aeff"),
	Stat_types.lowest_num   : Color("db2124"),
}


#endregion

















func spin():
	
	Gamble1 = randi_range(Riglow, Rigmax)
	Gamble2 = randi_range(Riglow, Rigmax)
	Gamble3 = randi_range(Riglow, Rigmax)
	
	#Randomized zahlen und setzt zeichen mit glueck gleich
	if randi_range(1, 100) <= double_chance:
		print("double")
		match randi_range(1, 3):
			1:
				Gamble1 = Gamble2
			2:
				Gamble2 = Gamble3
			3:
				Gamble3 = Gamble1
	elif randi_range(1, 100) <= triple_chance:
		print("triple chance trigger")
		Gamble1 = Gamble2
		Gamble3 = Gamble1
	else:
		print("standart spin")
	
	Total_Spins += 1
	roll_ticket()


func Zeichenerkennung(give_Coins:bool):
	
		if Gamble1 == Rigmax and Gamble2 == Rigmax and Gamble3 == Rigmax: # 3 gleiche Zeichen und die hoechste ziehbare Zahl
			if give_Coins == true:
				add_spin_Coins("Jackpot")
			return "Jackpot"
		
		elif Gamble1 == Gamble2 and Gamble2 == Gamble3: # 3 gleiche Zahlen
			if give_Coins == true:
				add_spin_Coins("Drei_Zeichen")
			return "Drei_Zeichen"
		
		elif Gamble1 == Gamble2 or Gamble2 == Gamble3 or Gamble1 == Gamble3: # 2 gleiche Zahlen
			if give_Coins == true:
				add_spin_Coins("Zwei_Zeichen")
			return "Zwei_Zeichen"
		
		elif not Gamble1 == Gamble2 and not Gamble2 == Gamble3: # keine gleiche Zahl
			if give_Coins == true:
				add_spin_Coins("Ein_Zeichen")
			return "Ein_Zeichen"

func add_spin_Coins(Zeichen_Case:String):
	match Zeichen_Case:
		"Jackpot":
			Coins += Jackpot_value * mult
		"Drei_Zeichen":
			Coins += Drei_Zeichen_value * mult
		"Zwei_Zeichen":
			Coins += Zwei_Zeichen_value * mult
		"Ein_Zeichen":
			Coins += Ein_Zeichen_value * mult 


#region Lootbox relevant

func roll_ticket():
	if randi_range(1, 100) <= ticket_chance:
		Tickets += Ticket_earn_value
		print("Ticket roll sucessfull")
	else:
		print("no ticket :]")


func randomize_lootbox_item(Lootbox_type: Lootbox_preset) -> Dictionary:
	
	var base_weights: Dictionary = Lootbox_base_raritys.duplicate()
	var LB_modifiers: Dictionary = Lootbox_type.weights
	
	for rarity in LB_modifiers:
		base_weights[rarity] += LB_modifiers[rarity]
	
	#Berechnet insgesamt wert aller raritys dynamisch
	var total_rarity_weight: int = 0
	
	for rarity in Lootbox_base_raritys:
		total_rarity_weight += base_weights[rarity]
	
	
	
	
	#Waehlt rarity und addet die dazugehoerigen items in den item pool
	var pool: Array = get_items_from_rarity(choose_rarity(total_rarity_weight, base_weights))
	
	#Waehlt ein Item aus dem Pool random aus und gibt es als wert der func aus
	var Final_Item: Dictionary = pool[randi_range(0, len(pool) - 1)]
	
	print(Final_Item)
	return Final_Item

func get_items_from_rarity(chosen_rarity: String) -> Array:
	
	var item_rarity_pool: Array = []
	for item_id in Lootbox_Items:
		var item = Lootbox_Items[item_id]
		if item.has("rarity") and item["rarity"] == chosen_rarity:
			item_rarity_pool.append(Lootbox_Items[item_id])
	
	return item_rarity_pool

func choose_rarity(total_rarity_weight: int, base_weights: Dictionary) :
	
	
	var roll = randi_range(1 ,total_rarity_weight)
	
	print(str(roll) + " roll")
	for rarity in base_weights:
		
		var current_sum: int = 0 
		current_sum += base_weights[rarity]
		print(str(current_sum) + " sum")
		
		if roll <= current_sum :
			
			
			return rarity
			
		elif roll > current_sum and rarity == "common":
			return rarity


func Purchase_Lootbox(Lootbox_type: Lootbox_preset):
	
	var selected_lootbox = Lootbox_type
	var price = selected_lootbox.price
	
	if price <= Tickets :
		open_lootbox(Lootbox_type)
		print("lootbox bought")
	else:
		print("not enough tickets")
		return false
	
	Tickets -= price

func open_lootbox(Lootbox_type: Lootbox_preset):
	apply_lootbox_item_effect(randomize_lootbox_item(Lootbox_type))

func apply_lootbox_item_effect(item: Dictionary):
	
	var lootbox_item_name_match = item["item_name"]
	
	match lootbox_item_name_match:
		"Chocolate rabbits foot":
			triple_chance += 3
		"Chewed piece of gum":
			Zwei_Zeichen_value += 0.2
		"Vitamin pill":
			mult += 0.1
		"Fair Waves":
			pass
		"Ketamin energy drink":
			pass
		"Piece of a broken broom":
			Drei_Zeichen_value += 4
		"Green Slime":
			triple_chance += 7


#region Dictionarys

#region Lootbox Class und Objects
class Lootbox_preset:
	
	var name   : String
	var price  : int
	var weights: Dictionary
	
	func _init(set_name, set_price, set_weights) -> void:
		name    = set_name
		price   = set_price
		weights = set_weights

var Shoebox_Lootbox: Lootbox_preset  = Lootbox_preset.new("Shoebox", 10, 
{
"legendary" :  -2,
"epic"      :  -5,
"rare"      :   0,
"common"    : +10,
})


var Lootbox_Lootbox: Lootbox_preset = Lootbox_preset.new("Lootbox", 40, 
{
"legendary" :  +2,
"epic"      :  +5,
"rare"      : +10,
"common"    :  +5,
})

var Ultra_Lootbox: Lootbox_preset = Lootbox_preset.new("Ultra Lootbox", 100,
{
"legendary" : +10,
"epic"      : +20,
"rare"      :  -5,
"common"    : -10,
})

#endregion


var Lootboxes: Dictionary = {
	
	"Shoebox"   : Shoebox_Lootbox,
	"Lootbox"   : Lootbox_Lootbox,
	"Ultra_Box" : Ultra_Lootbox
}

var Lootbox_base_raritys: Dictionary = { 
	
	"legendary" : 5 ,
	"epic"      : 15,
	"rare"      : 30,
	"common"    : 50,
}

var Lootbox_Items: Dictionary = {
	#Ticket items are small items of which you can own an undefined of. They are suppossed to enforce small stat changes
	
	
	1: {
		
		"item_name"   = "Chocolate rabbits foot",
		"effect_desc" = "+3 triple chance",
		"rarity"      = "common"
	},
	2: {
		
		"item_name"   = "Chewed piece of gum",
		"effect_desc" = "+0.2 two symbol value",
		"rarity"      = "common"
	},
	3: {
		
		"item_name"   = "Vitamin pill",
		"effect_desc" = "+ 0.1 mult",
		"rarity"      = "common"
	},
	4: {
		
		"item_name"   = "Fair Waves",
		"effect_desc" = "",
		"rarity"      = "rare"
	},
	5: {
		
		"item_name"   = "Ketamin energy drink",
		"effect_desc" = "",
		"rarity"      = "epic"
	} ,
	6: {
		
		"item_name"   = "Piece of a broken broom",
		"effect_desc" = "+4 win value",
		"rarity"      = "legendary"
		
	},
	7: {
		"item_name"   = "Green Slime",
		"effect_desc" = "+7 triple chance",
		"rarity"      = "legendary"
	}
}

#endregion

#endregion

#region Shop dict and funcs


func get_upgrade_price(item_id):
	var item  = Shop_Upgrades[item_id]
	var price = item.base_price
	
	price *= pow(item.inflation, item.count )
	
	return float(price)

func Purchase(item_id):
	var item: Shop_Upgrade_preset  = Shop_Upgrades[item_id]
	var price: float = get_upgrade_price(item_id)
	
	if Coins < price:
		return false
	
	if item.type == "stack":
		if item.count >= item.max_count and item.max_count != -1:
			return false 
		else:
			item.count += 1
		
	elif item.type == "single" and item.count == 0:
		item.count += 1
		
	else:
		return false
	
	
	Coins -= price
	
	apply_shop_upgrade_effect(item_id)

func apply_shop_upgrade_effect(item_id: int):
	
	var shop_upgrade = Shop_Upgrades[item_id]
	var shop_upgrade_name_match = shop_upgrade.name
	
	match shop_upgrade_name_match:
		"Lucky Charm":
			double_chance += 25
			triple_chance     += 20
		"Onion Rings":
			Jackpot_value += 20
			Rigmax += 2
		"Suplements":
			mult += 0.2
		"Looser Insurance":
			Ein_Zeichen_value += 0.2
		"Gambling Handbook":
			double_chance -= 10
			triple_chance     += 20
		"Gambling Coolant":
			Cooldown -= 0.2499
		"Gift Card 31":
			Riglow += 1


class Shop_Upgrade_preset:
	
	var name       : String
	var description: String
	var effect_desc: String
	var type       : String
	
	var base_price : float
	var inflation  : float = 1.0
	
	var count      : int = 0
	var max_count  : int
	
	var texture    : Texture
	
	func _init(_name:String, _description:String, _effect_desc:String, _type:String, _base_price:float, 
	_inflation:float , _max_count:Variant, _texture:Texture):
		
		name        = _name
		description = _description
		effect_desc = _effect_desc
		type        = _type
		base_price  = _base_price
		inflation   = _inflation
		texture     = _texture
		
		match type:
			"single":
				max_count = 1
			"stack":
				max_count = _max_count


var Shop_Upgrades: Dictionary = {
	
	1: Shop_Upgrade_preset.new(
		
		"Lucky Charm",
		"You will feel way luckier ;)",
		"+25 double chance +20 triple chance",
		"single",
		30,
		1.0,
		null,
		load("uid://duhkv8tqiws1g")
	),
	2: Shop_Upgrade_preset.new(
		"Onion Rings",
		"The boyfriend of a friends sister wants some onion rings desperately.",
		"+20 Jackpot value +2 Highest number",
		"single",
		50,
		1.0,
		null,
		load("uid://3kwhppolfd57")
	),
	3: Shop_Upgrade_preset.new(
	
		"Suplements",
		"Regular intake results in better gambling -Doctor Karl Heinz",
		"+ 0.2 Mult",
		"stack",
		100,
		1.3,
		-1,
		load("uid://c65e3cuw65uvs")
		),
	4: Shop_Upgrade_preset.new(
		
		"Looser Insurance",
		"Are you really that desperate?",
		"Losses grant 0.2 Coins",
		"single",
		18,
		1.0,
		null,
		load("")
		
	),
	5: Shop_Upgrade_preset.new(
		
		"Gambling Handbook",
		"'A comprehensive guide to make you a real Gambler'",
		"-10 double chance +20 triple chance",
		"single",
		80,
		1.0,
		null,
		load("")
		
	),
	6: Shop_Upgrade_preset.new(
		
		"Gambling Coolant",
		"The maschine is going to cool down quicker",
		"Spin cooldown reduced by 0.2 seconds",
		"stack",
		100,
		5,
		3,
		load("")
	),
	7: Shop_Upgrade_preset.new(
		
		"Gift Card 31",
		"Heinous things were said...",
		"+1 lowest number",
		"stack",
		200,
		5,
		Rigmax - 2,
		load("")
		
	)
}



#endregion 
