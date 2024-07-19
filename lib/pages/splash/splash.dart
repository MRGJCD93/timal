import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/menu/menu.dart';
import 'package:timal/pages/onbording/onbording.dart';
import 'package:timal/pages/splash/functions/load_inti.dart';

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
    final bool onBordingPage = await loadInitFunction();
    final bool loginPage = await loadLogintFunction();
    setState(() {
      showOnBordingPage = onBordingPage;
      showLoginPage = loginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FlutterSplashScreen.gif(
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
    );
  }
}
