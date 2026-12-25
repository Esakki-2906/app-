import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thought_dump/data/local_vent_repository.dart';
import 'package:thought_dump/screens/pin_lock_dialog.dart';
import 'package:thought_dump/screens/vault_screen.dart';
import 'package:thought_dump/services/pin_service.dart';
import 'package:thought_dump/state/thought_dump_controller.dart';
import 'package:thought_dump/theme/app_theme.dart';

void main() {
  const service = PinService();

  group('PinService', () {
    test('validates 4-digit PINs only', () {
      expect(PinService.isValidPin('1234'), isTrue);
      expect(PinService.isValidPin('0000'), isTrue);
      expect(PinService.isValidPin('123'), isFalse);
      expect(PinService.isValidPin('12ab'), isFalse);
    });

    test('salted SHA-256 credentials verify matching PIN and reject wrong PIN', () {
      final creds = service.createCredentials('4829');
      expect(creds.hash, isNot('4829'));
      expect(creds.salt, isNotEmpty);

      expect(
        service.verifyPin(
          pin: '4829',
          expectedHash: creds.hash,
          salt: creds.salt,
        ),
        isTrue,
      );
      expect(
        service.verifyPin(
          pin: '4820',
          expectedHash: creds.hash,
          salt: creds.salt,
        ),
        isFalse,
      );
    });
  });

  testWidgets('PinLockDialog gates locked vault entries until correct PIN entered',
      (tester) async {
    final controller = ThoughtDumpController(
      repository: InMemoryVentRepository(),
    );
    await controller.load();
    final creds = service.createCredentials('2468');
    await controller.setPinCredentials(creds.hash, creds.salt);
    await controller.addEntry(
      transcript: 'Very private locked vent note.',
      isLocked: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: VaultScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    // Tapping locked entry opens the PIN gate instead of the transcript.
    await tester.tap(find.text('Locked entry — tap to view or unlock.'));
    await tester.pumpAndSettle();
    expect(find.text('Unlock private entry'), findsOneWidget);

    // Wrong PIN stays locked and displays an error.
    for (final digit in ['1', '1', '1', '1']) {
      await tester.ensureVisible(find.text(digit));
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Incorrect PIN. Please try again.'), findsOneWidget);

    // Correct PIN opens EntryDetailScreen with transcript visible.
    for (final digit in ['2', '4', '6', '8']) {
      await tester.ensureVisible(find.text(digit));
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Very private locked vent note.'), findsOneWidget);
  });

  testWidgets('PinLockDialog create mode confirms matching digits', (tester) async {
    final controller = ThoughtDumpController(
      repository: InMemoryVentRepository(),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  PinLockDialog.showCreate(context, controller: controller),
              child: const Text('Set PIN'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Set PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Create 4-digit PIN'), findsOneWidget);

    for (final digit in ['1', '3', '5', '7']) {
      await tester.ensureVisible(find.text(digit));
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Confirm your PIN'), findsOneWidget);

    for (final digit in ['1', '3', '5', '7']) {
      await tester.ensureVisible(find.text(digit));
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(controller.hasPin, isTrue);
  });
}
