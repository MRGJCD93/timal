import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_onboarding_slider/flutter_onboarding_slider.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/onbording/functions/set_finish.dart';
import 'package:timal/pages/register/register.dart';

class OnBordingPage extends StatefulWidget {
  final void Function(String) changeLang;

  const OnBordingPage({
    required this.changeLang,
    super.key,
  });

  @override
  OnBordingPageState createState() => OnBordingPageState();
}

class OnBordingPageState extends State<OnBordingPage> {
  final Color kDarkBlueColor = const Color(0xFF053149);
  final PageController _pageController = PageController();

  void _changeLanguageAndPage(String lang) {
    widget.changeLang(lang);
    // Avanza a la siguiente página
    _pageController.nextPage(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiStreamLanguage(
      screenRoute: const ['onbording'],
      builder: (c, langdata) => OnBoardingSlider(
        pageController: _pageController, // Añade el controlador aquí
        centerBackground: true,
        finishButtonText: langdata.getValue(route: ['register']),
        onFinish: () {
          setLogin();
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (context) => RegisterPage(
                changeLang: widget.changeLang,
              ),
            ),
          );
        },
        finishButtonStyle: const FinishButtonStyle(
          backgroundColor: Color(0xFF163564),
        ),
        skipTextButton: Text(
          langdata.getValue(route: ['skip']),
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Text(
          langdata.getValue(route: ['login']),
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailingFunction: () {
          setLogin();
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (context) => LoginPage(
                changeLang: widget.changeLang,
              ),
            ),
          );
        },
        controllerColor: kDarkBlueColor,
        totalPage: 2,
        headerBackgroundColor: Colors.white,
        pageBackgroundColor: Colors.white,
        background: [
          Image.asset(
            'assets/images/translate.png',
            height: 200,
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(140.0),
            child: Image.asset(
              'assets/images/timal_jobs.png',
              height: 500,
            ),
          )
          /* 
          Image.asset(
            'assets/images/onbording_2.png',
            height: 400,
          ),
          Image.asset(
            'assets/images/onbording_3.png',
            height: 400,
          ), */
        ],
        speed: 1.8,
        pageBodies: [
          Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 200,
                ),
                Text(
                  'Select your language',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: kDarkBlueColor,
                    fontSize: 24.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  'Escoge tu idioma',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(
                  height: 40,
                ),
                Column(
                  children: [
                    ListTile(
                      leading: Image.asset(
                        'assets/images/usa.png',
                        width: 30,
                      ),
                      title: const Text('English'),
                      onTap: () => _changeLanguageAndPage('en_US'),
                    ),
                    ListTile(
                      leading: Image.asset(
                        'assets/images/esp.png',
                        width: 30,
                      ),
                      title: const Text('Español'),
                      onTap: () => _changeLanguageAndPage('es_ES'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 520,
                ),
                Text(
                  langdata.getValue(route: ['text1']),
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          /* Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 430,
                ),
                Text(
                  langdata.getValue(route: ['text2']),
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 430,
                ),
                Text(
                  langdata.getValue(route: ['text3']),
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        */
        ],
      ),
    );
  }
}
