import 'package:bliss_mobile/visa_ticket_holidays/screens/travel_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the travel portal dashboard', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TravelDashboardScreen()));

    expect(find.text('Bliss Connect Travel Services Portal'), findsOneWidget);
  });
}
