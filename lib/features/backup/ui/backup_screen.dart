import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/errors/domain_exception.dart';
import '../../../core/storage/local_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/forms.dart';
import '../../../core/widgets/page.dart';
import '../../../data/database/db_provider.dart';
import '../data/backup_service.dart';

final backupServiceProvider = Provider((ref) => BackupService(ref.watch(databaseProvider)));

/// Список локальных копий (в т.ч. автоматических перед восстановлением).
final localBackupsProvider = FutureProvider.autoDispose<List<BackupEntry>>(
    (ref) => ref.watch(backupServiceProvider).store.list());

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});
  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final local = ref.watch(localBackupsProvider).value ?? const [];
    return PageScaffold(
      title: 'Резервное копирование',
      children: [
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Экспорт', style: t.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Все данные сохраняются в один JSON-файл. Отправьте его в «Файлы», iCloud Drive или себе в мессенджер.',
              style: t.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: _busy ? null : _export,
              icon: const Icon(CupertinoIcons.square_arrow_up),
              label: const Text('Экспортировать данные'),
            ),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Импорт', style: t.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Файл проверяется (формат, версия, структура). Перед заменой текущие данные автоматически '
              'сохраняются в локальную копию, а восстановление идёт одной транзакцией — при ошибке ничего не меняется.',
              style: t.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _busy ? null : _pickAndRestore,
              icon: const Icon(CupertinoIcons.square_arrow_down),
              label: const Text('Восстановить из файла'),
            ),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Фотографии прогресса не входят в JSON (только записи о них) — их файлы остаются на устройстве.',
          style: t.bodySmall?.copyWith(color: pal.warning),
        ),
        if (local.isNotEmpty) ...[
          const SectionHeader('Копии на устройстве'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
            child: Column(children: [
              for (final f in local.take(15))
                ListRow(
                  title: f.name,
                  subtitle:
                      '${Dates.numeric(f.modified)} ${Dates.time(f.modified)} · ${(f.size / 1024).toStringAsFixed(0)} КБ',
                  onTap: () => _localActions(f),
                ),
            ]),
          ),
        ],
        if (_busy) const Padding(padding: EdgeInsets.all(24), child: Center(child: CupertinoActivityIndicator())),
      ],
    );
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final entry = await ref.read(backupServiceProvider).exportLocal();
      ref.invalidate(localBackupsProvider);
      await _share(entry);
    } catch (e) {
      if (mounted) showSnack(context, 'Не удалось экспортировать: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share(BackupEntry entry) async {
    final file = await ref.read(backupServiceProvider).store.toXFile(entry);
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      files: [file],
      fileNameOverrides: [entry.name],
      downloadFallbackEnabled: true,
      subject: 'MyLife backup',
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  Future<void> _pickAndRestore() async {
    final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['json']);
    if (files.isEmpty) return;
    final file = files.first;
    await _restore(() async => utf8.decode(await file.readAsBytes()));
  }

  Future<void> _restore(Future<String> Function() readJson) async {
    final service = ref.read(backupServiceProvider);
    final String json;
    final BackupInfo info;
    try {
      json = await readJson();
      info = service.validate(json);
    } on DomainException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
      return;
    } catch (e) {
      if (mounted) showSnack(context, 'Не удалось прочитать файл: $e', error: true);
      return;
    }
    if (!mounted) return;
    final ok = await confirmDelete(
      context,
      title: 'Восстановить данные?',
      message: 'Копия от ${info.exportedAt == null ? 'неизвестной даты' : '${Dates.numeric(info.exportedAt!)} ${Dates.time(info.exportedAt!)}'}, '
          '${info.totalRows} записей, схема v${info.schemaVersion}.\n\n'
          'ВСЕ текущие данные будут заменены. Перед этим будет создана автоматическая копия.',
      action: 'Восстановить',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final safety = await service.restore(json);
      ref.invalidate(localBackupsProvider);
      if (mounted) showSnack(context, 'Данные восстановлены. Предыдущие сохранены в ${safety.name}');
    } on DomainException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } catch (e) {
      if (mounted) showSnack(context, 'Восстановление не выполнено, данные не изменены: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _localActions(BackupEntry f) async {
    final r = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: const Text('Поделиться'), onTap: () => Navigator.pop(ctx, 'share')),
          ListTile(title: const Text('Восстановить из этой копии'), onTap: () => Navigator.pop(ctx, 'restore')),
          ListTile(
              title: Text('Удалить копию', style: TextStyle(color: AppPalette.of(ctx).error)),
              onTap: () => Navigator.pop(ctx, 'delete')),
        ]),
      ),
    );
    if (!mounted) return;
    if (r == 'share') await _share(f);
    if (r == 'restore') await _restore(() => ref.read(backupServiceProvider).store.read(f));
    if (!mounted) return;
    if (r == 'delete') {
      final ok = await confirmDelete(context, title: 'Удалить копию?', message: 'Копия будет удалена безвозвратно.');
      if (ok) {
        await ref.read(backupServiceProvider).store.delete(f);
        ref.invalidate(localBackupsProvider);
      }
    }
  }
}
