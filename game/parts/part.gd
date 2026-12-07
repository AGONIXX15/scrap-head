class_name Part extends Resource

const HEAD := "head"
const ARM := "arm"
const LEGS := "legs"
const BACK := "back"
const SHOULDER := "shoulder"
const FRAME_SIZE := 32

@export var name: String
@export_enum("head", "arm", "legs", "back", "shoulder") var slot: String
@export_enum("chatarra", "reparada", "legendaria") var rarity := 0
@export_multiline var description: String
@export var texture: Texture2D
@export var stats: Dictionary
@export var scene: PackedScene
# Solo piezas generadas (ver PartGenerator); -1 = sin material
@export var material := -1
@export var secondary_material := -1
@export var set_id := "" # Para piezas fusionadas con split visual de color
@export var accessories: Array[Texture2D]
@export var effects: Array[String]
@export var pedigree: Dictionary = {} # Info de herencia y mutaciones para UI/inspección

func frames() -> int:
	return int(texture.get_width() / float(FRAME_SIZE))
