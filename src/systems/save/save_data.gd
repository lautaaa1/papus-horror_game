class_name SaveData
extends Resource

@export var avatar: AvatarData
@export var dia: int = 1
@export var resentimiento: int = 0
@export var apego: int = 0
@export var cajas_entregadas: int = 0
@export var pablo_ayudo: bool = false
@export var llamada_hecha: bool = false
@export var conocidos: Array[StringName] = []
@export var tareas_hechas: Array[StringName] = []
@export var avisados: Array[StringName] = []
@export var eventos_hechos: Array[StringName] = []
@export var charlas_hoy: Array[StringName] = []
@export var conteo_tareas: Dictionary = {}
@export var amistad: Dictionary = {}
@export var minijuegos_hoy: Array[StringName] = []
@export var inventario: Array[StringName] = []
## Minijuegos ganados, como "minijuego_compu@1" (cuál y en qué día).
@export var victorias: Array[StringName] = []
## Pesadillas que ya te tocaron (para no repetir hasta ver todas).
@export var pesadillas_vistas: Array[StringName] = []
## En qué noche toca cada pesadilla (se sortea al empezar la partida): ruta de la escena → noche.
@export var noches_pesadilla: Dictionary = {}
## Cuántas veces jugaste con cada amigo (id → veces).
@export var jugados: Dictionary = {}
## Escondite elegido para cada trampa (id del objeto → número de escondite).
@export var escondites: Dictionary = {}
## Para mostrar en las ranuras.
@export var titulo_dia: String = ""
@export var guardado_el: String = ""
