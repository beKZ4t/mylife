import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// Точка на поверхности, отмечающая место замера.
class BodyMarker {
  const BodyMarker(this.zone, this.x, this.y, this.z, this.nx, this.ny, this.nz);
  final int zone;
  final double x, y, z, nx, ny, nz;
}

/// Мерная лента зоны: отдельный кусок сетки, рисуется только при выборе.
class BodyTape {
  const BodyTape(this.zone, this.positions, this.normals, this.triangles);
  final int zone;
  final Float32List positions;
  final Float32List normals;
  final Uint16List triangles;
}

/// Сетка тела из assets/body/body.bin (собирается tool/body_model/build.py).
/// Координаты в метрах, Y вверх от середины роста, +Z вперёд, +X — левая сторона тела.
class BodyModel {
  BodyModel._(this.positions, this.normals, this.shade, this.triangles, this.zoneWeights, this.tapes, this.markers);

  final Float32List positions;
  final Float32List normals;

  /// Запечённое затенение 0..255.
  final Uint8List shade;
  final Uint16List triangles;

  /// zoneWeights[зона][вершина], 0..255: мягкие края подсветки и выбор касанием.
  final List<Uint8List> zoneWeights;
  final List<BodyTape> tapes;
  final List<BodyMarker> markers;

  int get vertexCount => shade.length;

  static const _unit = 1 / 15000;

  factory BodyModel.parse(ByteData d) {
    var o = 0;
    int u16() {
      final v = d.getUint16(o, Endian.little);
      o += 2;
      return v;
    }

    if (d.getUint32(0) != 0x424F4459) throw const FormatException('body.bin: неверная сигнатура');
    o = 4;
    if (u16() != 1) throw const FormatException('body.bin: неизвестная версия');
    final nv = u16();
    final nt = d.getUint32(o, Endian.little);
    o += 4;
    final nTapes = u16(), nMarks = u16(), nZones = u16();
    o += 2;

    (Float32List, Float32List, Uint8List) vertices(int n) {
      final p = Float32List(n * 3), q = Float32List(n * 3), s = Uint8List(n);
      for (var i = 0; i < n; i++, o += 10) {
        for (var k = 0; k < 3; k++) {
          p[i * 3 + k] = d.getInt16(o + k * 2, Endian.little) * _unit;
          q[i * 3 + k] = d.getInt8(o + 6 + k) / 127;
        }
        s[i] = d.getUint8(o + 9);
      }
      return (p, q, s);
    }

    Uint16List indices(int n) {
      final r = Uint16List(n);
      for (var i = 0; i < n; i++) {
        r[i] = u16();
      }
      return r;
    }

    final (pos, nor, shade) = vertices(nv);
    final tris = indices(nt * 3);
    final weights = <Uint8List>[];
    for (var z = 0; z < nZones; z++) {
      final w = Uint8List(nv);
      final n = u16();
      for (var i = 0; i < n; i++) {
        w[d.getUint16(o + i * 2, Endian.little)] = d.getUint8(o + n * 2 + i);
      }
      o += n * 3;
      weights.add(w);
    }
    final tapes = <BodyTape>[];
    for (var r = 0; r < nTapes; r++) {
      final zone = u16(), n = u16(), t = u16();
      final (p, q, _) = vertices(n);
      tapes.add(BodyTape(zone, p, q, indices(t * 3)));
    }
    final marks = <BodyMarker>[];
    for (var m = 0; m < nMarks; m++) {
      final zone = u16();
      final (p, q, _) = vertices(1);
      marks.add(BodyMarker(zone, p[0], p[1], p[2], q[0], q[1], q[2]));
    }
    return BodyModel._(pos, nor, shade, tris, weights, tapes, marks);
  }
}

/// Маркер в координатах экрана; [opacity] = 0, если точка отвёрнута или закрыта.
typedef ScreenMarker = ({int zone, Offset at, double opacity});

/// Программный 3D-конвейер: поворот, перспектива, отсечение задних граней и
/// сортировка по глубине в Dart; растеризация — [Canvas.drawVertices].
/// Одинаково работает в Impeller (iOS) и в браузере, без нативных модулей.
class BodyRenderer {
  BodyRenderer(this.model)
      : _maxV = model.vertexCount + _tapeV(model),
        _maxT = model.triangles.length ~/ 3 + _tapeT(model) {
    _screen = Float32List(_maxV * 2);
    _uv = Float32List(_maxV * 2);
    _depth = Float32List(_maxV);
    _colors = Int32List(_maxV);
    _tris = Uint16List(_maxT * 3)..setAll(0, model.triangles);
    _visible = Int32List(_maxT);
    _bin = Uint16List(_maxT);
    _sorted = Int32List(_maxT);
    _indices = Uint16List(_maxT * 3);
  }

