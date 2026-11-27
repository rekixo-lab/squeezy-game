"""Blender (background) bake: baareek model ki detail + fur -> game model ke textures.

  blender -b --factory-startup --python tools/char/blender_bake.py -- \
      <game.glb> <high.ply> <out.glb> [tex_size=1024] [fur=1]

1. game .glb (rig + 9 animations + shape keys) aur high .ply (rang ke saath) kholta hai
2. game mesh par UV (smart project)
3. high mesh par fur bump (khadi baareek latein) - fur=0 ho to sirf chikni skin
4. bake: NORMAL (tangent) + DIFFUSE colour (selected -> active)
5. "Skin" material par base colour texture + normal map; baaki materials (aankh, munh) waise hi
6. .glb export (skin, morphs, animations, vertex colours ke saath)
"""
import sys
import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
GAME, HIGH, OUT = argv[0], argv[1], argv[2]
TEX = int(argv[3]) if len(argv) > 3 else 1024
FUR = (argv[4] != "0") if len(argv) > 4 else True

# ------------------------------------------------------------ khaali scene
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

bpy.ops.import_scene.gltf(filepath=GAME)
game_objs = list(bpy.context.selected_objects)
arm = next((o for o in game_objs if o.type == "ARMATURE"), None)
meshes = [o for o in game_objs if o.type == "MESH"]
game = max(meshes, key=lambda o: len(o.data.vertices))
if arm:
    arm.data.pose_position = "REST"          # bake bind pose mein
print("game mesh:", game.name, len(game.data.vertices), "verts; materials:", [m.name for m in game.data.materials])

bpy.ops.wm.ply_import(filepath=HIGH)
high = bpy.context.selected_objects[0]
print("high mesh:", high.name, len(high.data.vertices), "verts; attrs:", [a.name for a in high.data.color_attributes])

# ------------------------------------------------------------ UV
for o in bpy.context.selected_objects:
    o.select_set(False)
bpy.context.view_layer.objects.active = game
game.select_set(True)
if not game.data.uv_layers:
    game.data.uv_layers.new(name="UVMap")
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.004, area_weight=0.0, scale_to_bounds=False)
bpy.ops.object.mode_set(mode="OBJECT")

# ------------------------------------------------------------ high mesh material: vertex rang + fur bump
hm = bpy.data.materials.new("HighSrc")
hm.use_nodes = True
nt = hm.node_tree
bsdf = nt.nodes["Principled BSDF"]
attr = nt.nodes.new("ShaderNodeVertexColor")
attr.layer_name = high.data.color_attributes[0].name if high.data.color_attributes else "Col"
# PLY ke rang sRGB mein likhe hain, Blender unhe seedha (linear) padhta hai -> 2.2 gamma se sahi karo,
# warna bake ka rang feeka (kaala grey) ho jaata hai
gam = nt.nodes.new("ShaderNodeGamma")
gam.inputs["Gamma"].default_value = 2.2
nt.links.new(attr.outputs["Color"], gam.inputs["Color"])
nt.links.new(gam.outputs["Color"], bsdf.inputs["Base Color"])
if FUR:
    # khadi baareek latein: noise ko Z (upar) disha mein khincha hua + chhote daane
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (260.0, 260.0, 38.0)
    nz = nt.nodes.new("ShaderNodeTexNoise")
    nz.inputs["Detail"].default_value = 3.0
    nz.inputs["Roughness"].default_value = 0.6
    nz2 = nt.nodes.new("ShaderNodeTexNoise")
    nz2.inputs["Scale"].default_value = 900.0
    mix = nt.nodes.new("ShaderNodeMath")
    mix.operation = "MULTIPLY_ADD"
    mix.inputs[1].default_value = 0.35
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.25
    bump.inputs["Distance"].default_value = 0.0025
    nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
    nt.links.new(mp.outputs["Vector"], nz.inputs["Vector"])
    nt.links.new(tc.outputs["Object"], nz2.inputs["Vector"])
    nt.links.new(nz2.outputs["Fac"], mix.inputs[0])
    nt.links.new(nz.outputs["Fac"], mix.inputs[2])
    nt.links.new(mix.outputs["Value"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
high.data.materials.clear()
high.data.materials.append(hm)
for p in high.data.polygons:
    p.use_smooth = True

# ------------------------------------------------------------ bake images (har material mein active node)
name = bpy.path.basename(OUT).rsplit(".", 1)[0]
img_col = bpy.data.images.new(name + "_col", TEX, TEX, alpha=False)
img_nrm = bpy.data.images.new(name + "_nrm", TEX, TEX, alpha=False)
img_nrm.colorspace_settings.name = "Non-Color"
nodes = {}
for mat in game.data.materials:
    mat.use_nodes = True
    n = mat.node_tree.nodes.new("ShaderNodeTexImage")
    nodes[mat.name] = n


def set_active(img):
    for mat in game.data.materials:
        n = nodes[mat.name]
        n.image = img
        mat.node_tree.nodes.active = n


sc.render.engine = "CYCLES"
sc.cycles.device = "CPU"
sc.cycles.samples = 4
bk = sc.render.bake
bk.use_selected_to_active = True
bk.cage_extrusion = 0.012
bk.max_ray_distance = 0.05
bk.margin = 6

for o in bpy.context.selected_objects:
    o.select_set(False)
high.select_set(True)
game.select_set(True)
bpy.context.view_layer.objects.active = game

set_active(img_nrm)
bpy.ops.object.bake(type="NORMAL", normal_space="TANGENT")
print("baked normal")
set_active(img_col)
bpy.ops.object.bake(type="DIFFUSE", pass_filter={"COLOR"})
print("baked colour")

# ------------------------------------------------------------ Skin material: texture lagao
skin = next((m for m in game.data.materials if m.name.lower().startswith("skin")), None)
if skin:
    snt = skin.node_tree
    sb = next(n for n in snt.nodes if n.type == "BSDF_PRINCIPLED")
    tcol = snt.nodes.new("ShaderNodeTexImage")
    tcol.image = img_col
    tnrm = snt.nodes.new("ShaderNodeTexImage")
    tnrm.image = img_nrm
    nmap = snt.nodes.new("ShaderNodeNormalMap")
    snt.links.new(tcol.outputs["Color"], sb.inputs["Base Color"])
    snt.links.new(tnrm.outputs["Color"], nmap.inputs["Color"])
    snt.links.new(nmap.outputs["Normal"], sb.inputs["Normal"])
for mat in game.data.materials:          # bake wale khaali nodes hata do
    mat.node_tree.nodes.remove(nodes[mat.name])

for img in (img_col, img_nrm):
    img.pack()

# ------------------------------------------------------------ export (high mesh ke bina)
bpy.data.objects.remove(high, do_unlink=True)
if arm:
    arm.data.pose_position = "POSE"
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_skins=True, export_morph=True,
                          export_animations=True, export_vertex_color="ACTIVE", export_image_format="AUTO",
                          export_yup=True)
print("wrote", OUT)
