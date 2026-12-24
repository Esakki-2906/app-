import 'package:material_ui/material_ui.dart';

import '../models/emotion_type.dart';
import '../models/vent_entry.dart';
import '../state/thought_dump_controller.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/vent_entry_card.dart';
import 'entry_detail_screen.dart';
import 'pin_lock_dialog.dart';

/// Private chronological list of saved venting entries with live search,
/// emotion filter chips, locked-only filter, and instant lock/delete actions.
class VaultScreen extends StatefulWidget {
  const VaultScreen({
    super.key,
    required this.controller,
    this.onRequestVentTab,
  });

  final ThoughtDumpController controller;
  final VoidCallback? onRequestVentTab;

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _deleteWithUndo(VentEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    await widget.controller.deleteEntry(entry.id);
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Entry deleted from this device.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.controller.undoDelete(),
          ),
        ),
      );
  }

  Future<void> _openEntry(VentEntry entry) async {
    final navigator = Navigator.of(context);
    if (entry.isLocked &&
        widget.controller.hasPin &&
        !widget.controller.isEntryUnlocked(entry.id)) {
      final ok = await PinLockDialog.ensureUnlocked(
        context,
        controller: widget.controller,
      );
      if (!ok || !mounted) return;
      widget.controller.unlockEntryTemporarily(entry.id);
    }
    await navigator.push<void>(
      MaterialPageRoute(
        builder: (_) => EntryDetailScreen(
          controller: widget.controller,
          entryId: entry.id,
        ),
      ),
    );
  }

  Future<void> _toggleEntryLock(VentEntry entry) async {
    if (entry.isLocked && widget.controller.hasPin) {
      final ok = await PinLockDialog.ensureUnlocked(
        context,
        controller: widget.controller,
        title: 'Unlock entry',
        subtitle: 'Enter your PIN to remove the lock on this thought.',
      );
      if (!ok || !mounted) return;
    }
    await widget.controller.toggleLock(entry.id);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final entries = controller.filteredEntries;
        final hasAnyEntries = controller.totalEntries > 0;
        final hasFilters = controller.searchQuery.isNotEmpty ||
            controller.emotionFilter != null ||
            controller.lockedOnly;

        final presentEmotions = controller.emotionCounts.keys.toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Private Vault'),
            actions: [
              if (controller.totalEntries > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Chip(
                    avatar: Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                    label: Text(
                      controller.lockedCount > 0
                          ? '${controller.totalEntries} saved · ${controller.lockedCount} locked'
                          : '${controller.totalEntries} saved',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: !hasAnyEntries
                ? EmptyState(
                    icon: Icons.lock_outline_rounded,
                    title: 'Your Vault is quiet',
                    subtitle:
                        'Saved vents stay exclusively on this device. Speak or write a thought whenever you need to let it out.',
                    action: widget.onRequestVentTab == null
                        ? null
                        : FilledButton.icon(
                            onPressed: widget.onRequestVentTab,
                            icon: const Icon(Icons.mic_rounded),
                            label: const Text('Start a vent'),
                          ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                            child: TextField(
                              controller: _searchController,
                              onChanged: controller.setSearchQuery,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search_rounded),
                                hintText: 'Search thoughts or emotions...',
                                suffixIcon: controller.searchQuery.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear search',
                                        onPressed: () {
                                          _searchController.clear();
                                          controller.setSearchQuery('');
                                        },
                                        icon: const Icon(Icons.close_rounded),
                                      ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 44,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              children: [
                                FilterChip(
                                  selected: controller.lockedOnly,
                                  onSelected: controller.setLockedOnly,
                                  avatar: Icon(
                                    Icons.lock_rounded,
                                    size: 16,
                                    color: controller.lockedOnly
                                        ? scheme.onSecondaryContainer
                                        : scheme.onSurfaceVariant,
                                  ),
                                  label: const Text('Locked'),
                                ),
                                const SizedBox(width: 8),
                                ...presentEmotions.map(
                                  (EmotionType emotion) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: EmotionChip(
                                      emotion: emotion,
                                      compact: true,
                                      selected:
                                          controller.emotionFilter == emotion,
                                      onTap: () =>
                                          controller.setEmotionFilter(emotion),
                                    ),
                                  ),
                                ),
                                if (hasFilters)
                                  TextButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      controller.clearFilters();
                                    },
                                    child: const Text('Reset'),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: entries.isEmpty
                                ? EmptyState(
                                    icon: Icons.filter_list_off_rounded,
                                    title: 'No matching entries',
                                    subtitle:
                                        'Try clearing your search or emotion filter.',
                                    action: OutlinedButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        controller.clearFilters();
                                      },
                                      child: const Text('Clear filters'),
                                    ),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      4,
                                      20,
                                      28,
                                    ),
                                    itemCount: entries.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final entry = entries[index];
                                      return VentEntryCard(
                                        entry: entry,
                                        isUnlocked: controller
                                            .isEntryUnlocked(entry.id),
                                        onTap: () => _openEntry(entry),
                                        onToggleLock: () =>
                                            _toggleEntryLock(entry),
                                        onDelete: () => _deleteWithUndo(entry),
                                      );
                                    },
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