  final BodyModel model;
  final int _maxV, _maxT;

  static int _tapeV(BodyModel m) => m.tapes.fold(0, (a, t) => a + t.positions.length ~/ 3);
  static int _tapeT(BodyModel m) => m.tapes.fold(0, (a, t) => a + t.triangles.length ~/ 3);

  static const matcapSize = 256;
  static const _brightU = matcapSize * .34, _brightV = matcapSize * .26;
  static const _camera = 5.2; // метры до камеры
  static const _bins = 4096;
  static const _near = .65; // половина глубины сцены, метры

  late final Float32List _screen, _uv, _depth;
  late final Int32List _colors, _visible, _sorted;
  late final Uint16List _tris, _bin, _indices;
  final _count = Int32List(_bins + 1);
  int _visibleCount = 0;
  int _vertexCount = 0;

  /// Видимые маркеры последнего кадра.
  List<ScreenMarker> markers = const [];

  /// Пересчитывает кадр. [highlight] 0..1 — проявление выбранной зоны,
  /// [fading] — зона, с которой выделение уходит.
  void layout(Size size, double yaw, {int selected = -1, int fading = -1, double highlight = 1, required Color accent}) {
    final c = math.cos(yaw), s = math.sin(yaw);
    final scale = size.height / 1.90 * _camera;
    final cx = size.width / 2, cy = size.height / 2;

    void transform(Float32List p, Float32List n, int from) {
      final count = p.length ~/ 3;
      for (var i = 0, j = 0, k = from; i < count; i++, j += 3, k++) {
        final x = p[j] * c + p[j + 2] * s;
        final z = p[j + 2] * c - p[j] * s;
        final f = scale / (_camera - z);
        _screen[k * 2] = cx + x * f;
        _screen[k * 2 + 1] = cy - p[j + 1] * f;
        _depth[k] = z;
        _uv[k * 2] = (n[j] * c + n[j + 2] * s) * (matcapSize / 2 - 2) + matcapSize / 2;
        _uv[k * 2 + 1] = -n[j + 1] * (matcapSize / 2 - 2) + matcapSize / 2;
      }
    }

    transform(model.positions, model.normals, 0);
    _paintColors(selected, fading, highlight, accent);
    if (selected >= 0) {
      // Выбранная зона светится: её точки сдвигаются к яркой части света.
      final w = model.zoneWeights[selected];
      for (var i = 0; i < w.length; i++) {
        if (w[i] == 0) continue;
        final k = w[i] / 255 * highlight * .45;
        _uv[i * 2] += (_brightU - _uv[i * 2]) * k;
        _uv[i * 2 + 1] += (_brightV - _uv[i * 2 + 1]) * k;
      }
    }

    var nv = model.vertexCount, nt = model.triangles.length ~/ 3;
    if (selected >= 0) {
      final tape = _argb(Color.lerp(const Color(0xFF30363A), const Color(0xFFFFFFFF), highlight)!);
      for (final t in model.tapes) {
        if (t.zone != selected) continue;
        transform(t.positions, t.normals, nv);
        final n = t.positions.length ~/ 3;
        // Лента без затенения: точка матовой карты с самым ярким светом.
        for (var i = nv; i < nv + n; i++) {
          _uv[i * 2] = _brightU;
          _uv[i * 2 + 1] = _brightV;
        }
        _colors.fillRange(nv, nv + n, tape);
        for (var i = 0; i < t.triangles.length; i++) {
          _tris[nt * 3 + i] = t.triangles[i] + nv;
        }
        nv += n;
        nt += t.triangles.length ~/ 3;
      }
    }
    _vertexCount = nv;

    // Отсечение невидимых граней и сортировка подсчётом: дальние — первыми.
    final bodyT = model.triangles.length ~/ 3;
    _count.fillRange(0, _count.length, 0);
    var m = 0;
    for (var t = 0, j = 0; t < nt; t++, j += 3) {
      final a = _tris[j], b = _tris[j + 1], d = _tris[j + 2];
      final ax = _screen[a * 2], ay = _screen[a * 2 + 1];
      final area = (_screen[b * 2] - ax) * (_screen[d * 2 + 1] - ay) - (_screen[b * 2 + 1] - ay) * (_screen[d * 2] - ax);
      if (area >= 0) continue; // ось Y экрана направлена вниз
      // Лента лежит на коже: небольшой сдвиг к камере убирает мерцание.
      final z = (_depth[a] + _depth[b] + _depth[d]) / 3 + (t >= bodyT ? .012 : 0);
      final q = ((z + _near) * (_bins / (2 * _near))).toInt().clamp(0, _bins - 1);
      _visible[m] = t;
      _bin[m++] = q;
      _count[q + 1]++;
    }
    for (var i = 0; i < _bins; i++) {
      _count[i + 1] += _count[i];
    }
    for (var i = 0; i < m; i++) {
      _sorted[_count[_bin[i]]++] = _visible[i];
    }
    for (var i = 0, k = 0; i < m; i++) {
      final j = _sorted[i] * 3;
      _indices[k++] = _tris[j];
      _indices[k++] = _tris[j + 1];
      _indices[k++] = _tris[j + 2];
    }
    _visibleCount = m;
    _layoutMarkers(c, s, scale, cx, cy);
  }

