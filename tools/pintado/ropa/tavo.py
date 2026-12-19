"""Ropa de Tavo: en cuero, short de jean baggy (con la forma BaggyShort del maniquí) y zapatillas negras."""
import comun

JEAN = (170, 132, 100)
SHOE, SOLE = (28, 28, 30), (55, 55, 58)


def pintar(lz):
	comun.sin_remera(lz)
	_short(lz)
	_zapatillas(lz)


def _short(lz):
	comun.pintar_jean(lz, comun.molde_pantalon(lz, comun.SHORT_BAGGY_ABAJO), JEAN, comun.SHORT_BAGGY_ABAJO)


def _zapatillas(lz):
	zapatilla, suela = comun.molde_zapatillas(lz)
	lz.paint(zapatilla, SHOE)
	lz.paint(suela, SOLE)
