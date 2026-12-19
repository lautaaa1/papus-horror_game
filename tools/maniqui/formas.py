"""Agrega formas del cuerpo (blend shapes de glTF) al maniquí base sin tocar su UV ni su esqueleto.

Uso: python tools/maniqui/formas.py assets/models/personajes/base/maniqui.glb
Correr una vez después de crear_maniqui.py (sobre un .glb sin formas).
En Godot cada forma aparece en el Npc como `blend_shapes` (0 = cuerpo base, 1 = forma completa).
Godot: Y arriba, frente hacia +Z.
"""
import json
import struct
import sys

import numpy as np

FLOAT = 5126
ARRAY_BUFFER = 34962

PIERNA_X = 0.085
CINTURA_Y = 0.90
MUSLO_Y = 0.78
RODILLA_Y = 0.50
TOBILLO_Y = 0.15
ZAPATILLA_Y = 0.11
PIE_Y = 0.09
ADENTRO = 0.35

BAGGY_MUSLO = 1.5
BAGGY_RODILLA = 1.85
BAGGY_TOBILLO = 2.1
SHORT_DOBLADILLO_Y = 0.47
SHORT_PANTORRILLA_Y = 0.42

PANZA_ABAJO, PANZA_CENTRO, PANZA_ARRIBA = 0.86, 1.08, 1.40
PANZA_ANCHO = 0.32
PANZA_X_MAX = 0.17
PANZA_ADELANTE = 0.8


def _leer(path):
	raw = open(path, "rb").read()
	jlen = struct.unpack_from("<I", raw, 12)[0]
	g = json.loads(raw[20:20 + jlen])
	blen = struct.unpack_from("<I", raw, 20 + jlen)[0]
	buf = bytearray(raw[28 + jlen:28 + jlen + blen])
	return g, buf


def _escribir(path, g, buf):
	buf += b"\0" * (-len(buf) % 4)
	g["buffers"][0]["byteLength"] = len(buf)
	js = json.dumps(g, separators=(",", ":")).encode()
	js += b" " * (-len(js) % 4)
	with open(path, "wb") as f:
		f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(buf)))
		f.write(struct.pack("<II", len(js), 0x4E4F534A))
		f.write(js)
		f.write(struct.pack("<II", len(buf), 0x004E4942))
		f.write(buf)


def _posiciones(g, buf, prim):
	a = g["accessors"][prim["attributes"]["POSITION"]]
	bv = g["bufferViews"][a["bufferView"]]
	off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
	return np.frombuffer(bytes(buf), np.float32, a["count"] * 3, off).reshape(-1, 3).astype(np.float64)


def _rampa(y, y_cero, y_uno):
	return np.clip((y - y_cero) / (y_uno - y_cero), 0, 1)


def _perfil_baggy(y):
	f = np.interp(y, [TOBILLO_Y, RODILLA_Y, MUSLO_Y], [BAGGY_TOBILLO, BAGGY_RODILLA, BAGGY_MUSLO])
	return 1 + (f - 1) * _rampa(y, CINTURA_Y, MUSLO_Y) * _rampa(y, PIE_Y, ZAPATILLA_Y)


def _ensanchar_piernas(p, perfil):
	x, y, z = p[:, 0], p[:, 1], p[:, 2]
	lado = np.where(x >= 0, 1.0, -1.0)
	dx = x - lado * PIERNA_X
	hacia_afuera = dx * lado > 0
	fx = np.where(hacia_afuera, perfil, 1 + (perfil - 1) * ADENTRO)
	d = np.zeros_like(p)
	piernas = y < CINTURA_Y
	d[piernas, 0] = (dx * (fx - 1))[piernas]
	d[piernas, 2] = (z * (perfil - 1))[piernas]
	return d


def forma_baggy(p):
	return _ensanchar_piernas(p, _perfil_baggy(p[:, 1]))


def forma_baggy_short(p):
	y = p[:, 1]
	return _ensanchar_piernas(p, 1 + (_perfil_baggy(y) - 1) * _rampa(y, SHORT_PANTORRILLA_Y, SHORT_DOBLADILLO_Y))


def forma_gordito(p):
	x, y, z = p[:, 0], p[:, 1], p[:, 2]
	alto = np.where(y < PANZA_CENTRO, _rampa(y, PANZA_ABAJO, PANZA_CENTRO), _rampa(y, PANZA_ARRIBA, PANZA_CENTRO))
	peso = np.sin(alto * np.pi / 2) * (np.abs(x) < PANZA_X_MAX)
	d = np.zeros_like(p)
	d[:, 0] = x * PANZA_ANCHO * peso
	d[:, 2] = z * PANZA_ANCHO * peso * np.where(z > 0, 1 + PANZA_ADELANTE, 1)
	return d


FORMAS = {"Baggy": forma_baggy, "BaggyShort": forma_baggy_short, "Gordito": forma_gordito}


def _agregar_accessor(g, buf, datos):
	datos = datos.astype(np.float32)
	off = len(buf)
	buf += datos.tobytes()
	g["bufferViews"].append({"buffer": 0, "byteOffset": off, "byteLength": datos.nbytes, "target": ARRAY_BUFFER})
	g["accessors"].append({
		"bufferView": len(g["bufferViews"]) - 1, "componentType": FLOAT, "count": len(datos), "type": "VEC3",
		"min": datos.min(0).tolist(), "max": datos.max(0).tolist(),
	})
	return len(g["accessors"]) - 1


def main():
	path = sys.argv[1]
	g, buf = _leer(path)
	mesh = g["meshes"][0]
	prim = mesh["primitives"][0]
	if "targets" in prim:
		sys.exit("El .glb ya tiene formas: regeneralo con crear_maniqui.py antes de correr este script.")
	base = _posiciones(g, buf, prim)
	prim["targets"] = [{"POSITION": _agregar_accessor(g, buf, f(base))} for f in FORMAS.values()]
	mesh["weights"] = [0.0] * len(FORMAS)
	mesh["extras"] = {"targetNames": list(FORMAS)}
	_escribir(path, g, buf)
	print("formas:", ", ".join(FORMAS))


if __name__ == "__main__":
	main()
