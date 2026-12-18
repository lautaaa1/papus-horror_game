"""Genera el maniquí base (cuerpo + cabeza + esqueleto humanoide) y lo exporta a .glb.

Uso: python crear_maniqui.py <salida.glb>
Blender: Z arriba, frente hacia -Y (en Godot queda mirando a +Z).
"""
import math
import sys

import bpy
import bmesh
from mathutils import Vector

OUT = sys.argv[-1]

HEAD_CENTER = Vector((0.0, 0.005, 1.635))
HEAD_RADII = Vector((0.135, 0.14, 0.165))

# Articulaciones del cuerpo (pose T) y su radio de sección (ancho, profundidad)
JOINTS = {
	"pelvis": ((0, 0, 0.95), (0.12, 0.085)),
	"spine": ((0, 0, 1.10), (0.105, 0.07)),
	"chest": ((0, 0, 1.25), (0.125, 0.078)),
	"upper": ((0, 0, 1.36), (0.115, 0.072)),
	"neck": ((0, 0, 1.52), (0.045, 0.045)),
}
for side, sx in (("L", 1), ("R", -1)):
	JOINTS.update({
		f"shoulder{side}": ((sx * 0.16, 0, 1.37), (0.048, 0.048)),
		f"elbow{side}": ((sx * 0.42, 0, 1.37), (0.037, 0.037)),
		f"wrist{side}": ((sx * 0.66, 0, 1.37), (0.031, 0.031)),
		f"hand{side}": ((sx * 0.77, 0, 1.37), (0.036, 0.022)),
		f"hip{side}": ((sx * 0.085, 0, 0.90), (0.072, 0.072)),
		f"knee{side}": ((sx * 0.085, 0, 0.50), (0.05, 0.05)),
		f"ankle{side}": ((sx * 0.085, 0, 0.09), (0.04, 0.04)),
		f"toe{side}": ((sx * 0.085, -0.15, 0.04), (0.042, 0.03)),
	})

EDGES = [("pelvis", "spine"), ("spine", "chest"), ("chest", "upper"), ("upper", "neck")]
for s in ("L", "R"):
	EDGES += [
		("upper", f"shoulder{s}"), (f"shoulder{s}", f"elbow{s}"), (f"elbow{s}", f"wrist{s}"), (f"wrist{s}", f"hand{s}"),
		("pelvis", f"hip{s}"), (f"hip{s}", f"knee{s}"), (f"knee{s}", f"ankle{s}"), (f"ankle{s}", f"toe{s}"),
	]

# Huesos con nombres del perfil humanoide de Godot: (cabeza, cola, padre)
BONES = {
	"Hips": ((0, 0, 0.93), (0, 0, 1.05), None),
	"Spine": ((0, 0, 1.05), (0, 0, 1.18), "Hips"),
	"Chest": ((0, 0, 1.18), (0, 0, 1.30), "Spine"),
	"UpperChest": ((0, 0, 1.30), (0, 0, 1.40), "Chest"),
	"Neck": ((0, 0, 1.40), (0, 0, 1.50), "UpperChest"),
	"Head": ((0, 0, 1.50), (0, 0, 1.80), "Neck"),
}
for side, sx in (("Left", 1), ("Right", -1)):
	BONES.update({
		f"{side}Shoulder": ((sx * 0.03, 0, 1.37), (sx * 0.16, 0, 1.37), "UpperChest"),
		f"{side}UpperArm": ((sx * 0.16, 0, 1.37), (sx * 0.42, 0, 1.37), f"{side}Shoulder"),
		f"{side}LowerArm": ((sx * 0.42, 0, 1.37), (sx * 0.66, 0, 1.37), f"{side}UpperArm"),
		f"{side}Hand": ((sx * 0.66, 0, 1.37), (sx * 0.79, 0, 1.37), f"{side}LowerArm"),
		f"{side}UpperLeg": ((sx * 0.085, 0, 0.90), (sx * 0.085, 0, 0.50), "Hips"),
		f"{side}LowerLeg": ((sx * 0.085, 0, 0.50), (sx * 0.085, 0, 0.09), f"{side}UpperLeg"),
		f"{side}Foot": ((sx * 0.085, 0, 0.09), (sx * 0.085, -0.10, 0.035), f"{side}LowerLeg"),
		f"{side}Toes": ((sx * 0.085, -0.10, 0.035), (sx * 0.085, -0.19, 0.035), f"{side}Foot"),
	})


def _activate(obj: bpy.types.Object) -> None:
	bpy.ops.object.select_all(action="DESELECT")
	obj.select_set(True)
	bpy.context.view_layer.objects.active = obj


