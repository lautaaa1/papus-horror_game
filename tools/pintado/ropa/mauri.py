"""Ropa de Mauri: remera blanca con la cara de Kanye estampada, short marrón y zapatillas de cuero blancas."""
from pathlib import Path

import cv2
import numpy as np

import comun

WHITE, COLLAR = (236, 236, 238), (205, 205, 208)
SHORTS = (40, 62, 98)
SHOE, SOLE = (225, 232, 236), (170, 175, 178)
PRINT_EDGE = (22, 22, 24)
PRINT_PATH = Path(__file__).resolve().parents[3] / "assets/textures/personajes/estampas/kanye.jpg"

PRINT_CENTER = np.array([0.0, 1.2])
PRINT_HALF = np.array([0.095, 0.095])
PRINT_BORDER = 0.97


def pintar(lz):
	_remera(lz)
	_estampa(lz)
	_short(lz)
	_zapatillas(lz)


def _remera(lz):
	torso, lz.shirt = comun.molde_remera(lz)
	lz.paint(lz.shirt, WHITE)
	lz.paint(comun.molde_cuello(lz, torso, lz.shirt), COLLAR)


def _estampa(lz):
	"""Foto de la estampa proyectada de frente sobre el pecho, con un borde fino."""
	foto = cv2.imread(str(PRINT_PATH))
	front, u, v = comun.proyectar_frente(lz, lz.shirt, foto, PRINT_CENTER, PRINT_HALF)
	lz.paint(front & ((np.abs(u) > PRINT_BORDER) | (np.abs(v) > PRINT_BORDER)), PRINT_EDGE)


def _short(lz):
	lz.paint(comun.molde_pantalon(lz, comun.SHORT_ABAJO), SHORTS)


def _zapatillas(lz):
	zapatilla, suela = comun.molde_zapatillas(lz)
	lz.paint(zapatilla, SHOE)
	lz.paint(suela, SOLE)
