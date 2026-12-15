"""Читает исходники MakeHuman (CC0), применяет спортивную форму и опускает руки."""
import json
import os
import numpy as np

TARGETS = {
    'caucasian-male-young': 1.0,
    'universal-male-young-maxmuscle-averageweight': 0.62,
    'universal-male-young-maxmuscle-minweight': 0.38,
    'male-young-maxmuscle-averageweight-idealproportions': 0.8,
    'torso-muscle-dorsi-incr': 0.55,
    'torso-muscle-pectoral-incr': 0.35,
    'torso-vshape-incr': 0.35,
    'stomach-tone-incr': 1.0,
    'pelvis-tone-incr': 0.5,
    'buttocks-volume-incr': 0.15,
    **{f'{s}-{p}-muscle-incr': w for s in 'lr' for p, w in
       (('lowerarm', .6), ('upperarm', .6), ('lowerleg', .5), ('upperleg', .4), ('upperarm-shoulder', .5))},
}
ARM_DOWN = np.radians(27)
ELBOW_BACK = np.radians(27)  # исходная поза держит предплечья впереди корпуса

PARTS = {
    'arm': ['upperarm01.L', 'upperarm01.R'], 'fore': ['lowerarm01.L', 'lowerarm01.R'],
    'hand': ['wrist.L', 'wrist.R'], 'leg': ['upperleg01.L', 'upperleg01.R'],
    'neck': ['neck01', 'neck02', 'neck03'], 'head': ['head'],
}


def load(src):
    verts, faces, group = [], [], ''
    with open(os.path.join(src, 'base.obj')) as fh:
        for line in fh:
            if line.startswith('v '):
                verts.append([float(x) for x in line.split()[1:4]])
            elif line.startswith('g '):
                group = line.split()[1]
            elif line.startswith('f ') and group == 'body':
                faces.append([int(t.split('/')[0]) - 1 for t in line.split()[1:]])
    v = np.array(verts)
    for name, w in TARGETS.items():
        with open(os.path.join(src, name + '.target')) as fh:
            for line in fh:
                p = line.split()
                if len(p) == 4 and not line.startswith('#'):
                    v[int(p[0])] += w * np.array([float(x) for x in p[1:]])
    v, parts = pose(v, src)
    used = np.unique(np.concatenate([np.array(f) for f in faces]))
    remap = np.full(len(v), -1)
    remap[used] = np.arange(len(used))
    v = v[used] * 0.1  # дециметры -> метры
    v[:, 1] -= v[:, 1].min()
    return v, [[int(remap[i]) for i in f] for f in faces], {k: w[used] for k, w in parts.items()}


def pose(v, src):
    """Линейный скиннинг: плечо опускается вокруг оси Z, ключица — на четверть угла."""
    skel = json.load(open(os.path.join(src, 'default.mhskel')))
    weights = json.load(open(os.path.join(src, 'default_weights.mhw')))['weights']
    bones = skel['bones']

    def joint(b):
        return v[skel['joints'][bones[b]['head']]].mean(0)

    def chain(root):
        out = {root}
        grew = True
        while grew:
            grew = False
            for b, d in bones.items():
                if d['parent'] in out and b not in out:
                    out.add(b)
                    grew = True
        return out

    out = v.copy()
    for side, sign in (('L', -1), ('R', 1)):
        for root, ang in ((f'upperarm01.{side}', ARM_DOWN * .55), (f'shoulder01.{side}', ARM_DOWN * .45)):
            c = out[skel['joints'][bones[root]['head']]].mean(0)
            w = np.zeros(len(v))
            for b in chain(root):
                for i, x in weights.get(b, []):
                    w[i] += x
            w = np.clip(w, 0, 1)
            a = sign * ang * w
            d = out - c
            ca, sa = np.cos(a), np.sin(a)
            x = d[:, 0] * ca - d[:, 1] * sa
            y = d[:, 0] * sa + d[:, 1] * ca
            out = np.stack([c[0] + x, c[1] + y, out[:, 2]], 1)
        root = f'lowerarm01.{side}'
        c = out[skel['joints'][bones[root]['head']]].mean(0)
        w = np.zeros(len(v))
        for b in chain(root):
            for i, x in weights.get(b, []):
                w[i] += x
        a = ELBOW_BACK * np.clip(w, 0, 1)
        d = out - c
        ca, sa = np.cos(a), np.sin(a)
        out = np.stack([out[:, 0], c[1] + d[:, 1] * ca - d[:, 2] * sa, c[2] + d[:, 1] * sa + d[:, 2] * ca], 1)
    parts = {}
    for name, roots in PARTS.items():
        w = np.zeros(len(v))
        for r in roots:
            for b in (chain(r) if name != 'neck' else {r}):
                for i, x in weights.get(b, []):
                    w[i] += x
        parts[name] = np.clip(w, 0, 1)
    return out, parts
