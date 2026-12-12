import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';

import 'controller.dart';
import 'home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.menamoner.churchradio.channel.audio',
    androidNotificationChannelName: 'راديو الكنيسة',
    androidNotificationOngoing: true,
  );
  await Ctl.I.init();
  runApp(const ChurchRadioApp());
  _askOnce();
}

Future<void> _askOnce() async {
  try {
    await Permission.notification.request();
    if (!await Permission.ignoreBatteryOptimizations.isGranted) {
      await Permission.ignoreBatteryOptimizations.request();
    }
  } catch (_) {}
}

class ChurchRadioApp extends StatelessWidget {
  const ChurchRadioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'راديو الكنيسة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F6E56)),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
              textScaler: MediaQuery.of(context)
                  .textScaler
                  .clamp(minScaleFactor: 1.0, maxScaleFactor: 1.3)),
          child: child!,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
