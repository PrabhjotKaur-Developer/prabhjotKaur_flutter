import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prabhjotkaur_flutter/theme/app_theme.dart';
import 'package:prabhjotkaur_flutter/views/home_page.dart';
import 'controllers/item_controller.dart';

void main() {
  Get.put(ItemController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ItemController themeController = Get.find();

    return Obx(() => GetMaterialApp(
      title: 'Advanced Item Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeController.isDarkMode.value
          ? ThemeMode.dark
          : ThemeMode.light,
      home: const MyHomePage(),
    ));
  }
}
