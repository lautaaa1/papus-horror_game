import json, sys, numpy as np, cv2
import struct
model, out = sys.argv[1], sys.argv[2]
N = int(sys.argv[3]) if len(sys.argv) > 3 else 1024
raw = open(model, "rb").read()
jlen = struct.unpack_from("<I", raw, 12)[0]
g = json.loads(raw[20:20 + jlen])
buf = raw[20 + jlen + 8:]
CT = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
def acc(i):
    a = g["accessors"][i]; bv = g["bufferViews"][a["bufferView"]]
    dt = CT[a["componentType"]]; n = NC[a["type"]]
    off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    stride = bv.get("byteStride", 0)
    if stride and stride != n * np.dtype(dt).itemsize:
        raw = np.frombuffer(buf, np.uint8, a["count"] * stride, off).reshape(-1, stride)
        return raw[:, : n * np.dtype(dt).itemsize].copy().view(dt).reshape(-1, n)
    return np.frombuffer(buf, dt, a["count"] * n, off).reshape(-1, n)
m = g["meshes"][0]["primitives"][0]
P = acc(m["attributes"]["POSITION"]).astype(np.float64)
Nn = acc(m["attributes"]["NORMAL"]).astype(np.float64)
UV = acc(m["attributes"]["TEXCOORD_0"]).astype(np.float64)
I = acc(m["indices"]).reshape(-1, 3)
pos = np.zeros((N, N, 3), np.float32); nor = np.zeros((N, N, 3), np.float32); cov = np.zeros((N, N), np.uint8)
px = UV * N - 0.5
for t in I:
    a, b, c = px[t]
    x0, y0 = np.floor(np.minimum(np.minimum(a, b), c)).astype(int)
    x1, y1 = np.ceil(np.maximum(np.maximum(a, b), c)).astype(int)
    x0, y0 = max(x0, 0), max(y0, 0); x1, y1 = min(x1, N - 1), min(y1, N - 1)
    if x1 < x0 or y1 < y0: continue
    ys, xs = np.mgrid[y0:y1 + 1, x0:x1 + 1]
    d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(d) < 1e-12: continue
    w0 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / d
    w1 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / d
    w2 = 1 - w0 - w1
    ins = (w0 >= -0.01) & (w1 >= -0.01) & (w2 >= -0.01)
    if not ins.any(): continue
    W = np.stack([w0, w1, w2], -1)[ins]
    yy, xx = ys[ins], xs[ins]
    pos[yy, xx] = W @ P[t]; nor[yy, xx] = W @ Nn[t]; cov[yy, xx] = 255
np.savez_compressed(out, pos=pos, nor=nor, cov=cov)
print("coverage", (cov > 0).mean(), "ybounds", P[:, 1].min(), P[:, 1].max())
