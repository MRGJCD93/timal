import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/menu/menu.dart';
import 'package:timal/pages/splash/splash.dart';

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

  final language = MultiLanguageBloc(
    initialLanguage: 'en_US',
    defaultLanguage: 'en_US',
    commonRoute: 'common',
    supportedLanguages: ['en_US', 'es_ES'],
  );

  @override
  void initState() {
    super.initState();
    loadEnv();
    loadLogintFunction();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> loadEnv() async {
    await dotenv.load(fileName: ".env");
  }

  void changeLang(String lang) {
    language.changeLanguage(lang);
  }

  void loadLogintFunction() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    //await prefs.setBool('loginpage', false);
    final bool? loginPage = prefs.getBool('loginpage');
    setState(() {
      showLoginPage = loginPage.toString() == 'true' ? true : false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiLanguageStart(
      future: language.init(),
      builder: (c) => MultiStreamLanguage(
        screenRoute: const ['onbording'],
        builder: (c, langdata) => MaterialApp(
          title: 'Timal',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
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
