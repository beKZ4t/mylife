import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import 'body_model.dart';
import 'body_zones.dart';

/// Модель и карта света загружаются один раз за запуск приложения.
Future<(BodyModel, ui.Image)>? _assets;
Future<(BodyModel, ui.Image)> loadBodyAssets() => _assets ??= () async {
      try {
        final data = await rootBundle.load('assets/body/body.bin');
        return (BodyModel.parse(data), await BodyRenderer.buildMatcap());
      } catch (_) {
        _assets = null; // следующая попытка загрузит заново
        rethrow;
      }
    }();

/// Интерактивная 3D-модель тела: вращение пальцем, ракурсы, выбор зоны.
class BodyView extends StatefulWidget {
  const BodyView({
    super.key,
    required this.selected,
    required this.onSelect,
    this.measured = const {},
    required this.height,
  });

  /// Ключ выбранной зоны или null.
  final String? selected;

  /// Касание зоны; null — касание мимо тела.
  final ValueChanged<String?> onSelect;

  /// Ключи зон, по которым уже есть замеры (маркер залит).
  final Set<String> measured;
  final double height;

  @override
  State<BodyView> createState() => BodyViewState();
}

class BodyViewState extends State<BodyView> with TickerProviderStateMixin {
  // Сцена всегда тёмная: модель и свет рассчитаны на тёмный фон.
  static const _dark = AppPalette.dark;

  BodyRenderer? _renderer;
  ui.Image? _matcap;
  Object? _error;

  late final _yaw = AnimationController.unbounded(vsync: this);
  late final _glow = AnimationController(vsync: this, duration: AppDurations.normal, value: 1);
  int _fading = -1;

  /// Зона, выбранная касанием самой модели: поворачивать к ней не нужно.
  String? _tapped;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final (model, matcap) = await loadBodyAssets();
      if (mounted) {
        setState(() {
          _error = null;
          _renderer = BodyRenderer(model);
          _matcap = matcap;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void didUpdateWidget(BodyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;
    _fading = BodyZone.indexOf(oldWidget.selected);
    _glow.forward(from: 0);
    final i = BodyZone.indexOf(widget.selected);
    if (i >= 0 && widget.selected != _tapped) _turnTo(BodyZone.all[i].side);
    _tapped = null;
  }

  @override
  void dispose() {
    _yaw.dispose();
    _glow.dispose();
    super.dispose();
  }

  /// Поворот к ракурсу по кратчайшей дуге.
  void _turnTo(BodySide side) {
    const full = 2 * math.pi;
    final delta = (side.yaw - _yaw.value + math.pi) % full - math.pi;
    if (delta.abs() < .01) return;
    final target = _yaw.value + delta;
    if (MediaQuery.disableAnimationsOf(context)) {
      _yaw.value = target;
    } else {
      _yaw.animateTo(target, duration: const Duration(milliseconds: 620), curve: Curves.easeInOutCubic);
    }
  }

  // Полоборота на ширину ~300 пт: поверхность идёт почти вровень с пальцем.
  static const _perPoint = math.pi / 300;

  void _tap(Offset p) {
    final zone = _renderer?.hitTest(p) ?? -1;
    if (zone < 0) {
      if (widget.selected != null) widget.onSelect(null);
      return;
    }
    HapticFeedback.selectionClick();
    _tapped = BodyZone.all[zone].key;
    widget.onSelect(_tapped);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: const RadialGradient(
          center: Alignment(0, -.25),
          radius: .95,
          colors: [Color(0xFF1B1F22), Color(0xFF0A0B0C)],
        ),
      ),
      child: Column(children: [
        SizedBox(height: widget.height, width: double.infinity, child: _stage()),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: AnimatedBuilder(animation: _yaw, builder: (_, _) => _sides()),
        ),
      ]),
    );
  }

  Widget _stage() {
    final renderer = _renderer;
    if (_error != null) {
      return Center(
        child: TextButton(onPressed: _load, child: const Text('Модель не загрузилась. Повторить')),
      );
    }
    if (renderer == null) return const SizedBox.shrink();
    return Semantics(
      label: '3D-модель тела. Все показатели также доступны в форме замера, кнопка «плюс» вверху.',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _tap(d.localPosition),
        // Только горизонтальный жест: вертикальный прокручивает страницу.
        onHorizontalDragStart: (_) => _yaw.stop(),
        onHorizontalDragUpdate: (d) => _yaw.value += d.delta.dx * _perPoint,
        onHorizontalDragEnd: (d) {
          final v = d.velocity.pixelsPerSecond.dx * _perPoint;
          if (v.abs() > .3) {
            _yaw.animateWith(FrictionSimulation(.04, _yaw.value, v.clamp(-14.0, 14.0),
                tolerance: const Tolerance(velocity: .02, distance: .001)));
          }
        },
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _BodyPainter(
              renderer: renderer,
              matcap: _matcap!,
              yaw: _yaw,
              glow: _glow,
              selected: BodyZone.indexOf(widget.selected),
              fading: _fading,
              measured: widget.measured,
              accent: _dark.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sides() {
    final active = BodySide.nearest(_yaw.value);
    return Row(children: [
      for (final s in BodySide.values)
        Expanded(
          child: Semantics(
            button: true,
            selected: s == active,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _turnTo(s),
              child: Container(
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: s == active ? _dark.text.withValues(alpha: .1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(s.label,
                    maxLines: 1,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: s == active ? _dark.text : _dark.textSecondary)),
              ),
            ),
          ),
        ),
    ]);
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter({
    required this.renderer,
    required this.matcap,
    required this.yaw,
    required this.glow,
    required this.selected,
    required this.fading,
    required this.measured,
    required this.accent,
  }) : super(repaint: Listenable.merge([yaw, glow]));

  final BodyRenderer renderer;
  final ui.Image matcap;
  final Animation<double> yaw, glow;
  final int selected, fading;
  final Set<String> measured;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    // Тень под стопами, чтобы фигура стояла, а не висела.
    final floor = Rect.fromCenter(
        center: Offset(size.width / 2, size.height * .957), width: size.height * .5, height: size.height * .05);
    canvas.drawOval(
        floor,
        Paint()
          ..shader = ui.Gradient.radial(floor.center, floor.width / 2, const [Color(0x2EFFFFFF), Color(0x00FFFFFF)],
              null, TileMode.clamp, Float64List.fromList([1, 0, 0, 0, 0, .1, 0, 0, 0, 0, 1, 0, 0, floor.center.dy * .9, 0, 1])));

    renderer.layout(size, yaw.value,
        selected: selected, fading: fading, highlight: Curves.easeOut.transform(glow.value), accent: accent);
    renderer.paint(canvas, matcap);

    final fill = Paint();
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final m in renderer.markers) {
      if (m.zone == selected) continue;
      final a = m.opacity * (selected >= 0 ? .55 : 1);
      canvas.drawCircle(m.at, 5.4, fill..color = Color.fromRGBO(0, 0, 0, .38 * a));
      if (measured.contains(BodyZone.all[m.zone].key)) {
        canvas.drawCircle(m.at, 3.4, fill..color = Color.fromRGBO(255, 255, 255, .95 * a));
      } else {
        canvas.drawCircle(m.at, 3, ring..color = Color.fromRGBO(255, 255, 255, .85 * a));
      }
    }
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.selected != selected ||
      old.fading != fading ||
      !setEquals(old.measured, measured) ||
      old.renderer != renderer;
}
