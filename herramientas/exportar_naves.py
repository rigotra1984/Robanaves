"""Hace el modelo de Teo (.glb) con las piezas del arte de concepto (arte/concepto/codigo).

    Blender -b -P herramientas/exportar_naves.py -- CARPETA_DE_SALIDA
"""
import math, os, sys

raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
salida = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(raiz, "arte/concepto/codigo"))
import bpy
import k2, sp

# El concepto era una imagen fija; en el juego bastan menos poligonos.
k2.SPH = k2.prim(k2.P.primitive_uv_sphere_add, segments=20, ring_count=12, radius=1)
k2.CYL = k2.prim(k2.P.primitive_cylinder_add, vertices=14, radius=1, depth=1, end_fill_type="NOTHING")


def aro(p, R, r, material, rx=0):
    k2.P.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=36, minor_segments=8)
    o = bpy.context.object
    malla = o.data
    bpy.data.objects.remove(o)
    for f in malla.polygons:
        f.use_smooth = True
    return k2.put(malla, k2.M.Translation(p) @ k2.M.Rotation(math.radians(rx), 4, "X"), material)


def exporta(nombre, dibuja):
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    dibuja()
    objetos = list(bpy.data.objects)
    for o in objetos: # las mallas se comparten: sin copiarlas no se pueden unir
        o.data = o.data.copy()
        o.select_set(True)
    bpy.context.view_layer.objects.active = objetos[0]
    bpy.ops.object.join()
    o = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    o.name = nombre
    for m in o.data.materials: # lo que brilla, que brille tambien en Godot
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs
        if b["Emission Strength"].default_value > 0.5:
            b["Emission Strength"].default_value = 2.0
        b["Coat Weight"].default_value = 0
    bpy.ops.export_scene.gltf(filepath=os.path.join(salida, nombre + ".glb"), export_format="GLB", use_selection=True, export_yup=True)
    print("EXPORTADO", nombre, len(o.data.polygons), "caras", len(o.data.materials), "materiales")


def teo():
    """Teo con casco: solo se le ve de lejos, mientras salta de una nave a otra."""
    traje, blanco, oscuro = sp.mat("#ff7a1a"), sp.mat("#ffffff"), sp.mat("#2a2f4a")
    for s in (-1, 1):
        sp.bend([(s * .2, 0, .5), (s * .27, .1, .25), (s * .3, .3, .05)], .15, traje)
        sp.sph((s * .3, .32, 0), (.19, .26, .16), blanco)
        sp.bend([(s * .4, 0, 1.0), (s * .75, -.15, 1.1), (s * .95, -.4, 1.25)], .13, traje)
        sp.sph((s * .97, -.45, 1.27), .18, blanco)
    sp.sph((0, 0, .8), (.45, .38, .5), traje)
    sp.box((0, .38, .9), (.5, .3, .6), blanco, .1)
    sp.sph((0, 0, 1.6), .56, blanco)
    sp.sph((0, -.2, 1.6), (.45, .42, .38), sp.mat("#7df3ff", .05))
    aro((0, 0, 1.18), .36, .09, oscuro)
    sp.cap((.3, 0, 2.0), (.38, 0, 2.35), .03, oscuro)
    sp.sph((.38, 0, 2.4), .09, sp.mat("#ffd21f", .2, 4))


sp.torus = aro
os.makedirs(salida, exist_ok=True)
exporta("Teo", teo)
