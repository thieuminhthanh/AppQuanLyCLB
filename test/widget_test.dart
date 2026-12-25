import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humg_it_club_manager/core/constants/seed_data.dart';
import 'package:humg_it_club_manager/models/models.dart';

void main() {
  test('Seed data contains 28 active members and 9 events', () {
    expect(SeedData.members.length, 28);
    expect(SeedData.events.length, 9);
    expect(SeedData.sv5tHonorees.length, 5);
  });

  test('Admin and member roles are configured correctly', () {
    final admin = SeedData.members.firstWhere(
      (m) => m.username == 'thieuminhthanh',
    );
    expect(admin.role, UserRole.admin);
    expect(admin.password, '04112003');
  });

  testWidgets('Basic MaterialApp renders club name', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Text(SeedData.clubFullName)),
      ),
    );
    expect(find.text(SeedData.clubFullName), findsOneWidget);
  });
}
