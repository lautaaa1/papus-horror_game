"""Parte común del pintado de personajes: cabeza (piel, pelo, cara de la foto), moldes de ropa y relleno de costuras.

Si el JSON del personaje trae "recorte" (óvalo de la cara en la foto: cx, cy, rx, ry), la cara se arma estilo PES:
lo de afuera del óvalo pasa a piel, la cara se estira a todo el frente de la cabeza y el pelo se pinta encima.
"""
import cv2
import numpy as np
from scipy.spatial import cKDTree

# Medidas de la cabeza del maniquí base (tools/maniqui/crear_maniqui.py)
HEAD_C = np.array([0.0, 1.635, -0.005])
HEAD_R = np.array([0.135, 0.165, 0.14])
HEAD_TOP = 1.80
HEAD_SHELL = 0.08
HAIR_FADE = 0.05
FACE_FADE = 0.18
FACE_SIDE_FADE = 0.3
SEAM_PASSES = 8
RECORTE_FADE = 0.25

# Cortes de la ropa sobre el maniquí base
CINTURA = 0.93
SHORT_ABAJO = 0.56
SHORT_BAGGY_ABAJO = 0.44
ZAPATILLA_ARRIBA = 0.1
SUELA_ARRIBA = 0.03
PANTALON_ABAJO = ZAPATILLA_ARRIBA

# Molde de remera de manga corta sobre el maniquí base
REMERA_ABAJO = CINTURA
REMERA_HOMBRO = 1.42
REMERA_HOMBRO_ALTO = 1.47
REMERA_CUELLO_R = 0.06
MANGA_X = 0.15
MANGA_ABAJO, MANGA_ARRIBA = 1.30, 1.45
MANGA_LARGO = 0.30
MANGA_LARGA_LARGO = 0.65
CUELLO_ABAJO, CUELLO_ARRIBA = 1.38, 1.52
CUELLO_DESDE = 1.36
CUELLO_ANCHO = 0.012

# Tela de jean: trama diagonal, grano y desgaste
JEAN_TRAMA = 0.004
JEAN_TRAMA_CONTRASTE = 0.10
JEAN_GRANO = 0.07
JEAN_DESGASTE = 0.22
JEAN_DESGASTE_RODILLA_Y = 0.5
JEAN_COSTURA = 0.07
JEAN_COSTURA_ANCHO = 0.006
JEAN_DOBLADILLO = 0.018
JEAN_SEMILLA = 7
PIERNA_X = 0.085


class Lienzo:
	"""Textura en espacio UV con la posición 3D de cada píxel; la ropa pinta sobre `img`."""

	def __init__(self, posmap_path):
		d = np.load(posmap_path)
		self.pos = d["pos"]
		self.cov = d["cov"] > 0
		self.X, self.Y, self.Z = self.pos[..., 0], self.pos[..., 1], self.pos[..., 2]
		self.img = None
		self.head = None

	def paint(self, mask, color, alpha=None):
		a = mask.astype(np.float32) if alpha is None else alpha * mask
		self.img = self.img * (1 - a[..., None]) + np.asarray(color, np.float32) * a[..., None]


