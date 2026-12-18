"""Pinta la textura de un personaje sobre el maniquí: cara y pelo de su foto + su ropa.

Uso: python pintar.py <personaje> <posmap.npz> <foto.png> <salida.png>
La foto va en assets/textures/personajes/fotos/<personaje>.png.
El posmap sale de: python tools/posmap.py assets/models/personajes/base/maniqui.glb posmap.npz 2048
Lee los datos de la foto de personajes/<personaje>.json y la ropa de ropa/<personaje>.py.
"""
import importlib
import json
import sys
from pathlib import Path

import cv2

import comun


def main():
	nombre, posmap, foto, salida = sys.argv[1:5]
	cfg = json.loads((Path(__file__).parent / "personajes" / f"{nombre}.json").read_text(encoding="utf-8"))
	ropa = importlib.import_module(f"ropa.{nombre}")
	lz = comun.Lienzo(posmap)
	comun.pintar_cabeza(lz, foto, cfg)
	ropa.pintar(lz)
	cv2.imwrite(salida, comun.rellenar_costuras(lz))


if __name__ == "__main__":
	main()
