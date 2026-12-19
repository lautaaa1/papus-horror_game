"""Ropa de Tomi: campera negra con cierre y cuello alto, jean oscuro y zapatillas negras."""
import numpy as np

import comun

CAMPERA, RIBETE, CIERRE = (40, 32, 28), (30, 24, 20), (150, 150, 155)
JEAN = (85, 60, 45)
SHOE, SOLE = (28, 28, 30), (55, 55, 58)

CAMPERA_ABAJO = 0.88
CUELLO_ALTO = 1.50
PUNO = 0.04
CIERRE_ANCHO = 0.004
TIRADOR_Y, TIRADOR_LARGO, TIRADOR_ANCHO = 1.44, 0.03, 0.007


def pintar(lz):
	_campera(lz)
	_jean(lz)
	_zapatillas(lz)


def _campera(lz):
	X, Y, Z = lz.X, lz.Y, lz.Z
	torso, lz.shirt = comun.molde_remera(lz, comun.MANGA_LARGA_LARGO, CAMPERA_ABAJO)
	cuello = lz.cov & ~lz.head & ~lz.shirt & (Y > comun.CUELLO_ABAJO) & (Y < CUELLO_ALTO)
	lz.paint(lz.shirt | cuello, CAMPERA)
	lz.paint(cuello & (Y > CUELLO_ALTO - PUNO / 2), RIBETE)
	lz.paint(lz.shirt & ~torso & (np.abs(X) > comun.MANGA_LARGA_LARGO - PUNO), RIBETE)
	lz.paint(torso & (Y < CAMPERA_ABAJO + PUNO), RIBETE)
	frente = (torso | cuello) & (Z > 0)
	lz.paint(frente & (np.abs(X) < CIERRE_ANCHO), CIERRE)
	tirador = frente & (np.abs(X - CIERRE_ANCHO) < TIRADOR_ANCHO) & (Y < TIRADOR_Y) & (Y > TIRADOR_Y - TIRADOR_LARGO)
	lz.paint(tirador, CIERRE)


def _jean(lz):
	comun.pintar_jean(lz, comun.molde_pantalon(lz, comun.PANTALON_ABAJO), JEAN, comun.PANTALON_ABAJO)


def _zapatillas(lz):
	zapatilla, suela = comun.molde_zapatillas(lz)
	lz.paint(zapatilla, SHOE)
	lz.paint(suela, SOLE)
