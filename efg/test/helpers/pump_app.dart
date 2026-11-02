import 'package:efg/app.dart';
import 'package:efg/core/storage/storage_providers.dart';
import 'package:efg/features/announcements/data/announcements_repository_impl.dart';
import 'package:efg/features/announcements/data/mock_announcements_repository.dart';
import 'package:efg/features/auth/data/auth_repository_impl.dart';
import 'package:efg/features/auth/data/mock_auth_repository.dart';
import 'package:efg/features/calendar/data/calendar_repository_impl.dart';
import 'package:efg/features/calendar/data/mock_calendar_repository.dart';
import 'package:efg/features/home/data/home_repository_impl.dart';
import 'package:efg/features/home/data/mock_home_repository.dart';
import 'package:efg/features/notifications/data/mock_notifications_repository.dart';
import 'package:efg/features/notifications/data/notifications_repository_impl.dart';
import 'package:efg/features/tasks/data/mock_tasks_repository.dart';
import 'package:efg/features/tasks/data/tasks_repository_impl.dart';
import 'package:efg/features/teams/data/mock_teams_repository.dart';
import 'package:efg/features/teams/data/teams_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared helpers for app-level widget tests.
Future<void> setUpTestEnvironment() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await initializeDateFormatting('tr_TR');
}

Future<void> pumpApp(
  WidgetTester tester, {
  Map<String, String> secureStorage = const {},
}) async {
  // Phone-sized surface so the login layout matches the mockups.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  FlutterSecureStorage.setMockInitialValues(Map.of(secureStorage));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(MockAuthRepository(latency: Duration.zero)),
        homeRepositoryProvider.overrideWithValue(MockHomeRepository(latency: Duration.zero)),
        tasksRepositoryProvider.overrideWithValue(MockTasksRepository(latency: Duration.zero)),
        teamsRepositoryProvider.overrideWithValue(MockTeamsRepository(latency: Duration.zero)),
        calendarRepositoryProvider.overrideWithValue(MockCalendarRepository(latency: Duration.zero)),
        announcementsRepositoryProvider.overrideWithValue(MockAnnouncementsRepository(latency: Duration.zero)),
        notificationsRepositoryProvider.overrideWithValue(MockNotificationsRepository(latency: Duration.zero)),
      ],
      child: const IueTechClubApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Logs in through the real login form.
Future<void> logIn(WidgetTester tester, {String email = 'acar.acay@ieu.edu.tr', String password = 'secret123'}) async {
  await tester.enterText(find.byKey(const Key('login_email')), email);
  await tester.enterText(find.byKey(const Key('login_password')), password);
  await tester.tap(find.byKey(const Key('login_submit')));
  await tester.pumpAndSettle();
}

