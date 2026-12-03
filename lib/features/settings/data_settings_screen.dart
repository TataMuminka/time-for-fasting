import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/controllers/app_controller.dart';
import '../../app/theme.dart';
import '../../data/db/repositories.dart';
import '../../data/services/backup_service.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/dialog_actions.dart';
import '../fasting/fast_controller.dart';
import '../onboarding/onboarding_controller.dart';
import '../plans/plan_controller.dart';
import '../tracking/tracking_controller.dart';

class DataSettingsScreen extends WatchingWidget {
  const DataSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = watchIt<AppController>();
    final theme = Theme.of(context);
    final messenger = ScaffoldMessenger.of(context);

    Future<void> exportBackup() async {
      try {
        final service = di<BackupService>();
        final file = await service.writeBackupFile();
        try {
          final result = await SharePlus.instance.share(
            ShareParams(
              files: [XFile(file.path, mimeType: 'application/json')],
              subject: '${'app_name'.tr()} — backup',
              text: 'backup_share_hint'.tr(),
            ),
          );
          if (result.status != ShareResultStatus.dismissed) {
            messenger.showSnackBar(
              SnackBar(content: Text('backup_exported'.tr())),
            );
          }
        } finally {
          // The export holds health data; do not leave it in the temp folder.
          if (await file.exists()) await file.delete();
        }
      } catch (error) {
        messenger.showSnackBar(
          SnackBar(content: Text('${'backup_error'.tr()}: $error')),
        );
      }
    }

    Future<void> importBackup() async {
      final confirmed = await showAppConfirmDialog(
        context,
        title: 'import_backup'.tr(),
        message: 'import_backup_confirm'.tr(),
        confirmLabel: 'import'.tr(),
      );
      if (confirmed != true) return;
      try {
        final picked = await FilePicker.pickFile(
          dialogTitle: 'choose_backup_file'.tr(),
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
        if (picked == null) return;
        final bytes = await picked.readAsBytes();
        final fastController = di<FastController>();
        late final BackupSummary summary;
        // A running tick could write with ids that the import is replacing.
        fastController.pause();
        try {
          summary = await di<BackupService>().importBytes(bytes);
          // The repositories cache their rows in memory, so the import has to
          // refresh them before the controllers read the new data.
          await di<FastRepository>().load();
          await di<PlanRepository>().load();
          await di<PlanTemplateRepository>().load();
          await di<TrackingRepository>().load();
          await app.reloadSettings();
          await di<PlanController>().init();
          di<TrackingController>().reload();
        } finally {
          await fastController.resume();
        }
        if (!context.mounted) return;
        context.setLocale(Locale(app.locale.languageCode));
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('import_success_title'.tr()),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('backup_imported_count'.tr(args: ['${summary.total}'])),
                const SizedBox(height: 8),
                Text(
                  '${'fast'.tr()}: ${summary.fasts} · '
                  '${'weight'.tr()}: ${summary.weights} · '
                  '${'blood'.tr()}: ${summary.blood} · '
                  '${'notes'.tr()}: ${summary.notes}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text('ok'.tr()),
              ),
            ],
          ),
        );
        if (context.mounted) context.go('/dashboard');
      } on BackupException catch (error) {
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
      } catch (error) {
        messenger.showSnackBar(
          SnackBar(content: Text('${'backup_error'.tr()}: $error')),
        );
      }
    }

    Future<void> saveBackup() async {
      try {
        final service = di<BackupService>();
        final bytes = await service.buildBackupBytes();
        final saved = await FilePicker.saveFile(
          fileName: service.suggestedFileName(),
          bytes: bytes,
          mimeType: 'application/json',
          dialogTitle: 'save_backup'.tr(),
        );
        if (saved == null) return;
        messenger.showSnackBar(SnackBar(content: Text('backup_saved'.tr())));
      } on BackupException catch (error) {
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
      } catch (error) {
        messenger.showSnackBar(
          SnackBar(content: Text('${'backup_error'.tr()}: $error')),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text('data'.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SectionTitle('data_and_backup'.tr()),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.save_alt,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text('save_backup'.tr()),
                  subtitle: Text('save_backup_subtitle'.tr()),
                  onTap: saveBackup,
                ),
                const Divider(height: 20),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.ios_share,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text('export_backup'.tr()),
                  subtitle: Text('export_backup_subtitle'.tr()),
                  onTap: exportBackup,
                ),
                const Divider(height: 20),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.file_download_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text('import_backup'.tr()),
                  subtitle: Text('import_backup_subtitle'.tr()),
                  onTap: importBackup,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionTitle('statistics'.tr()),
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.query_stats, color: AppColors.danger),
              title: Text('clear_stats'.tr()),
              subtitle: Text('clear_stats_subtitle'.tr()),
              onTap: () async {
                final confirmed = await showAppConfirmDialog(
                  context,
                  title: 'clear_stats'.tr(),
                  message: 'clear_stats_confirm'.tr(),
                  confirmLabel: 'clear'.tr(),
                  danger: true,
                );
                if (confirmed == true) {
                  await di<FastController>().resetStats();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('stats_cleared'.tr())),
                    );
                  }
                }
              },
            ),
          ),
          const SizedBox(height: 14),
          SectionTitle('reset_section'.tr()),
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.delete_outline,
                color: AppColors.danger,
              ),
              title: Text('reset_all'.tr()),
              subtitle: Text('reset_all_subtitle'.tr()),
              onTap: () async {
                final confirmed = await showAppConfirmDialog(
                  context,
                  title: 'reset_all'.tr(),
                  message: 'reset_all_confirm'.tr(),
                  confirmLabel: 'reset'.tr(),
                  danger: true,
                );
                if (confirmed == true) {
                  await app.resetAll();
                  di<OnboardingController>().reset();
                  if (context.mounted) context.go('/dashboard');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