  static int _argb(Color c) => c.toARGB32().toSigned(32);

  (int, int, double, Color)? _colorKey;
  void _paintColors(int selected, int fading, double t, Color accent) {
    final key = (selected, fading, t, accent);
    if (key == _colorKey) return;
    _colorKey = key;
    final on = selected >= 0 ? model.zoneWeights[selected] : null;
    final off = fading >= 0 && fading != selected ? model.zoneWeights[fading] : null;
    // Остальное тело слегка приглушается, чтобы зона читалась сразу.
    final dim = 1 - .26 * ((on != null ? t : 0) + (off != null ? 1 - t : 0)).clamp(0, 1);
    final r = accent.r, g = accent.g, b = accent.b;
    for (var i = 0; i < model.vertexCount; i++) {
      final sh = model.shade[i] / 255;
      final w = ((on == null ? 0 : on[i] / 255 * t) + (off == null ? 0 : off[i] / 255 * (1 - t))).clamp(0.0, 1.0);
      final base = sh * dim * (1 - w) * 255, lit = math.sqrt(sh) * w * 255;
      _colors[i] = (0xFF000000 |
              (base + lit * r).toInt().clamp(0, 255) << 16 |
              (base + lit * g).toInt().clamp(0, 255) << 8 |
              (base + lit * b).toInt().clamp(0, 255))
          .toSigned(32);
    }
  }

  void _layoutMarkers(double c, double s, double scale, double cx, double cy) {
    final out = <ScreenMarker>[];
    final deep = <double>[];
    for (final m in model.markers) {
      final facing = m.nz * c - m.nx * s;
      if (facing < .12) continue;
      final x = m.x * c + m.z * s, z = m.z * c - m.x * s;
      final f = scale / (_camera - z);
      out.add((zone: m.zone, at: Offset(cx + x * f, cy - m.y * f), opacity: ((facing - .12) / .3).clamp(0, 1)));
      deep.add(z);
    }
    final hidden = List.filled(out.length, false);
    for (var i = 0; i < _visibleCount; i++) {
      final j = _sorted[i] * 3;
      final a = _tris[j], b = _tris[j + 1], d = _tris[j + 2];
      final z = (_depth[a] + _depth[b] + _depth[d]) / 3;
      for (var k = 0; k < out.length; k++) {
        if (!hidden[k] && z > deep[k] + .03 && _bary(a, b, d, out[k].at.dx, out[k].at.dy) != null) hidden[k] = true;
      }
    }
    markers = [for (var k = 0; k < out.length; k++) if (!hidden[k]) out[k]];
  }

