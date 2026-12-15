"""blender -b -P preview.py -- SRC OUT.png — контрольный рендер формы."""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, shape
src, out = sys.argv[sys.argv.index('--') + 1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
v, f = shape.load(src)
print('SIZE', v.min(0), v.max(0), len(v), len(f))
for k, yaw in enumerate((0, 180, 90, 35)):
    me = bpy.data.meshes.new('b'); me.from_pydata([(x, -z, y) for x, y, z in v], [], f)
    for p in me.polygons: p.use_smooth = True
    o = bpy.data.objects.new('b', me); bpy.context.collection.objects.link(o)
    o.location.x = k * .95; o.rotation_euler.z = math.radians(yaw)
    m = o.modifiers.new('s', 'SUBSURF'); m.render_levels = 1
cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 3.8
c = bpy.data.objects.new('c', cam); c.location = (1.42, -6, .92); c.rotation_euler = (math.pi / 2, 0, 0)
bpy.context.collection.objects.link(c)
s = bpy.context.scene; s.camera = c; s.render.engine = 'BLENDER_WORKBENCH'
sh = s.display.shading; sh.light = 'MATCAP'; sh.show_cavity = True; sh.cavity_type = 'BOTH'
s.render.resolution_x = 1800; s.render.resolution_y = 950; s.render.filepath = out
bpy.ops.render.render(write_still=True)
