import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'app_theme.dart';
import 'splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    // options: FirebaseOptions(
    //   apiKey: "AIzaSyAe2a_ygJm8Z_eTCMA1phewT_avy9BxsZQ",
    //   appId: "1:668123176653:android:51aacabfa58f508b81d384",
    //   messagingSenderId: "716985676210",
    //   projectId: "farzan2030-f5a22",
    //   storageBucket: "farzan2030-f5a22.firebasestorage.app",
    // ),
  );
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
    appleProvider: AppleProvider.appAttest, // أو .debug لأغراض التطوير
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  // 540754790
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: AppTheme.lightTheme.copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Tajawal'),
      ),
      darkTheme: AppTheme.darkTheme.copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Tajawal'),
      ),

      title: 'فرزان السداد',
      debugShowCheckedModeBanner: false,

      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', ''), // Arabic
      ],
      locale: const Locale('ar', ''),
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: SplashScreen(),
    );
  }
}
