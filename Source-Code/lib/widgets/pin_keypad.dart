import 'package:material_ui/material_ui.dart';

import '../services/pin_service.dart';

/// Reusable 4-digit local passcode keypad with subtle haptic-free visual feedback.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.enteredLength,
    required this.onDigit,
    required this.onBackspace,
    this.errorText,
    this.subtitle,
  });

  final int enteredLength;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final String? errorText;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (subtitle != null) ...[
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(PinService.pinLength, (index) {
            final filled = index < enteredLength;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled
                    ? (errorText != null ? scheme.error : scheme.primary)
                    : Colors.transparent,
                border: Border.all(
                  color: errorText != null
                      ? scheme.error
                      : (filled ? scheme.primary : scheme.outline),
                  width: 1.8,
                ),
              ),
            );
          }),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          child: Center(
            child: errorText == null
                ? null
                : Text(
                    errorText!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row
                  .map(
                    (digit) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: _KeypadButton(
                        label: digit,
                        onPressed: () => onDigit(digit),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 72),
            const SizedBox(width: 16),
            _KeypadButton(
              label: '0',
              onPressed: () => onDigit('0'),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 72,
              height: 48,
              child: IconButton(
                tooltip: 'Backspace',
                onPressed: enteredLength > 0 ? onBackspace : null,
                icon: const Icon(Icons.backspace_outlined),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 72,
      height: 48,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
