import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/menu/menu.dart';
import 'package:timal/pages/onbording/onbording.dart';

class SplashPage extends StatefulWidget {
  final void Function(String) changeLang;

  const SplashPage({
    required this.changeLang,
    super.key,
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool showOnBordingPage = false;
  bool showLoginPage = false;

  @override
  void initState() {
    super.initState();
    _loadInitFunction();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _loadInitFunction() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? onBordingPage = prefs.getBool('onbordingpage');
    final bool? loginPage = prefs.getBool('loginpage');
    //await prefs.setBool('onbordingpage', false);
    if (context.mounted) {
      setState(() {
        showOnBordingPage = onBordingPage.toString() == 'true' ? true : false;
        showLoginPage = loginPage.toString() == 'true' ? true : false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextScreen = showOnBordingPage
        ? showLoginPage
            ? MenuPage(
                changeLang: widget.changeLang,
              )
            : LoginPage(
                changeLang: widget.changeLang,
              )
        : OnBordingPage(
            changeLang: widget.changeLang,
          );

    return FlutterSplashScreen.fadeIn(
      backgroundColor: Colors.white,
      /* onInit: () {
        debugPrint("On Init");
      },
      onEnd: () {
        debugPrint("On End");
      }, */
      childWidget: SizedBox(
        height: 200,
        width: 200,
        child: Image.asset("assets/images/timal.png"),
      ),
      nextScreen: nextScreen,
    );

    /* return FlutterSplashScreen.gif(
      useImmersiveMode: true,
      gifPath: 'assets/gifs/example.gif',
      gifWidth: 300,
      gifHeight: 300,
      nextScreen: showOnBordingPage
          ? showLoginPage
              ? MenuPage(
                  changeLang: widget.changeLang,
                )
              : LoginPage(
                  changeLang: widget.changeLang,
                )
          : OnBordingPage(
              changeLang: widget.changeLang,
            ),
      duration: const Duration(milliseconds: 3515),
    ); */
  }
}
