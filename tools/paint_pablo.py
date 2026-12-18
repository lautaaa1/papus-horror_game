"""Pinta la textura de Pablo sobre el maniquí (cara de la foto estilo PES + ropa).

Uso: python paint_pablo.py <posmap.npz> <foto.png> <salida.png>
"""
import sys

import cv2
import numpy as np
from scipy.spatial import cKDTree

posmap, photo_path, out = sys.argv[1:4]
d = np.load(posmap)
pos, cov = d["pos"], d["cov"] > 0
X, Y, Z = pos[..., 0], pos[..., 1], pos[..., 2]

HEAD_C = np.array([0.0, 1.635, -0.005])
HEAD_R = np.array([0.135, 0.165, 0.14])
# Foto: centro de la cara en x=53, tope del pelo y=22, ojos y=63.5; escala foto->modelo
PHOTO_CX, PHOTO_TOP, SCALE, HEAD_TOP = 53.0, 22.0, 245.0, 1.80

ph = cv2.imread(photo_path).astype(np.float32)
yy, xx = np.mgrid[0:ph.shape[0], 0:ph.shape[1]]
inner = (((xx - 53) / 22) ** 2 + ((yy - 80) / 22) ** 2) < 1
lum = ph.mean(2)
skin = np.median(ph[inner & (lum > np.percentile(lum[inner], 35))], 0)
hair = np.median(ph[26:38, 42:66].reshape(-1, 3), 0) * 1.15

img = np.zeros(pos.shape, np.float32) + skin


def paint(mask, color, alpha=None):
	global img
	a = mask.astype(np.float32) if alpha is None else alpha * mask
	img = img * (1 - a[..., None]) + np.asarray(color, np.float32) * a[..., None]


# Cabeza: pelo pintado (más bajo atrás) y cara de la foto proyectada de frente
nx, ny, nz = (X - HEAD_C[0]) / HEAD_R[0], (Y - HEAD_C[1]) / HEAD_R[1], (Z - HEAD_C[2]) / HEAD_R[2]
head = cov & (np.abs(np.sqrt(nx ** 2 + ny ** 2 + nz ** 2) - 1) < 0.08)
phi = np.arctan2(nx, nz)
hairline = 0.455 - 0.755 * (1 - np.cos(phi)) / 2
paint(head, hair, np.clip((ny - hairline) / 0.05, 0, 1))

px = (PHOTO_CX + X * SCALE).astype(np.float32)
py = (PHOTO_TOP + (HEAD_TOP - Y) * SCALE).astype(np.float32)
photo = cv2.remap(ph, px, py, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
dist = np.sqrt(((px - 53) / 29) ** 2 + ((py - 64) / 40) ** 2)
face = np.clip((1 - dist) / 0.18, 0, 1) * np.clip(nz / 0.3, 0, 1)
img = img * (1 - (face * head)[..., None]) + photo * (face * head)[..., None]

# Remera de River: blanca, banda roja del hombro derecho a la cadera izquierda,
# cuello negro y tres rayas negras cerca del puño de cada manga
WHITE, RED, BLACK = (232, 233, 235), (38, 32, 200), (25, 25, 25)
arm = (np.abs(X) > 0.15) & (Y > 1.30) & (Y < 1.45)
torso = cov & ~head & (Y > 0.93) & ((Y < 1.42) | ((Y < 1.47) & (np.sqrt(X ** 2 + Z ** 2) > 0.06))) & ~arm
shirt = torso | (cov & arm & (np.abs(X) < 0.30))
paint(shirt, WHITE)
p0, p1 = np.array([-0.12, 1.40]), np.array([0.12, 1.0])
dv = (p1 - p0) / np.linalg.norm(p1 - p0)
band = np.abs((X - p0[0]) * dv[1] - (Y - p0[1]) * dv[0]) < 0.042
paint(torso & band, RED)
neck_skin = cov & ~shirt & ~head & (Y > 1.38) & (Y < 1.52)
near_neck = torso & (Y > 1.36)
dist_neck = cKDTree(pos[neck_skin]).query(pos[near_neck])[0]
collar = np.zeros_like(cov)
collar[near_neck] = dist_neck < 0.012
paint(collar, BLACK)
ax = np.abs(X)
paint(cov & arm & (((ax > 0.252) & (ax < 0.259)) | ((ax > 0.265) & (ax < 0.272)) | ((ax > 0.278) & (ax < 0.285))), BLACK)

# Pantalón deportivo negro con dos rayas blancas al costado
pants = cov & ~shirt & (Y > 0.1) & (Y <= 0.93)
paint(pants, (28, 26, 26))
side = np.sign(X)
ang = np.arctan2(Z, (X - side * 0.085) * side)
legs = pants & (Y < 0.86)
paint(legs & (np.abs(ang) > 0.08) & (np.abs(ang) < 0.28), (235, 235, 235))

# Zapatillas Gola blancas con suela verde
paint(cov & (Y <= 0.1), (238, 240, 240))
paint(cov & (Y <= 0.03), (60, 125, 25))

# Extiende los bordes de cada isla UV para que no se vean costuras
filled, known = img * cov[..., None], cov.astype(np.float32)
for _ in range(8):
	num = cv2.blur(filled, (3, 3))
	den = cv2.blur(known, (3, 3))[..., None]
	grow = (den[..., 0] > 0) & (known == 0)
	filled[grow] = (num / np.maximum(den, 1e-6))[grow]
	known[grow] = 1
cv2.imwrite(out, np.clip(filled, 0, 255).astype(np.uint8))
