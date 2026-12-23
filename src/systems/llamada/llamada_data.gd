class_name LlamadaData
extends Resource
## La llamada de Discord de una noche: quiénes están y qué se dice.

@export var participantes: Array[ParticipanteLlamada] = []
@export var dialogue: DialogueLine
@export_multiline var aviso: String = "(Te suena el celular. Llamada de Discord.)"
@export var opcion_atender: String = "Atender"
@export var canal: String = "🔊 general"
@export_multiline var cierre: String = "Ahora sí, a dormir."
## Participante que aparece "hablando" todo el tiempo sin decir nada (su cuadro titila).
@export var fantasma: String = ""
## Diálogo alternativo si avisaste a alguien sobre Pablo (si está vacío, se usa dialogue).
@export var dialogo_si_avisaste: DialogueLine
## Gente que se une en el medio de la llamada (con el evento "entra:Nombre" en una línea).
@export var se_unen: Array[ParticipanteLlamada] = []
## Al cortar, te dormís ahí nomás (sin ir a la cama), por ejemplo cuando no podés volver a tu depto.
@export var dormir_al_terminar: bool = false
