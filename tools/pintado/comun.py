"""Parte común del pintado de personajes: cabeza (piel, pelo, cara de la foto) y relleno de costuras."""
import cv2
import numpy as np

# Medidas de la cabeza del maniquí base (tools/maniqui/crear_maniqui.py)
HEAD_C = np.array([0.0, 1.635, -0.005])
HEAD_R = np.array([0.135, 0.165, 0.14])
HEAD_TOP = 1.80
HEAD_SHELL = 0.08
HAIR_FADE = 0.05
FACE_FADE = 0.18
FACE_SIDE_FADE = 0.3
SEAM_PASSES = 8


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
