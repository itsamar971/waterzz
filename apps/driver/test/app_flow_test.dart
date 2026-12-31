import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waterzz_driver/main.dart';
import 'package:waterzz_driver/mock/mock_store.dart';

void main() {
  testWidgets('driver full flow: sign in, go online, accept and deliver, earnings, sign out', (tester) async {
    MockStore.signedIn.value = false;
    await tester.pumpWidget(const WaterzzDriverApp());

    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();

    // Dashboard shows the assigned tanker and its bookings
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Tanker Alpha'), findsOneWidget);
    expect(find.text('MG Road, Bengaluru'), findsOneWidget);
    expect(find.text('Indiranagar 100 Ft Road'), findsNothing, reason: 'delivered bookings are hidden');

    // Open the pending booking and accept it
    await tester.tap(find.text('MG Road, Bengaluru'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery'), findsOneWidget);
    expect(find.textContaining('(map shows with Google Maps key)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('accept')));
    await tester.pumpAndSettle();
    expect(find.text('Status: accepted'), findsOneWidget);

    // Walk the booking through every status to delivered
    for (final label in ['Mark on the way', 'Mark arrived', 'Mark delivered']) {
      await tester.tap(find.byKey(const Key('next-status')));
      await tester.pumpAndSettle();
      expect(find.text(label), findsNothing, reason: 'button text changes each step');
    }
    expect(find.text('Status: delivered'), findsOneWidget);
    expect(find.byKey(const Key('next-status')), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Go offline and back online
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.text('Online — sharing location'), findsOneWidget);

    // Earnings: 12500 (MG Road is not delivered yet) + 7500 (Indiranagar delivered)
    await tester.tap(find.text('Earnings'));
    await tester.pumpAndSettle();
    expect(find.text('₹ 20000.00'), findsOneWidget);

    // Profile and sign out
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
