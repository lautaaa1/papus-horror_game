"""Mapas del avatar del jugador sobre el maniquí: regiones (para el shader que pinta cada parte con el color elegido) y detalle.

Uso: python avatar.py <posmap.npz> <salida_regiones.png> <salida_detalle.png>
El posmap sale de: python tools/posmap.py assets/models/personajes/base/maniqui.glb posmap.npz 1024

Regiones (valor del píxel = región * PASO), en el mismo orden que src/entities/avatar/avatar.gdshader:
0 piel, 1 pelo corto, 2 pelo largo, 3 ojo, 4 iris, 5 ceja, 6 boca, 7 remera, 8 manga corta, 9 antebrazo,
10 pantalón arriba, 11 pantalón abajo, 12 zapatilla, 13 suela, 14 pupila.
Detalle: canal R = sombras (nariz, cuello), canal G = trama de jean.
"""
import sys

import cv2
import numpy as np

import comun

PASO = 16
PIEL, PELO_CORTO, PELO_LARGO, OJO, IRIS, CEJA, BOCA, REMERA, MANGA, ANTEBRAZO, PANT_ARRIBA, PANT_ABAJO, ZAPATILLA, SUELA, PUPILA = range(15)

LINEA_PELO_CORTO = (0.45, 0.8)
LINEA_PELO_LARGO = (0.5, 1.75)
OJO_X, OJO_Y, OJO_RX, OJO_RY = 0.3, 0.05, 0.15, 0.1
IRIS_RX, IRIS_RY = 0.07, 0.085
PUPILA_R = 0.035
CEJA_Y0, CEJA_Y1 = 0.2, 0.27
BOCA_Y, BOCA_RX, BOCA_RY = -0.45, 0.2, 0.04
NARIZ_X, NARIZ_Y0, NARIZ_Y1 = 0.035, -0.28, -0.08
CARA_NZ = 0.3
NARIZ_SOMBRA = 0.82
CUELLO_SOMBRA = 0.85


def main():
	posmap, salida_regiones, salida_detalle = sys.argv[1:4]
	lz = comun.Lienzo(posmap)
	X, Y, Z, cov = lz.X, lz.Y, lz.Z, lz.cov
	nx, ny, nz = ((lz.pos - comun.HEAD_C) / comun.HEAD_R).transpose(2, 0, 1)
	lz.head = cov & (np.abs(np.sqrt(nx ** 2 + ny ** 2 + nz ** 2) - 1) < comun.HEAD_SHELL)
	reg = np.full(cov.shape, PIEL, np.uint8)
	detalle = np.ones(cov.shape + (2,), np.float32)

	phi = np.arctan2(nx, nz)
	def pelo(linea):
		frente, caida = linea
		return lz.head & (ny > frente - caida * (1 - np.cos(phi)) / 2)
	corto = pelo(LINEA_PELO_CORTO)
	reg[pelo(LINEA_PELO_LARGO)] = PELO_LARGO
	reg[corto] = PELO_CORTO

	cara = lz.head & (nz > CARA_NZ)
	for lado in (-1, 1):
		cx = lado * OJO_X
		ojo = cara & (((nx - cx) / OJO_RX) ** 2 + ((ny - OJO_Y) / OJO_RY) ** 2 < 1)
		reg[ojo] = OJO
		reg[ojo & (((nx - cx) / IRIS_RX) ** 2 + ((ny - OJO_Y) / IRIS_RY) ** 2 < 1)] = IRIS
		reg[ojo & (np.hypot(nx - cx, ny - OJO_Y) < PUPILA_R)] = PUPILA
		ceja = cara & (np.abs(nx - cx) < OJO_RX) & (ny > CEJA_Y0) & (ny < CEJA_Y1)
		reg[ceja] = CEJA
	reg[cara & ((nx / BOCA_RX) ** 2 + ((ny - BOCA_Y) / BOCA_RY) ** 2 < 1)] = BOCA
	nariz = cara & (nx > 0) & (nx < NARIZ_X) & (ny > NARIZ_Y0) & (ny < NARIZ_Y1)
	detalle[nariz, 0] = NARIZ_SOMBRA

	torso, corta = comun.molde_remera(lz)
	_, larga = comun.molde_remera(lz, comun.MANGA_LARGA_LARGO)
	reg[larga & ~corta] = ANTEBRAZO
	reg[corta & ~torso] = MANGA
	reg[torso] = REMERA
	cuello = comun.molde_cuello(lz, torso, corta)
	detalle[cuello, 0] = CUELLO_SOMBRA

	lz.shirt = corta
	reg[comun.molde_pantalon(lz, comun.SHORT_ABAJO)] = PANT_ARRIBA
	reg[cov & ~corta & (Y > comun.ZAPATILLA_ARRIBA) & (Y <= comun.SHORT_ABAJO)] = PANT_ABAJO
	zapatilla, suela = comun.molde_zapatillas(lz)
	reg[zapatilla] = ZAPATILLA
	reg[suela] = SUELA

	pantalon = (reg == PANT_ARRIBA) | (reg == PANT_ABAJO)
	lz.img = np.full(cov.shape + (3,), 255.0, np.float32)
	comun.pintar_jean(lz, pantalon, (255, 255, 255), comun.PANTALON_ABAJO)
	detalle[pantalon, 1] = np.clip(lz.img[pantalon, 0] / 255.0, 0, 1.2) / 1.2

	cv2.imwrite(salida_regiones, _rellenar_regiones(reg * PASO, cov))
	g = np.clip(detalle * 255, 0, 255).astype(np.uint8)
	cv2.imwrite(salida_detalle, np.dstack([np.zeros_like(g[..., 0]), g[..., 1], g[..., 0]]))


def _rellenar_regiones(img, cov):
	"""Extiende cada región hacia afuera de su isla UV (sin mezclar valores, que son ids)."""
	img = img.copy()
	conocido = cov.copy()
	for _ in range(comun.SEAM_PASSES):
		crecido = cv2.dilate(np.where(conocido, img + 1, 0).astype(np.uint16), np.ones((3, 3), np.uint8))
		nuevo = (crecido > 0) & ~conocido
		img[nuevo] = (crecido[nuevo] - 1).astype(np.uint8)
		conocido |= nuevo
	return img


if __name__ == "__main__":
	main()