def build_body() -> bpy.types.Object:
	names = list(JOINTS)
	mesh = bpy.data.meshes.new("Cuerpo")
	mesh.from_pydata([JOINTS[n][0] for n in names], [(names.index(a), names.index(b)) for a, b in EDGES], [])
	obj = bpy.data.objects.new("Cuerpo", mesh)
	bpy.context.collection.objects.link(obj)
	obj.modifiers.new("Skin", "SKIN")
	for i, n in enumerate(names):
		sv = mesh.skin_vertices[0].data[i]
		sv.radius = JOINTS[n][1]
		sv.use_root = n == "pelvis"
	sub = obj.modifiers.new("Subdiv", "SUBSURF")
	sub.levels = 1
	_activate(obj)
	bpy.ops.object.modifier_apply(modifier="Skin")
	bpy.ops.object.modifier_apply(modifier="Subdiv")
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
	bpy.ops.object.mode_set(mode="OBJECT")
	uv = mesh.uv_layers.active.data
	for loop in uv:
		loop.uv = (loop.uv.x, loop.uv.y * 0.5)
	return obj


def build_head() -> bpy.types.Object:
	bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=14, radius=1.0)
	obj = bpy.context.active_object
	obj.name = "Cabeza"
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	uv_layer = bm.loops.layers.uv.verify()
	for f in bm.faces:
		coords = []
		for loop in f.loops:
			p = loop.vert.co
			theta = math.atan2(p.x, -p.y)
			if abs(theta) > math.pi - 1e-4:
				theta = math.pi
			phi = math.acos(max(-1.0, min(1.0, p.z)))
			coords.append([theta, phi])
		thetas = [c[0] for c in coords]
		if max(thetas) - min(thetas) > math.pi:
			for c in coords:
				if c[0] > 0:
					c[0] -= 2 * math.pi
		for loop, (theta, phi) in zip(f.loops, coords):
			u = 0.5 + theta / (2 * math.pi)
			loop[uv_layer].uv = (u, 1.0 - 0.5 * phi / math.pi)
	for v in bm.verts:
		v.co = Vector((v.co.x * HEAD_RADII.x, v.co.y * HEAD_RADII.y, v.co.z * HEAD_RADII.z)) + HEAD_CENTER
	bm.to_mesh(obj.data)
	bm.free()
	return obj


def build_armature() -> bpy.types.Object:
	arm = bpy.data.armatures.new("Esqueleto")
	obj = bpy.data.objects.new("Esqueleto", arm)
	bpy.context.collection.objects.link(obj)
	_activate(obj)
	bpy.ops.object.mode_set(mode="EDIT")
	for name, (head, tail, _parent) in BONES.items():
		b = arm.edit_bones.new(name)
		b.head, b.tail = head, tail
	for name, (_h, _t, parent) in BONES.items():
		if parent:
			arm.edit_bones[name].parent = arm.edit_bones[parent]
			arm.edit_bones[name].use_connect = False
	bpy.ops.object.mode_set(mode="OBJECT")
	return obj


def _segment_distance(p: Vector, a: Vector, b: Vector) -> float:
	ab = b - a
	t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
	return (p - (a + ab * t)).length


def skin_weights(body: bpy.types.Object, head_vert_count: int) -> None:
	groups = {n: body.vertex_groups.new(name=n) for n in BONES}
	segs = {n: (Vector(h), Vector(t)) for n, (h, t, _p) in BONES.items() if n != "Head"}
	total = len(body.data.vertices)
	for v in body.data.vertices:
		if v.index >= total - head_vert_count:
			groups["Head"].add([v.index], 1.0, "REPLACE")
			continue
		p = v.co
		dists = sorted((_segment_distance(p, a, b), n) for n, (a, b) in segs.items())
		side = "Left" if p.x > 0.02 else "Right" if p.x < -0.02 else None
		near = [(d, n) for d, n in dists if side is None or not n.startswith("Right" if side == "Left" else "Left")][:3]
		ws = [1.0 / (d ** 4 + 1e-6) for d, _n in near]
		s = sum(ws)
		for (d, n), w in zip(near, ws):
			if w / s > 0.02:
				groups[n].add([v.index], w / s, "REPLACE")


def main() -> None:
	bpy.ops.wm.read_factory_settings(use_empty=True)
	body = build_body()
	head = build_head()
	head_verts = len(head.data.vertices)
	bpy.ops.object.select_all(action="DESELECT")
	head.select_set(True)
	body.select_set(True)
	bpy.context.view_layer.objects.active = body
	bpy.ops.object.join()
	bpy.ops.object.shade_smooth()
	armature = build_armature()
	skin_weights(body, head_verts)
	body.parent = armature
	mod = body.modifiers.new("Armature", "ARMATURE")
	mod.object = armature
	bpy.ops.export_scene.gltf(
		filepath=OUT, export_format="GLB", export_animations=False,
		export_skins=True, export_materials="NONE", export_yup=True,
	)
	print("OK verts", len(body.data.vertices), "head", head_verts)


main()
