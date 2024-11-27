import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/menu/menu.dart';
import 'package:timal/pages/splash/splash.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FastCachedImageConfig.init(clearCacheAfter: const Duration(days: 15));
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool showLoginPage = false;

  late MultiLanguageBloc language;

  @override
  void initState() {
    super.initState();
    setOnesignal();
    setlanguage();
    loadLogintFunction();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> setOnesignal() async {
    if (!kIsWeb) {
      //Remove this method to stop OneSignal Debugging
      //OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      OneSignal.initialize("04ef23fb-cbf2-48c9-b5f2-19a9512a59e1");

      OneSignal.Notifications.requestPermission(true);
    }
  }

  Future<void> setlanguage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('languaje');
    if (lang != null) {
      language = MultiLanguageBloc(
        initialLanguage: lang.toString(),
        defaultLanguage: lang.toString(),
        commonRoute: 'common',
        supportedLanguages: ['en_US', 'es_ES'],
      );
      await language.init();
    } else {
      language = MultiLanguageBloc(
        initialLanguage: 'en_US',
        defaultLanguage: 'en_US',
        commonRoute: 'common',
        supportedLanguages: ['en_US', 'es_ES'],
      );
      await language.init();
    }
  }

  Future<void> changeLang(String lang) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    language.changeLanguage(lang);
    await prefs.setString('languaje', lang);
  }

  void loadLogintFunction() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    //await prefs.setBool('loginpage', false);
    //await prefs.setBool('onbordingpage', false);
    final bool? loginPage = prefs.getBool('loginpage');
    setState(() {
      showLoginPage = loginPage.toString() == 'true' ? true : false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const MaterialColor customSwatch = MaterialColor(
      0xFF163564, // Color base
      <int, Color>{
        50: Color(0xFFe3f2fd), // Light blue
        100: Color(0xFFbbdefb),
        200: Color(0xFF90caf9),
        300: Color(0xFF64b5f6),
        400: Color(0xFF42a5f5),
        500: Color(0xFF163564), // Color base
        600: Color(0xFF1e88e5),
        700: Color(0xFF1976d2),
        800: Color(0xFF1565c0),
        900: Color(0xFF0d47a1),
      },
    );

    return MultiLanguageStart(
      future: setlanguage(),
      builder: (c) => MultiStreamLanguage(
        screenRoute: const ['onbording'],
        builder: (c, langdata) => MaterialApp(
          title: 'Timal',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            primarySwatch: customSwatch,
          ),
          home: kIsWeb
              ? showLoginPage
                  ? MenuPage(
                      changeLang: changeLang,
                    )
                  : LoginPage(
                      changeLang: changeLang,
                    )
              : SplashPage(
                  changeLang: changeLang,
                ),
        ),
      ),
    );
  }
}
