import 'package:anime_emb/pages/home_page.dart';
import 'package:anime_emb/services/local_storage_service.dart';
import 'package:anime_emb/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة التخزين المحلي
  await LocalStorageService.init();

  // إعداد شريط الحالة
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const AnimeHavenApp());
}

class AnimeHavenApp extends StatelessWidget {
  const AnimeHavenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anime Haven - عالم الأنمي',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const HomePage(),
      // إعداد الخطوط العربية
      builder: (context, child) {
        return child!;
      },
    );
  }
}
