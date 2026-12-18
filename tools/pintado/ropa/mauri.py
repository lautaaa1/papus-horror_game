"""Ropa de Mauri: remera blanca con la cara de Kanye estampada, short marrón y zapatillas de cuero blancas."""
from pathlib import Path

import cv2
import numpy as np
from scipy.spatial import cKDTree

WHITE, COLLAR = (236, 236, 238), (205, 205, 208)
SHORTS = (40, 62, 98)
SHOE, SOLE = (225, 232, 236), (170, 175, 178)
PRINT_EDGE = (22, 22, 24)
PRINT_PATH = Path(__file__).resolve().parents[3] / "assets/textures/personajes/estampas/kanye.jpg"

PRINT_CENTER = np.array([0.0, 1.2])
PRINT_HALF = np.array([0.095, 0.095])
PRINT_BORDER = 0.97
SHORTS_BOTTOM = 0.56
SHOE_TOP, SOLE_TOP = 0.1, 0.03


def pintar(lz):
	_remera(lz)
	_estampa(lz)
	_short(lz)
	_zapatillas(lz)


def _remera(lz):
	X, Y, Z, cov, head = lz.X, lz.Y, lz.Z, lz.cov, lz.head
	arm = (np.abs(X) > 0.15) & (Y > 1.30) & (Y < 1.45)
	torso = cov & ~head & (Y > 0.93) & ((Y < 1.42) | ((Y < 1.47) & (np.sqrt(X ** 2 + Z ** 2) > 0.06))) & ~arm
	lz.shirt = torso | (cov & arm & (np.abs(X) < 0.30))
	lz.paint(lz.shirt, WHITE)
	neck_skin = cov & ~lz.shirt & ~head & (Y > 1.38) & (Y < 1.52)
	near_neck = torso & (Y > 1.36)
	collar = np.zeros_like(cov)
	collar[near_neck] = cKDTree(lz.pos[neck_skin]).query(lz.pos[near_neck])[0] < 0.012
	lz.paint(collar, COLLAR)


def _estampa(lz):
	"""Foto de la estampa proyectada de frente sobre el pecho, con un borde fino."""
	u = (lz.X - PRINT_CENTER[0]) / PRINT_HALF[0]
	v = (lz.Y - PRINT_CENTER[1]) / PRINT_HALF[1]
	front = lz.shirt & (lz.Z > 0) & (np.abs(u) < 1) & (np.abs(v) < 1)
	foto = cv2.imread(str(PRINT_PATH)).astype(np.float32)
	h, w = foto.shape[:2]
	px = ((u + 1) / 2 * (w - 1)).astype(np.float32)
	py = ((1 - v) / 2 * (h - 1)).astype(np.float32)
	estampa = cv2.remap(foto, px, py, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
	lz.img[front] = estampa[front]
	lz.paint(front & ((np.abs(u) > PRINT_BORDER) | (np.abs(v) > PRINT_BORDER)), PRINT_EDGE)


def _short(lz):
	shorts = lz.cov & ~lz.shirt & (lz.Y > SHORTS_BOTTOM) & (lz.Y <= 0.93)
	lz.paint(shorts, SHORTS)


def _zapatillas(lz):
	lz.paint(lz.cov & (lz.Y <= SHOE_TOP), SHOE)
	lz.paint(lz.cov & (lz.Y <= SOLE_TOP), SOLE)
