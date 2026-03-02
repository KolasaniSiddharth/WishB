import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'features/events/models/event_model.dart';
import 'features/events/providers/event_provider.dart';
import 'features/events/screens/home_screen.dart';
import 'features/events/services/event_service.dart';
import 'features/events/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);

  final importanceLevelAdapter = ImportanceLevelAdapter();
  final eventModelAdapter = EventModelAdapter();

  if (!Hive.isAdapterRegistered(importanceLevelAdapter.typeId)) {
    Hive.registerAdapter(importanceLevelAdapter);
  }
  if (!Hive.isAdapterRegistered(eventModelAdapter.typeId)) {
    Hive.registerAdapter(eventModelAdapter);
  }

  await Hive.openBox<EventModel>(AppConstants.birthdaysBoxName);

  await NotificationService.instance.initialize();

  runApp(const BirthdayApp());
}

class BirthdayApp extends StatelessWidget {
  const BirthdayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<EventProvider>(
          create: (_) => EventProvider(
            eventService: EventService(),
            notificationService: NotificationService.instance,
          )..loadBirthdays(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Birthday',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}