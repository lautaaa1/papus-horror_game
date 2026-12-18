"""Ropa de Pablo: remera de River, pantalón deportivo negro con rayas y zapatillas Gola."""
import numpy as np
from scipy.spatial import cKDTree

WHITE, RED, BLACK = (232, 233, 235), (38, 32, 200), (25, 25, 25)
PANTS, STRIPE = (28, 26, 26), (235, 235, 235)
SHOE, SOLE = (238, 240, 240), (60, 125, 25)


def pintar(lz):
	_remera(lz)
	_pantalon(lz)
	_zapatillas(lz)


def _remera(lz):
	"""Blanca, banda roja del hombro derecho a la cadera izquierda, cuello negro y tres rayas en cada puño."""
	X, Y, Z, cov, head = lz.X, lz.Y, lz.Z, lz.cov, lz.head
	arm = (np.abs(X) > 0.15) & (Y > 1.30) & (Y < 1.45)
	torso = cov & ~head & (Y > 0.93) & ((Y < 1.42) | ((Y < 1.47) & (np.sqrt(X ** 2 + Z ** 2) > 0.06))) & ~arm
	lz.shirt = torso | (cov & arm & (np.abs(X) < 0.30))
	lz.paint(lz.shirt, WHITE)
	p0, p1 = np.array([-0.12, 1.40]), np.array([0.12, 1.0])
	dv = (p1 - p0) / np.linalg.norm(p1 - p0)
	band = np.abs((X - p0[0]) * dv[1] - (Y - p0[1]) * dv[0]) < 0.042
	lz.paint(torso & band, RED)
	neck_skin = cov & ~lz.shirt & ~head & (Y > 1.38) & (Y < 1.52)
	near_neck = torso & (Y > 1.36)
	dist_neck = cKDTree(lz.pos[neck_skin]).query(lz.pos[near_neck])[0]
	collar = np.zeros_like(cov)
	collar[near_neck] = dist_neck < 0.012
	lz.paint(collar, BLACK)
	ax = np.abs(X)
	cuffs = ((ax > 0.252) & (ax < 0.259)) | ((ax > 0.265) & (ax < 0.272)) | ((ax > 0.278) & (ax < 0.285))
	lz.paint(cov & arm & cuffs, BLACK)


def _pantalon(lz):
	X, Y, Z = lz.X, lz.Y, lz.Z
	pants = lz.cov & ~lz.shirt & (Y > 0.1) & (Y <= 0.93)
	lz.paint(pants, PANTS)
	side = np.sign(X)
	ang = np.arctan2(Z, (X - side * 0.085) * side)
	legs = pants & (Y < 0.86)
	lz.paint(legs & (np.abs(ang) > 0.08) & (np.abs(ang) < 0.28), STRIPE)


def _zapatillas(lz):
	lz.paint(lz.cov & (lz.Y <= 0.1), SHOE)
	lz.paint(lz.cov & (lz.Y <= 0.03), SOLE)
