extends Resource
class_name fnat_save

@export var nbt : Dictionary = {
	"fullscreen" = false,
	"vsync" = false,
	"one" = false,
	"show" = true,
	"sound" = 1.0,
	"ambient" = 1.0,
	"lange" = "english",
	"night" = 1,
	"voice" = -1,
	"stars" = [false,false,false,false,false,false,false,false,false,false,false],
	"coins" = 0,
	"gems" = 0,
	"kasane" = ["gibus"],
	"debug" = false
	
}

@export var fullscreen : bool
@export var vsync : bool
@export var one : bool
@export var lange : String 
@export var stars : Array[bool]
@export var volume : int = -1
@export var ver : String = ""
@export var night : int  = -1
@export var night1_deads : int = -1
@export var night2_deads : int = -1
@export var night6_deads : int = -1
@export var voiceover : int = -1
@export var promo_used : Array[String] = []
@export var coins : int = -1
@export var gems : int = -1
#@export var inventory : fnat_inventory


# long story short about ver
# relese_year.major.patch
