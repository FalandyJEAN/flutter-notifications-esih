import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  await _requestNotificationPermission();
  runApp(const MyApp());
}

Future<void> _requestNotificationPermission() async {
  // Request notification permission (Android 13+)
  final status = await Permission.notification.status;
  if (status.isDenied) {
    await Permission.notification.request();
  }

  // Request exact alarm permission (Android 14+ / API 34+)
  if (Platform.isAndroid) {
    final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
    if (!exactAlarmStatus.isGranted) {
      await Permission.scheduleExactAlarm.request();
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notification Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final notificationService = NotificationService();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Flutter Notification Demo'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Chwazi yon tip notifikasyon:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              _buildNotificationButton(
                context,
                title: 'Notifikasyon Imedya',
                description: 'Voye yon notifikasyon touswit.',
                icon: Icons.notifications_active,
                onPressed: () => notificationService.showInstantNotification(),
              ),

              const SizedBox(height: 15),

              _buildNotificationButton(
                context,
                title: 'Notifikasyon Pwograme (5s)',
                description: 'Ap parèt apre 5 segonn.',
                icon: Icons.timer,
                onPressed: () =>
                    notificationService.showScheduledNotification(),
              ),

              const SizedBox(height: 15),

              _buildNotificationButton(
                context,
                title: 'Notifikasyon Repete (Chak minit)',
                description: 'Ap repete chak minit.',
                icon: Icons.repeat,
                onPressed: () =>
                    notificationService.showRepeatingNotification(),
              ),

              const SizedBox(height: 15),

              _buildNotificationButton(
                context,
                title: 'Gwo Tèks Notifikasyon',
                description: 'Notifikasyon ki gen anpil tèks.',
                icon: Icons.text_fields,
                onPressed: () => notificationService.showBigTextNotification(),
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: () => notificationService.cancelAllNotifications(),
                icon: const Icon(Icons.cancel),
                label: const Text('Anile Tout Notifikasyon'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade100,
                  foregroundColor: Colors.red.shade900,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 28, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
