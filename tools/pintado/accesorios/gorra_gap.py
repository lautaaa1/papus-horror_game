"""Textura de la gorra Yeezy Gap de Supra a partir de la foto de frente (llamas grises con borde blanco y GAP al medio).

Uso: python tools/pintado/accesorios/gorra_gap.py assets/textures/personajes/referencias/gorra_gap_frente.png assets/textures/personajes/accesorios/gorra_gap.png
La UV la arma src/entities/npc/accesorios/gorra.gd (valores por defecto):
copa con u = longitud (frente en 0.5) y v de 0 (arriba) a COPA_V (borde); visera en v de VISERA_V0 (unión) a 1 (punta).
Cada texel del frente toma el color de la foto donde se ve ese punto de la gorra; la parte de atrás queda negra.
"""
import sys

import cv2
import numpy as np

TAM = 1024
COPA_V = 0.6
VISERA_V0 = 0.65

# Copia de los valores por defecto de gorra.gd
HEAD_CENTER_Y = 0.135
HEAD_RADII = np.array([0.135, 0.165, 0.14])
DOME_SCALE = 1.03
RIM_FRONT, RIM_BACK = 0.05, -0.06
VISOR_HALF_ANGLE = 0.95
VISOR_U_SPAN = 0.9

# Dónde está la gorra en la foto (píxeles de gorra_gap_frente.png)
FOTO_CENTRO_X = 213
FOTO_ARRIBA_Y = 131
FOTO_BORDE_Y = 268
FOTO_PUNTA_Y = 356
FOTO_MEDIO_ANCHO = 127
FONDO_TOLERANCIA = 18
NEGRO = (20, 20, 22)
FRENTE_FADE = 0.2


def _sin_fondo(foto):
	"""Pinta de negro el fondo claro de la foto para que no aparezca en los costados de la gorra."""
	foto = foto.copy()
	mask = np.zeros((foto.shape[0] + 2, foto.shape[1] + 2), np.uint8)
	tol = (FONDO_TOLERANCIA,) * 3
	for x, y in ((0, 0), (foto.shape[1] - 1, 0), (0, foto.shape[0] - 1), (foto.shape[1] - 1, foto.shape[0] - 1)):
		cv2.floodFill(foto, mask, (x, y), NEGRO, tol, tol, cv2.FLOODFILL_FIXED_RANGE)
	return foto


def _rim_y(phi):
	return np.interp((np.cos(phi) + 1) / 2, [0, 1], [RIM_BACK, RIM_FRONT])


def _copa(u, v, radii):
	"""Punto de la copa (x, y) para cada texel y cuánto mira hacia adelante."""
	phi = (u - 0.5) * 2 * np.pi
	theta = v / COPA_V * np.arccos(np.clip(_rim_y(phi) / radii[1], -1, 1))
	return radii[0] * np.sin(theta) * np.sin(phi), radii[1] * np.cos(theta), np.cos(phi)


def _foto_y(y, radii):
	"""Altura en la copa → fila de la foto (arriba de la copa a la unión con la visera adelante)."""
	return FOTO_ARRIBA_Y + (radii[1] - y) / (radii[1] - RIM_FRONT) * (FOTO_BORDE_Y - FOTO_ARRIBA_Y)


def main():
	foto = _sin_fondo(cv2.imread(sys.argv[1], cv2.IMREAD_COLOR)).astype(np.float32)
	radii = HEAD_RADII * DOME_SCALE
	sx = FOTO_MEDIO_ANCHO / radii[0]
	vv, uu = np.mgrid[0:TAM, 0:TAM].astype(np.float32) / (TAM - 1)
	px = np.zeros_like(uu)
	py = np.zeros_like(uu)
	peso = np.zeros_like(uu)

	copa = vv <= COPA_V
	x, y, frente = _copa(uu, np.minimum(vv, COPA_V), radii)
	px[copa] = (FOTO_CENTRO_X + x * sx)[copa]
	py[copa] = _foto_y(y, radii)[copa]
	peso[copa] = np.clip(frente / FRENTE_FADE, 0, 1)[copa]

	visera = vv >= VISERA_V0
	a = (uu - 0.5) * 2 * VISOR_HALF_ANGLE / VISOR_U_SPAN
	t = (vv - VISERA_V0) / (1 - VISERA_V0)
	theta = np.arccos(np.clip(_rim_y(a) / radii[1], -1, 1))
	x_rim, y_rim = radii[0] * np.sin(theta) * np.sin(a), radii[1] * np.cos(theta)
	px_v = FOTO_CENTRO_X + (x_rim * (1 - t) + radii[0] * np.sin(a) / np.sin(VISOR_HALF_ANGLE) * t) * sx
	py_v = _foto_y(y_rim, radii) * (1 - t) + FOTO_PUNTA_Y * t
	px[visera] = px_v[visera]
	py[visera] = py_v[visera]
	peso[visera] = (np.abs(a) <= VISOR_HALF_ANGLE)[visera]

	img = cv2.remap(foto, px, py, cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=NEGRO)
	img = img * peso[..., None] + np.asarray(NEGRO, np.float32) * (1 - peso[..., None])
	cv2.imwrite(sys.argv[2], img.astype(np.uint8))


if __name__ == "__main__":
	main()