def pintar_cabeza(lz, foto_path, cfg):
	ph = cv2.imread(foto_path).astype(np.float32)
	yy, xx = np.mgrid[0:ph.shape[0], 0:ph.shape[1]]
	pcx, pcy, prx, pry = cfg["piel_elipse"]
	inner = (((xx - pcx) / prx) ** 2 + ((yy - pcy) / pry) ** 2) < 1
	lum = ph.mean(2)
	skin = np.median(ph[inner & (lum > np.percentile(lum[inner], cfg["piel_percentil"]))], 0)
	y0, y1, x0, x1 = cfg["pelo_muestra"]
	hair = np.median(ph[y0:y1, x0:x1].reshape(-1, 3), 0) * cfg["pelo_brillo"]
	if "pelo_color" in cfg:
		hair = np.asarray(cfg["pelo_color"], np.float32)

	if "recorte" in cfg:
		ph = _rellenar_con_piel(ph, skin, cfg["recorte"])
	lz.img = np.zeros(lz.pos.shape, np.float32) + skin

	X, Y, Z = lz.X, lz.Y, lz.Z
	nx, ny, nz = (X - HEAD_C[0]) / HEAD_R[0], (Y - HEAD_C[1]) / HEAD_R[1], (Z - HEAD_C[2]) / HEAD_R[2]
	lz.head = lz.cov & (np.abs(np.sqrt(nx ** 2 + ny ** 2 + nz ** 2) - 1) < HEAD_SHELL)
	phi = np.arctan2(nx, nz)
	frente, caida = cfg["linea_pelo"]
	hairline = frente - caida * (1 - np.cos(phi)) / 2
	pelo = np.clip((ny - hairline) / HAIR_FADE, 0, 1)
	if "recorte" not in cfg:
		lz.paint(lz.head, hair, pelo)

	px = (cfg["cara_centro_x"] + X * cfg["escala"]).astype(np.float32)
	py = (cfg["pelo_tope_y"] + (HEAD_TOP - Y) * cfg["escala"]).astype(np.float32)
	photo = cv2.remap(ph, px, py, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
	fcx, fcy, frx, fry = cfg["cara_elipse"]
	dist = np.sqrt(((px - fcx) / frx) ** 2 + ((py - fcy) / fry) ** 2)
	face = np.clip((1 - dist) / FACE_FADE, 0, 1) * np.clip(nz / FACE_SIDE_FADE, 0, 1)
	lz.img = lz.img * (1 - (face * lz.head)[..., None]) + photo * (face * lz.head)[..., None]
	if "recorte" in cfg:
		lz.paint(lz.head, hair, pelo)


def _rellenar_con_piel(ph, skin, recorte):
	"""Estilo cara editable del PES: fuera del óvalo de la cara la foto pasa a piel lisa, así la cara se puede estirar a toda la cabeza."""
	yy, xx = np.mgrid[0:ph.shape[0], 0:ph.shape[1]]
	cx, cy, rx, ry = recorte
	dist = np.sqrt(((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2)
	a = np.clip((1 - dist) / RECORTE_FADE, 0, 1)[..., None]
	return ph * a + skin * (1 - a)


def molde_remera(lz, largo_manga=MANGA_LARGO, abajo=REMERA_ABAJO):
	"""Máscaras de una prenda de arriba: devuelve (torso, prenda completa con mangas).

	Manga corta por defecto; con `MANGA_LARGA_LARGO` llega a la muñeca (buzo, campera).
	"""
	X, Y, Z, cov = lz.X, lz.Y, lz.Z, lz.cov
	arm = (np.abs(X) > MANGA_X) & (Y > MANGA_ABAJO) & (Y < MANGA_ARRIBA)
	hombro = (Y < REMERA_HOMBRO) | ((Y < REMERA_HOMBRO_ALTO) & (np.sqrt(X ** 2 + Z ** 2) > REMERA_CUELLO_R))
	torso = cov & ~lz.head & (Y > abajo) & hombro & ~arm
	return torso, torso | (cov & arm & (np.abs(X) < largo_manga))


def sin_remera(lz):
	"""Para personajes en cuero: no hay prenda arriba que el pantalón tenga que respetar."""
	lz.shirt = np.zeros_like(lz.cov)


def proyectar_frente(lz, mascara, imagen, centro, medio):
	"""Proyecta `imagen` de frente (eje Z) sobre `mascara`, en el rectángulo centro ± medio (X, Y en metros).

	Devuelve (máscara de los píxeles cubiertos, u, v), con u y v en [-1, 1].
	"""
	u = (lz.X - centro[0]) / medio[0]
	v = (lz.Y - centro[1]) / medio[1]
	frente = mascara & (lz.Z > 0) & (np.abs(u) < 1) & (np.abs(v) < 1)
	h, w = imagen.shape[:2]
	px = ((u + 1) / 2 * (w - 1)).astype(np.float32)
	py = ((1 - v) / 2 * (h - 1)).astype(np.float32)
	proyectada = cv2.remap(imagen.astype(np.float32), px, py, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
	lz.img[frente] = proyectada[frente]
	return frente, u, v


def molde_cuello(lz, torso, remera):
	"""Franja del borde de la remera pegada a la piel del cuello."""
	Y = lz.Y
	neck_skin = lz.cov & ~remera & ~lz.head & (Y > CUELLO_ABAJO) & (Y < CUELLO_ARRIBA)
	near_neck = torso & (Y > CUELLO_DESDE)
	collar = np.zeros_like(lz.cov)
	collar[near_neck] = cKDTree(lz.pos[neck_skin]).query(lz.pos[near_neck])[0] < CUELLO_ANCHO
	return collar


def molde_pantalon(lz, abajo):
	"""Pantalón o short desde la cintura hasta `abajo` (PANTALON_ABAJO o SHORT_ABAJO), sin pisar la remera."""
	return lz.cov & ~lz.shirt & (lz.Y > abajo) & (lz.Y <= CINTURA)


def pintar_jean(lz, mascara, color, abajo):
	"""Tela de jean del color dado sobre `mascara`: trama diagonal, grano, desgaste, costura lateral y dobladillo en `abajo`."""
	X, Y, Z = lz.X, lz.Y, lz.Z
	lado = np.where(X >= 0, 1.0, -1.0)
	ang = np.arctan2(Z, (X - lado * PIERNA_X) * lado)
	alrededor = ang * np.hypot(X - lado * PIERNA_X, Z)
	trama = np.sin(2 * np.pi * (alrededor + Y) / JEAN_TRAMA)
	rng = np.random.default_rng(JEAN_SEMILLA)
	grano = cv2.GaussianBlur(rng.standard_normal(lz.cov.shape).astype(np.float32), (0, 0), 0.7)
	rodilla = np.exp(-((Y - JEAN_DESGASTE_RODILLA_Y) / 0.12) ** 2) * (Z > 0)
	muslo = np.clip((Y - 0.6) / 0.25, 0, 1) * np.clip(Z / 0.05, 0, 1)
	luz = 1 + JEAN_TRAMA_CONTRASTE * trama + JEAN_GRANO * grano + JEAN_DESGASTE * np.maximum(rodilla, muslo)
	costura = (np.abs(np.abs(ang) - np.pi / 2) * np.hypot(X - lado * PIERNA_X, Z) < JEAN_COSTURA_ANCHO) & (Y < CINTURA - 0.03)
	luz = luz - JEAN_COSTURA * costura + JEAN_DESGASTE * (Y < abajo + JEAN_DOBLADILLO)
	tela = np.clip(np.asarray(color, np.float32) * luz[..., None], 0, 255)
	lz.img[mascara] = tela[mascara]


def molde_zapatillas(lz):
	"""Máscaras de las zapatillas: devuelve (zapatilla completa, suela)."""
	return lz.cov & (lz.Y <= ZAPATILLA_ARRIBA), lz.cov & (lz.Y <= SUELA_ARRIBA)


def rellenar_costuras(lz):
	"""Extiende los bordes de cada isla UV para que no se vean costuras."""
	filled, known = lz.img * lz.cov[..., None], lz.cov.astype(np.float32)
	for _ in range(SEAM_PASSES):
		num = cv2.blur(filled, (3, 3))
		den = cv2.blur(known, (3, 3))[..., None]
		grow = (den[..., 0] > 0) & (known == 0)
		filled[grow] = (num / np.maximum(den, 1e-6))[grow]
		known[grow] = 1
	return np.clip(filled, 0, 255).astype(np.uint8)
