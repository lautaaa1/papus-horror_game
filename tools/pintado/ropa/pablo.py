"""Ropa de Pablo: remera de River, pantalón deportivo negro con rayas y zapatillas Gola."""
import numpy as np

import comun

WHITE, RED, BLACK = (232, 233, 235), (38, 32, 200), (25, 25, 25)
PANTS, STRIPE = (28, 26, 26), (235, 235, 235)
SHOE, SOLE = (238, 240, 240), (60, 125, 25)


def pintar(lz):
	_remera(lz)
	_pantalon(lz)
	_zapatillas(lz)


def _remera(lz):
	"""Blanca, banda roja del hombro derecho a la cadera izquierda, cuello negro y tres rayas en cada puño."""
	X, Y = lz.X, lz.Y
	torso, lz.shirt = comun.molde_remera(lz)
	lz.paint(lz.shirt, WHITE)
	p0, p1 = np.array([-0.12, 1.40]), np.array([0.12, 1.0])
	dv = (p1 - p0) / np.linalg.norm(p1 - p0)
	band = np.abs((X - p0[0]) * dv[1] - (Y - p0[1]) * dv[0]) < 0.042
	lz.paint(torso & band, RED)
	lz.paint(comun.molde_cuello(lz, torso, lz.shirt), BLACK)
	ax = np.abs(X)
	cuffs = ((ax > 0.252) & (ax < 0.259)) | ((ax > 0.265) & (ax < 0.272)) | ((ax > 0.278) & (ax < 0.285))
	lz.paint(lz.shirt & ~torso & cuffs, BLACK)


def _pantalon(lz):
	X, Y, Z = lz.X, lz.Y, lz.Z
	pants = comun.molde_pantalon(lz, comun.PANTALON_ABAJO)
	lz.paint(pants, PANTS)
	side = np.sign(X)
	ang = np.arctan2(Z, (X - side * 0.085) * side)
	legs = pants & (Y < 0.86)
	lz.paint(legs & (np.abs(ang) > 0.08) & (np.abs(ang) < 0.28), STRIPE)


def _zapatillas(lz):
	zapatilla, suela = comun.molde_zapatillas(lz)
	lz.paint(zapatilla, SHOE)
	lz.paint(suela, SOLE)
