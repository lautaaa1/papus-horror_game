"""Ropa de Supra: buzo azul con capucha, jean baggy (forma Baggy del maniquí), zapatillas negras y ojeras."""
import numpy as np

import comun

BUZO, SOMBRA, CORDON = (200, 80, 20), (150, 58, 14), (230, 232, 235)
JEAN = (125, 88, 62)
SHOE, SOLE = (28, 28, 30), (55, 55, 58)
OJERA = (70, 60, 85)
OJERA_ALFA = 0.22

BUZO_ABAJO = 0.86
PUNO = 0.04
CAPUCHA_ABAJO = 1.34
CORDON_X, CORDON_ABAJO, CORDON_ANCHO = 0.03, 1.27, 0.004
BOLSILLO_Y, BOLSILLO_X, BOLSILLO_BORDE = (0.97, 1.12), 0.09, 0.006

# Ojeras en metros sobre la cabeza (salen de la foto: debajo de cada ojo)
OJERAS = ((-0.062, 1.64), (0.061, 1.64))
OJERA_MEDIO = np.array([0.03, 0.013])


def pintar(lz):
	_ojeras(lz)
	_buzo(lz)
	_jean(lz)
	_zapatillas(lz)


def _ojeras(lz):
	for x, y in OJERAS:
		d = ((lz.X - x) / OJERA_MEDIO[0]) ** 2 + ((lz.Y - y) / OJERA_MEDIO[1]) ** 2
		lz.paint(lz.head & (lz.Z > 0), OJERA, OJERA_ALFA * np.clip(1 - d, 0, 1))


def _buzo(lz):
	X, Y, Z = lz.X, lz.Y, lz.Z
	torso, lz.shirt = comun.molde_remera(lz, comun.MANGA_LARGA_LARGO, BUZO_ABAJO)
	lz.paint(lz.shirt, BUZO)
	lz.paint(lz.shirt & ~torso & (np.abs(X) > comun.MANGA_LARGA_LARGO - PUNO), SOMBRA)
	lz.paint(torso & (Y < BUZO_ABAJO + PUNO), SOMBRA)
	lz.paint(torso & (Z < 0) & (Y > CAPUCHA_ABAJO), SOMBRA)
	lz.paint(comun.molde_cuello(lz, torso, lz.shirt), SOMBRA)
	cordones = torso & (Z > 0) & (np.abs(np.abs(X) - CORDON_X) < CORDON_ANCHO) & (Y > CORDON_ABAJO) & (Y < comun.REMERA_HOMBRO)
	lz.paint(cordones, CORDON)
	en_bolsillo = (Y > BOLSILLO_Y[0]) & (Y < BOLSILLO_Y[1]) & (np.abs(X) < BOLSILLO_X) & (Z > 0)
	adentro = (Y > BOLSILLO_Y[0] + BOLSILLO_BORDE) & (Y < BOLSILLO_Y[1] - BOLSILLO_BORDE) & (np.abs(X) < BOLSILLO_X - BOLSILLO_BORDE)
	lz.paint(torso & en_bolsillo & ~adentro, SOMBRA)


def _jean(lz):
	comun.pintar_jean(lz, comun.molde_pantalon(lz, comun.PANTALON_ABAJO), JEAN, comun.PANTALON_ABAJO)


def _zapatillas(lz):
	zapatilla, suela = comun.molde_zapatillas(lz)
	lz.paint(zapatilla, SHOE)
	lz.paint(suela, SOLE)
