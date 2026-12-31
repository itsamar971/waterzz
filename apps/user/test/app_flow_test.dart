import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waterzz_user/main.dart';
import 'package:waterzz_user/mock/mock_store.dart';

void main() {
  testWidgets('customer full flow: sign in, browse, book, track, cancel, sign out', (tester) async {
    MockStore.signedIn.value = false;
    await tester.pumpWidget(const WaterzzUserApp());

    // Login screen
    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();

    // Tankers list
    expect(find.text('Available tankers'), findsOneWidget);
    expect(find.text('Tanker Alpha'), findsOneWidget);
    expect(find.text('Tanker Gamma'), findsNothing, reason: 'offline tankers are hidden');

    // Search filters the list
    await tester.enterText(find.byType(TextField).first, 'beta');
    await tester.pumpAndSettle();
    expect(find.text('Tanker Beta'), findsOneWidget);
    expect(find.text('Tanker Alpha'), findsNothing);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    // Detail and booking
    await tester.tap(find.text('Tanker Alpha'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Delivery address'), 'Test Street 1');
    await tester.enterText(find.widgetWithText(TextField, 'Litres'), '2000');
    await tester.pump();
    expect(find.textContaining('5000.00'), findsOneWidget, reason: '2000 L x 2.50 estimate');
    await tester.tap(find.textContaining('Book now'));
    await tester.pumpAndSettle();
    expect(find.text('Booking sent. The driver will confirm shortly.'), findsOneWidget);

    // Bookings tab shows the new pending booking, which can be cancelled
    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Test Street 1'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancel').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Status: cancelled'), findsWidgets);

    // Tracking screen opens for an on-the-way booking
    await tester.tap(find.byKey(const Key('booking-b-1')));
    await tester.pumpAndSettle();
    expect(find.text('Track delivery'), findsOneWidget);
    expect(find.textContaining('Tanker Beta is at'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Profile and sign out
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
