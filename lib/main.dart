import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/events/models/event_model.dart';
import 'features/events/providers/event_provider.dart';
import 'features/events/screens/home_screen.dart';
import 'features/events/services/event_cache_service.dart';
import 'features/events/services/event_service.dart';
import 'features/events/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');
  await Hive.initFlutter();

  final importanceLevelAdapter = ImportanceLevelAdapter();
  final eventModelAdapter = EventModelAdapter();
  if (!Hive.isAdapterRegistered(importanceLevelAdapter.typeId)) {
    Hive.registerAdapter(importanceLevelAdapter);
  }
  if (!Hive.isAdapterRegistered(eventModelAdapter.typeId)) {
    Hive.registerAdapter(eventModelAdapter);
  }
  await Hive.openBox<EventModel>(AppConstants.birthdaysBoxName);

  // Never use service-role key in frontend apps. It bypasses RLS and would
  // expose full database access if the app bundle is reverse-engineered.
  await Supabase.initialize(
    url: _getRequiredEnv('SUPABASE_URL'),
    anonKey: _getRequiredEnv('SUPABASE_ANON_KEY'),
  );

  await NotificationService.instance.initialize();

  runApp(const BirthdayApp());
}

String _getRequiredEnv(String key) {
  final value = dotenv.env[key];
  if (value == null || value.isEmpty) {
    throw StateError('Missing required env key: $key');
  }
  return value;
}

class BirthdayApp extends StatelessWidget {
  const BirthdayApp({super.key});
  static final EventService _eventService = EventService();
  static final EventCacheService _cacheService = EventCacheService();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<EventProvider>(
          create: (_) => EventProvider(
            eventService: _eventService,
            cacheService: _cacheService,
            notificationService: NotificationService.instance,
          )..loadBirthdays(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'WishB',
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
