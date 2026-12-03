import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app/core/network/dio_client.dart';
import 'app/core/services/auth_service.dart';
import 'app/core/services/theme_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/meal_local_datasource.dart';
import 'app/data/models/meal_model.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';
import 'hive_registrar.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Bonus B: adapter harus terdaftar sebelum box cache dibuka
  await Hive.initFlutter();
  Hive.registerAdapters();
  await Hive.openBox<MealModel>(MealLocalDataSource.boxName);

  // Bonus C: tema terakhir dibaca sebelum aplikasi tampil
  final themeService = await Get.putAsync(() => ThemeService().init(), permanent: true);

  // Satu DioClient dipakai bersama oleh seluruh RemoteDataSource
  Get.put(DioClient(), permanent: true);
  Get.put(AuthService().init(), permanent: true);

  runApp(
    GetMaterialApp(
      title: 'ResepKita',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeService.themeMode,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}
