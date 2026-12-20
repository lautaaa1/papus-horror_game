class_name AvatarData
extends Resource

enum PeloEstilo { RAPADO, CORTO, LARGO, RULOS, GORRA }
enum Arriba { REMERA, BUZO }
enum Abajo { JOGGING, JEAN, SHORT }
enum Contextura { FLACO, GORDITO }

@export var nombre: String = "Nuevo"
@export var piel: Color = Color(0.8, 0.6, 0.45)
@export var pelo_estilo: PeloEstilo = PeloEstilo.CORTO
@export var pelo: Color = Color(0.2, 0.12, 0.07)
@export var ojos: Color = Color(0.3, 0.17, 0.08)
@export var arriba: Arriba = Arriba.REMERA
@export var arriba_color: Color = Color(0.12, 0.2, 0.5)
@export var abajo: Abajo = Abajo.JEAN
@export var abajo_color: Color = Color(0.25, 0.35, 0.55)
@export var zapatillas: Color = Color(0.08, 0.08, 0.09)
@export var contextura: Contextura = Contextura.FLACO
