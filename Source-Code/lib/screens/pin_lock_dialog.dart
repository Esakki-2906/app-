import 'package:material_ui/material_ui.dart';

import '../services/pin_service.dart';
import '../state/thought_dump_controller.dart';
import '../widgets/pin_keypad.dart';

/// Modes supported by [PinLockDialog].
enum PinDialogMode {
  verify,
  create,
  remove,
}

/// Modal 4-digit PIN gate used to create, verify, or remove the local Vault PIN.
class PinLockDialog extends StatefulWidget {
  const PinLockDialog({
    super.key,
    required this.controller,
    required this.mode,
    this.pinService = const PinService(),
    this.title,
    this.subtitle,
  });

  final ThoughtDumpController controller;
  final PinDialogMode mode;
  final PinService pinService;
  final String? title;
  final String? subtitle;

  /// Prompts the user to verify their current PIN. Returns `true` if unlocked
  /// (or immediately `true` when no PIN is configured yet).
  static Future<bool> ensureUnlocked(
    BuildContext context, {
    required ThoughtDumpController controller,
    String? title,
    String? subtitle,
  }) async {
    if (!controller.hasPin) return true;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PinLockDialog(
        controller: controller,
        mode: PinDialogMode.verify,
        title: title ?? 'Unlock private entry',
        subtitle: subtitle ?? 'Enter your 4-digit local Vault PIN.',
      ),
    );
    return result == true;
  }

  static Future<bool> showCreate(
    BuildContext context, {
    required ThoughtDumpController controller,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PinLockDialog(
        controller: controller,
        mode: PinDialogMode.create,
      ),
    );
    return result == true;
  }

  static Future<bool> showRemove(
    BuildContext context, {
    required ThoughtDumpController controller,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PinLockDialog(
        controller: controller,
        mode: PinDialogMode.remove,
      ),
    );
    return result == true;
  }

  @override
  State<PinLockDialog> createState() => _PinLockDialogState();
}

class _PinLockDialogState extends State<PinLockDialog> {
  String _entered = '';
  String? _firstPin;
  String? _error;

  String get _effectiveTitle {
    if (widget.title != null) return widget.title!;
    return switch (widget.mode) {
      PinDialogMode.verify => 'Enter Vault PIN',
      PinDialogMode.create =>
        _firstPin == null ? 'Create 4-digit PIN' : 'Confirm your PIN',
      PinDialogMode.remove => 'Remove Vault PIN',
    };
  }

  String get _effectiveSubtitle {
    if (widget.subtitle != null) return widget.subtitle!;
    return switch (widget.mode) {
      PinDialogMode.verify => 'Stored locally as a salted SHA-256 hash.',
      PinDialogMode.create => _firstPin == null
          ? 'Protects locked vents on this device only.'
          : 'Re-enter the same 4 digits to confirm.',
      PinDialogMode.remove => 'Enter your current PIN to disable the lock.',
    };
  }

  void _onDigit(String digit) {
    if (_entered.length >= PinService.pinLength) return;
    setState(() {
      _error = null;
      _entered += digit;
    });
    if (_entered.length == PinService.pinLength) {
      _handleComplete();
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() {
      _error = null;
      _entered = _entered.substring(0, _entered.length - 1);
    });
  }

  Future<void> _handleComplete() async {
    switch (widget.mode) {
      case PinDialogMode.verify:
        final ok = widget.pinService.verifyPin(
          pin: _entered,
          expectedHash: widget.controller.settings.pinHash,
          salt: widget.controller.settings.pinSalt,
        );
        if (ok) {
          if (mounted) Navigator.of(context).pop(true);
        } else {
          setState(() {
            _entered = '';
            _error = 'Incorrect PIN. Please try again.';
          });
        }
        return;

      case PinDialogMode.remove:
        final ok = widget.pinService.verifyPin(
          pin: _entered,
          expectedHash: widget.controller.settings.pinHash,
          salt: widget.controller.settings.pinSalt,
        );
        if (ok) {
          await widget.controller.clearPin();
          if (mounted) Navigator.of(context).pop(true);
        } else {
          setState(() {
            _entered = '';
            _error = 'Incorrect PIN. Please try again.';
          });
        }
        return;

      case PinDialogMode.create:
        if (_firstPin == null) {
          setState(() {
            _firstPin = _entered;
            _entered = '';
          });
          return;
        }
        if (_firstPin != _entered) {
          setState(() {
            _firstPin = null;
            _entered = '';
            _error = 'PINs did not match. Start again.';
          });
          return;
        }
        final creds = widget.pinService.createCredentials(_entered);
        await widget.controller.setPinCredentials(creds.hash, creds.salt);
        if (mounted) Navigator.of(context).pop(true);
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.12),
                ),
                child: Icon(Icons.lock_rounded, color: scheme.primary),
              ),
              const SizedBox(height: 10),
              Text(
                _effectiveTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              PinKeypad(
                enteredLength: _entered.length,
                onDigit: _onDigit,
                onBackspace: _onBackspace,
                errorText: _error,
                subtitle: _effectiveSubtitle,
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
