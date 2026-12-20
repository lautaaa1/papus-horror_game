shader_type spatial;

// Mismo orden que tools/pintado/avatar.py
const float PASO = 16.0;
const int PIEL = 0;
const int PELO_CORTO = 1;
const int PELO_LARGO = 2;
const int OJO = 3;
const int IRIS = 4;
const int CEJA = 5;
const int BOCA = 6;
const int REMERA = 7;
const int MANGA = 8;
const int ANTEBRAZO = 9;
const int PANT_ARRIBA = 10;
const int PANT_ABAJO = 11;
const int ZAPATILLA = 12;
const int SUELA = 13;
const int PUPILA = 14;

// Mismo orden que AvatarData.PeloEstilo
const int ESTILO_RAPADO = 0;
const int ESTILO_LARGO = 2;

const vec3 BLANCO_OJO = vec3(0.93, 0.92, 0.9);
const vec3 PUPILA_COLOR = vec3(0.02);
const vec3 BOCA_COLOR = vec3(0.55, 0.22, 0.22);
const vec3 SUELA_COLOR = vec3(0.85, 0.84, 0.8);
const float BOCA_MEZCLA = 0.6;
const float RAPADO_MEZCLA = 0.35;
const float CEJA_OSCURA = 0.8;
const float JEAN_ESCALA = 1.2;

uniform sampler2D regiones : filter_nearest, repeat_disable;
uniform sampler2D detalle : filter_linear, repeat_disable;
uniform vec3 piel : source_color = vec3(0.8, 0.6, 0.45);
uniform vec3 pelo : source_color = vec3(0.2, 0.12, 0.07);
uniform vec3 ojos : source_color = vec3(0.3, 0.17, 0.08);
uniform vec3 arriba : source_color = vec3(0.12, 0.2, 0.5);
uniform vec3 abajo : source_color = vec3(0.25, 0.35, 0.55);
uniform vec3 zapatillas : source_color = vec3(0.08);
uniform int pelo_estilo = 1;
uniform bool manga_larga = false;
uniform bool pantalon_largo = true;
uniform bool jean = false;

vec3 color_region(int region) {
	if (region == PELO_CORTO) {
		return pelo_estilo == ESTILO_RAPADO ? mix(piel, pelo, RAPADO_MEZCLA) : pelo;
	}
	if (region == PELO_LARGO) {
		return pelo_estilo == ESTILO_LARGO ? pelo : piel;
	}
	if (region == OJO) return BLANCO_OJO;
	if (region == IRIS) return ojos;
	if (region == PUPILA) return PUPILA_COLOR;
	if (region == CEJA) return pelo * CEJA_OSCURA;
	if (region == BOCA) return mix(piel, BOCA_COLOR, BOCA_MEZCLA);
	if (region == REMERA || region == MANGA) return arriba;
	if (region == ANTEBRAZO) return manga_larga ? arriba : piel;
	if (region == PANT_ARRIBA) return abajo;
	if (region == PANT_ABAJO) return pantalon_largo ? abajo : piel;
	if (region == ZAPATILLA) return zapatillas;
	if (region == SUELA) return SUELA_COLOR;
	return piel;
}

void fragment() {
	int region = int(round(texture(regiones, UV).r * 255.0 / PASO));
	vec4 d = texture(detalle, UV);
	vec3 color = color_region(region) * d.r;
	bool es_pantalon = region == PANT_ARRIBA || (region == PANT_ABAJO && pantalon_largo);
	if (jean && es_pantalon) {
		color *= d.g * JEAN_ESCALA;
	}
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
