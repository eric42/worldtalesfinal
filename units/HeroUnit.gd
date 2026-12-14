extends Node2D
class_name HeroUnit

# =========================
# REFERÊNCIAS
# =========================
var map: BattleMap = null
var grid_pos: Vector2i
var unit_manager: UnitManager
@export var faction: Faction.Type

# =========================
# STATS (BASE)
# =========================
@export var max_hp: int = 20
@export var atk: int = 10
@export var def: int = 5
@export var res: int = 3
@export var spd: int = 5
@export var move_range: int = 3

# =========================
# ESTADO
# =========================
var hp: int
var has_acted: bool = false
const ACTED_MODULATE: Color = Color(0.55, 0.55, 0.55, 1.0)
const NORMAL_MODULATE: Color = Color.WHITE

#==========================
# CONSTANTE
#==========================
const HP_BAR_WIDTH: float = 44.0
const HP_BAR_HEIGHT: float = 6.0
const HP_BAR_OFFSET: Vector2 = Vector2(-22,-42)

#==========================
#RANGE
#==========================
var attack_range_min: int = 1
var attack_range_max: int = 1

# =========================
# GODOT
# =========================
func _ready() -> void:
	hp = max_hp
	queue_redraw()
	_sync_world_position()

# =========================
# TURNO
# =========================
func reset_turn() -> void:
	has_acted = false
	update_unit_appearance()
	queue_redraw()

# =========================
# VIDA
# =========================
func is_alive() -> bool:
	return hp > 0

func take_damage(amount: int) -> void:
	hp = max(hp - amount, 0)
	queue_redraw()

# =========================
# POSIÇÃO (ÚNICA FONTE DA VERDADE)
# =========================
func set_grid_pos(new_pos: Vector2i) -> void:
	grid_pos = new_pos
	_sync_world_position()

func _sync_world_position() -> void:
	if map != null:
		position = Vector2(grid_pos) * map.tile_size

func die():
	if unit_manager:
		unit_manager.remove_unit(self)
	
	queue_free()

func _draw() -> void:
	var background := Rect2(
		HP_BAR_OFFSET,
		Vector2(HP_BAR_WIDTH, HP_BAR_HEIGHT)
	)
	
	#Fundo escuro
	draw_rect(
		background,
		Color(0.12, 0.12, 0.12, 1.0),
		true
	)
	
	#Proporção da Vida
	var ratio: float = 0.0
	
	if max_hp > 0:
		ratio = clampf(float(hp) / float(max_hp), 0.0, 1.0)
	
	#Escolha da cor conforme o HP
	var hp_color: Color
	
	if ratio > 0.5:
		hp_color = Color("#22C55E")
	elif ratio > 0.25:
		hp_color = Color("#EAB308")
	else:
		hp_color = Color("#EF4444")
	
	#Preenchimento em verde
	var fill_width: float = (HP_BAR_WIDTH - 2.0) * ratio
	
	var fill := Rect2(
		HP_BAR_OFFSET + Vector2(1,1),
		Vector2(fill_width, HP_BAR_HEIGHT - 2.0)
	)
	
	draw_rect(
		fill,
		hp_color,
		true
	)
	
	#Contorno
	draw_rect(
		background,
		Color.WHITE,
		false,
		1.0
	)
	
	if has_acted:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func update_unit_appearance() -> void:
	var body := get_node_or_null("Body")
	
	if body:
		body.modulate = ACTED_MODULATE if has_acted else NORMAL_MODULATE

func mark_as_acted() -> void:
	has_acted = true
	update_unit_appearance()
	queue_redraw()
