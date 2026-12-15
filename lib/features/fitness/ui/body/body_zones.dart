import 'dart:math' as math;

enum BodySide {
  front('Спереди', 0),
  back('Сзади', math.pi),
  left('Слева', -math.pi / 2),
  right('Справа', math.pi / 2);

  const BodySide(this.label, this.yaw);
  final String label;

  /// Поворот модели вокруг вертикали. left/right — стороны тела, а не экрана.
  final double yaw;

  static BodySide nearest(double yaw) {
    double distance(BodySide s) => (1 - math.cos(yaw - s.yaw));
    return values.reduce((a, b) => distance(a) <= distance(b) ? a : b);
  }
}

/// Зона модели. [key] совпадает с ключом MeasureField.
class BodyZone {
  const BodyZone(this.key, this.side, this.hint);
  final String key;

  /// Ракурс, с которого зона видна лучше всего.
  final BodySide side;

  /// Где проходит лента.
  final String hint;

  /// Порядок совпадает с ZONES в tool/body_model/build.py.
  static const all = <BodyZone>[
    BodyZone('neck', BodySide.front, 'Под кадыком, лента слегка наклонена вперёд'),
    BodyZone('shoulders', BodySide.front, 'По самой широкой части дельт, руки опущены'),
    BodyZone('chest', BodySide.front, 'По линии сосков, на спокойном выдохе'),
    BodyZone('armLeft', BodySide.front, 'По пику бицепса, рука напряжена'),
    BodyZone('armRight', BodySide.front, 'По пику бицепса, рука напряжена'),
    BodyZone('forearmLeft', BodySide.front, 'Самая широкая часть под локтем'),
    BodyZone('forearmRight', BodySide.front, 'Самая широкая часть под локтем'),
    BodyZone('waist', BodySide.front, 'Самое узкое место между рёбрами и тазом'),
    BodyZone('belly', BodySide.front, 'На уровне пупка, не втягивая живот'),
    BodyZone('lowerBelly', BodySide.front, 'На 5 см ниже пупка'),
    BodyZone('hips', BodySide.front, 'По тазовым костям, стопы вместе'),
    BodyZone('legLeft', BodySide.front, 'Середина бедра, вес на обеих ногах'),
    BodyZone('legRight', BodySide.front, 'Середина бедра, вес на обеих ногах'),
    BodyZone('calfLeft', BodySide.back, 'Самая широкая часть голени'),
    BodyZone('calfRight', BodySide.back, 'Самая широкая часть голени'),
    BodyZone('back', BodySide.back, 'Обхват под нижним краем лопаток'),
    BodyZone('backWidth', BodySide.back, 'По спине от подмышки до подмышки'),
    BodyZone('triceps', BodySide.back, 'Середина плеча, рука расслаблена'),
    BodyZone('glutes', BodySide.back, 'По самой выступающей точке ягодиц'),
    BodyZone('hamstring', BodySide.back, 'Верх бедра, сразу под ягодичной складкой'),
  ];

  static final _index = {for (var i = 0; i < all.length; i++) all[i].key: i};

  /// Индекс зоны или -1, если показатель не связан с моделью (вес).
  static int indexOf(String? key) => _index[key] ?? -1;
}
