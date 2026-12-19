"""Ropa de Fran: remera de Boca, short negro y zapatillas negras."""
from pathlib import Path

import cv2
import numpy as np

import comun

ESTAMPA = Path(__file__).resolve().parents[3] / "assets/textures/personajes/estampas/boca.png"
AZUL, AMARILLO, CUELLO = (120, 52, 32), (10, 185, 245), (95, 40, 25)
SHORTS = (26, 25, 25)
SHOE, SOLE = (28, 28, 30), (55, 55, 58)

FRENTE_CENTRO = np.array([0.0, (comun.REMERA_HOMBRO + comun.REMERA_ABAJO) / 2])
FRENTE_MEDIO = np.array([0.135, (comun.REMERA_HOMBRO - comun.REMERA_ABAJO) / 2])
BANDA_ARRIBA, BANDA_ABAJO = 210 / 640, 335 / 640


def pintar(lz):
	_remera(lz)
	_short(lz)
	_zapatillas(lz)


def _remera(lz):
	"""Azul con la banda amarilla dando toda la vuelta; el frente es la imagen de la camiseta."""
	torso, lz.shirt = comun.molde_remera(lz)
	lz.paint(lz.shirt, AZUL)
	alto = 2 * FRENTE_MEDIO[1]
	arriba = FRENTE_CENTRO[1] + FRENTE_MEDIO[1]
	banda = (lz.Y < arriba - alto * BANDA_ARRIBA) & (lz.Y > arriba - alto * BANDA_ABAJO)
	lz.paint(torso & banda, AMARILLO)
	comun.proyectar_frente(lz, torso, cv2.imread(str(ESTAMPA)), FRENTE_CENTRO, FRENTE_MEDIO)
	lz.paint(comun.molde_cuello(lz, torso, lz.shirt), CUELLO)


def _short(lz):
	lz.paint(comun.molde_pantalon(lz, comun.SHORT_ABAJO), SHORTS)


def _zapatillas(lz):
	zapatilla, suela = comun.molde_zapatillas(lz)
	lz.paint(zapatilla, SHOE)
	lz.paint(suela, SOLE)