  (double, double, double)? _bary(int a, int b, int d, double x, double y) {
    final ax = _screen[a * 2], ay = _screen[a * 2 + 1];
    final bx = _screen[b * 2], by = _screen[b * 2 + 1];
    final dx = _screen[d * 2], dy = _screen[d * 2 + 1];
    if ((x < ax && x < bx && x < dx) || (x > ax && x > bx && x > dx)) return null;
    if ((y < ay && y < by && y < dy) || (y > ay && y > by && y > dy)) return null;
    final den = (by - dy) * (ax - dx) + (dx - bx) * (ay - dy);
    if (den == 0) return null;
    final u = ((by - dy) * (x - dx) + (dx - bx) * (y - dy)) / den;
    final v = ((dy - ay) * (x - dx) + (ax - dx) * (y - dy)) / den;
    final w = 1 - u - v;
    return u < 0 || v < 0 || w < 0 ? null : (u, v, w);
  }

  /// Зона под точкой последнего кадра: сначала поверхность, затем ближайший
  /// видимый маркер в радиусе [slop] (руки и голени тоньше пальца).
  int hitTest(Offset p, {double slop = 26}) {
    for (var i = _visibleCount - 1; i >= 0; i--) {
      final t = _sorted[i], j = t * 3;
      if (t * 3 >= model.triangles.length) continue; // лента
      final a = _tris[j], b = _tris[j + 1], d = _tris[j + 2];
      final bc = _bary(a, b, d, p.dx, p.dy);
      if (bc == null) continue;
      var best = -1;
      var weight = 60.0;
      for (var z = 0; z < model.zoneWeights.length; z++) {
        final w = model.zoneWeights[z];
        final x = w[a] * bc.$1 + w[b] * bc.$2 + w[d] * bc.$3;
        if (x > weight) {
          weight = x;
          best = z;
        }
      }
      if (best >= 0) return best;
      break;
    }
    var best = -1;
    var dist = slop;
    for (final m in markers) {
      final r = (m.at - p).distance;
      if (r < dist) {
        dist = r;
        best = m.zone;
      }
    }
    return best;
  }

  void paint(Canvas canvas, Image matcap) {
    final vertices = Vertices.raw(
      VertexMode.triangles,
      Float32List.sublistView(_screen, 0, _vertexCount * 2),
      textureCoordinates: Float32List.sublistView(_uv, 0, _vertexCount * 2),
      colors: Int32List.sublistView(_colors, 0, _vertexCount),
      indices: Uint16List.sublistView(_indices, 0, _visibleCount * 3),
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()
        ..shader = ImageShader(matcap, TileMode.clamp, TileMode.clamp, _identity, filterQuality: FilterQuality.low),
    );
    vertices.dispose();
  }

  static final _identity = Float64List.fromList([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);

  /// Студийный свет, запечённый по направлению нормали: мягкий ключ сверху
  /// слева, слабое заполнение и холодный контровой по краям.
  static Future<Image> buildMatcap() {
    const n = matcapSize;
    final px = Uint8List(n * n * 4);
    double dot(double x, double y, double z, double lx, double ly, double lz) {
      final l = math.sqrt(lx * lx + ly * ly + lz * lz);
      return math.max(0, (x * lx + y * ly + z * lz) / l);
    }

    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        var x = (i + .5 - n / 2) / (n / 2 - 2), y = -(j + .5 - n / 2) / (n / 2 - 2);
        final r = math.sqrt(x * x + y * y);
        if (r > 1) {
          x /= r;
          y /= r;
        }
        final z = math.sqrt(math.max(0, 1 - x * x - y * y));
        final key = math.pow(dot(x, y, z, -.55, .75, .62), 1.55) * .74;
        final fill = dot(x, y, z, .8, .1, .6) * .07;
        final spec = math.pow(dot(x, y, z, -.38, .55, .95), 22) * .17;
        final edge = math.pow(1 - z, 2.6) * (1 - math.pow(1 - z, 9));
        final rim = edge * (.22 + .75 * math.max(0, x) + .25 * math.max(0, y));
        final warm = .022 + key + spec + fill;
        final o = (j * n + i) * 4;
        int b(double v) => (math.pow(v.clamp(0, 1), 1 / 1.25) * 255).round();
        px[o] = b(warm * .97 + rim * .80);
        px[o + 1] = b(warm * .985 + rim * .95);
        px[o + 2] = b(warm + rim * 1.05);
        px[o + 3] = 255;
      }
    }
    return ImmutableBuffer.fromUint8List(px).then((buffer) async {
      final codec = await ImageDescriptor.raw(buffer, width: n, height: n, pixelFormat: PixelFormat.rgba8888).instantiateCodec();
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      buffer.dispose();
      return image;
    });
  }
}
