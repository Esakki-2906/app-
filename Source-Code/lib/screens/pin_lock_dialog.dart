import 'package:material_ui/material_ui.dart';

/// Modal dialog flow for creating, verifying, or removing the local 4-digit PIN.
/// Implemented in M5.
class PinLockDialog extends StatelessWidget {
  const PinLockDialog({super.key});

  @override
  Widget build(BuildContext context) => const Dialog(child: SizedBox.shrink());
}
