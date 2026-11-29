"""luxo_prep.py - Blender 5.2 headless: malha do Tripo (GLB) -> GLB na medida do jogo, pe no chao, para o render_sprites.py.

Os luxos dos distritos 2-6 (docs/LOTE_PRAZO_29.md) chegam do Tripo em escala arbitraria. A View desenha a folha na escala real
(WorldView.RealCell: 1 m do Blender = 1 m do mundo), entao a medida sai daqui: altura (`h`) ou maior lado da planta (`w`).

Uso: blender -b --factory-startup --python-exit-code 1 --python luxo_prep.py -- <entrada.glb> <saida.glb> <h|w> <metros>
"""

import sys

import bpy
from mathutils import Vector

entrada, saida, eixo, metros = sys.argv[sys.argv.index("--") + 1 :][:4]
metros = float(metros)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=entrada)
malhas = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not malhas:
    sys.exit("ERRO sem malha em " + entrada)

bpy.context.view_layer.update()
cantos = [o.matrix_world @ Vector(c) for o in malhas for c in o.bound_box]
lo = Vector(
    (min(c.x for c in cantos), min(c.y for c in cantos), min(c.z for c in cantos))
)
hi = Vector(
    (max(c.x for c in cantos), max(c.y for c in cantos), max(c.z for c in cantos))
)
tam = hi - lo
atual = tam.z if eixo == "h" else max(tam.x, tam.y)
k = metros / atual

raiz = bpy.data.objects.new("luxo", None)
bpy.context.scene.collection.objects.link(raiz)
for o in bpy.context.scene.objects:
    if o.parent is None and o is not raiz:
        o.parent = raiz
# pe no chao (z = 0) e centro da planta na origem: o pivo da folha e' a origem do modelo
raiz.location = (-(lo.x + hi.x) / 2 * k, -(lo.y + hi.y) / 2 * k, -lo.z * k)
raiz.scale = (k, k, k)
bpy.context.view_layer.update()
bpy.ops.export_scene.gltf(filepath=saida, export_format="GLB", export_apply=True)
print("LUXO_PREP_OK %s %.2f x %.2f x %.2f m" % (saida, tam.x * k, tam.y * k, tam.z * k))
