import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sample_entries.dart';
import '../models/app_settings.dart';
import '../state/thought_dump_controller.dart';
import 'pin_lock_dialog.dart';

/// Privacy, theme, reflection tone, local PIN, JSON export, and data wipe settings.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final ThoughtDumpController controller;

  Future<void> _showExportDialog(BuildContext context) async {
    final json = controller.exportAsJson();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Local JSON export'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied JSON export to clipboard.')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all entries?'),
        content: const Text(
          'This permanently erases every vent stored on this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await controller.deleteAllEntries();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local entries erased.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.settings;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    Text(
                      'Customize privacy, theme, and reflection tone.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Appearance',
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (selection) =>
                            controller.setThemeMode(selection.first),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Reflection tone',
                      child: Column(
                        children: ReflectionTone.values.map((tone) {
                          final selected = settings.reflectionTone == tone;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              selected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: selected
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                            title: Text(tone.label),
                            subtitle: Text(tone.description),
                            onTap: () => controller.setReflectionTone(tone),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Privacy & Vault lock',
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              settings.hasPin
                                  ? Icons.verified_user_outlined
                                  : Icons.lock_outline_rounded,
                              color: scheme.primary,
                            ),
                            title: Text(
                              settings.hasPin
                                  ? 'Vault PIN is active'
                                  : 'Set a 4-digit Vault PIN',
                            ),
                            subtitle: Text(
                              settings.hasPin
                                  ? 'Stored locally as a salted SHA-256 hash.'
                                  : 'Require a local passcode to open locked entries.',
                            ),
                            trailing: settings.hasPin
                                ? TextButton(
                                    onPressed: () async {
                                      final removed =
                                          await PinLockDialog.showRemove(
                                        context,
                                        controller: controller,
                                      );
                                      if (!removed || !context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Vault PIN removed.'),
                                        ),
                                      );
                                    },
                                    child: const Text('Remove'),
                                  )
                                : FilledButton.tonal(
                                    onPressed: () async {
                                      final created =
                                          await PinLockDialog.showCreate(
                                        context,
                                        controller: controller,
                                      );
                                      if (!created || !context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Local Vault PIN enabled.',
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text('Set PIN'),
                                  ),
                          ),
                          const Divider(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Auto-lock on background'),
                            subtitle: const Text(
                              'Re-lock unlocked entries when the app pauses.',
                            ),
                            value: settings.autoLockOnPause,
                            onChanged: controller.setAutoLockOnPause,
                          ),
                          if (controller.lockedCount > 0) ...[
                            const Divider(height: 8),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.lock_clock_outlined),
                              title: const Text('Lock open entries now'),
                              onTap: () {
                                controller.lockAllSessions();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Locked entries re-secured.'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Your data (100% offline)',
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.download_outlined),
                            title: const Text('Export entries as JSON'),
                            subtitle: Text(
                              '${controller.totalEntries} local ${controller.totalEntries == 1 ? 'entry' : 'entries'}',
                            ),
                            onTap: () => _showExportDialog(context),
                          ),
                          const Divider(height: 8),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.science_outlined),
                            title: const Text('Load sample entries'),
                            subtitle: const Text(
                              'Add 5 example vents locally to preview Vault and Insights.',
                            ),
                            onTap: () async {
                              await controller.mergeSampleEntries(
                                SampleEntries.build(),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Sample entries loaded locally.'),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 8),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.delete_forever_outlined,
                              color: scheme.error,
                            ),
                            title: Text(
                              'Delete all entries',
                              style: TextStyle(color: scheme.error),
                            ),
                            subtitle: const Text(
                              'Wipe every stored vent from this device immediately.',
                            ),
                            onTap: controller.totalEntries == 0
                                ? null
                                : () => _confirmDeleteAll(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'ThoughtDump has no account, no cloud sync, and no analytics. Everything stays on this device.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
