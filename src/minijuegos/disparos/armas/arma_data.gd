class_name ArmaData
extends Resource
## Un arma del juego de disparos del Supra: balas, cadencia, daño por zona y sonido.

@export var id: StringName
@export var nombre: String = ""
@export var tecla: int = 1
@export var cargador: int = 20
@export var reserva: int = 100
## Segundos entre tiro y tiro.
@export var cadencia: float = 0.15
## Si es automática, dispara mientras mantenés el click.
@export var automatica: bool = false
@export var recarga: float = 2.0
@export var danio_cabeza: int = 100
@export var danio_pecho: int = 30
@export var danio_piernas: int = 12
## Desvío del tiro en radianes: quieto, moviéndote y cuánto suma cada tiro seguido.
@export var dispersion: float = 0.01
@export var dispersion_movimiento: float = 0.03
@export var dispersion_rafaga: float = 0.0
@export var velocidad: float = 5.0
## Con click derecho se pone la mira (solo la AWP).
@export var mira: bool = false
@export var dispersion_sin_mira: float = 0.0
@export var sonido: AudioStream
## El sonido es una ráfaga que se repite mientras dispara (la AK).
@export var sonido_rafaga: bool = false
