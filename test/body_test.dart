import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/errors/domain_exception.dart';
import 'package:mylife/data/database/app_database.dart';
import 'package:mylife/features/fitness/data/fitness_repository.dart';
import 'package:mylife/features/fitness/domain/fitness_calc.dart';
import 'package:mylife/features/fitness/ui/body/body_model.dart';
import 'package:mylife/features/fitness/ui/body/body_zones.dart';

import 'helpers.dart';

void main() {
  group('3D-модель', () {
    final model = BodyModel.parse(ByteData.sublistView(File('assets/body/body.bin').readAsBytesSync()));

    test('зоны, ленты и маркеры соответствуют показателям', () {
      expect(model.zoneWeights, hasLength(BodyZone.all.length));
      final fields = MeasureField.all.map((f) => f.key).toSet();
      for (var i = 0; i < BodyZone.all.length; i++) {
        final key = BodyZone.all[i].key;
        expect(fields, contains(key));
        expect(model.tapes.any((t) => t.zone == i), isTrue, reason: 'лента $key');
        expect(model.markers.any((m) => m.zone == i), isTrue, reason: 'маркер $key');
      }
      expect(fields.difference(BodyZone.all.map((z) => z.key).toSet()), {'weight'});
    });

    test('каждая зона выбирается касанием со своего ракурса', () {
      final r = BodyRenderer(model);
      for (var i = 0; i < BodyZone.all.length; i++) {
        final zone = BodyZone.all[i];
        r.layout(const Size(390, 460), zone.side.yaw, accent: const Color(0xFF00FF00));
        final own = r.markers.where((m) => m.zone == i).toList();
        expect(own, isNotEmpty, reason: '${zone.key} не видна');
        for (final m in own) {
          expect(r.hitTest(m.at), i, reason: zone.key);
        }
      }
      expect(r.hitTest(const Offset(5, 5)), -1);
    });

    test('левая рука — справа на экране при виде спереди', () {
      final r = BodyRenderer(model)..layout(const Size(390, 460), 0, accent: const Color(0xFF00FF00));
      double x(String k) => r.markers.firstWhere((m) => m.zone == BodyZone.indexOf(k)).at.dx;
      expect(x('armLeft'), greaterThan(x('armRight')));
    });

    test('ракурсы', () {
      expect(BodySide.nearest(.2), BodySide.front);
      expect(BodySide.nearest(-3.1), BodySide.back);
      expect(BodySide.nearest(4.7), BodySide.left);
    });
  });

  group('Замер зоны', () {
    late AppDatabase db;
    late FitnessRepository repo;
    setUp(() {
      db = newTestDb();
      repo = FitnessRepository(db);
    });
    tearDown(() => db.close());

    test('каждая зона сохраняется и читается', () async {
      for (final (i, z) in BodyZone.all.indexed) {
        await repo.saveField(z.key, 500 + i, DateTime(2026, 5, 1));
      }
      final m = (await repo.loadSnapshot()).measurements.single; // один день — одна запись
      for (final (i, z) in BodyZone.all.indexed) {
        expect(MeasureField.byKey(z.key).read(m), 500 + i, reason: z.key);
      }
    });

    test('дополняет замер дня, не стирая остальное; другой день — новая запись', () async {
      await repo.saveMeasurement(BodyMeasurementsCompanion(
          date: Value(DateTime(2026, 5, 1, 18, 30)), weight: const Value(80000), chest: const Value(990)));
      await repo.saveField('chest', 980, DateTime(2026, 5, 1));
      await repo.saveField('chest', 970, DateTime(2026, 5, 2));
      final list = (await repo.loadSnapshot()).measurements;
      expect(list, hasLength(2));
      expect(list.last.weight, 80000);
      expect(MeasurementCalc.entries(list, MeasureField.byKey('chest')).map((e) => e.$2), [970, 980]);
    });

    test('неверные значения отклоняются', () {
      expect(() => repo.saveField('chest', 0, DateTime(2026)), throwsA(isA<DomainException>()));
      expect(() => repo.saveField('wing', 100, DateTime(2026)), throwsA(isA<DomainException>()));
    });
  });

  test('обновление базы v2 → v3 сохраняет старые замеры', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = Directory.systemTemp.createTempSync('mylife_v2');
    final file = File('${dir.path}/db.sqlite');
    const added = [
      'neck', 'lower_belly', 'forearm_left', 'forearm_right', 'calf_left', 'calf_right', //
      'back', 'back_width', 'triceps', 'glutes', 'hamstring',
    ];
    final old = AppDatabase(NativeDatabase(file));
    for (final c in added) {
      await old.customStatement('ALTER TABLE body_measurements DROP COLUMN $c');
    }
    await old.customStatement('INSERT INTO body_measurements (date, chest, forearm, calves) VALUES (1767225600, 1000, 300, 380)');
    await old.customStatement('PRAGMA user_version = 2');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    final repo = FitnessRepository(db);
    final m = (await repo.loadSnapshot()).measurements.single;
    int? read(String k) => MeasureField.byKey(k).read(m);
    expect(read('chest'), 1000);
    expect([read('forearmLeft'), read('forearmRight')], [300, 300]);
    expect([read('calfLeft'), read('calfRight')], [380, 380]);
    expect(read('neck'), isNull);
    await repo.saveField('neck', 390, m.date);
    expect((await repo.loadSnapshot()).measurements.single.neck, 390);
    await db.close();
    dir.deleteSync(recursive: true);
  });
}
