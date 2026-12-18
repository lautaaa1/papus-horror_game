"""Parte común del pintado de personajes: cabeza (piel, pelo, cara de la foto), moldes de ropa y relleno de costuras."""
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

# Cortes de la ropa sobre el maniquí base
CINTURA = 0.93
SHORT_ABAJO = 0.56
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
CUELLO_ABAJO, CUELLO_ARRIBA = 1.38, 1.52
CUELLO_DESDE = 1.36
CUELLO_ANCHO = 0.012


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

	lz.img = np.zeros(lz.pos.shape, np.float32) + skin

	X, Y, Z = lz.X, lz.Y, lz.Z
	nx, ny, nz = (X - HEAD_C[0]) / HEAD_R[0], (Y - HEAD_C[1]) / HEAD_R[1], (Z - HEAD_C[2]) / HEAD_R[2]
	lz.head = lz.cov & (np.abs(np.sqrt(nx ** 2 + ny ** 2 + nz ** 2) - 1) < HEAD_SHELL)
	phi = np.arctan2(nx, nz)
	frente, caida = cfg["linea_pelo"]
	hairline = frente - caida * (1 - np.cos(phi)) / 2
	lz.paint(lz.head, hair, np.clip((ny - hairline) / HAIR_FADE, 0, 1))

	px = (cfg["cara_centro_x"] + X * cfg["escala"]).astype(np.float32)
	py = (cfg["pelo_tope_y"] + (HEAD_TOP - Y) * cfg["escala"]).astype(np.float32)
	photo = cv2.remap(ph, px, py, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
	fcx, fcy, frx, fry = cfg["cara_elipse"]
	dist = np.sqrt(((px - fcx) / frx) ** 2 + ((py - fcy) / fry) ** 2)
	face = np.clip((1 - dist) / FACE_FADE, 0, 1) * np.clip(nz / FACE_SIDE_FADE, 0, 1)
	lz.img = lz.img * (1 - (face * lz.head)[..., None]) + photo * (face * lz.head)[..., None]


def molde_remera(lz):
	"""Máscaras de una remera de manga corta: devuelve (torso, remera completa con mangas)."""
	X, Y, Z, cov = lz.X, lz.Y, lz.Z, lz.cov
	arm = (np.abs(X) > MANGA_X) & (Y > MANGA_ABAJO) & (Y < MANGA_ARRIBA)
	hombro = (Y < REMERA_HOMBRO) | ((Y < REMERA_HOMBRO_ALTO) & (np.sqrt(X ** 2 + Z ** 2) > REMERA_CUELLO_R))
	torso = cov & ~lz.head & (Y > REMERA_ABAJO) & hombro & ~arm
	return torso, torso | (cov & arm & (np.abs(X) < MANGA_LARGO))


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
