"""Ropa de Moya: remera negra "I LOVE RACING AND VALEN", chupín de jean roto y zapatillas negras."""
import cv2
import numpy as np

import comun

SHIRT, COLLAR = (28, 26, 26), (45, 43, 43)
LETRAS = (235, 205, 120)
JEAN = (140, 100, 70)
PIEL_ROTURA_OSCURA = 0.75
HILOS = (225, 228, 230)
SHOE, SOLE = (28, 28, 30), (55, 55, 58)

TEXTO = ("I LOVE RACING", "AND VALEN")
TEXTO_CENTRO = np.array([0.0, 1.22])
TEXTO_MEDIO = np.array([0.11, 0.05])
TEXTO_PX = (520, 200)

# Roturas: (lado, Y del centro, ancho, alto), sobre el frente de cada pierna
ROTURAS = ((1, 0.52, 0.035, 0.022), (-1, 0.50, 0.03, 0.03), (1, 0.72, 0.025, 0.012), (-1, 0.33, 0.02, 0.01))
HILO_PASO = 0.006


def pintar(lz):
	_remera(lz)
	_texto(lz)
	_chupin(lz)
	_zapatillas(lz)


def _remera(lz):
	torso, lz.shirt = comun.molde_remera(lz)
	lz.paint(lz.shirt, SHIRT)
	lz.paint(comun.molde_cuello(lz, torso, lz.shirt), COLLAR)


def _texto(lz):
	w, h = TEXTO_PX
	img = np.zeros((h, w, 3), np.uint8)
	img[:] = SHIRT
	for i, linea in enumerate(TEXTO):
		(tw, th), _ = cv2.getTextSize(linea, cv2.FONT_HERSHEY_DUPLEX, 2.2, 5)
		cv2.putText(img, linea, ((w - tw) // 2, 80 + i * 95), cv2.FONT_HERSHEY_DUPLEX, 2.2, LETRAS, 5, cv2.LINE_AA)
	comun.proyectar_frente(lz, lz.shirt, img, TEXTO_CENTRO, TEXTO_MEDIO)


def _chupin(lz):
	pants = comun.molde_pantalon(lz, comun.PANTALON_ABAJO)
	piel = lz.img.copy()
	comun.pintar_jean(lz, pants, JEAN, comun.PANTALON_ABAJO)
	X, Y = lz.X, lz.Y
	for lado, y, ancho, alto in ROTURAS:
		dx = (X - lado * comun.PIERNA_X) / ancho
		dy = (Y - y) / alto
		agujero = pants & (lz.Z > 0) & (dx ** 2 + dy ** 2 < 1)
		lz.img[agujero] = piel[agujero] * PIEL_ROTURA_OSCURA
		hilos = agujero & (np.mod(Y, HILO_PASO) < HILO_PASO * 0.35)
		lz.paint(hilos, HILOS)


def _zapatillas(lz):
	zapatilla, suela = comun.molde_zapatillas(lz)
	lz.paint(zapatilla, SHOE)
	lz.paint(suela, SOLE)
